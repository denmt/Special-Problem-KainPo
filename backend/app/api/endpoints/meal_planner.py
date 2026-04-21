"""
Recipe-first hybrid meal plan generation.

Flow:
  1. CSP  → daily exchange prescription (how many Rice/Meat/Veg/etc. per day)
  2. For each of the 5 meal times, determine which food groups it should cover
  3. For each meal slot across 7 days:
       a. Find the recipe (matching meal_type) whose ingredients best cover
          the needed food groups — scored by group overlap, variety-penalised
       b. Tier 1 recipe (has recipe_ingredients in DB):
            exact exchange items + kcal are derived from recipe_ingredients
       c. Tier 2 recipe (scraped, no recipe_ingredients):
            each ingredient is keyword-classified, then mapped to the FEL
            household measure for 1 exchange — scraped quantities are discarded
       d. Gaps (groups the recipe doesn't cover) are filled with suggested
          "add on the side" exchange items from the food_exchanges table
  4. For each day a DailyExchangeTable is computed:
       prescribed (from CSP) vs actual (from slot exchange counts) per group
  5. Save recipe_id rows to meal_plan_items; return full weekly plan
"""

from fastapi import APIRouter
from pydantic import BaseModel
from typing import List, Optional, Dict, Set, Tuple
from datetime import date, timedelta
import logging
import hashlib
import math
import random
import re

from app.core.constraint_satisfaction import ConstraintSatisfactionSolver
from app.core.recipe_classifier import classify_ingredient
from app.models.domain import FoodGroup, FoodExchangeItem, DailyExchangePrescription
from app.core.supabase_client import get_supabase_admin
from app.core.meal_plan_ai import ai_select_meals

router = APIRouter()
logger = logging.getLogger(__name__)

MEAL_TIMES = ["Breakfast", "AM Snack", "Lunch", "PM Snack", "Dinner"]

# Canonical food groups each meal time should cover.
# Used for recipe scoring and gap-filling suggestions.
# Canonical food groups each meal should cover — follows FEL 4th Ed. Table 1.6
# Breakfast : Veg, Fruit, Rice C (bread), Milk, Meat LF, Fat, Sugar
# AM Snack  : Fruit, Rice B
# Lunch     : Veg, Fruit, Rice B, Meat MF, Fat
# PM Snack  : Rice A, Sugar
# Dinner    : Veg, Fruit, Rice B  (no meat/fat per FEL sample distribution)
MEAL_GROUPS: Dict[str, Set[str]] = {
    "Breakfast": {
        FoodGroup.VEGETABLE.value,
        FoodGroup.FRUIT.value,
        FoodGroup.RICE_C.value,
        FoodGroup.MILK_WHOLE.value,     # fallback only — prescription path uses dynamic milk group
        FoodGroup.MEAT_LOW_FAT.value,
        FoodGroup.FAT.value,
        FoodGroup.SUGAR.value,
    },
    "AM Snack": {
        FoodGroup.FRUIT.value,
        FoodGroup.RICE_B.value,
    },
    "Lunch": {
        FoodGroup.VEGETABLE.value,
        FoodGroup.FRUIT.value,
        FoodGroup.RICE_A.value,   # arroz caldo / bihon guisado / sotanghon
        FoodGroup.RICE_B.value,
        FoodGroup.RICE_C.value,   # pasta/noodle lunches cover Rice C
        FoodGroup.MEAT_MED_FAT.value,
        FoodGroup.FAT.value,
    },
    "PM Snack": {
        FoodGroup.RICE_A.value,
        FoodGroup.SUGAR.value,
    },
    "Dinner": {
        FoodGroup.VEGETABLE.value,
        FoodGroup.FRUIT.value,
        FoodGroup.RICE_B.value,
        FoodGroup.RICE_C.value,   # noodle/pasta dinners cover Rice C
        FoodGroup.MEAT_MED_FAT.value,
        FoodGroup.FAT.value,
    },
}

# kcal per 1 exchange — FEL 4th Ed. reference values used for kcal totals
_EXCHANGE_KCAL: Dict[str, int] = {
    FoodGroup.VEGETABLE.value:     16,
    FoodGroup.FRUIT.value:         40,
    FoodGroup.MILK_WHOLE.value:   170,
    FoodGroup.MILK_LOW_FAT.value: 125,
    FoodGroup.MILK_NON_FAT.value:  80,
    FoodGroup.RICE_A.value:        92,
    FoodGroup.RICE_B.value:       100,
    FoodGroup.RICE_C.value:       108,
    FoodGroup.MEAT_LOW_FAT.value:  41,
    FoodGroup.MEAT_MED_FAT.value:  86,
    FoodGroup.MEAT_HIGH_FAT.value:122,
    FoodGroup.FAT.value:           45,
    FoodGroup.SUGAR.value:         20,
}

# Maps exchange_component group abbreviations (used in the DB's Selected/Special
# rows) to the canonical FoodGroup value strings used everywhere else in code.
_COMP_GROUP_MAP: Dict[str, str] = {
    "HF Meat":   FoodGroup.MEAT_HIGH_FAT.value,
    "MF Meat":   FoodGroup.MEAT_MED_FAT.value,
    "LF Meat":   FoodGroup.MEAT_LOW_FAT.value,
    "Rice A":    FoodGroup.RICE_A.value,
    "Rice B":    FoodGroup.RICE_B.value,
    "Rice C":    FoodGroup.RICE_C.value,
    "Fat":       FoodGroup.FAT.value,
    "Sugar":     FoodGroup.SUGAR.value,
    "Vegetable": FoodGroup.VEGETABLE.value,
    "Fruit":     FoodGroup.FRUIT.value,
    "Milk":      FoodGroup.MILK_WHOLE.value,
}

# Filipino ↔ English synonym pairs for FEL item-name matching.
# Lets _best_fel_match score "Hipon, sugpo" correctly when the raw ingredient says "shrimp".
_FEL_SYNONYMS: Dict[str, str] = {
    # Seafood
    "hipon": "shrimp",     "shrimp": "hipon",
    "pusit": "squid",      "squid": "pusit",
    "alimango": "crab",    "crab": "alimango",
    "alimasag": "crab",
    "tahong": "mussel",    "mussel": "tahong",
    "halaan": "clam",      "clam": "halaan",
    "talaba": "oyster",    "oyster": "talaba",
    "bangus": "milkfish",  "milkfish": "bangus",
    
    # Meat / poultry
    "manok": "chicken",    "chicken": "manok",
    "baboy": "pork",       "pork": "baboy",
    "baka": "beef",        "beef": "baka",
    "itlog": "egg",        "egg": "itlog",
    "tokwa": "tofu",       "tofu": "tokwa",
    "kasim": "shoulder",   "shoulder": "kasim",
    "pigue": "leg",        "liempo": "belly",
    "giniling": "ground",  "ground": "giniling",
    "pecho": "brisket",    "brisket": "pecho",
    "bulalo": "shank",     "shank": "bulalo",
    # Vegetables
    "sibuyas": "onion",    "onion": "sibuyas",
    "kamatis": "tomato",   "tomato": "kamatis",
    "sitaw": "bean",       "bean": "sitaw",
    "kalabasa": "squash",  "squash": "kalabasa",
    "talong": "eggplant",  "eggplant": "talong",
    "sayote": "chayote",   "chayote": "sayote",
    "labanos": "radish",   "radish": "labanos",
    "bawang": "garlic",    "garlic": "bawang",
    "kabute": "mushroom",  "mushroom": "kabute",
    "sitsaro": "peas",     "peas": "sitsaro",
    "repolyo": "cabbage",  "cabbage": "repolyo",
    "patatas": "potato",   "potato": "patatas",
    "karot": "carrot",     "carrot": "karot",
    "ampalaya": "gourd",
    "upo": "gourd",
    "sili": "pepper",        "pepper": "sili",
    "kinchay": "celery",     "celery": "kinchay",
    # Fruit / starch
    "saging": "banana",    "banana": "saging",
    "mangga": "mango",     "mango": "mangga",
    "pinya": "pineapple",  "pineapple": "pinya",
    # Juice form — maps "juice" ↔ "katas" so "pineapple juice" scores higher
    # against "Pineapple Juice (Pinya, katas)" than against "Pinya (cubed)"
    "juice": "katas",      "katas": "juice",
    "shake": "katas",
}

# Unicode fraction char → float value (for measure normalisation)
_UNICODE_FRAC_TO_FLOAT = {
    "½": 0.5,   "¼": 0.25,  "¾": 0.75,
    "⅓": 1/3,   "⅔": 2/3,
    "⅛": 0.125, "⅜": 0.375, "⅝": 0.625, "⅞": 0.875,
    "⅙": 1/6,   "⅕": 0.2,
}

# Strips leading quantity + unit from a scraped ingredient string.
# Requires a leading digit or fraction char so words like "cucumber" are safe.
# e.g. "¼ lb. shrimp (deveined)" → "shrimp (deveined)"
#      "5 pieces quail eggs"     → "quail eggs"
#      "Salt and pepper to taste" → "Salt and pepper to taste"  (unchanged)
_QTY_PREFIX = re.compile(
    r'^[\d½¼¾⅓⅔⅛⅜⅝⅞⅙⅕][\d\s½¼¾⅓⅔⅛⅜⅝⅞⅙⅕./]*'
    r'(?:lbs?\.?|oz\.?|ounces?|cups?|tbsps?\.?|tsps?\.?|'
    r'teaspoons?|tablespoons?|pieces?|pcs?\.?|g\b|kg\b|ml\b|'
    r'cloves?|stalks?|heads?|bunches?|slices?|cans?|sachets?)?'
    r'\s*',
    re.IGNORECASE,
)


def _strip_qty(text: str) -> str:
    """Remove the leading quantity + unit from a scraped ingredient string."""
    return _QTY_PREFIX.sub("", text, count=1).strip()


def _fmt_measure(measure: str) -> str:
    """
    Replace Unicode fraction characters in a measure string with decimals.
    e.g. "½ cup" → "0.5 cup", "1¼ cups" → "1.25 cups", "⅓ cup boiled" → "0.33 cup boiled"
    """
    result = measure
    for frac, val in _UNICODE_FRAC_TO_FLOAT.items():
        if frac not in result:
            continue
        # Mixed number: digit immediately before the fraction → sum (e.g. "1¼" → "1.25")
        def _sub(m, v=val):
            total = int(m.group(1)) + v
            return f"{total:.2f}".rstrip("0").rstrip(".")
        result = re.sub(r"(\d)" + re.escape(frac), _sub, result)
        # Standalone fraction
        result = result.replace(frac, f"{val:.2f}".rstrip("0").rstrip("."))
    return result


# FEL 4th Ed. standard macros (protein_g, carbs_g, fats_g) per 1 exchange —
# used as fallback when no food_exchanges row exists for the group.
_GROUP_MACROS: Dict[str, tuple] = {
    FoodGroup.VEGETABLE.value:     (1,  3, 0),
    FoodGroup.FRUIT.value:         (0, 10, 0),
    FoodGroup.MILK_WHOLE.value:    (8, 12, 10),
    FoodGroup.MILK_LOW_FAT.value:  (8, 12,  5),
    FoodGroup.MILK_NON_FAT.value:  (8, 12,  0),
    FoodGroup.RICE_A.value:        (0, 23,  0),
    FoodGroup.RICE_B.value:        (2, 23,  0),
    FoodGroup.RICE_C.value:        (4, 23,  0),
    FoodGroup.MEAT_LOW_FAT.value:  (8,  0,  1),   # FEL Table 2.6
    FoodGroup.MEAT_MED_FAT.value:  (8,  0,  6),
    FoodGroup.MEAT_HIGH_FAT.value: (8,  0, 10),
    FoodGroup.FAT.value:           (0,  0,  5),
    FoodGroup.SUGAR.value:         (0,  5,  0),
}

# Canonical display order for the exchange table rows
_GROUP_ORDER: List[str] = [
    FoodGroup.VEGETABLE.value,
    FoodGroup.FRUIT.value,
    FoodGroup.MILK_NON_FAT.value,
    FoodGroup.MILK_LOW_FAT.value,
    FoodGroup.MILK_WHOLE.value,
    FoodGroup.RICE_A.value,
    FoodGroup.RICE_B.value,
    FoodGroup.RICE_C.value,
    FoodGroup.MEAT_LOW_FAT.value,
    FoodGroup.MEAT_MED_FAT.value,
    FoodGroup.MEAT_HIGH_FAT.value,
    FoodGroup.FAT.value,
    FoodGroup.SUGAR.value,
]


# ─── Per-meal exchange fractions (FEL 4th Ed. Table 1.6) ─────────────────────
#
# Each food group is distributed across the meal times it appears in.
# Fractions sum to 1.0 for each group.  Used to scale exchange quantities
# per slot so that the daily total matches the CSP prescription.
#
#   Group        | Bfast | AM  | Lunch | PM  | Dinner
#   -------------|-------|-----|-------|-----|-------
#   Vegetable    |  1/3  |  —  |  1/3  |  —  |  1/3
#   Fruit        |  1/4  | 1/4 |  1/4  |  —  |  1/4
#   Milk         |  1    |  —  |   —   |  —  |   —
#   Rice A       |   —   |  —  |   —   |  1  |   —
#   Rice B       |   —   | 1/8 |  4/8  |  —  |  3/8
#   Rice C       |  1    |  —  |   —   |  —  |   —
#   LF Meat      |  1    |  —  |   —   |  —  |   —
#   MF Meat      |   —   |  —  |  1/2  |  —  |  1/2   ← Pinggang Pinoy: meat at both main meals
#   Fat          |  1/4  |  —  |  1/2  |  —  |  1/4   ← split across Breakfast + Lunch + Dinner
#   Sugar        |  2/3  |  —  |   —   | 1/3 |   —
PER_MEAL_FRACTIONS: Dict[str, Dict[str, float]] = {
    FoodGroup.VEGETABLE.value: {
        "Breakfast": 1/3, "Lunch": 1/3, "Dinner": 1/3,
    },
    FoodGroup.FRUIT.value: {
        "Breakfast": 1/4, "AM Snack": 1/4, "Lunch": 1/4, "Dinner": 1/4,
    },
    FoodGroup.MILK_WHOLE.value:   {"Breakfast": 1.0},
    FoodGroup.MILK_LOW_FAT.value: {"Breakfast": 1.0},
    FoodGroup.MILK_NON_FAT.value: {"Breakfast": 1.0},
    FoodGroup.RICE_A.value: {
        # PM Snack gets the majority; Lunch can also have arroz caldo / bihon guisado
        "PM Snack": 2/3, "Lunch": 1/3,
    },
    FoodGroup.RICE_B.value: {
        "AM Snack": 1/8, "Lunch": 4/8, "Dinner": 3/8,
    },
    FoodGroup.RICE_C.value: {
        # Split across main meals: Breakfast (bread/oats), Lunch (pasta/noodles),
        # Dinner (noodles/pasta).  Fractions sum to 1.0; rounded to 0.5 per slot.
        "Breakfast": 1/3, "Lunch": 1/3, "Dinner": 1/3,
    },
    FoodGroup.MEAT_LOW_FAT.value:    {"Breakfast": 1.0},
    FoodGroup.MEAT_MED_FAT.value: {"Lunch": 1/2, "Dinner": 1/2},
    FoodGroup.FAT.value: {
        "Breakfast": 1/4, "Lunch": 1/2, "Dinner": 1/4,
    },
    FoodGroup.SUGAR.value: {
        "Breakfast": 2/3, "PM Snack": 1/3,
    },
}


def _per_meal_exchange_targets(
    meal_time: str,
    prescription: DailyExchangePrescription,
) -> Dict[str, float]:
    """
    Return the target exchange count for each food group in this meal time.
    Values are the daily prescription total × the Table 1.6 fraction for
    this meal.  Groups not assigned to this meal return 0 (excluded).
    """
    milk_group = (prescription.milk_group or FoodGroup.MILK_WHOLE).value
    daily_totals: Dict[str, float] = {
        FoodGroup.VEGETABLE.value:    prescription.veg_exchanges,
        FoodGroup.FRUIT.value:        prescription.fruit_exchanges,
        milk_group:                   prescription.milk_exchanges,
        FoodGroup.RICE_A.value:       prescription.rice_a_exchanges,
        FoodGroup.RICE_B.value:       prescription.rice_b_exchanges,
        FoodGroup.RICE_C.value:       prescription.rice_c_exchanges,
        FoodGroup.MEAT_LOW_FAT.value: prescription.lf_meat_exchanges,
        FoodGroup.MEAT_MED_FAT.value: prescription.meat_exchanges,
        FoodGroup.FAT.value:          prescription.fat_exchanges,
        FoodGroup.SUGAR.value:        prescription.sugar_exchanges,
    }
    targets: Dict[str, float] = {}
    for group, total in daily_totals.items():
        if total <= 0:
            continue
        frac = PER_MEAL_FRACTIONS.get(group, {}).get(meal_time, 0.0)
        if frac > 0:
            # Round to nearest 0.5 — exchanges are always prescribed in half-unit increments
            raw = total * frac
            targets[group] = math.floor(raw * 2 + 0.5) / 2
    return targets


def _needed_groups(
    mt: str,
    prescription: Optional[DailyExchangePrescription],
) -> Set[str]:
    """
    Return the set of food groups that recipe selection should target for
    this meal time.

    When a prescription is available the groups are derived dynamically:
    only groups that actually have >0 exchanges allocated to this meal
    (via PER_MEAL_FRACTIONS × daily total) are included.  This prevents
    meat-heavy recipes from being preferred for a meal that has no meat
    prescribed — e.g. if the CSP outputs 0 MF-Meat exchanges, lunch and
    dinner no longer score recipes higher just because they contain meat.

    Falls back to the static MEAL_GROUPS table when no prescription is
    provided (e.g. unauthenticated/self-guided preview without macros).
    """
    if prescription:
        targets = _per_meal_exchange_targets(mt, prescription)
        if targets:
            return set(targets.keys())
    return MEAL_GROUPS.get(mt, set())


