from enum import Enum
from typing import Optional, List, Dict, Any
from pydantic import BaseModel, ConfigDict
from datetime import date, datetime

class UserRole(str, Enum):
    PATIENT = "patient"
    RND = "rnd"

class ActivityLevel(str, Enum):
    BEDREST = "bedrest"
    SEDENTARY = "sedentary"
    LIGHT = "light"
    MODERATE = "moderate"
    VERY_ACTIVE = "very_active"

class Gender(str, Enum):
    MALE = "male"
    FEMALE = "female"

# ---------------- Anthropometrics & Profile Models ----------------

class PatientProfile(BaseModel):
    id: str
    user_id: str
    first_name: str
    last_name: str
    date_of_birth: date
    gender: Gender
    height_cm: float
    weight_kg: float
    activity_level: ActivityLevel

# ---------------- Food Exchange Models (FNRI FEL) ----------------

class FoodGroup(str, Enum):
    VEGETABLE = "Vegetable"
    FRUIT = "Fruit"
    MILK_WHOLE = "Milk Whole"
    MILK_LOW_FAT = "Milk Low Fat"
    MILK_NON_FAT = "Milk Non-fat"
    RICE_A = "Rice A"        # 0g protein (kamote, gabi, cassava, bihon, sotanghon, saging saba) — 92 kcal / 23g carbs
    RICE_B = "Rice B"        # 2g protein (white rice, corn, puto, suman) — 100 kcal / 23g carbs
    RICE_C = "Rice C"        # 4g protein (pan de sal, bread, pasta, oatmeal) — 108 kcal / 23g carbs
    MEAT_LOW_FAT = "Meat Low Fat"
    MEAT_MED_FAT = "Meat Medium Fat"
    MEAT_HIGH_FAT = "Meat High Fat"
    FAT = "Fat"
    SUGAR = "Sugar"

class FoodExchangeItem(BaseModel):
    id: str
    group_name: FoodGroup
    item_name: str
    measure: str
    weight_g: float
    calories: int
    carbs_g: int
    protein_g: int
    fats_g: int
    # Optional multi-exchange breakdown.
    # NULL / None  → single exchange of group_name with count 1.
    # Non-null     → list of {"group": str, "count": float} dicts from the
    #                FEL Selected Food List (e.g. hotdog = HF Meat + Sugar).
    exchange_components: Optional[List[Dict[str, Any]]] = None
    # English cut-name aliases seeded in the DB (e.g. ["chuck","paypay"] for
    # Beef, Paypay, laman).  Used by _best_fel_match() for +2 alias scoring.
    aliases: Optional[List[str]] = None
    # Meal context tag — controls which items appear in ADD ON THE SIDE.
    # 'side'       → standalone side dish (cooked veg, whole fruit, glass of milk,
    #                pandesal, fish fillet, egg) — eligible for _suggest_additions
    # 'snack'      → between-meal snack (kakanin, banana chips, taho, candy)
    # 'drink'      → drinkable form (milk, juice)
    # 'ingredient' → cooking ingredient / condiment — never suggested as a side
    # None         → untagged; falls back to keyword-preferred selection
    meal_context: Optional[str] = None

# ---------------- Prescription Models ----------------

class DietPrescription(BaseModel):
    id: str
    patient_id: str
    rnd_id: str
    target_calories: int
    carbs_g: int
    protein_g: int
    fats_g: int
    valid_until: date
    created_at: datetime
    
    model_config = ConfigDict(from_attributes=True)

class DailyExchangePrescription(BaseModel):
    """
    Translates macros into specific number of exchanges per food group.
    Follows the FEL 4th Ed. 4-step algorithm (Section 4, pp. 21-22).
    """
    veg_exchanges:      float = 0
    fruit_exchanges:    float = 0
    milk_group:         Optional[FoodGroup] = None
    milk_exchanges:     float = 0
    rice_a_exchanges:   float = 0   # low-protein rice (PM snack / root crops)
    rice_b_exchanges:   float = 0   # medium-protein rice (main meals)
    rice_c_exchanges:   float = 0   # high-protein rice (breakfast bread)
    rice_exchanges:     float = 0   # total rice (sum of A+B+C, kept for compat)
    lf_meat_exchanges:  float = 0   # Meat Low Fat  (breakfast)
    meat_group:         Optional[FoodGroup] = None
    meat_exchanges:     float = 0   # Meat Med Fat  (lunch)
    fat_exchanges:      float = 0
    sugar_exchanges:    float = 0

class MealPlanItem(BaseModel):
    id: str
    day_number: int  # 1 to 7
    meal_type: str # Breakfast, AM Snack, Lunch, PM Snack, Dinner
    food_exchange_id: str
    exchanges: float