# Vegetables that appear as aromatics/seasoning in Filipino recipes.
# They still count as full vegetable exchanges clinically, but are shown
# under a separate "Vegetable (aromatic)" section in the breakdown so
# patients can distinguish main vegetable portions from flavoring agents.
# ─── Allergen keyword map ─────────────────────────────────────────────────────
# Maps the allergen labels stored in user_profiles.food_allergies (Title Case)
# to ingredient substrings that indicate the allergen is present in a recipe.
_ALLERGEN_KEYWORDS: Dict[str, List[str]] = {
    "eggs":      ["egg", "itlog", "mayonnaise", "mayo"],
    "milk":      ["milk", "gata", "cream", "cheese", "yogurt", "condensed", "evaporated", "kesong"],
    "peanuts":   ["peanut", "mani"],
    "tree nuts": ["almond", "cashew", "walnut", "pistachio", "pecan", "hazelnut"],
    "soy":       ["soy", "tofu", "tokwa", "soya", "edamame"],
    "wheat":     ["wheat", "flour", "bread", "pasta", "spaghetti", "macaroni", "noodle", "pandesal", "tinapay"],
    "fish":      ["fish", "tilapia", "bangus", "tuna", "sardine", "dilis", "galunggong", "tanigue"],
    "shellfish": ["shrimp", "hipon", "prawn", "crab", "alimango", "tahong", "clam", "oyster", "talaba", "pusit", "squid"],
    "sesame":    ["sesame", "linga"],
}


def _recipe_has_allergen(recipe_row: dict, allergens: List[str]) -> bool:
    """
    Return True if any ingredient in the recipe matches one of the user's allergens.
    allergens is a list of lowercase allergen label strings (e.g. ["eggs", "milk"]).
    """
    if not allergens:
        return False
    ingredients = " ".join(recipe_row.get("ingredients_raw") or []).lower()
    for allergen in allergens:
        keywords = _ALLERGEN_KEYWORDS.get(allergen.lower(), [allergen.lower()])
        if any(kw in ingredients for kw in keywords):
            return True
    return False


_AROMATIC_VEG: frozenset = frozenset([
    "onion", "sibuyas",
    "leek",
    "celery", "kinchay",
    "shallot", "echalote",
])

_AROMATIC_VEG_GROUP = "Vegetable (aromatic)"


# ─── Models ───────────────────────────────────────────────────────────────────

class MealPlanRequest(BaseModel):
    patient_id: Optional[str] = None
    user_id: Optional[str] = None   # auth.users id — used to load favorites for scoring
    target_kcal: int
    carbs_g: float
    protein_g: float
    fats_g: float
    # Optional: RND's exchange prescription — when provided, CSP is skipped and
    # these exchange counts are used directly for meal slot distribution.
    # Keys match frontend ExchangeKey: vegetable, fruit, milk, rice_a, rice_b,
    # rice_c, meat_lf, meat_mf, fat, sugar.
    exchanges_json: Optional[Dict[str, float]] = None
    # Optional: override the plan start date (ISO 8601, e.g. "2025-04-21").
    # Used when generating the next week's plan without overwriting the current one.
    # Defaults to date.today() when not provided.
    start_date: Optional[str] = None


class TargetExchanges(BaseModel):
    veg_exchanges: float
    fruit_exchanges: float
    milk_exchanges: float
    rice_exchanges: float
    meat_exchanges: float
    fat_exchanges: float
    sugar_exchanges: float


class ExchangeItem(BaseModel):
    food_exchange_id: str
    item_name: str
    measure: str
    weight_g: int = 0
    group_name: str
    calories: int
    quantity: float = 1.0
    # Custom food fields
    is_custom: bool = False
    carbs_g: float = 0.0
    protein_g: float = 0.0
    fats_g: float = 0.0
    note: Optional[str] = None


class SnackAlternativeItem(BaseModel):
    food_exchange_id: str
    item_name: str
    measure: str
    weight_g: float
    group_name: str
    calories: int
    protein_g: float
    carbs_g: float
    fats_g: float


class FelIngredientServing(BaseModel):
    """
    FEL-standardized serving for one Tier 2 ingredient.
    Replaces the scraped raw quantity with the FEL household measure for
    1 exchange of the classified food group.
    """
    ingredient_raw: str   # original scraped text (kept for reference)
    food_group: str       # classified FEL food group (primary / dominant)
    fel_item: str         # best-matching food_exchanges item_name
    fel_measure: str      # FEL household measure (e.g. "1 slice (30g)")
    fel_calories: int     # kcal for 1 serving of this item (all components combined)
    weight_g: int = 0     # serving weight in grams (from food_exchanges.weight_g)
    protein_g: int = 0    # grams of protein per 1 serving
    carbs_g: int = 0      # grams of carbohydrates per 1 serving
    fats_g: int = 0       # grams of fat per 1 serving
    # Multi-exchange breakdown from food_exchanges.exchange_components.
    # None → 1 exchange of food_group.
    # Non-null → e.g. [{"group":"Meat High Fat","count":1},{"group":"Sugar","count":2}]
    exchange_components: Optional[List[dict]] = None
    # Scaled serving count for this meal slot (meal target ÷ ingredients in group).
    # 1.0 when no prescription scaling is applied.
    quantity: float = 1.0


class DailyExchangeRow(BaseModel):
    """One food-group row in the daily exchange accounting table."""
    food_group: str
    prescribed: float     # target from CSP
    breakfast: float = 0
    am_snack: float = 0
    lunch: float = 0
    pm_snack: float = 0
    dinner: float = 0
    total: float = 0      # sum of all meal slots
    delta: float = 0      # total − prescribed  (+: over, −: under)


class DailyExchangeTable(BaseModel):
    """
    Per-day exchange accounting table.
    Rows cover every food group that has either a prescribed target
    or at least one actual exchange in the day's meal plan.
    """
    rows: List[DailyExchangeRow]
    total_prescribed_kcal: int
    total_actual_kcal: int


class RecipeCard(BaseModel):
    recipe_id: str
    name: str
    image_url: Optional[str]
    source_url: Optional[str]
    prep_time_min: Optional[int] = None
    is_favorite: bool = False
    # Ingredient strings bucketed by FEL food group for display.
    # Format: "ingredient  [≈ FEL item]  ·  measure (Xg)  [exchanges]  (macros)"
    ingredient_breakdown: Dict[str, List[str]]
    # Structured FEL-mapped servings for richer frontend use.
    ingredient_servings: List[FelIngredientServing] = []
    # How many of the meal's needed food groups this recipe covers.
    # None = not computed (full slot recipe; coverage is implicit from groups_covered).
    coverage_count: Optional[int] = None
    groups_needed_count: Optional[int] = None


class RecipeDetail(RecipeCard):
    """Full recipe data including instructions and raw ingredient list."""
    meal_type: str
    instructions: str
    ingredients_raw: List[str]


class MealSlot(BaseModel):
    recipe: Optional[RecipeCard] = None
    # Tier 1: exact exchange items from recipe_ingredients.
    # Tier 2: one ExchangeItem per classified ingredient group (qty = count).
    recipe_exchanges: List[ExchangeItem] = []
    # Suggested additions for food groups the recipe doesn't cover.
    # Includes side-recipe FEL items (if a side was picked) + individual FEL items.
    additions: List[ExchangeItem] = []
    groups_needed: List[str] = []
    groups_covered: List[str] = []
    groups_missing: List[str] = []
    estimated_kcal: int = 0
    # Exchange counts for this slot (recipe + additions) by food group.
    # Used to build the DailyExchangeTable.
    slot_exchange_counts: Dict[str, float] = {}
    # Alternative recipe candidates for this slot (light — no exchange breakdown).
    # Frontend can show these as swap options without a full rebuild.
    recipe_options: List[RecipeCard] = []


class MealPlanResponse(BaseModel):
    plan_id: Optional[str]
    target_exchanges: TargetExchanges
    weekly_plan: List[Dict[str, MealSlot]]
    # One exchange table per day — prescribes vs actual per food group.
    daily_exchange_tables: List[DailyExchangeTable]


# ─── Helpers ──────────────────────────────────────────────────────────────────

_LEGACY_GROUP_MAP: Dict[str, str] = {
    # Vegetable variants
    "Vegetables A":          "Vegetable",
    "Vegetables B":          "Vegetable",
    "Vegetable (Processed)": "Vegetable",
    # Rice variants
    "Rice Low Protein":      "Rice A",
    "Rice Medium Protein":   "Rice B",
    "Rice High Protein":     "Rice C",
    # Fruit variants
    "Fruits":                "Fruit",
    # Milk variants
    "Milk":                  "Milk Whole",
    "Milk, Whole":           "Milk Whole",
    "Whole Milk":            "Milk Whole",    # DB group name as stored
    "Milk, Low Fat":         "Milk Low Fat",
    "Low Fat Milk":          "Milk Low Fat",  # DB group name as stored
    "Milk, Non-fat":         "Milk Non-fat",
    "Milk Non-Fat":          "Milk Non-fat",
    "Non Fat Milk":          "Milk Non-fat",  # DB group name as stored
    # Meat variants
    "Meat, Low Fat":         "Meat Low Fat",
    "Meat Low-Fat":          "Meat Low Fat",
    "Meat, Med Fat":         "Meat Medium Fat",
    "Meat Med Fat":          "Meat Medium Fat",
    "Meat, Medium Fat":      "Meat Medium Fat",
    "Meat, High Fat":        "Meat High Fat",
    "Meat High-Fat":         "Meat High Fat",
    # Legacy beverage rows are mixed-composition items in FEL seed data.
    # They are resolved via exchange_components or macro fallback in _load_food_db.
    "Beverage":              "Beverage",
}

# All three meat fat tiers — used for consolidation logic in _build_meal_slot.
_MEAT_GROUPS: Set[str] = {
    FoodGroup.MEAT_LOW_FAT.value,
    FoodGroup.MEAT_MED_FAT.value,
    FoodGroup.MEAT_HIGH_FAT.value,
}


def _load_food_db(supabase) -> Dict[str, List[FoodExchangeItem]]:
    """Load all food exchanges from DB grouped by group_name."""
    rows = supabase.table("food_exchanges").select(
        "id, group_name, item_name, measure, weight_g, calories, carbs_g, protein_g, fats_g, exchange_components, aliases, meal_context"
    ).execute().data or []

    by_group: Dict[str, List[FoodExchangeItem]] = {}
    for row in rows:
        try:
            gn = _LEGACY_GROUP_MAP.get(row["group_name"], row["group_name"])
            if gn in {"Selected/Special", "Beverage"}:
                # Derive primary group from first exchange_component and expand
                # all abbreviations so downstream code sees full FoodGroup names.
                components = row.get("exchange_components") or []
                if components:
                    for comp in components:
                        comp["group"] = _COMP_GROUP_MAP.get(comp["group"], comp["group"])
                    gn = components[0]["group"]
                elif gn == "Beverage":
                    # Fallback for beverage rows without exchange_components.
                    # Most are sugar-based drinks; protein-containing entries are
                    # treated as milk exchanges according to fat level.
                    protein = float(row.get("protein_g") or 0)
                    fat = float(row.get("fats_g") or 0)
                    if protein >= 7:
                        if fat >= 6:
                            gn = FoodGroup.MILK_WHOLE.value
                        elif fat >= 2:
                            gn = FoodGroup.MILK_LOW_FAT.value
                        else:
                            gn = FoodGroup.MILK_NON_FAT.value
                    else:
                        gn = FoodGroup.SUGAR.value
                else:
                    continue
            item = FoodExchangeItem(
                id=str(row["id"]),
                group_name=FoodGroup(gn),
                item_name=row["item_name"],
                measure=_fmt_measure(row["measure"]),
                weight_g=float(row.get("weight_g") or 0),
                calories=int(row["calories"]),
                carbs_g=int(row["carbs_g"]),
                protein_g=int(row["protein_g"]),
                fats_g=int(row["fats_g"]),
                exchange_components=row.get("exchange_components"),
                aliases=row.get("aliases"),
                meal_context=row.get("meal_context"),
            )
            by_group.setdefault(gn, []).append(item)
        except (ValueError, KeyError, TypeError) as e:
            logger.warning(
                "food_exchanges row skipped — id=%s group_name=%r error=%s",
                row.get("id"), row.get("group_name"), e,
            )
    return by_group


def _recipe_covered_groups(recipe_row: dict) -> Set[str]:
    """
    Return the set of food group names covered by a recipe.
    Tier 1: derived from recipe_ingredients → food_exchanges.
    Tier 2: from food_groups array (pre-classified or keyword-inferred).
    """
    ris = recipe_row.get("recipe_ingredients") or []
    if ris:
        return {
            ri["food_exchanges"]["group_name"]
            for ri in ris
            if ri.get("food_exchanges")
        }
    return set(recipe_row.get("food_groups") or [])


def _pick_recipe(
    meal_type: str,
    needed: Set[str],
    pool: Dict[str, list],
    used_ids: Set[str],
    favorite_ids: Set[str] = set(),
    allergens: List[str] = [],
    top_n: int = 3,
    meal_targets: Optional[Dict[str, float]] = None,
    protein_counts: Optional[Dict[str, int]] = None,
    day_flavors: Optional[List[str]] = None,
    day_textures: Optional[List[str]] = None,
) -> List[dict]:
    """
    Return the top_n highest-coverage recipes for this meal slot.
    The first item is the primary pick (marked as used); the rest are alternatives.
    Allergen-containing recipes are excluded.

    Scoring priority:
      1. Protein variety — recipes with an underused protein type this week are
         preferred via a diversity multiplier (fewer uses → higher multiplier).
      2. Flavor/texture diversity — recipes whose flavor_profile or texture_type
         already appears earlier in the same day are gently penalised so the day
         feels varied (e.g. no sinigang at both lunch and dinner).
      3. Group overlap count — how many needed food groups the recipe covers.
      4. Exchange-weight tiebreaker — within the same overlap tier, prefer recipes
         that cover the higher-exchange groups.
      5. Favourites — float to the front within any tier.
    """
    candidates = [
        r for r in pool.get(meal_type, [])
        if not _recipe_has_allergen(r, allergens)
    ]
    if not candidates:
        return []

    unused = [r for r in candidates if str(r["id"]) not in used_ids]
    pool_to_use = unused if unused else candidates

    # Pre-shuffle so that within any score tier the order is random.
    shuffled = list(pool_to_use)
    random.shuffle(shuffled)

    # Identify "anchor groups" — the top-2 most prescribed groups for this meal.
    # Recipes that miss ALL anchor groups are deprioritised (moved to a fallback
    # pool) so we don't serve a rice-free meal when 3 Rice exchanges are prescribed,
    # while still preserving variety among the recipes that do cover them.
    anchor_groups: Set[str] = set()
    if meal_targets:
        sorted_targets = sorted(meal_targets.items(), key=lambda x: x[1], reverse=True)
        anchor_groups = {g for g, _ in sorted_targets[:2] if g in needed}

    # Score every candidate.
    scored: List[tuple] = []
    for r in shuffled:
        covered = _recipe_covered_groups(r)
        matched = covered & needed
        group_count = len(matched)
        exchange_score = sum(meal_targets.get(g, 1.0) for g in matched) if meal_targets else float(group_count)
        covers_anchor = 1 if (not anchor_groups or matched & anchor_groups) else 0
        is_fav = 1 if str(r["id"]) in favorite_ids else 0

        # Protein diversity multiplier: recipes whose protein type has been used
        # fewer times this week get a higher multiplier, pushing them to the front.
        # None/unknown protein type is treated as neutral (count = 0 → max boost).
        pt = r.get("protein_type")
        if protein_counts is not None and pt:
            uses = protein_counts.get(pt, 0)
            # 1.0 for 0 uses, 0.5 for 1 use, 0.33 for 2 uses, etc.
            protein_diversity = 1.0 / (1 + uses)
        else:
            protein_diversity = 1.0

        # Flavor/texture diversity: penalise recipes that repeat a flavor or
        # texture already served earlier today so the day feels balanced.
        # e.g. sinigang (sour/soupy) at lunch → adobo (savory/saucy) at dinner.
        flavor_penalty = 1.0
        if day_flavors and r.get("flavor_profile") in day_flavors:
            flavor_penalty *= 0.6
        if day_textures and r.get("texture_type") in day_textures:
            flavor_penalty *= 0.7

        scored.append((covers_anchor, protein_diversity, flavor_penalty, group_count, exchange_score, is_fav, r))

    if not scored:
        return []

    best_count = max(s[3] for s in scored)
    threshold = max(0, best_count - 1)
    top_tier = [r for _anch, _pdiv, _flav, cnt, _exch, _fav, r in scored if cnt >= threshold]

    # Within the tier sort: anchor → protein diversity → flavor penalty → favorites.
    top_tier.sort(
        key=lambda r: (
            1 if (anchor_groups and _recipe_covered_groups(r) & anchor_groups) else 0,
            1.0 / (1 + (protein_counts or {}).get(r.get("protein_type") or "", 0)),
            (0.6 if (day_flavors and r.get("flavor_profile") in day_flavors) else 1.0) *
            (0.7 if (day_textures and r.get("texture_type") in day_textures) else 1.0),
            1 if str(r["id"]) in favorite_ids else 0,
        ),
        reverse=True,
    )

    ranked = top_tier[:top_n]
    if ranked:
        used_ids.add(str(ranked[0]["id"]))
    return ranked




def _best_fel_match(
    ingredient_raw: str,
    items: List[FoodExchangeItem],
) -> Optional[FoodExchangeItem]:
    """
    Find the food_exchange item whose name best matches the ingredient text.

    FEL item names follow the pattern "Filipino Name (English Name, prep)".
    Since recipe ingredients are usually in English, words inside the
    parenthesized English portion score 2 while Filipino-name words score 1.

    A small penalty (0.1 per word) is applied for each scoreable FEL word that
    does NOT appear in the ingredient.  This breaks ties in favour of simpler,
    more directly matching items — e.g. "Plain Rice" beats "Bibingka, galapong
    (Rice cake, bibingka)" when the ingredient is "uncooked rice", because
    Bibingka has several non-matching words while Plain Rice has only one.

    Falls back to the first item in the group if nothing scores above 0.
    """
    if not items:
        return None
    raw_lower = ingredient_raw.lower()
    raw_no_space = re.sub(r"[^a-z]", "", raw_lower)
    best, best_score = items[0], -1.0
    for item in items:
        score = 0.0
        non_matches = 0
        name_lower = item.item_name.lower()
        # Extract English portion (text inside parentheses)
        eng_match = re.search(r'\(([^)]+)\)', name_lower)
        eng_words: set = set()
        if eng_match:
            eng_words = {
                re.sub(r"[^a-z]", "", w)
                for w in eng_match.group(1).split()
                if len(re.sub(r"[^a-z]", "", w)) >= 3
            }
        for word in name_lower.split():
            clean = re.sub(r"[^a-z]", "", word)
            if len(clean) < 3:
                continue

            clean_str = str(clean)
            clean_sing = clean_str[:-1] if clean_str.endswith("s") else clean_str

            alias = _FEL_SYNONYMS.get(clean_str)

            matched = False
            if clean_str in raw_lower or clean_sing in raw_lower or clean_str in raw_no_space:
                score += 2 if clean_str in eng_words else 1
                matched = True
            elif alias:
                alias_str = str(alias)
                alias_sing = alias_str[:-1] if alias_str.endswith("s") else alias_str
                if alias_str in raw_lower or alias_sing in raw_lower or alias_str in raw_no_space:
                    score += 2 if clean_str in eng_words else 1
                    matched = True

            if not matched:
                non_matches += 1

        # Alias scoring: DB-seeded English cut names (e.g. "chuck", "sirloin").
        # A full alias match adds +2, the same weight as an English-portion word.
        # We only add once per item to avoid double-counting multi-word aliases.
        for alias in (item.aliases or []):
            if alias.lower() in raw_lower:
                score += 2
                break

        # Penalise items with unmatched words so simpler items win on ties
        final_score = score - non_matches * 0.1

        if final_score > best_score:
            best, best_score = item, final_score
    return best


# ---------------------------------------------------------------------------
# Canonical FEL defaults for vague/generic ingredient descriptions.
#
# When a recipe ingredient is non-specific (e.g. "chicken", "beef", "rice"),
# the fuzzy scorer can pick exotic items (intestine, tendon, espasol) simply
# because they share one matching word.  The canonical table short-circuits
# that: if the ingredient contains a trigger keyword AND none of the blocker
# words that indicate a more-specific preparation, we look up the canonical
# FEL item by exact name instead of scoring.
#
# Each entry: (trigger_keywords, blocker_keywords, food_group, item_name)
# ---------------------------------------------------------------------------
_CANONICAL_FEL: List[Tuple[tuple, tuple, str, str]] = [
    (
        # "ground chicken" → Chicken, Hita (Thigh) — thigh is the standard cut
        # used for grinding; must appear before the generic chicken entry.
        ("ground chicken", "ground manok"),
        (),
        FoodGroup.MEAT_MED_FAT.value,
        "Chicken, Hita (Thigh)",
    ),
    (
        # Generic chicken (no cut specified) → Chicken, Binti (Leg/drumstick).
        # Specific named cuts fall through to fuzzy matching (aliases resolve them).
        ("chicken", "manok"),
        ("breast", "dibdib", "thigh", "hita", "leg", "binti",
         "wing", "pakpak", "drumstick", "intestine", "bituka",
         "liver", "atay", "feet", "paa", "head", "ulo", "heart", "puso",
         "gizzard", "balun-balunan", "blood", "dugo", "barbeque", "bbq",
         "ground"),
        FoodGroup.MEAT_MED_FAT.value,
        "Chicken, Binti (Leg/drumstick)",
    ),
    (
        # "sirloin", "sirloin steak", "sirloin strips" (standalone, no "beef" prefix)
        # → Beef, Tagiliran, hulihan (Sirloin)  (MEAT_LOW_FAT)
        # Must appear BEFORE the generic "beef" entry so that "beef sirloin" also
        # resolves here (triggers on "sirloin" first; "beef" entry's blocker list
        # would skip it anyway, so this entry gives the direct canonical lookup).
        ("sirloin", "tagiliran"),
        (),
        FoodGroup.MEAT_LOW_FAT.value,
        "Beef, Tagiliran, hulihan (Sirloin)",
    ),
    (
        # "solomilyo", "beef tenderloin", "tenderloin steak"
        # → Beef, Solomilyo (Tenderloin)  (MEAT_LOW_FAT)
        ("solomilyo", "solomillo"),
        (),
        FoodGroup.MEAT_LOW_FAT.value,
        "Beef, Solomilyo (Tenderloin)",
    ),
    (
        ("beef", "baka"),
        # Named cuts → fall through to fuzzy so aliases pick the right item
        ("chuck", "sirloin", "brisket", "shank", "round", "flank",
         "tenderloin", "ribs", "rib", "porterhouse", "t-bone",
         "paypay", "kenchi", "solomilyo", "camto", "punta", "pierna", "tagiliran",
         # Organ/variety meats
         "intestine", "bituka", "liver", "atay", "tripe", "goto",
         "tendon", "litid", "brain", "utak", "heart", "puso",
         "blood", "dugo", "omasum", "librilyo", "kidney", "bato",
         "spleen", "lapay", "lung", "baga"),
        FoodGroup.MEAT_LOW_FAT.value,
        "Beef, Laman (Lean meat)",
    ),
    (
        ("pork", "baboy"),
        # Named cuts → fall through to fuzzy so aliases pick the right item
        ("kasim", "liempo", "belly", "shoulder", "pata", "pigi", "lomo",
         "loin", "tadyang", "ham", "tenderloin", "ribs",
         # Processed / specialty
         "chicharon", "lechon", "longganisa", "chorizo", "bacon",
         # Organ/variety meats
         "intestine", "bituka", "liver", "atay", "brain", "utak", "heart", "puso",
         "blood", "dugo", "kidney", "bato", "spleen", "lapay", "lung", "baga"),
        FoodGroup.MEAT_MED_FAT.value,
        "Pork, Pata (Leg)",
    ),
    (
        # pasta / macaroni / spaghetti → Pasta (enriched/unenriched)
        # Exclude rice-based noodles (bihon, sotanghon) and canton (wheat but different entry)
        ("macaroni", "pasta", "spaghetti", "penne", "fettuccine", "linguine",
         "miki", "egg noodle", "pancit canton", "canton"),
        ("rice", "bihon", "sotanghon", "glass noodle", "misua"),
        FoodGroup.RICE_C.value,
        "Pasta (enriched/unenriched)",
    ),
    (
        # malunggay leaves / moringa → Malunggay (Horseradish tree)
        ("malunggay", "moringa"),
        (),
        FoodGroup.VEGETABLE.value,
        "Malunggay (Horseradish tree)",
    ),
    (
        # "garlic fried rice", "sinangag", "fried rice" → Plain Rice (Rice B).
        # Without this, the generic "rice" entry below blocks on "fried"/"sinangag"
        # and fuzzy matching picks "Espasol" (highest-scoring Rice B item by accident).
        # Fried rice is still plain rice — the cooking fat is accounted for separately.
        ("sinangag", "fried rice"),
        (),
        FoodGroup.RICE_B.value,
        ("Plain Rice", "White Rice (cooked)", "Kanin (Rice, cooked)"),
    ),
    (
        # "steamed white rice", "cooked rice", "white rice", "rice" →
        # try multiple candidate names in order so older DB seeds (pre-
        # 20260331 migration, where item was "White Rice (cooked)") still
        # resolve instead of falling through to fuzzy and picking Cuapao.
        ("rice", "bigas"),
        ("malagkit", "glutinous", "sticky",
         "bihon", "noodle", "cake", "bibingka", "puto", "suman",
         "lugaw", "congee", "goto", "arroz", "caldo"),
        FoodGroup.RICE_B.value,
        ("Plain Rice", "White Rice (cooked)", "Kanin (Rice, cooked)"),
    ),
    (
        ("bread", "tinapay"),
        ("pita", "wheat", "rye", "toast", "crouton"),
        FoodGroup.RICE_C.value,
        "Bread",
    ),
    (
        # "potato (cubed)", "potatoes", "patatas" → Patatas (Potato)
        # Blockers prevent sweet potato / kamote / ube from hitting this
        ("potato", "patatas"),
        ("sweet", "kamote", "ube", "noodle", "fries", "chips"),
        FoodGroup.RICE_B.value,
        "Patatas (Potato)",
    ),
    (
        # Plain "butter" or "mantikilya" → Butter (salted)
        # Blockers prevent compound butters (peanut, almond, cocoa) from hitting this
        ("butter", "mantikilya"),
        ("peanut", "mani", "almond", "cocoa"),
        FoodGroup.FAT.value,
        "Butter (salted)",
    ),
    (
        # "olive oil", "extra virgin olive oil" → Olive / Peanut Oil
        # Without this, "extra" and "virgin" in "Coconut Oil (virgin, extra virgin)"
        # score +2 each and dominate over "olive"'s +1 in "Olive / Peanut Oil".
        ("olive",),
        (),
        FoodGroup.FAT.value,
        "Olive / Peanut Oil",
    ),
    (
        # "hotdog", "hotdogs (cubed)" → Hotdog, regular  (MEAT_HIGH_FAT)
        # FEL Selected Food List places all hotdog variants under HF Meat.
        # The canonical picks the most generic variant; specific variants
        # (cocktail, jumbo, chicken) still fall through to fuzzy matching
        # naturally since their names match well enough.
        ("hotdog", "hot dog"),
        (),
        FoodGroup.MEAT_HIGH_FAT.value,
        "Hotdog, regular",
    ),
    (
        # "egg", "eggs", "egg (beaten)", "hard boiled eggs" → Egg, Manok, buo (Chicken, whole)
        # Without this:
        #   - "hard boiled eggs": "oil" is a substring of "boiled" → scorer gives +2 to
        #     "Canned, Salmon sa mantika (Runner, two-finned, in oil)" which wins.
        #   - plain "eggs": "Egg, Pugo (Quail)" wins over "Egg, Manok, buo" because Pugo
        #     has fewer non-matching words (2 vs 4).
        ("egg", "itlog"),
        ("quail", "pugo", "duck", "pato", "balut", "penoy",
         "salted", "maalat", "fish", "roe", "caviar"),
        FoodGroup.MEAT_MED_FAT.value,
        "Egg, Manok, buo (Chicken, whole)",
    ),
    (
        # "cheese", "american cheese", "cheddar" → Cheese, Cheddar, pasteurized, processed
        # Blockers route specialty cheeses to fuzzy so they find their own FEL entries:
        #   cottage → Meat Low Fat, feta/gouda/parmesan/edam → Meat High Fat,
        #   cream cheese → Fat
        ("cheese", "kesong puti"),
        ("cottage", "feta", "gouda", "parmesan", "grated", "edam",
         "keso de bola", "cream cheese", "pimiento"),
        FoodGroup.MEAT_MED_FAT.value,
        "Cheese, Cheddar, pasteurized, processed",
    ),
    (
        # "pork loin", "pork tenderloin" → Pork, Lomo (Tenderloin)  (MEAT_LOW_FAT)
        ("pork loin", "pork tenderloin"),
        (),
        FoodGroup.MEAT_LOW_FAT.value,
        "Pork, Lomo (Tenderloin)",
    ),
    (
        # "liver", "pork liver", "chicken liver", "beef liver", "atay" → Atay
        # (Liver is MEAT_LOW_FAT in FEL regardless of animal source)
        ("liver", "atay"),
        (),
        FoodGroup.MEAT_LOW_FAT.value,
        "Atay (Liver (pork, beef, carabeef, chicken))",
    ),
    (
        # "blood", "pork blood", "coagulated blood", "dugo" → Dugo  (MEAT_LOW_FAT)
        ("blood", "dugo"),
        (),
        FoodGroup.MEAT_LOW_FAT.value,
        "Dugo (Blood (pork, beef, chicken))",
    ),
    (
        # "pig ear", "pig ears", "pork ear", "tenga ng baboy", "tenga" →
        # Tenga, baboy (Pork ear) — Meat High Fat in FEL 4th Ed.
        ("pig ear", "pork ear", "tenga"),
        (),
        FoodGroup.MEAT_HIGH_FAT.value,
        "Tenga, baboy (Pork ear)",
    ),
    (
        # "pig snout", "pork snout", "snout", "ilong baboy" →
        # No dedicated FEL item; map to Tenga, baboy (same anatomical category:
        # pork offal, skin+cartilage, Meat High Fat macros: 8g P / 0g C / 10g F).
        # Without this, the fuzzy scorer picks "Cheese, Feta" because cheese items
        # have only 2 scoreable words (fewest non-matches, wins by penalty alone).
        ("pig snout", "pork snout", "snout", "ilong"),
        (),
        FoodGroup.MEAT_HIGH_FAT.value,
        "Tenga, baboy (Pork ear)",
    ),
    (
        # "longanisa", "longganisa", "skinless longanisa", "pork longanisa" →
        # Longganisa (cooked)  (MEAT_HIGH_FAT).
        # Must appear before the generic "pork" entry whose blocker list does NOT
        # include "longanisa", so it would fall to Pork, Pata (Leg) without this.
        ("longganisa", "longanisa"),
        (),
        FoodGroup.MEAT_HIGH_FAT.value,
        ("Longganisa (cooked)", "Meat Products, Longanisa, chorizo (Sausage, chorizo)"),
    ),
    (
        # "oxtail", "ox tail" → no dedicated FEL item for beef tail;
        # Tenga, baboy (pork ear) has the same connective-tissue / Meat High Fat
        # macro profile (8g P / 0g C / 10g F / 35g serving).
        # Without this entry, oxtail falls through _CANONICAL_FEL and fuzzy
        # matching picks an unrelated item.
        ("oxtail", "ox tail"),
        (),
        FoodGroup.MEAT_HIGH_FAT.value,
        "Tenga, baboy (Pork ear)",
    ),
    (
        ("lung", "baga"),
        (),
        FoodGroup.MEAT_LOW_FAT.value,
        "Baga (Lungs (pork, beef, carabeef))",
    ),
    (
        ("gizzard", "balun-balunan"),
        (),
        FoodGroup.MEAT_LOW_FAT.value,
        "Balun-balunan (Gizzard (chicken, duck))",
    ),
    (
        ("kidney",),
        (),
        FoodGroup.MEAT_LOW_FAT.value,
        "Bato (Kidney (pork, beef, carabeef))",
    ),
    (
        # Generic intestine (not isaw barbeque — that goes MEAT_HIGH_FAT via classifier)
        ("intestine", "bituka"),
        ("isaw", "barbeque", "bbq", "barbecue"),
        FoodGroup.MEAT_LOW_FAT.value,
        "Bitukang maliit (Small intestine (pork, beef))",
    ),
    (
        ("spleen", "lapay"),
        (),
        FoodGroup.MEAT_LOW_FAT.value,
        "Lapay (Spleen (pork, beef, carabeef))",
    ),
    (
        ("omasum", "librilyo"),
        (),
        FoodGroup.MEAT_LOW_FAT.value,
        "Librilyo (Omasum (beef, carabeef))",
    ),
    (
        ("tendon", "litid"),
        (),
        FoodGroup.MEAT_LOW_FAT.value,
        "Litid (Tendon (beef))",
    ),
    (
        # "heart", "puso" → MEAT_LOW_FAT (pork/beef heart)
        # "chicken heart" is caught by _PRIORITY_OVERRIDES → MEAT_HIGH_FAT
        # "puso ng saging" → VEGETABLE via _PRIORITY_OVERRIDES (banana blossom)
        ("heart", "puso"),
        ("saging", "banana", "chicken", "manok"),
        FoodGroup.MEAT_LOW_FAT.value,
        "Puso (Heart (pork, beef, carabeef))",
    ),
    (
        # "beef tripe", "tripe (sliced)" → Goto (Tripe, beef)  (MEAT_MED_FAT)
        ("tripe", "goto"),
        (),
        FoodGroup.MEAT_MED_FAT.value,
        "Goto (Tripe, beef)",
    ),
    (
        # Canned / flaked tuna in water or brine → "Canned, Tuna flakes, in brine"
        # (MEAT_LOW_FAT: 41 kcal / 8g P / 0g C / 1g F per ¼ cup / 45 g).
        # Must appear BEFORE the generic "tuna" entry so the more specific item wins
        # when any canned/flakes/water/brine keyword is present.
        ("canned tuna", "tuna flakes", "tuna in water", "tuna in brine",
         "tuna, canned", "chunk tuna", "tuna chunks"),
        (),
        FoodGroup.MEAT_LOW_FAT.value,
        "Canned, Tuna flakes, in brine",
    ),
    (
        # Generic / fresh tuna → "Fish, Tambakol (Tuna, yellow-fin)"
        # (MEAT_LOW_FAT: 41 kcal / 8g P / 0g C / 1g F per ½ slice / 35 g).
        # Blockers route canned/processed forms to the entry above.
        ("tuna", "tambakol"),
        ("canned", "flakes", "in water", "in brine", "in oil", "chunk", "chunks"),
        FoodGroup.MEAT_LOW_FAT.value,
        "Fish, Tambakol (Tuna, yellow-fin)",
    ),
    (
        # Generic shrimp → Hipon, suwahe (greasy back, 4 pcs) — the standard
        # market shrimp.  Blockers route specific varieties to fuzzy matching:
        #   alamang = tiny dried/paste shrimp; sugpo = tiger prawn
        ("shrimp", "hipon", "prawn"),
        ("alamang", "sugpo", "tagunton", "ulang"),
        FoodGroup.MEAT_LOW_FAT.value,
        "Hipon, suwahe (Shrimp, greasy back)",
    ),
    (
        # "tofu", "tokwa", "extra firm tofu" → Nuts/Bean, Tofu  (MEAT_MED_FAT)
        ("tofu", "tokwa"),
        (),
        FoodGroup.MEAT_MED_FAT.value,
        "Nuts/Bean, Tofu (Soy bean curd, tofu)",
    ),
    (
        # "peanut", "roasted peanuts" → Mani, walang balok  (MEAT_HIGH_FAT)
        # Blockers: "peanut butter" classifies to FAT via _PRIORITY_OVERRIDES
        # and won't reach here; "peanut oil" → FAT via PATTERNS.
        ("peanut", "mani"),
        ("butter", "oil", "sauce", "paste"),
        FoodGroup.MEAT_HIGH_FAT.value,
        "Nuts/Bean, Mani, walang balok, binusa (Peanut w/o skin, roasted)",
    ),
    (
        # "ham (cubed)", "sliced ham" → Meat Products, Sausage, ham  (MEAT_MED_FAT)
        # Blocker: "pork ham" falls through to fuzzy → Pork, Pigi (Ham) via alias.
        ("ham",),
        ("pork ham",),
        FoodGroup.MEAT_MED_FAT.value,
        "Meat Products, Sausage, ham",
    ),
    (
        # "sugar", "brown sugar", "granulated white sugar" → Sugar (muscovado, brown, white)
        # Without this, "Coco sugar (Sugar, coconut sap)" wins because "sugar" sits
        # inside its English parenthetical and scores +2, while in
        # "Sugar (muscovado, brown, white)" it is the main name and only scores +1.
        ("sugar", "asukal"),
        ("coco", "coconut", "honey", "pulot", "tablea", "cacao",
         "syrup", "molasses", "arnibal"),
        FoodGroup.SUGAR.value,
        "Sugar (muscovado, brown, white)",
    ),
    (
        # "bacon", "bacon strips", "crispy bacon" → Bacon  (Fat)
        # FEL 4th Ed.: 1 strip (10g) = 45 kcal / 0g P / 0g C / 5g F
        ("bacon",),
        (),
        FoodGroup.FAT.value,
        "Bacon",
    ),
    (
        # "coconut milk", "gata", "kakang gata" → Coconut Milk (Gata)  (Fat)
        # Must come BEFORE fuzzy matching so "gata" doesn't score against
        # "Carabao milk (Gatas, kalabaw)" which contains "gatas".
        # FEL 4th Ed.: 2 tbsp (30g) = 45 kcal / 0g P / 0g C / 5g F
        ("coconut milk", "gata", "kakang gata", "coconut cream"),
        ("latik",),   # latik is a separate Fat item — exclude it here
        FoodGroup.FAT.value,
        "Coconut Milk (Gata)",
    ),
    (
        # "latik", "coconut latik" → Coconut cream curd (Latik)  (Fat)
        # FEL 4th Ed.: 2 tsp (10g) = 45 kcal / 0g P / 0g C / 5g F
        ("latik",),
        (),
        FoodGroup.FAT.value,
        "Coconut cream curd (Latik)",
    ),
    (
        # "baguio beans", "lima beans", "pop beans" → Lima beans / Pop beans  (Fat)
        # FEL 4th Ed.: 5 pcs (10g) = 45 kcal / 0g P / 0g C / 5g F
        ("baguio beans", "lima beans", "pop beans"),
        (),
        FoodGroup.FAT.value,
        "Lima beans / Pop beans",
    ),
    (
        # "bisugo", "dried bisugo", "daing bisugo" → Daing, Bisugo  (MEAT_LOW_FAT)
        # FEL 4th Ed.: 1 pc (25g) = 41 kcal / 8g P / 0g C / 1g F
        ("bisugo",),
        (),
        FoodGroup.MEAT_LOW_FAT.value,
        "Daing, Bisugo (Nemipterid, ribbon-finned)",
    ),
    (
        # "corn on cob", "cobs corn", "corn cob", "corn" → Mais sa busal  (Rice B)
        # FEL 4th Ed.: ½ pc (65g) = 100 kcal / 2g P / 23g C / 0g F
        # Blockers exclude rice-based and processed corn forms already
        # covered by more specific keywords above (grits, kernel, mais).
        ("corn cob", "cobs corn", "corn on cob"),
        (),
        FoodGroup.RICE_B.value,
        "Mais sa busal (dilaw, puti) (Corn on cob (yellow, white))",
    ),
    (
        # "singkamas", "jicama", "turnip" → Singkamas (Turnip)  (Vegetable)
        # FEL 4th Ed.: ½ cup (45g) = 16 kcal / 1g P / 3g C / 0g F
        ("singkamas", "jicama", "turnip"),
        (),
        FoodGroup.VEGETABLE.value,
        "Singkamas (Turnip)",
    ),
    (
        # "baby corn", "baby corn cobs" → Baby corn (Mais)  (Vegetable)
        # FEL 4th Ed.: 2 pcs (75g) = 16 kcal / 1g P / 3g C / 0g F
        # Without this, "corn" in "baby corn" hits Rice B's catch-all.
        ("baby corn",),
        (),
        FoodGroup.VEGETABLE.value,
        "Baby corn (Mais)",
    ),
]


def _canonical_fel_lookup(
    ingredient_raw: str,
    food_group: str,
    items: List[FoodExchangeItem],
) -> Optional[FoodExchangeItem]:
    """
    Return the canonical FEL item for a vague ingredient, or None if the
    ingredient is specific enough to use fuzzy matching instead.

    item_name in _CANONICAL_FEL may be a string OR a tuple of strings.
    When a tuple is provided the candidates are tried in order so that
    older DB seeds ("White Rice (cooked)") are found even if the newer
    canonical name ("Plain Rice") does not yet exist in the database.

    If triggers match and blockers are clear but none of the candidate
    names exist in the DB, we continue to the next _CANONICAL_FEL entry
    (rather than returning None immediately) so that a second entry for
    the same group can still resolve.
    """
    text = ingredient_raw.lower()
    for triggers, blockers, group, item_name in _CANONICAL_FEL:
        if group != food_group:
            continue
        if not any(t in text for t in triggers):
            continue
        if any(b in text for b in blockers):
            continue
        # item_name may be a plain string or a tuple of fallback names.
        candidates: tuple = (item_name,) if isinstance(item_name, str) else item_name
        for candidate in candidates:
            cand_lower = candidate.lower()
            for item in items:
                if item.item_name.lower() == cand_lower:
                    return item
        # Trigger matched but none of the candidate names exist in this DB
        # instance — continue to next entry instead of hard-returning None.
    return None


def _build_fel_servings(
    ingredients_raw: List[str],
    food_db: Dict[str, List[FoodExchangeItem]],
) -> List[FelIngredientServing]:
    """
    Map Tier 2 raw ingredient strings to FEL-standardised 1-exchange servings.

    Scraped quantities (e.g. "300g chicken breast") are discarded.
    Each ingredient is classified to a food group and matched to the closest
    entry in food_exchanges, giving the FEL household measure instead
    (e.g. "1 slice (30g) = 1 Meat Low Fat exchange").
    Free foods (condiments, spices, water) are silently skipped.
    """
    servings = []
    for raw in ingredients_raw:
        group = classify_ingredient(raw)
        if not group:
            continue  # free food
        items = food_db.get(group, [])
        matched = _canonical_fel_lookup(raw, group, items) or _best_fel_match(raw, items)
        if matched:
            servings.append(FelIngredientServing(
                ingredient_raw=raw,
                food_group=group,
                fel_item=matched.item_name,
                fel_measure=matched.measure,
                fel_calories=matched.calories,
                weight_g=int(matched.weight_g),
                protein_g=matched.protein_g,
                carbs_g=matched.carbs_g,
                fats_g=matched.fats_g,
                exchange_components=matched.exchange_components,
            ))
        else:
            # Classified to a food group but no food_exchanges row exists
            # (e.g. migration not yet applied).  Still show under the correct
            # group — never silently demote a classified ingredient to Free foods.
            p, c, f = _GROUP_MACROS.get(group, (0, 0, 0))
            servings.append(FelIngredientServing(
                ingredient_raw=raw,
                food_group=group,
                fel_item=_strip_qty(raw),
                fel_measure="1 serving",
                fel_calories=_EXCHANGE_KCAL.get(group, 0),
                protein_g=p,
                carbs_g=c,
                fats_g=f,
            ))
    return servings


def _fel_serving_from_recipe_name(
    recipe_name: str,
    food_db: Dict[str, List[FoodExchangeItem]],
) -> Optional[FelIngredientServing]:
    """
    Try to match a recipe name directly to a FEL food exchange item.
    Used for snack recipes (puto, suman, bibingka, etc.) where the recipe IS
    the FEL item — more accurate than classifying raw ingredients.

    Example: recipe "Puto" → FEL "Puto (Galapong)" under Rice B
             → 1 exchange = 1 pc (45g) = 100 kcal

    Returns a FelIngredientServing or None if no confident match found.
    """
    clean = re.sub(r'\s*\(.*?\)', '', recipe_name).strip().lower()
    # Spelling variants
    variants = {clean}
    if "pan de sal" in clean:
        variants.add("pandesal")
    if "pandesal" in clean:
        variants.add("pan de sal")
    if "sweet potato" in clean:
        variants.add("kamote")
    if "cassava" in clean:
        variants.add("cassava cake")

    best_item: Optional[FoodExchangeItem] = None
    best_group: str = ""
    best_score: int = 0

    for group, items in food_db.items():
        for item in items:
            item_clean = re.sub(r'\s*\(.*?\)', '', item.item_name).strip().lower()
            for v in variants:
                if v == item_clean or (len(v) >= 4 and (v in item_clean or item_clean in v)):
                    score = len(v)
                    if score > best_score:
                        best_score = score
                        best_item = item
                        best_group = group

    if best_item and best_score >= 4:
        return FelIngredientServing(
            ingredient_raw=recipe_name,
            food_group=best_group,
            fel_item=best_item.item_name,
            fel_measure=best_item.measure,
            fel_calories=best_item.calories,
            weight_g=int(best_item.weight_g),
            protein_g=best_item.protein_g,
            carbs_g=best_item.carbs_g,
            fats_g=best_item.fats_g,
            exchange_components=best_item.exchange_components,
        )
    return None


def _build_tier2_exchange_items(
    fel_servings: List[FelIngredientServing],
    meal_targets: Optional[Dict[str, float]] = None,
) -> List[ExchangeItem]:
    """
    Build ExchangeItem list for a Tier 2 recipe from its FEL-mapped servings.

    For simple items each ingredient line = 1 exchange of its food group.
    For multi-exchange items (exchange_components is not None) the counts are
    spread across all component groups — e.g. a hotdog serving contributes
    1 to Meat High Fat and 2 to Sugar.
    Multiple ingredients mapping to the same group are summed.

    When meal_targets is provided (derived from CSP prescription × Table 1.6
    fractions), the quantity for each group is set to the target rather than
    the raw ingredient count, so the daily exchange totals match the prescription.
    The recipe ingredients still anchor the food choice; only the quantity scales.
    """
    group_counts: Dict[str, float] = {}
    group_rep:    Dict[str, FelIngredientServing] = {}
    group_names:  Dict[str, List[str]] = {}

    for s in fel_servings:
        # Skip items with 0 kcal — FEL treats them as negligible (no exchange consumed)
        if s.fel_calories == 0:
            continue
        components = s.exchange_components or [{"group": s.food_group, "count": 1.0}]
        for comp in components:
            g   = _COMP_GROUP_MAP.get(comp["group"], comp["group"])
            cnt = float(comp["count"])
            group_counts[g] = group_counts.get(g, 0.0) + cnt
            if g not in group_rep:
                group_rep[g] = s
            group_names.setdefault(g, []).append(s.ingredient_raw)

    items = []
    for group, count in group_counts.items():
        rep = group_rep[group]
        # Use the per-meal prescribed target when available; fall back to the
        # ingredient-derived count (1 per ingredient, which is nutritionally
        # correct for a single recipe serving).
        quantity = (meal_targets or {}).get(group, count)
        kcal = round(_EXCHANGE_KCAL.get(group, rep.fel_calories) * quantity)
        items.append(ExchangeItem(
            food_exchange_id="",
            item_name=", ".join(group_names[group]),
            measure=rep.fel_measure,
            group_name=group,
            calories=kcal,
            quantity=quantity,
        ))
    return items


def _build_breakdown(
    recipe_row: dict,
    fel_servings: List[FelIngredientServing],
    meal_targets: Optional[Dict[str, float]] = None,
) -> Dict[str, List[str]]:
    """
    Build ingredient breakdown dict for display from FEL-mapped servings.
    Each line: "ingredient  [≈ FEL item]  ·  Nx measure (Xg)  [exchanges]  (macros)"
    When meal_targets is provided, serving counts and macros are scaled to the
    per-meal exchange target.  Free foods are shown under a "Free foods" key.
    """
    # Count how many non-negligible ingredients map to each food group so we
    # can split the group's target evenly across them.
    group_cnt: Dict[str, int] = {}
    for s in fel_servings:
        if s.fel_calories > 0:
            group_cnt[s.food_group] = group_cnt.get(s.food_group, 0) + 1

    classified = {s.ingredient_raw for s in fel_servings}
    breakdown: Dict[str, List[str]] = {}
    for s in fel_servings:
        name = _strip_qty(s.ingredient_raw).title()
        fel_hint = (
            f"  [≈ {s.fel_item}]"
            if s.fel_item.lower().strip() != name.lower().strip()
            else ""
        )

        # 0-kcal items: tag as negligible, no scaling
        if s.fel_calories == 0:
            raw_measure = (
                f"{s.fel_measure}  ({s.weight_g}g)" if s.weight_g > 0 else s.fel_measure
            )
            label = f"{name}{fel_hint}  ·  {raw_measure}  (negligible · eat freely)"
            display_group = (
                _AROMATIC_VEG_GROUP
                if s.food_group == FoodGroup.VEGETABLE.value
                   and any(kw in s.ingredient_raw.lower() for kw in _AROMATIC_VEG)
                else s.food_group
            )
            breakdown.setdefault(display_group, []).append(label)
            continue

        # Per-ingredient quantity: meal target split evenly across ingredients
        # in the same food group.  Falls back to 1.0 when no target is set
        # (e.g. ingredient group not in this meal's prescription).
        target = (meal_targets or {}).get(s.food_group)
        qty = (target / group_cnt[s.food_group]) if target is not None else 1.0

        # Scale macros and weight by qty
        total_g    = round(s.weight_g    * qty)
        total_kcal = round(s.fel_calories * qty)
        total_p    = round(s.protein_g   * qty, 1)
        total_c    = round(s.carbs_g     * qty, 1)
        total_f    = round(s.fats_g      * qty, 1)

        # Measure display: prepend quantity when > 1 exchange
        qty_str = f"{qty:.4g}"
        if qty != 1.0:
            measure = (
                f"{qty_str}×  {s.fel_measure}  ({total_g}g)"
                if s.weight_g > 0
                else f"{qty_str}×  {s.fel_measure}"
            )
        else:
            measure = (
                f"{s.fel_measure}  ({s.weight_g}g)"
                if s.weight_g > 0
                else s.fel_measure
            )

        if s.exchange_components and len(s.exchange_components) > 1:
            parts = "  +  ".join(
                f"{c['count'] * qty:.4g}× {c['group']}"
                for c in s.exchange_components
            )
            exchanges_hint = f"  [{parts}]"
        else:
            exchanges_hint = ""

        macro = f"P {total_p}g · C {total_c}g · F {total_f}g · {total_kcal} kcal"
        label = f"{name}{fel_hint}  ·  {measure}{exchanges_hint}  ({macro})"
        # Route aromatic vegetables to their own display section so patients
        # can see which vegetables are main portions vs seasoning agents.
        # Exchange counts still use s.food_group (Vegetable) for clinical accuracy.
        text_lower = s.ingredient_raw.lower()
        display_group = (
            _AROMATIC_VEG_GROUP
            if s.food_group == FoodGroup.VEGETABLE.value
               and any(kw in text_lower for kw in _AROMATIC_VEG)
            else s.food_group
        )
        breakdown.setdefault(display_group, []).append(label)
    # Free foods: ingredients that didn't match any FEL group (deduplicated by name)
    seen_free: set = set()
    for raw in (recipe_row.get("ingredients_raw") or []):
        if raw not in classified:
            name = _strip_qty(raw).title()
            if name in seen_free:
                continue
            seen_free.add(name)
            breakdown.setdefault("Free foods", []).append(name)
    return breakdown


def _compute_slot_exchange_counts(
    recipe_exchanges: List[ExchangeItem],
    additions: List[ExchangeItem],
) -> Dict[str, float]:
    """Sum exchange quantities by food group across recipe + additions."""
    counts: Dict[str, float] = {}
    for item in recipe_exchanges + additions:
        counts[item.group_name] = counts.get(item.group_name, 0.0) + item.quantity
    return counts


# ─── Side suggestion configuration ──────────────────────────────────────────
#
# For Lunch and Dinner the only clinically appropriate "add on the side" item is
# fruit (eaten as dessert/accompaniment).  Fat and cooking oils are implicit in
# recipe preparation and should never appear as an explicit side suggestion.
# Breakfast and snack meals allow a broader range of additions.
#
# Each entry is the SET of food groups that may be suggested as additions for
# that meal time.  Missing groups NOT in this set are silently skipped.

_ALLOWED_SIDE_GROUPS: Dict[str, Set[str]] = {
    # ── What belongs in "ADD ON THE SIDE" ─────────────────────────────────────
    # Only suggest items a patient can literally put on their plate / drink.
    #
    # Vegetable is intentionally EXCLUDED from all meal times here.
    # Vegetable exchange gaps are filled exclusively by the side-recipe system
    # (_pick_side_recipe → a real dish like Ginisang Kangkong or Pinakbet).
    # Suggesting raw FEL vegetable items (e.g. "½ cup ampalaya leaves") as sides
    # is culinarily absurd and confusing.  If no side recipe covers the gap it
    # simply shows as uncovered in the daily exchange table — the RND can advise.
    #
    # Sugar and Fat are always excluded — they are implicit cooking ingredients,
    # not standalone foods a patient should be told to add on the side.
    # ── Philosophy ────────────────────────────────────────────────────────────
    # Protein (Meat groups) is ONLY suggested at Breakfast because Filipino
    # breakfast sides are naturally protein-based (tuyo, egg, tocino pattern).
    # At Lunch/Dinner the main recipe already supplies protein; suggesting a
    # meat side alongside another protein dish is redundant and confusing.
    # If a Lunch/Dinner recipe genuinely lacks protein, the gap is shown in the
    # daily exchange table so the RND can advise or swap the recipe.
    #
    # Vegetable is excluded from all meal times here — covered by side recipes
    # (_pick_side_recipe). Sugar and Fat are always excluded (cooking ingredients).
    "Breakfast": {
        FoodGroup.FRUIT.value,
        FoodGroup.MILK_WHOLE.value,
        FoodGroup.MILK_LOW_FAT.value,
        FoodGroup.MILK_NON_FAT.value,
        FoodGroup.RICE_C.value,         # bread / pandesal on the side
        FoodGroup.MEAT_LOW_FAT.value,   # tuyo, bangus, dried fish — natural breakfast protein
        FoodGroup.MEAT_MED_FAT.value,   # egg, tofu — natural breakfast protein
    },
    "AM Snack": {
        FoodGroup.FRUIT.value,
        FoodGroup.RICE_B.value,
        FoodGroup.RICE_A.value,
    },
    "Lunch": {
        FoodGroup.FRUIT.value,          # fresh fruit as dessert / accompaniment
    },
    "PM Snack": {
        FoodGroup.RICE_A.value,
        FoodGroup.SUGAR.value,
    },
    "Dinner": {
        FoodGroup.FRUIT.value,          # fresh fruit as dessert / accompaniment
    },
}

# ── Second-gate context filter ─────────────────────────────────────────────────
# _ALLOWED_SIDE_GROUPS controls WHICH food groups are eligible per meal time.
# _ADDITION_CONTEXTS controls WHICH meal_context tag values within a group are
# valid at each meal time. This replaces the old flat {"side","drink"} constant.
#
# Design rules:
#  - Fruit  → always "side"  (whole fresh fruit only; juice is "drink" but not
#              served as a side dish — it's a beverage, handled below for Milk)
#  - Milk   → always "drink" (glass of milk, not condensed/evaporated)
#  - Rice A → "side" at Breakfast (boiled kamote/gabi); "snack"+"side" at PM Snack
#  - Rice B → "side" at main meals (plain kanin); "snack" at AM Snack (puto/suman)
#  - Rice C → "side" at Breakfast (pandesal/bread); "snack"+"side" at AM Snack
#  - Sugar  → "snack" at PM Snack only (taho, candy); never at main meals
#  - Meat   → "side" at Breakfast only (tuyo, egg, bangus)
#
# Default (group not in map, or meal_time not in group's sub-map): {"side","drink"}
# — safe conservative fallback for any group not explicitly listed here.
_ADDITION_CONTEXTS: Dict[str, Dict[str, Set[str]]] = {
    FoodGroup.FRUIT.value: {
        "Breakfast": {"side"},
        "AM Snack":  {"side"},
        "Lunch":     {"side"},
        "PM Snack":  {"side"},
        "Dinner":    {"side"},
    },
    FoodGroup.MILK_WHOLE.value: {
        "Breakfast": {"drink"},
        "AM Snack":  {"drink"},
    },
    FoodGroup.MILK_LOW_FAT.value: {
        "Breakfast": {"drink"},
        "AM Snack":  {"drink"},
    },
    FoodGroup.MILK_NON_FAT.value: {
        "Breakfast": {"drink"},
        "AM Snack":  {"drink"},
    },
    # Root crops at Breakfast = side (boiled kamote alongside sinangag).
    # At PM Snack, open to both 'side' (root crops) and 'snack' (kakanin).
    FoodGroup.RICE_A.value: {
        "Breakfast": {"side"},
        "PM Snack":  {"snack", "side"},
    },
    # Plain rice at main meals = side; kakanin (puto, suman) at AM Snack = snack.
    FoodGroup.RICE_B.value: {
        "Breakfast": {"side"},
        "AM Snack":  {"snack"},
        "Lunch":     {"side"},
        "Dinner":    {"side"},
    },
    # Pandesal / bread at Breakfast = side; biscuits / ensaymada at AM Snack.
    FoodGroup.RICE_C.value: {
        "Breakfast": {"side"},
        "AM Snack":  {"snack", "side"},
    },
    # Taho / candy / banana chips are legitimate PM Snack items — "snack" tagged.
    # Sugar should NEVER fill a gap at Breakfast / Lunch / Dinner.
    FoodGroup.SUGAR.value: {
        "PM Snack": {"snack"},
    },
    # Breakfast protein sides only (tuyo, egg, bangus pattern).
    # Lunch/Dinner: main recipe already provides protein — no meat side needed.
    FoodGroup.MEAT_LOW_FAT.value: {
        "Breakfast": {"side"},
    },
    FoodGroup.MEAT_MED_FAT.value: {
        "Breakfast": {"side"},
    },
}

# Preferred item keywords per food group — common everyday Filipino foods.
# Filtered first; falls back to the full group list only when nothing matches.
_ADDITION_PREFERRED: Dict[str, List[str]] = {
    FoodGroup.VEGETABLE.value: [
        # Everyday Filipino vegetables (from FEL 4th Ed. migration)
        "ampalaya", "sitaw", "kangkong", "pechay", "kalabasa",
        "sayote", "okra", "kamatis", "repolyo", "talong",
        "malunggay", "upo", "patola", "labanos", "pipino",
    ],
    FoodGroup.FRUIT.value: [
        # Common market fruits — whole/fresh forms only (not canned/dried/juice)
        "saging, lakatan", "saging, latundan", "saging, cavendish", "saging, saba",
        "mangga",           # mango (any variety)
        "mansanas",         # apple
        "dalandan",         # orange
        "papaya, ripe",
        "pinya",            # pineapple slice/cup
        "pakwan",           # watermelon
        "bayabas",          # guava
        "melon",
        "atis",             # sugar apple
        "chico",            # sapodilla
        "rambutan",
        "lansones",
    ],
    # Milk — prefer clearly drinkable forms; evaporated/condensed are cooking ingredients
    FoodGroup.MILK_WHOLE.value:   ["gatas, baka", "cow milk", "powdered", "fresh milk"],
    FoodGroup.MILK_LOW_FAT.value: ["low fat milk", "gatas, low fat", "powdered"],
    FoodGroup.MILK_NON_FAT.value: ["skim milk", "gatas, skim", "plain skim yogurt", "powdered"],
    FoodGroup.RICE_A.value: [
        "kamote", "saging saba",        # boiled sweet potato / saba banana
        "gabi",                          # taro
        "sago nilaga",
    ],
    FoodGroup.RICE_B.value: ["plain rice", "kanin", "lugaw"],
    FoodGroup.RICE_C.value: ["pan de sal", "loaf bread", "tinapay, tostado", "bread"],
    FoodGroup.MEAT_LOW_FAT.value: [
        "tilapia", "bangus", "galunggong", "tambakol", "tuna",
        "hipon, suwahe",
    ],
    FoodGroup.MEAT_MED_FAT.value: [
        "egg, manok, buo",              # whole chicken egg
        "egg, pugo",                    # quail egg
        "tofu", "tokwa",
        "chicken, binti", "chicken, hita",
    ],
    FoodGroup.SUGAR.value: ["sugar (muscovado", "asukal"],
}


def _get_side_candidates(
    mt: str,
    needed: Set[str],
    recipe_food_groups: List[str],
    food_db: Dict[str, List[FoodExchangeItem]],
    max_per_group: int = 12,
) -> Dict[str, List[str]]:
    """
    Return {group_name: [candidate_item_names]} for groups the recipe doesn't
    already cover.  Mirrors the filtering logic of _suggest_additions so the
    LLM receives exactly the items that would otherwise be chosen randomly.
    """
    covered   = set(recipe_food_groups or [])
    missing   = needed - covered
    allowed   = _ALLOWED_SIDE_GROUPS.get(mt, missing)
    actionable = {g for g in missing if g in allowed}

    _DEFAULT_CONTEXTS: Set[str] = {"side", "drink"}
    result: Dict[str, List[str]] = {}

    for group in actionable:
        items = food_db.get(group, [])
        group_ctx_map  = _ADDITION_CONTEXTS.get(group, {})
        valid_contexts = group_ctx_map.get(mt, _DEFAULT_CONTEXTS)
        items = [it for it in items if it.calories > 0 and it.meal_context in valid_contexts]

        # Mirror preference narrowing from _suggest_additions
        preferred_kws = _ADDITION_PREFERRED.get(group, [])
        preferred     = [it for it in items if any(kw in it.item_name.lower() for kw in preferred_kws)]
        pool = preferred if preferred else items

        if pool:
            result[group] = [it.item_name for it in pool[:max_per_group]]

    return result


def _suggest_additions(
    missing: Set[str],
    food_db: Dict[str, List[FoodExchangeItem]],
    meal_targets: Optional[Dict[str, float]] = None,
    meal_time: Optional[str] = None,
    ai_picks: Optional[Dict[str, str]] = None,
) -> List[ExchangeItem]:
    """
    Pick one keyword-preferred FEL item for each missing food group.

    Only groups listed in _ALLOWED_SIDE_GROUPS for this meal time are
    suggested.  Quantity is set to the per-meal exchange target when provided.

    Note: Vegetable gaps for Lunch / Dinner are handled first by
    _pick_side_recipe() (a complementary side-dish recipe).  This function
    only fills in the vegetable slot if no side recipe was found.
    """
    allowed = _ALLOWED_SIDE_GROUPS.get(meal_time, set(missing)) if meal_time else set(missing)
    actionable = {g for g in missing if g in allowed}

    # Per-group, per-meal-time context gate (see _ADDITION_CONTEXTS above).
    # Falls back to {"side","drink"} for any group/meal-time not explicitly mapped.
    # Untagged items (meal_context=None) and 'ingredient'-tagged items are
    # always excluded — they are cooking inputs, not standalone foods.
    _DEFAULT_CONTEXTS: Set[str] = {"side", "drink"}

    candidates_by_group: Dict[str, List[FoodExchangeItem]] = {}
    for group in actionable:
        items = food_db.get(group, [])
        if not items:
            for g, v in food_db.items():
                if g == FoodGroup.VEGETABLE.value + " (aromatic)":
                    continue
                if g.startswith(group.split()[0]) and v:
                    items = v
                    break
        # Resolve valid context set for this group at this meal time.
        group_ctx_map = _ADDITION_CONTEXTS.get(group, {})
        valid_contexts = group_ctx_map.get(meal_time, _DEFAULT_CONTEXTS) if meal_time else _DEFAULT_CONTEXTS
        items = [it for it in items if it.calories > 0 and it.meal_context in valid_contexts]
        if items:
            candidates_by_group[group] = items

    additions = []
    for group in sorted(actionable):
        items = candidates_by_group.get(group)
        if not items:
            # No tagged side item for this group — gap stays uncovered,
            # visible in the daily exchange table.
            logger.debug(f"[additions] No tagged side item for group '{group}' at {meal_time}")
            continue

        # Within the tagged pool, prefer items from _ADDITION_PREFERRED keywords
        preferred_kws = _ADDITION_PREFERRED.get(group, [])
        preferred = [it for it in items if any(kw in it.item_name.lower() for kw in preferred_kws)]
        pool = preferred if preferred else items

        # Cross-group family dedup: exclude items from the same ingredient family
        # as any side already chosen (e.g. don't add plantain/Rice B if banana/Fruit
        # was already added — they're the same plant, just different ripeness).
        chosen_families = {_family_of(a.item_name) for a in additions} - {None}
        if chosen_families:
            no_overlap = [it for it in pool if _family_of(it.item_name) not in chosen_families]
            if no_overlap:
                pool = no_overlap

        # If the LLM already chose a specific item for this group, use it.
        # Fall back to random if the AI pick isn't found in the pool.
        ai_name = (ai_picks or {}).get(group)
        if ai_name:
            ai_item = next((it for it in pool if it.item_name == ai_name), None)
            item = ai_item if ai_item else random.choice(pool)
        else:
            item = random.choice(pool)

        quantity = (meal_targets or {}).get(group, 1.0)

        # Selected/Special items cover multiple exchange groups (exchange_components).
        # Expand them into one ExchangeItem per component so that every group they
        # contribute is counted in slot_exchange_counts — e.g. a hotdog addition
        # correctly registers both Meat High Fat AND Sugar exchanges.
        if item.exchange_components and len(item.exchange_components) > 1:
            for comp in item.exchange_components:
                g   = _COMP_GROUP_MAP.get(comp["group"], comp["group"])
                cnt = float(comp["count"]) * quantity
                kcal = round(_EXCHANGE_KCAL.get(g, item.calories) * cnt)
                additions.append(ExchangeItem(
                    food_exchange_id=str(item.id),
                    item_name=item.item_name,
                    measure=item.measure,
                    weight_g=int(item.weight_g),
                    group_name=g,
                    calories=kcal,
                    quantity=cnt,
                ))
        else:
            kcal = round(item.calories * quantity)
            additions.append(ExchangeItem(
                food_exchange_id=str(item.id),
                item_name=item.item_name,
                measure=item.measure,
                weight_g=int(item.weight_g),
                group_name=item.group_name.value,
                calories=kcal,
                quantity=quantity,
            ))
    return additions


def _build_meal_slot(
    recipe_row: Optional[dict],
    mt: str,
    food_db: Dict[str, List[FoodExchangeItem]],
    favorite_ids: Set[str] = set(),
    prescription: Optional[DailyExchangePrescription] = None,
    ai_side_picks: Optional[Dict[str, str]] = None,
) -> MealSlot:
    """Build a complete MealSlot for one meal time / one day."""
    # Derive needed groups dynamically from the prescription so that
    # groups_needed / groups_covered / groups_missing reflect what is
    # actually prescribed for this meal time, not a hardcoded list.
    meal_targets: Optional[Dict[str, float]] = (
        _per_meal_exchange_targets(mt, prescription)
        if prescription else None
    )
    needed = set(meal_targets.keys()) if meal_targets else MEAL_GROUPS.get(mt, set())

    if not recipe_row:
        additions = _suggest_additions(needed, food_db, meal_targets, meal_time=mt, ai_picks=ai_side_picks)
        return MealSlot(
            groups_needed=sorted(needed),
            groups_covered=[],
            groups_missing=sorted(needed),
            additions=additions,
            estimated_kcal=sum(e.calories for e in additions),
            slot_exchange_counts=_compute_slot_exchange_counts([], additions),
        )

    ingredients_raw = recipe_row.get("ingredients_raw") or []

    # For snack meal times, try matching the recipe name directly to a FEL item
    # first — more accurate than classifying raw ingredients for foods like puto,
    # suman, or bibingka that ARE FEL items themselves.
    fel_servings: List[FelIngredientServing] = []
    if mt in _SNACK_MEAL_TIMES:
        name_match = _fel_serving_from_recipe_name(recipe_row.get("name", ""), food_db)
        if name_match:
            logger.info(
                f"FEL-first snack: '{recipe_row.get('name')}' "
                f"→ '{name_match.fel_item}' ({name_match.food_group})"
            )
            fel_servings = [name_match]

    # Fall back to ingredient-based classification if no FEL name match
    if not fel_servings:
        fel_servings = _build_fel_servings(ingredients_raw, food_db)

    # Deduplicate by (food_group, fel_item) so that multiple raw ingredients
    # mapping to the same FEL item (e.g. two oils → Coconut Oil) are counted
    # only once — keeps estimated_kcal, exchange counts, and the display in sync.
    _seen: set = set()
    deduped: list = []
    for s in fel_servings:
        key = (s.food_group, s.fel_item)
        if key not in _seen:
            _seen.add(key)
            deduped.append(s)
    fel_servings = deduped

    # Filipino meals always come with rice — inject Rice B if no rice group
    # is already present in the recipe (Lunch / Dinner only).
    if mt in ("Lunch", "Dinner"):
        rice_groups = {FoodGroup.RICE_A.value, FoodGroup.RICE_B.value, FoodGroup.RICE_C.value}
        has_rice = any(s.food_group in rice_groups for s in fel_servings)
        if not has_rice:
            rice_items = food_db.get(FoodGroup.RICE_B.value, [])
            _PLAIN_RICE_NAMES = {
                "plain rice", "white rice", "kanin", "cooked rice",
            }
            white_rice = next(
                (i for i in rice_items
                 if i.item_name.lower() in _PLAIN_RICE_NAMES
                 or any(i.item_name.lower().startswith(n) for n in _PLAIN_RICE_NAMES)),
                rice_items[0] if rice_items else None,
            )
            if white_rice:
                fel_servings.append(FelIngredientServing(
                    ingredient_raw="steamed white rice",
                    food_group=FoodGroup.RICE_B.value,
                    fel_item=white_rice.item_name,
                    fel_measure=white_rice.measure,
                    fel_calories=white_rice.calories,
                    protein_g=white_rice.protein_g,
                    carbs_g=white_rice.carbs_g,
                    fats_g=white_rice.fats_g,
                ))

    # ── Meat consolidation ──────────────────────────────────────────────────
    # If the recipe already contains a meat ingredient (any fat tier), pool ALL
    # prescribed meat exchanges for this meal into that single ingredient rather
    # than adding a separate protein side.  E.g. if Breakfast has Ground Pork
    # (Meat MF) and the prescription allocates 2.5 Meat LF to breakfast, we
    # scale the Ground Pork to 2.5 exchanges instead of tacking on Tuna.
    meal_targets_adj = dict(meal_targets) if meal_targets else {}
    if meal_targets_adj:
        recipe_meat = next(
            (s.food_group for s in fel_servings
             if s.food_group in _MEAT_GROUPS and s.fel_calories > 0),
            None,
        )
        if recipe_meat and meal_targets_adj.get(recipe_meat, 0.0) > 0:
            # Recipe has a meat ingredient AND that same tier is prescribed for
            # this meal → absorb all other prescribed meat tiers into it so we
            # don't add a redundant protein side.
            # Only do this when the recipe's own tier is actually prescribed;
            # otherwise leave each tier as-is so missing ones become sides.
            other_meat_total = sum(
                meal_targets_adj.pop(g, 0.0)
                for g in list(_MEAT_GROUPS)
                if g != recipe_meat
            )
            meal_targets_adj[recipe_meat] = meal_targets_adj.get(recipe_meat, 0.0) + other_meat_total

    # Recalculate needed from the adjusted targets so groups_needed / covered /
    # missing are consistent with the consolidated meat group.
    if meal_targets_adj:
        needed = set(meal_targets_adj.keys())

    recipe_exchanges = _build_tier2_exchange_items(fel_servings, meal_targets_adj)

    covered = {item.group_name for item in recipe_exchanges} & needed

    # Meat tiers are interchangeable for coverage purposes — an omelette (Meat MF)
    # satisfies a Breakfast "Meat LF" prescription just as well clinically.
    # If the recipe covers ANY meat tier and the prescription needs ANY meat tier,
    # treat ALL needed meat tiers as covered so they don't show as missing/side items.
    recipe_has_meat = any(item.group_name in _MEAT_GROUPS for item in recipe_exchanges)
    needed_meat = needed & _MEAT_GROUPS
    if recipe_has_meat and needed_meat:
        covered |= needed_meat

    missing = needed - covered

    additions_expanded = _suggest_additions(missing, food_db, meal_targets_adj, meal_time=mt, ai_picks=ai_side_picks)

    # Deduplicate additions by item name for display.
    # Special/Selected FEL items (e.g. Spanish bread) cover multiple exchange
    # groups and are expanded into one ExchangeItem per component — correct for
    # slot_exchange_counts but confusing in the UI (looks like 3 separate foods).
    # Collapse into one display row with summed calories; keep expanded list for
    # accounting so slot_exchange_counts still reflects all groups correctly.
    _seen_addition: Dict[str, ExchangeItem] = {}
    for _a in additions_expanded:
        if _a.item_name not in _seen_addition:
            _seen_addition[_a.item_name] = ExchangeItem(
                food_exchange_id=_a.food_exchange_id,
                item_name=_a.item_name,
                measure=_a.measure,
                weight_g=_a.weight_g,
                group_name=_a.group_name,
                calories=_a.calories,
                quantity=_a.quantity,
            )
        else:
            _seen_addition[_a.item_name].calories += _a.calories
    additions = list(_seen_addition.values())

    # Stamp quantity on each FelIngredientServing so the frontend can read it
    if meal_targets_adj:
        group_cnt: Dict[str, int] = {}
        for s in fel_servings:
            if s.fel_calories > 0:
                group_cnt[s.food_group] = group_cnt.get(s.food_group, 0) + 1
        for s in fel_servings:
            if s.fel_calories > 0 and s.food_group in meal_targets_adj:
                s.quantity = meal_targets_adj[s.food_group] / group_cnt[s.food_group]

    breakdown = _build_breakdown(recipe_row, fel_servings, meal_targets_adj)
    estimated_kcal = (
        sum(e.calories for e in recipe_exchanges)
        + sum(e.calories for e in additions_expanded)
    )
    # Use expanded list so every component of a special item is counted
    slot_exchange_counts = _compute_slot_exchange_counts(recipe_exchanges, additions_expanded)

    return MealSlot(
        recipe=RecipeCard(
            recipe_id=str(recipe_row["id"]),
            name=recipe_row["name"],
            image_url=recipe_row.get("image_url"),
            source_url=recipe_row.get("source_url"),
            prep_time_min=recipe_row.get("prep_time_min"),
            is_favorite=recipe_row["id"] in favorite_ids,
            ingredient_breakdown=breakdown,
            ingredient_servings=fel_servings,
        ),
        recipe_exchanges=recipe_exchanges,
        additions=additions,
        groups_needed=sorted(needed),
        groups_covered=sorted(covered),
        groups_missing=sorted(missing),
        estimated_kcal=estimated_kcal,
        slot_exchange_counts=slot_exchange_counts,
    )


_SNACK_MEAL_TIMES: Set[str] = {"AM Snack", "PM Snack"}

# Rice B items that are plain meal starches — excluded from AM Snack picks so that
# only actual Filipino snack foods (puto, suman, bibingka, etc.) are offered.
_SNACK_RICE_B_EXCLUDE: Set[str] = {"plain rice", "red rice", "brown rice", "lugaw", "kanin"}

# Rice C (bread/biscuit group) items that are clearly meal-specific and NOT snack foods.
# Valid snacks from Rice C: pan de sal, ensaymada, mamon, monay, spanish bread, biscocho,
#   bread rolls, biscuits, crackers, cookie, etc.
# Excluded: hot dog / burger buns, tortilla, chapati — these are meal components, not snacks.
# Also exclude junk snacks (chips, crackers with non-Filipino origin) — they sneak in because
# they share a starch group with kakanin but are not appropriate clinical snack suggestions.
_SNACK_RICE_C_EXCLUDE: List[str] = [
    "hot dog bun", "hamburger bun", "burger bun",
    "tortilla", "chapati", "roti", "pita",
    "potato chips", "corn chips", "cheese curls", "chichirya",
    "pretzels", "popcorn",
]

# Sugar items that are cooking/condiment sugars rather than snack foods — excluded
# from PM Snack picks (arnibal, coco syrup, molasses, honey, condensed milk etc.)
_SNACK_SUGAR_EXCLUDE: List[str] = [
    "arnibal", "coco syrup", "syrup, cane", "honey", "pulot",
    "condensed", "dulce de leche", "jam", "jellies",
]

# Fruits commonly found in the Philippines — AM Snack picks are restricted to
# this list so uncommon/exotic fruits (persimmon, fig, lychee, etc.) that appear
# in the FEL but are rarely eaten as everyday snacks don't get suggested.
# Ingredient families that should not appear twice across different food groups
# in the same meal slot (e.g. Banana/Fruit + Plantains/Rice B looks redundant).
# Keys are family labels; values are keywords matched against item names (lowercase).
_INGREDIENT_FAMILIES: Dict[str, List[str]] = {
    "banana":    ["banana", "saging", "plantain", "lacatan", "latundan", "cavendish", "lakatan"],
    "cassava":   ["cassava", "kamoteng kahoy", "tapioca"],
    "sweet_potato": ["kamote", "sweet potato"],
    "taro":      ["gabi", "taro"],
    "corn":      ["mais", "corn"],
}

def _family_of(item_name: str) -> Optional[str]:
    """Return the ingredient family label if the item belongs to a known family."""
    name = item_name.lower()
    for family, keywords in _INGREDIENT_FAMILIES.items():
        if any(kw in name for kw in keywords):
            return family
    return None


_FILIPINO_SNACK_FRUITS: Set[str] = {
    "banana", "saging", "mango", "mangga", "papaya", "papaya",
    "pineapple", "pinya", "watermelon", "pakwan", "melon",
    "orange", "dalandan", "mandarin", "suha", "pomelo",
    "guava", "bayabas", "star apple", "caimito", "lansones",
    "lanzones", "siniguelas", "atis", "guyabano", "jackfruit",
    "langka", "santol", "rambutan", "lychee", "coconut",
    "buko", "avocado", "abokado", "grapes", "ubas",
    "apple", "pear", "strawberry",
}


def _snack_seed(plan_id: Optional[str], day_index: int, mt: str) -> Optional[int]:
    """Stable integer seed so the same plan always shows the same snack combo."""
    if not plan_id:
        return None
    key = f"{plan_id}:{day_index}:{mt}"
    return int(hashlib.md5(key.encode()).hexdigest()[:8], 16)


def _find_snack_recipe(fel_item_name: str, all_recipes: List[dict]) -> Optional[dict]:
    """
    Try to find a recipe whose name matches a FEL item name.
    Strips parenthetical Filipino names before matching:
      "Suman (Malagkit)" → looks for recipes containing "suman"
      "Pan de sal"       → looks for recipes containing "pan de sal" or "pandesal"

    Returns the best-matching recipe row or None.
    """
    # Normalise FEL item name
    clean = re.sub(r'\s*\(.*?\)', '', fel_item_name).strip().lower()
    # Common spelling variants
    variants = {clean}
    if "pan de sal" in clean:
        variants.add("pandesal")
    if "pandesal" in clean:
        variants.add("pan de sal")

    best: Optional[dict] = None
    best_score = 0
    for r in all_recipes:
        rname = (r.get("name") or "").lower()
        for v in variants:
            if v in rname or rname in v:
                score = len(v)
                if score > best_score:
                    best_score = score
                    best = r
    return best


def _build_fel_snack_slot(
    mt: str,
    food_db: Dict[str, List[FoodExchangeItem]],
    prescription: Optional[DailyExchangePrescription] = None,
    seed: Optional[int] = None,
    all_recipes: Optional[List[dict]] = None,
    favorite_ids: Set[str] = set(),
    used_snack_ids: Optional[Set[str]] = None,
) -> MealSlot:
    """
    Build a snack slot from FEL food exchange items, upgrading to a full recipe
    card when a recipe whose name matches the chosen FEL item exists in the DB.

    AM Snack  = 1 Fruit + 1 starch snack (Rice B or Rice C)

    AM Snack  = 1 Fruit + 1 starch snack (Rice B or Rice C)
                Fruit: any fresh fruit from the FEL list
                Starch pool = Rice B kakanin (puto, suman, bibingka, espasol, mais, etc.)
                            + Rice C breads (pan de sal, ensaymada, mamon, biscuits, etc.)
                            — plain meal starches, hot dog buns, tortillas excluded

    PM Snack  = 1 Rice A item + 1 Sugar item
                Rice A: kamote, gabi, cassava prep, sago, noodles, etc.
                Sugar: candy, dried fruit, taho, banana chips, etc.
                       — cooking syrups/condiment sugars excluded

    When `seed` is provided the random selection is deterministic — the same
    plan_id + day + meal_time always produces the same snack combination.
    """
    rng = random.Random(seed) if seed is not None else random
    needed = MEAL_GROUPS.get(mt, set())
    meal_targets = _per_meal_exchange_targets(mt, prescription) if prescription else None

    # Pick one item per required food group using meal_context tags.
    # Fruit → 'side' (whole fresh fruit)
    # Everything else in snack slots → 'snack' (kakanin, root crops, candy, etc.)
    chosen: List[FoodExchangeItem] = []
    for group in sorted(needed):
        items = food_db.get(group, [])

        # For AM Snack's Rice B group also pull Rice C snack items (bread, biscuits)
        if group == FoodGroup.RICE_B.value:
            rice_c_raw = food_db.get(FoodGroup.RICE_C.value, [])
            items = items + rice_c_raw

        if not items:
            continue

        # Filter by meal_context — Fruit uses 'side', everything else uses 'snack'
        target_context = "side" if group == FoodGroup.FRUIT.value else "snack"
        tagged = [it for it in items if it.meal_context == target_context and it.calories > 0]

        # Fallback: untagged items filtered by the old keyword exclusion lists
        # (safety net while tagging coverage grows)
        if not tagged:
            untagged = [it for it in items if it.meal_context is None and it.calories > 0]
            if group == FoodGroup.RICE_B.value:
                untagged = [
                    it for it in untagged
                    if not any(ex in it.item_name.lower() for ex in _SNACK_RICE_B_EXCLUDE)
                    and not any(ex in it.item_name.lower() for ex in _SNACK_RICE_C_EXCLUDE)
                ]
            elif group == FoodGroup.SUGAR.value:
                untagged = [
                    it for it in untagged
                    if not any(ex in it.item_name.lower() for ex in _SNACK_SUGAR_EXCLUDE)
                ]
            elif group == FoodGroup.FRUIT.value:
                untagged = [
                    it for it in untagged
                    if not any(kw in it.item_name.lower() for kw in [
                        "juice", "sauce", "syrup", "canned", "de lata", "frozen",
                        "dried", "champoy", "dikyam", "raisins", "prunes", "dates",
                    ])
                ]
            tagged = untagged

        # For fruit: further restrict to common Filipino fruits so exotic/uncommon
        # items like persimmon, fig, or lychee don't appear as snack suggestions.
        if group == FoodGroup.FRUIT.value and tagged:
            filipino = [
                it for it in tagged
                if any(kw in it.item_name.lower() for kw in _FILIPINO_SNACK_FRUITS)
            ]
            if filipino:
                tagged = filipino

        if not tagged:
            continue

        # Cross-group family dedup: exclude items from the same ingredient family
        # as anything already chosen (e.g. don't pair banana/Fruit + plantain/Rice B).
        chosen_families = {_family_of(it.item_name) for it in chosen} - {None}
        if chosen_families:
            no_family_overlap = [
                it for it in tagged
                if _family_of(it.item_name) not in chosen_families
            ]
            if no_family_overlap:
                tagged = no_family_overlap

        chosen.append(rng.choice(tagged))

    if not chosen:
        return MealSlot(groups_needed=sorted(needed))

    # Wrap chosen items into FelIngredientServings
    fel_servings: List[FelIngredientServing] = []
    for item in chosen:
        group = item.group_name.value
        qty = (meal_targets or {}).get(group, 1.0)
        fel_servings.append(FelIngredientServing(
            ingredient_raw=item.item_name,
            food_group=group,
            fel_item=item.item_name,
            fel_measure=item.measure,
            fel_calories=item.calories,
            weight_g=int(item.weight_g),
            protein_g=item.protein_g,
            carbs_g=item.carbs_g,
            fats_g=item.fats_g,
            quantity=qty,
        ))

    # Build exchange items + kcal totals
    recipe_exchanges: List[ExchangeItem] = []
    estimated_kcal = 0
    slot_exchange_counts: Dict[str, float] = {}
    for s in fel_servings:
        qty = s.quantity
        kcal = round(s.fel_calories * qty)
        estimated_kcal += kcal
        slot_exchange_counts[s.food_group] = slot_exchange_counts.get(s.food_group, 0.0) + qty
        recipe_exchanges.append(ExchangeItem(
            food_exchange_id="",
            item_name=s.fel_item,
            measure=s.fel_measure,
            weight_g=s.weight_g,
            group_name=s.food_group,
            calories=kcal,
            quantity=qty,
        ))

    # Build ingredient breakdown for display
    breakdown: Dict[str, List[str]] = {}
    for s in fel_servings:
        qty = s.quantity
        g = round(s.weight_g * qty)
        total_kcal = round(s.fel_calories * qty)
        total_p = round(s.protein_g * qty, 1)
        total_c = round(s.carbs_g * qty, 1)
        total_f = round(s.fats_g * qty, 1)
        measure = f"{s.fel_measure}  ({g}g)" if g > 0 else s.fel_measure
        macro = f"P {total_p}g · C {total_c}g · F {total_f}g · {total_kcal} kcal"
        breakdown.setdefault(s.food_group, []).append(
            f"{s.fel_item}  ·  {measure}  ({macro})"
        )

    # Descriptive name: strip parenthetical Filipino names for brevity
    snack_name = " + ".join(
        re.sub(r"\s*\(.*?\)", "", s.fel_item).strip()
        for s in fel_servings
    )

    actual_groups = {s.food_group for s in fel_servings}
    covered = actual_groups & needed
    # Rice B and Rice C are interchangeable starch snacks — if the item picked
    # is Rice C (pan de sal) but needed says Rice B, count it as covered.
    _RICE_STARCH = {FoodGroup.RICE_B.value, FoodGroup.RICE_C.value}
    if actual_groups & _RICE_STARCH and needed & _RICE_STARCH:
        covered |= (needed & _RICE_STARCH)

    # ── Recipe upgrade: prefer DB snack recipes over bare FEL items ──────────
    # Priority 1: FEL item name matches a recipe name (most nutritionally accurate).
    # Priority 2: Any recipe with meal_type == "Snack" (picks from scraped snack/
    #             dessert recipes — puto, bibingka, kakanin, etc.).
    # Falls back to the bare FEL slot only when no snack recipes exist in the DB.
    if all_recipes:
        snack_pool = [r for r in all_recipes if r.get("meal_type") == "Snack"]

        matched: Optional[dict] = None

        # 1. Try FEL item name match first
        for s in fel_servings:
            candidate = _find_snack_recipe(s.fel_item, all_recipes)
            if candidate:
                matched = candidate
                logger.info(
                    f"Snack upgrade (name match): FEL '{s.fel_item}' → recipe '{matched['name']}'"
                )
                break

        # 2. Fall back to any snack recipe from the dedicated pool,
        #    preferring recipes not already used in this week's plan.
        if matched is None and snack_pool:
            unused = [r for r in snack_pool if str(r.get("id")) not in (used_snack_ids or set())]
            candidates = unused if unused else snack_pool
            matched = rng.choice(candidates)
            logger.info(f"Snack recipe (pool): picked '{matched['name']}' for {mt}")

        if matched is not None:
            if used_snack_ids is not None and matched.get("id"):
                used_snack_ids.add(str(matched["id"]))
            slot = _build_meal_slot(matched, mt, food_db, favorite_ids, prescription)
            return slot

    return MealSlot(
        recipe=RecipeCard(
            recipe_id=f"fel-snack-{mt.lower().replace(' ', '-')}",
            name=snack_name,
            image_url=None,
            source_url=None,
            prep_time_min=None,
            is_favorite=False,
            ingredient_breakdown=breakdown,
            ingredient_servings=fel_servings,
        ),
        recipe_exchanges=recipe_exchanges,
        additions=[],
        groups_needed=sorted(needed),
        groups_covered=sorted(covered),
        groups_missing=sorted(needed - covered),
        estimated_kcal=estimated_kcal,
        slot_exchange_counts=slot_exchange_counts,
        recipe_options=[],
    )


def _build_light_recipe_card(
    recipe_row: dict,
    food_db: Dict[str, List[FoodExchangeItem]],
    favorite_ids: Set[str] = set(),
    needed: Set[str] = set(),
) -> RecipeCard:
    """
    Build a minimal RecipeCard for alternative recipe options.
    Skips the full exchange analysis — just classifies ingredients so the
    frontend can show a preview without rebuilding the full slot.
    When `needed` is provided, coverage_count and groups_needed_count are
    computed so the swap UI can show a "3/5 groups" quality indicator.
    """
    ingredients_raw = recipe_row.get("ingredients_raw") or []
    fel_servings = _build_fel_servings(ingredients_raw, food_db)

    coverage_count: Optional[int] = None
    groups_needed_count: Optional[int] = None
    if needed:
        # Derive covered groups from the same fel_servings used by _build_meal_slot
        # so the coverage badge in the swap modal matches what the slot will show.
        covered = {s.food_group for s in fel_servings if s.food_group and s.fel_calories > 0}
        # Meat tiers interchangeable (same logic as _build_meal_slot)
        if covered & _MEAT_GROUPS and needed & _MEAT_GROUPS:
            covered |= needed & _MEAT_GROUPS
        # Rice B/C interchangeable
        _RICE_STARCH = {FoodGroup.RICE_B.value, FoodGroup.RICE_C.value}
        if covered & _RICE_STARCH and needed & _RICE_STARCH:
            covered |= needed & _RICE_STARCH
        coverage_count = len(covered & needed)
        groups_needed_count = len(needed)

    return RecipeCard(
        recipe_id=str(recipe_row["id"]),
        name=recipe_row["name"],
        image_url=recipe_row.get("image_url"),
        source_url=recipe_row.get("source_url"),
        prep_time_min=recipe_row.get("prep_time_min"),
        is_favorite=str(recipe_row["id"]) in favorite_ids,
        ingredient_breakdown={},
        ingredient_servings=fel_servings,
        coverage_count=coverage_count,
        groups_needed_count=groups_needed_count,
    )


def _build_exchange_table(
    day: Dict[str, MealSlot],
    prescription: DailyExchangePrescription,
) -> DailyExchangeTable:
    """
    Build the daily food-exchange accounting table.

    Columns: food group | prescribed | breakfast | am snack | lunch | pm snack | dinner | total | delta

    prescribed comes from the CSP output.
    actual columns come from each MealSlot's slot_exchange_counts.
    delta = total − prescribed  (positive = over target, negative = under).

    Note: The CSP prescribes all starchy foods as "rice_exchanges" using Rice B
    macros.  Rice A (PM snack) and Rice C appear under their own rows with
    prescribed = 0; the combined rice target is in the Rice B row.  An RND
    should read the Rice A/B total together against the rice_exchanges target.
    """
    milk_group = (prescription.milk_group or FoodGroup.MILK_WHOLE).value

    prescribed: Dict[str, float] = {
        FoodGroup.VEGETABLE.value:      prescription.veg_exchanges,
        FoodGroup.FRUIT.value:          prescription.fruit_exchanges,
        milk_group:                     prescription.milk_exchanges,
        FoodGroup.RICE_A.value:         prescription.rice_a_exchanges,
        FoodGroup.RICE_B.value:         prescription.rice_b_exchanges,
        FoodGroup.RICE_C.value:         prescription.rice_c_exchanges,
        FoodGroup.MEAT_LOW_FAT.value:   prescription.lf_meat_exchanges,
        FoodGroup.MEAT_MED_FAT.value:   prescription.meat_exchanges,
        FoodGroup.FAT.value:            prescription.fat_exchanges,
        FoodGroup.SUGAR.value:          prescription.sugar_exchanges,
    }
    # Drop rows where prescribed = 0 (keeps table clean for low-kcal plans)
    prescribed = {g: v for g, v in prescribed.items() if v > 0}

    # Actual exchanges per meal-time-key per food group
    slot_key = {
        "Breakfast": "breakfast",
        "AM Snack":  "am_snack",
        "Lunch":     "lunch",
        "PM Snack":  "pm_snack",
        "Dinner":    "dinner",
    }
    actual: Dict[str, Dict[str, float]] = {}
    for mt, slot in day.items():
        key = slot_key.get(mt, mt.lower().replace(" ", "_"))
        for group, count in slot.slot_exchange_counts.items():
            actual.setdefault(group, {})[key] = actual.get(group, {}).get(key, 0) + count

    all_groups = set(prescribed) | set(actual)

    rows: List[DailyExchangeRow] = []
    for group in _GROUP_ORDER:
        if group not in all_groups:
            continue
        p = prescribed.get(group, 0.0)
        gc = actual.get(group, {})
        bfast = gc.get("breakfast", 0.0)
        am    = gc.get("am_snack",  0.0)
        lunch = gc.get("lunch",     0.0)
        pm    = gc.get("pm_snack",  0.0)
        din   = gc.get("dinner",    0.0)
        total = round(bfast + am + lunch + pm + din, 2)
        rows.append(DailyExchangeRow(
            food_group=group,
            prescribed=p,
            breakfast=bfast,
            am_snack=am,
            lunch=lunch,
            pm_snack=pm,
            dinner=din,
            total=total,
            delta=round(total - p, 2),
        ))

    prescribed_kcal = round(sum(
        p * _EXCHANGE_KCAL.get(g, 0) for g, p in prescribed.items()
    ))
    actual_kcal = round(sum(
        count * _EXCHANGE_KCAL.get(group, 0)
        for slot in day.values()
        for group, count in slot.slot_exchange_counts.items()
    ))

    return DailyExchangeTable(
        rows=rows,
        total_prescribed_kcal=prescribed_kcal,
        total_actual_kcal=actual_kcal,
    )


def _make_target_exchanges(p: DailyExchangePrescription) -> TargetExchanges:
    return TargetExchanges(
        veg_exchanges=p.veg_exchanges,
        fruit_exchanges=p.fruit_exchanges,
        milk_exchanges=p.milk_exchanges,
        rice_exchanges=p.rice_exchanges,
        meat_exchanges=p.meat_exchanges,
        fat_exchanges=p.fat_exchanges,
        sugar_exchanges=p.sugar_exchanges,
    )


# ─── Endpoints ────────────────────────────────────────────────────────────────

def _prescription_from_exchanges_json(ex: Dict[str, float]) -> "DailyExchangePrescription":
    """
    Build a DailyExchangePrescription directly from the RND's exchanges_json dict,
    bypassing CSP computation.  Keys follow the frontend ExchangeKey convention.
    """
    rice_a = ex.get("rice_a", 0.0)
    rice_b = ex.get("rice_b", 0.0)
    rice_c = ex.get("rice_c", 0.0)
    meat_lf = ex.get("meat_lf", 0.0)
    meat_mf = ex.get("meat_mf", 0.0)
    # Determine dominant milk group (default to Whole)
    milk_group = FoodGroup.MILK_WHOLE
    return DailyExchangePrescription(
        veg_exchanges=ex.get("vegetable", 0.0),
        fruit_exchanges=ex.get("fruit", 0.0),
        milk_group=milk_group,
        milk_exchanges=ex.get("milk", 0.0),
        rice_a_exchanges=rice_a,
        rice_b_exchanges=rice_b,
        rice_c_exchanges=rice_c,
        rice_exchanges=rice_a + rice_b + rice_c,
        lf_meat_exchanges=meat_lf,
        meat_group=FoodGroup.MEAT_MED_FAT,
        meat_exchanges=meat_mf,
        fat_exchanges=ex.get("fat", 0.0),
        sugar_exchanges=ex.get("sugar", 0.0),
    )


@router.post("/generate", response_model=MealPlanResponse)
def generate_meal_plan(req: MealPlanRequest):
    """
    Recipe-first 7-day meal plan.
    Each slot = a Filipino recipe covering the required FEL food groups +
    'add on the side' items for any gaps.
    Tier 2 scraped recipes show FEL-standardised portions instead of
    raw scraped quantities.  Every day includes a food exchange table.
    """
    supabase = get_supabase_admin()

    if req.exchanges_json:
        logger.info("Using RND-provided exchanges_json — skipping CSP")
        prescription = _prescription_from_exchanges_json(req.exchanges_json)
    else:
        prescription = ConstraintSatisfactionSolver().solve_daily_exchanges(
            target_kcal=req.target_kcal,
            carbs_g=req.carbs_g,
            protein_g=req.protein_g,
            fats_g=req.fats_g,
        )

    food_db = _load_food_db(supabase)
    logger.info(
        f"Loaded {sum(len(v) for v in food_db.values())} exchange items "
        f"across {len(food_db)} groups"
    )

    # Load all recipes
    recipe_rows = supabase.table("recipes").select(
        "id, name, meal_type, protein_type, flavor_profile, texture_type, "
        "image_url, source_url, food_groups, ingredients_raw, prep_time_min"
    ).execute().data or []

    logger.info(f"Loaded {len(recipe_rows)} recipes")

    pool: Dict[str, list] = {mt: [] for mt in MEAL_TIMES}
    for r in recipe_rows:
        mt = r.get("meal_type")
        if mt in ("Lunch", "Dinner"):
            pool["Lunch"].append(r)
            pool["Dinner"].append(r)
        elif mt == "Snack":
            pool["AM Snack"].append(r)
            pool["PM Snack"].append(r)
        elif mt in pool:
            pool[mt].append(r)
    for mt in MEAL_TIMES:
        random.shuffle(pool[mt])

    # Load favorites to boost preferred recipes during scoring
    favorite_ids: Set[str] = set()
    if req.user_id:
        try:
            fav_rows = supabase.table("recipe_favorites").select("recipe_id").eq(
                "user_id", req.user_id
            ).execute().data or []
            favorite_ids = {r["recipe_id"] for r in fav_rows}
            logger.info(f"Loaded {len(favorite_ids)} favorite recipes for user {req.user_id}")
        except Exception as exc:
            logger.warning(f"Could not load favorites: {exc}")

    # Load user allergies from patients table (user_profiles was removed in migration)
    allergens: List[str] = []
    if req.patient_id:
        try:
            pat = supabase.table("patients").select("food_allergies") \
                .eq("id", req.patient_id).single().execute()
            if pat.data:
                allergens = [a.lower() for a in (pat.data.get("food_allergies") or [])]
                logger.info(f"Loaded allergies for patient {req.patient_id}: {allergens}")
        except Exception as exc:
            logger.warning(f"Could not load user allergies: {exc}")
    elif req.user_id:
        try:
            pat = supabase.table("patients").select("food_allergies") \
                .eq("user_id", req.user_id).single().execute()
            if pat.data:
                allergens = [a.lower() for a in (pat.data.get("food_allergies") or [])]
                logger.info(f"Loaded allergies for user {req.user_id}: {allergens}")
        except Exception as exc:
            logger.warning(f"Could not load user allergies: {exc}")

    # Build a rolling 7-day plan starting from today.
    # Day 0 = today, day 6 = today + 6. All 7 days get meals generated.
    used_ids: Set[str] = set()
    protein_counts: Dict[str, int] = {}   # tracks protein type usage across the week
    weekly_plan: List[Dict[str, MealSlot]] = []
    daily_exchange_tables: List[DailyExchangeTable] = []

    # ── Step 1: Collect top-5 candidates per non-snack slot ──────────────────
    # _pick_recipe is still used for greedy scoring (protein diversity, group
    # coverage, favorites) but now returns up to 5 candidates instead of 3.
    # The first candidate is marked used in used_ids (greedy diversity signal);
    # the AI may choose any of the 5 for the final weekly plan.
    _slot_data: List[tuple] = []   # (day_idx, mt, all_rows, needed)
    for day_idx in range(7):
        day_flavors:  List[str] = []
        day_textures: List[str] = []
        for mt in MEAL_TIMES:
            if mt not in _SNACK_MEAL_TIMES:
                needed     = _needed_groups(mt, prescription)
                mt_targets = _per_meal_exchange_targets(mt, prescription) if prescription else None
                top_recipes = _pick_recipe(
                    mt, needed, pool, used_ids, favorite_ids, allergens,
                    top_n=5,
                    meal_targets=mt_targets, protein_counts=protein_counts,
                    day_flavors=day_flavors, day_textures=day_textures,
                )
                primary_row = top_recipes[0] if top_recipes else None

                if primary_row:
                    if primary_row.get("protein_type"):
                        pt = primary_row["protein_type"]
                        protein_counts[pt] = protein_counts.get(pt, 0) + 1
                    if primary_row.get("flavor_profile"):
                        day_flavors.append(primary_row["flavor_profile"])
                    if primary_row.get("texture_type"):
                        day_textures.append(primary_row["texture_type"])

                _slot_data.append((day_idx, mt, top_recipes, needed))

    candidates_dict: Dict[str, List[dict]] = {
        f"{day_idx}_{mt}": all_rows
        for day_idx, mt, all_rows, needed in _slot_data
    }

    # ── Step 2: Single AI call — recipe selection + side pairing ─────────────
    # Build side_candidates for every slot upfront (union of all needed groups
    # regardless of which candidate recipe gets picked — the LLM decides which
    # sides are actually needed based on the recipe's covered groups).
    side_candidates_dict: Dict[str, Dict[str, List[str]]] = {}
    for day_idx, mt, all_rows, needed in _slot_data:
        slot_key = f"{day_idx}_{mt}"
        # Use needed as the full group set; _get_side_candidates handles allowed/context filtering
        candidates_for_slot = _get_side_candidates(mt, needed, [], food_db)
        if candidates_for_slot:
            side_candidates_dict[slot_key] = candidates_for_slot

    ai_result = ai_select_meals(candidates_dict, side_candidates=side_candidates_dict)
    ai_picks          = ai_result.recipe_picks   # {slot_key: recipe_id}
    ai_side_picks_map = ai_result.side_picks     # {slot_key: {group: item_name}}

    # ── Step 3: Build MealSlot objects from AI-selected recipes ──────────────
    day_slots: Dict[int, Dict[str, MealSlot]] = {i: {} for i in range(7)}
    for day_idx, mt, all_rows, needed in _slot_data:
        slot_key  = f"{day_idx}_{mt}"
        picked_id = ai_picks.get(slot_key)

        primary_row: Optional[dict] = None
        alt_rows:    List[dict]     = []
        if all_rows:
            if picked_id:
                for i, r in enumerate(all_rows):
                    if str(r["id"]) == picked_id:
                        primary_row = r
                        alt_rows    = [x for j, x in enumerate(all_rows) if j != i]
                        break
            if primary_row is None:
                primary_row = all_rows[0]
                alt_rows    = all_rows[1:]

        slot = _build_meal_slot(
            primary_row, mt, food_db, favorite_ids, prescription,
            ai_side_picks=ai_side_picks_map.get(slot_key),
        )
        slot.recipe_options = [
            _build_light_recipe_card(r, food_db, favorite_ids, needed)
            for r in alt_rows
        ]
        day_slots[day_idx][mt] = slot

    for day_idx in range(7):
        weekly_plan.append(day_slots[day_idx])

    # Save to Supabase — must happen before snacks so we have a stable plan_id.
    # Upsert: if a plan already exists for this patient starting today, reuse it
    # (delete its items and overwrite) so re-generating never creates duplicates.
    plan_id: Optional[str] = None
    if req.patient_id:
        try:
            # Use caller-supplied start_date when generating future weeks;
            # fall back to today for the normal "generate / regenerate" case.
            plan_start = (
                date.fromisoformat(req.start_date)
                if req.start_date
                else date.today()
            )
            # Check for an existing plan starting on plan_start
            existing = supabase.table("meal_plans") \
                .select("id") \
                .eq("patient_id", req.patient_id) \
                .eq("start_date", plan_start.isoformat()) \
                .limit(1).execute()

            if existing.data:
                plan_id = existing.data[0]["id"]
                # Wipe old items so we can write fresh ones
                supabase.table("meal_plan_items") \
                    .delete().eq("meal_plan_id", plan_id).execute()
                logger.info(f"Reusing existing plan {plan_id} for {plan_start}")
            else:
                plan_row = supabase.table("meal_plans").insert({
                    "patient_id": req.patient_id,
                    "start_date": plan_start.isoformat(),
                    "end_date":   (plan_start + timedelta(days=6)).isoformat(),
                }).execute()
                if plan_row.data:
                    plan_id = plan_row.data[0]["id"]

            if plan_id:
                rows_to_insert = []
                for day_idx, day in enumerate(weekly_plan):
                    for mt, slot in day.items():
                        if slot.recipe and not slot.recipe.recipe_id.startswith("fel-snack-"):
                            rows_to_insert.append({
                                "meal_plan_id": plan_id,
                                "day_of_week":  day_idx + 1,
                                "meal_type":    mt,
                                "recipe_id":    slot.recipe.recipe_id,
                                "additions":    [a.dict() for a in slot.additions],
                            })

                for i in range(0, len(rows_to_insert), 100):
                    supabase.table("meal_plan_items") \
                        .insert(rows_to_insert[i:i + 100]).execute()

                logger.info(f"Saved plan {plan_id} ({len(rows_to_insert)} recipe slots)")
        except Exception as e:
            logger.error(f"Failed to save meal plan: {e}")
            plan_id = None

    # Now add snack slots seeded by plan_id so reloads always show the same combo.
    # used_snack_ids tracks which snack recipes have already been assigned this week
    # so each day gets a different snack recipe (avoids 7 identical snacks).
    used_snack_ids: Set[str] = set()
    for day_idx, day in enumerate(weekly_plan):
        for mt in _SNACK_MEAL_TIMES:
            day[mt] = _build_fel_snack_slot(
                mt, food_db, prescription,
                seed=_snack_seed(plan_id, day_idx, mt),
                all_recipes=recipe_rows,
                favorite_ids=favorite_ids,
                used_snack_ids=used_snack_ids,
            )

    for day in weekly_plan:
        daily_exchange_tables.append(_build_exchange_table(day, prescription))

    return MealPlanResponse(
        plan_id=plan_id,
        target_exchanges=_make_target_exchanges(prescription),
        weekly_plan=weekly_plan,
        daily_exchange_tables=daily_exchange_tables,
    )


class PlanHistoryItem(BaseModel):
    plan_id: str
    start_date: str
    end_date: str
    created_at: str


@router.get("/history", response_model=List[PlanHistoryItem])
def get_plan_history(patient_id: str):
    """Return all saved plans for a patient, newest first."""
    supabase = get_supabase_admin()
    rows = supabase.table("meal_plans") \
        .select("id, start_date, end_date, created_at") \
        .eq("patient_id", patient_id) \
        .order("created_at", desc=True) \
        .execute().data or []
    return [
        PlanHistoryItem(
            plan_id=str(r["id"]),
            start_date=r["start_date"],
            end_date=r["end_date"],
            created_at=r["created_at"],
        )
        for r in rows
    ]


@router.get("/saved", response_model=MealPlanResponse)
def load_saved_plan(
    patient_id: str,
    target_kcal: int,
    carbs_g: float,
    protein_g: float,
    fats_g: float,
    plan_id: Optional[str] = None,
):
    """
    Load a saved plan from DB.  If plan_id is provided loads that specific plan;
    otherwise loads the patient's most recent plan.
    """
    supabase = get_supabase_admin()

    prescription = ConstraintSatisfactionSolver().solve_daily_exchanges(
        target_kcal=target_kcal,
        carbs_g=carbs_g,
        protein_g=protein_g,
        fats_g=fats_g,
    )

    empty_response = MealPlanResponse(
        plan_id=None,
        target_exchanges=_make_target_exchanges(prescription),
        weekly_plan=[],
        daily_exchange_tables=[],
    )

    if plan_id:
        plan_rows = supabase.table("meal_plans") \
            .select("id") \
            .eq("id", plan_id) \
            .eq("patient_id", patient_id) \
            .limit(1).execute().data or []
    else:
        plan_rows = supabase.table("meal_plans") \
            .select("id") \
            .eq("patient_id", patient_id) \
            .order("created_at", desc=True) \
            .limit(1).execute().data or []
    if not plan_rows:
        return empty_response

    plan_id = plan_rows[0]["id"]

    items = supabase.table("meal_plan_items") \
        .select("day_of_week, meal_type, recipe_id, additions") \
        .eq("meal_plan_id", plan_id) \
        .not_.is_("recipe_id", "null") \
        .execute().data or []

    food_db = _load_food_db(supabase)

    # Load patient's user_id and allergies (both live directly on patients table)
    favorite_ids: Set[str] = set()
    allergens: List[str] = []
    try:
        patient_row = supabase.table("patients").select("user_id, food_allergies") \
            .eq("id", patient_id).single().execute()
        if patient_row.data:
            pat_user_id = patient_row.data.get("user_id")
            allergens = [a.lower() for a in (patient_row.data.get("food_allergies") or [])]
            if pat_user_id:
                fav_rows = supabase.table("recipe_favorites").select("recipe_id") \
                    .eq("user_id", pat_user_id).execute().data or []
                favorite_ids = {r["recipe_id"] for r in fav_rows}
    except Exception as exc:
        logger.warning(f"Could not load favorites/allergies for patient {patient_id}: {exc}")

    recipe_ids = list({str(row["recipe_id"]) for row in items if row.get("recipe_id")})
    recipe_by_id: Dict[str, dict] = {}
    if recipe_ids:
        saved_rows = supabase.table("recipes").select(
            "id, name, image_url, source_url, food_groups, ingredients_raw, prep_time_min"
        ).in_("id", recipe_ids).execute().data or []
        recipe_by_id = {str(r["id"]): r for r in saved_rows}

    # Load full recipe pool so we can populate recipe_options (swap alternatives)
    all_recipe_rows = supabase.table("recipes").select(
        "id, name, meal_type, image_url, source_url, food_groups, ingredients_raw, prep_time_min"
    ).execute().data or []
    pool: Dict[str, list] = {mt: [] for mt in MEAL_TIMES}
    for r in all_recipe_rows:
        mt = r.get("meal_type")
        if mt == "Snack":
            pool["AM Snack"].append(r)
            pool["PM Snack"].append(r)
        elif mt in pool:
            pool[mt].append(r)

    # Build 7-day skeleton — snack slots seeded by plan_id so they stay stable across reloads.
    # used_snack_ids prevents the same snack recipe appearing on multiple days.
    weekly: List[Dict[str, MealSlot]] = []
    _used_snack_ids: Set[str] = set()
    for day_idx in range(7):
        day_slots: Dict[str, MealSlot] = {}
        for mt in MEAL_TIMES:
            if mt in _SNACK_MEAL_TIMES:
                day_slots[mt] = _build_fel_snack_slot(
                    mt, food_db, prescription,
                    seed=_snack_seed(plan_id, day_idx, mt),
                    all_recipes=all_recipe_rows,
                    favorite_ids=favorite_ids,
                    used_snack_ids=_used_snack_ids,
                )
            else:
                day_slots[mt] = MealSlot(groups_needed=sorted(_needed_groups(mt, prescription)))
        weekly.append(day_slots)

    for row in items:
        d = int(row["day_of_week"]) - 1
        mt = row["meal_type"]
        if d < 0 or d >= 7 or mt not in MEAL_TIMES or mt in _SNACK_MEAL_TIMES:
            continue
        r = recipe_by_id.get(str(row.get("recipe_id", "")))
        if not r:
            continue
        slot = _build_meal_slot(r, mt, food_db, favorite_ids=favorite_ids, prescription=prescription)

        # Override random additions with the stable ones saved in DB.
        # Fall back to freshly generated ones only if the column is missing/empty
        # (e.g. old plan rows created before this migration).
        saved_additions = row.get("additions") or []
        if saved_additions:
            slot.additions = [ExchangeItem(**a) for a in saved_additions]

        assigned_id = str(r["id"])
        needed = _needed_groups(mt, prescription)
        mt_targets = _per_meal_exchange_targets(mt, prescription) if prescription else None
        dummy_used: Set[str] = {assigned_id}
        alt_rows = _pick_recipe(mt, needed, pool, dummy_used, favorite_ids=favorite_ids, top_n=3, meal_targets=mt_targets)
        slot.recipe_options = [_build_light_recipe_card(a, food_db, favorite_ids, needed=needed) for a in alt_rows]
        weekly[d][mt] = slot

    daily_exchange_tables = [
        _build_exchange_table(day, prescription)
        for day in weekly
    ]

    return MealPlanResponse(
        plan_id=plan_id,
        target_exchanges=_make_target_exchanges(prescription),
        weekly_plan=weekly,
        daily_exchange_tables=daily_exchange_tables,
    )


# ─── Regenerate single day ────────────────────────────────────────────────────

class RegenerateDayRequest(BaseModel):
    plan_id: Optional[str] = None   # if set, DB is updated and other days' recipes are avoided
    day_of_week: int                # 1-indexed (1 = Monday … 7 = Sunday)
    user_id: Optional[str] = None
    patient_id: Optional[str] = None
    target_kcal: int
    carbs_g: float
    protein_g: float
    fats_g: float
    # Recipe IDs currently displayed for this day — always excluded so the user
    # never sees the same recipe twice in a row, even without a saved plan_id.
    exclude_recipe_ids: List[str] = []
    dry_run: bool = False           # if True, compute but do not persist to DB


@router.post("/regenerate-day", response_model=Dict[str, MealSlot])
def regenerate_day(req: RegenerateDayRequest):
    """
    Generate fresh meal slots for a single day without touching the other 6 days.
    Recipe IDs already used in other days are seeded into used_ids so the new day
    gets different recipes.  DB is updated when plan_id is provided.
    """
    supabase = get_supabase_admin()

    prescription = ConstraintSatisfactionSolver().solve_daily_exchanges(
        target_kcal=req.target_kcal,
        carbs_g=req.carbs_g,
        protein_g=req.protein_g,
        fats_g=req.fats_g,
    )
    food_db = _load_food_db(supabase)

    # Seed used_ids from all existing plan recipes so the regenerated day avoids
    # repeats.  Always include exclude_recipe_ids (the currently displayed day)
    # so the user never sees the same recipe twice in a row regardless of whether
    # a plan_id is available.
    used_ids: Set[str] = set(req.exclude_recipe_ids)
    if req.plan_id:
        try:
            existing_items = supabase.table("meal_plan_items") \
                .select("recipe_id") \
                .eq("meal_plan_id", req.plan_id) \
                .not_.is_("recipe_id", "null") \
                .execute().data or []
            used_ids.update(str(r["recipe_id"]) for r in existing_items)
        except Exception as exc:
            logger.warning(f"Could not load existing recipe IDs: {exc}")

    # Load favorites + allergies
    favorite_ids: Set[str] = set()
    allergens: List[str] = []
    if req.user_id:
        try:
            fav_rows = supabase.table("recipe_favorites").select("recipe_id") \
                .eq("user_id", req.user_id).execute().data or []
            favorite_ids = {r["recipe_id"] for r in fav_rows}
        except Exception as exc:
            logger.warning(f"Could not load favorites: {exc}")
        try:
            pat = supabase.table("patients").select("food_allergies") \
                .eq("user_id", req.user_id).single().execute()
            if pat.data:
                allergens = [a.lower() for a in (pat.data.get("food_allergies") or [])]
        except Exception as exc:
            logger.warning(f"Could not load allergies: {exc}")

    # Build recipe pool (same logic as generate endpoint)
    recipe_rows = supabase.table("recipes").select(
        "id, name, meal_type, protein_type, flavor_profile, texture_type, "
        "image_url, source_url, food_groups, ingredients_raw, prep_time_min"
    ).execute().data or []
    pool: Dict[str, list] = {mt: [] for mt in MEAL_TIMES}
    for r in recipe_rows:
        mt = r.get("meal_type")
        if mt in ("Lunch", "Dinner"):
            pool["Lunch"].append(r)
            pool["Dinner"].append(r)
        elif mt == "Snack":
            pool["AM Snack"].append(r)
            pool["PM Snack"].append(r)
        elif mt in pool:
            pool[mt].append(r)

    # Generate one day
    day: Dict[str, MealSlot] = {}
    for mt in MEAL_TIMES:
        if mt in _SNACK_MEAL_TIMES:
            day[mt] = _build_fel_snack_slot(
                mt, food_db, prescription,
                all_recipes=recipe_rows,
                favorite_ids=favorite_ids,
            )
        else:
            needed     = _needed_groups(mt, prescription)
            mt_targets = _per_meal_exchange_targets(mt, prescription) if prescription else None
            top_recipes = _pick_recipe(
                mt, needed, pool, used_ids, favorite_ids, allergens, meal_targets=mt_targets
            )
            primary_row = top_recipes[0] if top_recipes else None
            alt_rows    = top_recipes[1:]

            slot = _build_meal_slot(
                primary_row, mt, food_db, favorite_ids, prescription,
            )
            slot.recipe_options = [
                _build_light_recipe_card(r, food_db, favorite_ids, needed) for r in alt_rows
            ]
            day[mt] = slot

    # Persist to DB (skipped when dry_run=True)
    if req.plan_id and not req.dry_run:
        try:
            # Delete existing items for this day then re-insert
            supabase.table("meal_plan_items") \
                .delete() \
                .eq("meal_plan_id", req.plan_id) \
                .eq("day_of_week", req.day_of_week) \
                .execute()
            rows = [
                {"meal_plan_id": req.plan_id, "day_of_week": req.day_of_week,
                 "meal_type": mt, "recipe_id": slot.recipe.recipe_id,
                 "additions": [a.dict() for a in slot.additions]}
                for mt, slot in day.items() if slot.recipe
            ]
            if rows:
                supabase.table("meal_plan_items").insert(rows).execute()
        except Exception as exc:
            logger.warning(f"Could not persist regenerated day: {exc}")

    return day


# ─── Swap / Search endpoints ──────────────────────────────────────────────────

class SwapSlotRequest(BaseModel):
    plan_id: str
    day_of_week: int        # 1-indexed
    meal_type: str
    recipe_id: str
    patient_id: Optional[str] = None
    target_kcal: int
    carbs_g: float
    protein_g: float
    fats_g: float
    dry_run: bool = False   # if True, compute but do not persist to DB


@router.post("/swap-slot", response_model=MealSlot)
def swap_meal_slot(req: SwapSlotRequest):
    """
    Replace a recipe in an existing saved meal plan and return the rebuilt MealSlot.
    Updates meal_plan_items row in DB (or inserts if missing).
    """
    supabase = get_supabase_admin()

    prescription = ConstraintSatisfactionSolver().solve_daily_exchanges(
        target_kcal=req.target_kcal,
        carbs_g=req.carbs_g,
        protein_g=req.protein_g,
        fats_g=req.fats_g,
    )
    food_db = _load_food_db(supabase)

    # Load the swapped-in recipe
    recipe_rows = supabase.table("recipes").select(
        "id, name, meal_type, image_url, source_url, food_groups, ingredients_raw, prep_time_min"
    ).eq("id", req.recipe_id).execute().data or []

    if not recipe_rows:
        from fastapi import HTTPException
        raise HTTPException(status_code=404, detail=f"Recipe {req.recipe_id} not found")

    recipe_row = recipe_rows[0]

    # Persist the swap (skipped when dry_run=True)
    if not req.dry_run:
        try:
            existing = supabase.table("meal_plan_items") \
                .select("id") \
                .eq("meal_plan_id", req.plan_id) \
                .eq("day_of_week", req.day_of_week) \
                .eq("meal_type", req.meal_type) \
                .execute().data or []

            slot_for_save = _build_meal_slot(recipe_row, req.meal_type, food_db, prescription=prescription)
            additions_json = [a.dict() for a in slot_for_save.additions]
            if existing:
                supabase.table("meal_plan_items") \
                    .update({"recipe_id": req.recipe_id, "additions": additions_json}) \
                    .eq("id", existing[0]["id"]) \
                    .execute()
            else:
                supabase.table("meal_plan_items").insert({
                    "meal_plan_id": req.plan_id,
                    "day_of_week":  req.day_of_week,
                    "meal_type":    req.meal_type,
                    "recipe_id":    req.recipe_id,
                    "additions":    additions_json,
                }).execute()
        except Exception as exc:
            logger.warning(f"Could not persist swap: {exc}")

    slot = _build_meal_slot(recipe_row, req.meal_type, food_db, prescription=prescription)

    # Populate fresh alternatives (exclude the newly swapped-in recipe)
    try:
        all_pool_rows = supabase.table("recipes").select(
            "id, name, meal_type, image_url, source_url, food_groups, ingredients_raw, prep_time_min"
        ).eq("meal_type", req.meal_type).execute().data or []
        pool: Dict[str, list] = {req.meal_type: all_pool_rows}
        needed = _needed_groups(req.meal_type, prescription)
        dummy_used: Set[str] = {str(recipe_row["id"])}
        alt_rows = _pick_recipe(req.meal_type, needed, pool, dummy_used, top_n=3)
        slot.recipe_options = [_build_light_recipe_card(a, food_db, needed=needed) for a in alt_rows]
    except Exception as exc:
        logger.warning(f"Could not load swap alternatives: {exc}")

    return slot


# ─── Update a single side addition (user-initiated swap) ─────────────────────

class UpdateAdditionRequest(BaseModel):
    plan_id:     str
    day_of_week: int          # 1-indexed
    meal_type:   str
    additions:   List[ExchangeItem]   # full updated additions list for this slot


@router.post("/update-addition")
def update_addition(req: UpdateAdditionRequest):
    """
    Persist a user-modified additions list for one meal slot.
    Called when the user swaps a side item on the Plans screen.
    """
    supabase = get_supabase_admin()
    try:
        existing = supabase.table("meal_plan_items") \
            .select("id") \
            .eq("meal_plan_id", req.plan_id) \
            .eq("day_of_week", req.day_of_week) \
            .eq("meal_type", req.meal_type) \
            .execute().data or []
        if existing:
            supabase.table("meal_plan_items") \
                .update({"additions": [a.dict() for a in req.additions]}) \
                .eq("id", existing[0]["id"]) \
                .execute()
    except Exception as exc:
        logger.warning(f"Could not update addition: {exc}")
        from fastapi import HTTPException
        raise HTTPException(status_code=500, detail=str(exc))
    return {"ok": True}


@router.get("/search-recipes", response_model=List[RecipeCard])
def search_recipes(
    q: str = "",
    meal_type: Optional[str] = None,
    limit: int = 20,
    target_kcal: Optional[int] = None,
    carbs_g: Optional[float] = None,
    protein_g: Optional[float] = None,
    fats_g: Optional[float] = None,
):
    """
    Search recipes by name (case-insensitive substring match).
    Optionally filtered by meal_type.  Returns light RecipeCards (no exchange breakdown).
    When macro params are provided alongside meal_type, each card includes
    coverage_count / groups_needed_count so the swap UI can show quality badges.
    """
    supabase = get_supabase_admin()
    food_db = _load_food_db(supabase)

    # Compute needed groups for coverage scoring when macros are supplied
    needed: Set[str] = set()
    if meal_type and target_kcal and carbs_g is not None and protein_g is not None and fats_g is not None:
        prescription = ConstraintSatisfactionSolver().solve_daily_exchanges(
            target_kcal=target_kcal,
            carbs_g=carbs_g,
            protein_g=protein_g,
            fats_g=fats_g,
        )
        needed = _needed_groups(meal_type, prescription)

    # Search across ALL recipes regardless of meal_type — user can pick any recipe to swap in.
    base_query = supabase.table("recipes").select(
        "id, name, image_url, source_url, food_groups, ingredients_raw, prep_time_min"
    )

    if q:
        q_lower = q.lower()
        candidates = base_query.limit(1000).execute().data or []
        rows = [r for r in candidates if q_lower in (r.get("name") or "").lower()][:limit]
    else:
        rows = base_query.limit(limit).execute().data or []

    return [_build_light_recipe_card(r, food_db, needed=needed) for r in rows]


@router.get("/recipe/{recipe_id}", response_model=RecipeDetail)
def get_recipe_detail(recipe_id: str):
    """
    Return full recipe data for a single recipe by ID, including:
    - name, image, source URL, prep time, meal type, instructions
    - ingredients_raw (original scraped text)
    - ingredient_servings: each ingredient classified against the FEL database
      (food_group, fel_item, fel_measure, macros per exchange)
    """
    supabase = get_supabase_admin()
    food_db = _load_food_db(supabase)

    row = (
        supabase.table("recipes")
        .select("id, name, meal_type, instructions, ingredients_raw, source_url, image_url, prep_time_min")
        .eq("id", recipe_id)
        .single()
        .execute()
        .data
    )
    if not row:
        from fastapi import HTTPException
        raise HTTPException(status_code=404, detail="Recipe not found")

    ingredients_raw: List[str] = row.get("ingredients_raw") or []
    fel_servings = _build_fel_servings(ingredients_raw, food_db)

    return RecipeDetail(
        recipe_id=str(row["id"]),
        name=row["name"],
        meal_type=row.get("meal_type") or "",
        instructions=row.get("instructions") or "",
        ingredients_raw=ingredients_raw,
        image_url=row.get("image_url"),
        source_url=row.get("source_url"),
        prep_time_min=row.get("prep_time_min"),
        is_favorite=False,
        ingredient_breakdown={},
        ingredient_servings=fel_servings,
    )


@router.get("/snack-alternatives", response_model=List[SnackAlternativeItem])
def snack_alternatives(
    group: str,
    meal_time: str,
    exclude_item: Optional[str] = None,
):
    """
    Return all valid FEL items for a snack food group so the frontend can offer
    per-item swap (e.g. swap the Fruit in AM Snack for another fruit).

    Applies the same pool-filtering logic as _build_fel_snack_slot so only
    snack-appropriate items are returned (no cooking sugars, no meal-specific
    starches, etc.).  The currently-shown item is excluded via `exclude_item`.
    """
    supabase = get_supabase_admin()
    food_db = _load_food_db(supabase)

    # For the Rice B/C starch pool, both groups share the same combined pool.
    if group in (FoodGroup.RICE_B.value, FoodGroup.RICE_C.value):
        rice_b_raw = food_db.get(FoodGroup.RICE_B.value, [])
        rice_c_raw = food_db.get(FoodGroup.RICE_C.value, [])
        rice_b_snacks = [
            it for it in rice_b_raw
            if not any(ex in it.item_name.lower() for ex in _SNACK_RICE_B_EXCLUDE)
        ]
        rice_c_snacks = [
            it for it in rice_c_raw
            if not any(ex in it.item_name.lower() for ex in _SNACK_RICE_C_EXCLUDE)
        ]
        items = rice_b_snacks + rice_c_snacks
    elif group == FoodGroup.SUGAR.value:
        raw = food_db.get(group, [])
        filtered = [it for it in raw if not any(ex in it.item_name.lower() for ex in _SNACK_SUGAR_EXCLUDE)]
        items = filtered if filtered else raw
    elif group == FoodGroup.FRUIT.value:
        raw = food_db.get(group, [])
        fresh = [it for it in raw if not any(kw in it.item_name.lower() for kw in [
            "juice", "sauce", "syrup", "canned", "de lata", "frozen",
            "dried", "champoy", "dikyam", "raisins", "prunes", "dates",
        ])]
        items = fresh if fresh else raw
    else:
        items = food_db.get(group, [])

    if exclude_item:
        items = [it for it in items if it.item_name.lower() != exclude_item.lower()]

    return [
        SnackAlternativeItem(
            food_exchange_id=it.id,
            item_name=it.item_name,
            measure=it.measure,
            weight_g=it.weight_g,
            group_name=it.group_name.value,
            calories=it.calories,
            protein_g=it.protein_g,
            carbs_g=it.carbs_g,
            fats_g=it.fats_g,
        )
        for it in items
    ]
