"""
Keyword-based ingredient -> FNRI FEL food group classifier.

Used for scraped Panlasang Pinoy recipes that have ingredients_raw (text)
but no structured recipe_ingredients mappings.
"""

import re
from fractions import Fraction
from typing import Optional, Dict, List, Tuple
from app.models.domain import FoodGroup

# ─── FEL reference values per food group ─────────────────────────────────────

# kcal per 1 exchange — FNRI FEL 4th Edition (2019)
_KCAL_PER_EXCHANGE: Dict[str, float] = {
    FoodGroup.VEGETABLE.value:    16,
    FoodGroup.FRUIT.value:        40,
    FoodGroup.MILK_WHOLE.value:  170,
    FoodGroup.MILK_LOW_FAT.value:125,
    FoodGroup.MILK_NON_FAT.value: 80,
    FoodGroup.RICE_A.value:       92,
    FoodGroup.RICE_B.value:      100,
    FoodGroup.RICE_C.value:      108,
    FoodGroup.MEAT_LOW_FAT.value: 41,
    FoodGroup.MEAT_MED_FAT.value: 86,
    FoodGroup.MEAT_HIGH_FAT.value:122,
    FoodGroup.FAT.value:          45,
    FoodGroup.SUGAR.value:        20,
}

# Grams per 1 exchange — FEL 4th Ed. reference serving weight
_GRAMS_PER_EXCHANGE: Dict[str, float] = {
    FoodGroup.VEGETABLE.value:    45,   # ½ cup cooked (FEL 4th Ed. p.19)
    FoodGroup.FRUIT.value:        70,   # FEL avg EP across common fruits
    FoodGroup.MILK_WHOLE.value:  125,
    FoodGroup.MILK_LOW_FAT.value:125,
    FoodGroup.MILK_NON_FAT.value:240,
    FoodGroup.RICE_A.value:       50,
    FoodGroup.RICE_B.value:       80,   # FEL 4th Ed. p.34: ½ cup cooked = 80g
    FoodGroup.RICE_C.value:       60,
    FoodGroup.MEAT_LOW_FAT.value: 35,   # FEL 4th Ed. p.40: most items 35g
    FoodGroup.MEAT_MED_FAT.value: 35,   # FEL 4th Ed. p.45: most items 35g
    FoodGroup.MEAT_HIGH_FAT.value:35,   # FEL 4th Ed. p.47: most items 35g
    FoodGroup.FAT.value:           5,
    FoodGroup.SUGAR.value:         5,   # FEL 4th Ed. p.53: 5g per exchange
}

# Approximate grams per common household unit (weight/volume units only).
# NOTE: "cup" defaults to 240g (water density) but solid foods use
# _CUP_GRAMS_BY_GROUP below for accuracy.
_UNIT_GRAMS: Dict[str, float] = {
    "g": 1.0, "gram": 1.0, "grams": 1.0,
    "kg": 1000.0, "kilogram": 1000.0, "kilograms": 1000.0,
    "ml": 1.0, "l": 1000.0,
    "cup": 240.0, "cups": 240.0,
    "tbsp": 15.0, "tablespoon": 15.0, "tablespoons": 15.0,
    "tsp": 5.0, "teaspoon": 5.0, "teaspoons": 5.0,
    "oz": 28.35, "lb": 453.6,
}

# Per-group cup gram weights — overrides the generic 240g/cup for solid foods.
# 240g/cup is accurate for liquids (milk, oil); solid densities vary widely.
_CUP_GRAMS_BY_GROUP: Dict[str, float] = {
    FoodGroup.VEGETABLE.value:    55.0,   # raw leafy ~30g; raw non-leafy ~80g; avg ~55g
    FoodGroup.FRUIT.value:       150.0,   # cubed/sliced fresh fruit
    FoodGroup.RICE_A.value:      150.0,   # cubed kamote/gabi/cassava; bihon avg ~150g/cup EP
    FoodGroup.RICE_B.value:      180.0,   # cooked rice / cooked grains
    FoodGroup.RICE_C.value:      180.0,   # cooked pasta / oatmeal
    # Milk groups stay at 240ml (liquid) — no override needed
    # Meat: not measured in cups in Filipino recipes
    # Fat: measured in tsp/tbsp — no override needed
}

# Unicode fraction characters → float
_UNICODE_FRACS: Dict[str, str] = {
    "½": "1/2", "¼": "1/4", "¾": "3/4",
    "⅓": "1/3", "⅔": "2/3",
    "⅛": "1/8", "⅜": "3/8", "⅝": "5/8", "⅞": "7/8",
    "⅙": "1/6", "⅕": "1/5",
}


def _parse_qty_and_unit(text: str) -> Tuple[Optional[float], Optional[str]]:
    """
    Parse leading quantity and unit from an ingredient string.
    Returns (quantity_float, unit_string | None).
    Examples:
      "125g chicken thighs"  → (125.0, "g")
      "½ cup kangkong"       → (0.5,   "cup")
      "2 tbsp cooking oil"   → (2.0,   "tbsp")
      "3 cloves garlic"      → (3.0,   None)   # 'cloves' not a weight unit
      "chicken breast"       → (None,  None)
    """
    # Normalise unicode fractions
    t = text.strip()
    for char, slash in _UNICODE_FRACS.items():
        t = t.replace(char, f" {slash} ")

    # Match: optional integer + optional slash-fraction, then optional unit
    # e.g. "1 1/2 cup" or "1/2 cup" or "125 g" or "2"
    m = re.match(
        r"^\s*(\d+)\s+(\d+/\d+)"   # mixed: "1 1/2"
        r"|^\s*(\d+/\d+)"           # fraction: "1/2"
        r"|^\s*(\d+(?:\.\d+)?)",    # int or decimal: "125" or "1.5"
        t,
    )
    if not m:
        return None, None

    try:
        if m.group(1) and m.group(2):          # mixed number
            qty = float(int(m.group(1)) + Fraction(m.group(2)))
        elif m.group(3):                        # plain fraction
            qty = float(Fraction(m.group(3)))
        else:                                   # int / decimal
            qty = float(m.group(4))
    except (ValueError, ZeroDivisionError):
        return None, None

    # Unit is the first alphabetic word after the number
    rest = t[m.end():].strip()
    unit_m = re.match(r"([a-zA-Z]+)", rest)
    unit = unit_m.group(1).lower() if unit_m else None

    return qty, unit


def estimate_ingredient_kcal(ingredient: str) -> float:
    """
    Estimate kcal contribution of a single ingredient string.
    Uses parsed quantity + unit to compute number of FEL exchanges,
    then multiplies by kcal/exchange for the classified food group.
    Returns 0 for free foods (condiments, spices, water).
    """
    group = classify_ingredient(ingredient)
    if not group or group not in _KCAL_PER_EXCHANGE:
        return 0.0

    kcal_per_exchange = _KCAL_PER_EXCHANGE[group]
    grams_per_exchange = _GRAMS_PER_EXCHANGE.get(group, 30.0)

    qty, unit = _parse_qty_and_unit(ingredient)

    if qty is None:
        # No quantity found — assume 1 exchange
        return kcal_per_exchange

    if unit and unit in _UNIT_GRAMS:
        # Weight/volume-based: convert to grams then to exchanges.
        # For cups, use per-group density instead of generic 240g/cup (water),
        # which would massively overcount solid ingredients like vegetables and rice.
        if unit in ("cup", "cups") and group in _CUP_GRAMS_BY_GROUP:
            grams = qty * _CUP_GRAMS_BY_GROUP[group]
        else:
            grams = qty * _UNIT_GRAMS[unit]
        exchanges = grams / grams_per_exchange
    else:
        # Piece / count (e.g. "3 cloves garlic", "2 eggs", "1 medium banana")
        # Each piece treated as 1 exchange of its group
        exchanges = qty

    return round(kcal_per_exchange * exchanges, 1)


def estimate_recipe_kcal(ingredients_raw: List[str]) -> int:
    """Estimate total kcal for a Tier 2 recipe from its ingredients_raw list."""
    return round(sum(estimate_ingredient_kcal(ing) for ing in ingredients_raw))

PATTERNS: List[tuple] = [
    # VEGETABLE must come FIRST so that:
    #   • "eggplant" is caught here before MEAT_MED_FAT's "egg" fires
    #   • "kamote tops" is caught here before RICE_A's "kamote" fires
    (FoodGroup.VEGETABLE, [
        # Leafy / non-starchy vegetables
        "kangkong", "water spinach",
        "pechay", "bok choy", "bokchoy",
        "sitaw", "string bean", "yard-long bean",
        "okra", "ampalaya", "bitter gourd",
        "talong", "eggplant",
        "sayote", "chayote",
        "upo", "bottle gourd",
        "kalabasa", "squash", "pumpkin",
        "patola", "luffa",
        "bataw", "pole bean",
        "labanos", "radish",
        "mustasa", "mustard green",
        "togue", "bean sprout",
        "malunggay", "moringa",
        "kamote tops", "camote tops", "talbos ng kamote",  # must precede "kamote" in RICE_A
        "puso ng saging", "banana blossom", "banana heart",
        "spinach", "cabbage", "repolyo", "lettuce",
        "cucumber", "pipino",
        "tomato", "kamatis",
        "onion", "sibuyas",
        "banana pepper", "bell pepper", "capsicum",
        "carrot", "karot",
        "celery", "kinchay",
        "leek", "broccoli", "cauliflower",
        "snow peas", "sitsaro",
        "mushroom", "kabute",
        "singkamas", "jicama", "turnip",  # FEL 4th Ed.: Singkamas (Turnip) — Vegetable
        "baby corn",                       # FEL 4th Ed.: Baby corn (Mais) — Vegetable (16 kcal)
                                           # Must precede Rice B's generic "corn" catch-all
        # Note: garlic, ginger, lemongrass, green onion/scallion, kalamansi are free foods
        # (not listed in FEL; used as aromatics/garnish in negligible quantities)
    ]),
    (FoodGroup.MEAT_LOW_FAT, [
        "chicken breast", "manok na dibdib",
        "chicken", "manok",          # generic chicken defaults to lean (laman/white meat)
        "beef", "baka",              # generic beef defaults to lean (laman)
        "bangus", "milkfish",
        "tilapia", "galunggong", "alumahan", "tanigue", "tamban",
        "bisugo",                # threadfin bream — FEL: Daing, Bisugo (MEAT_LOW_FAT)
        "dilis", "dried anchovies",
        "shrimp", "hipon", "prawns",
        "squid", "pusit",
        "crab", "alimango", "alimasag",
        "tahong", "mussels", "halaan", "clams", "oyster", "talaba",
        "monggo", "mung bean", "munggo",
        "lapu-lapu", "maya-maya",
        # Organ meats — all MEAT_LOW_FAT in FEL 4th Ed. (p.40-41)
        "liver", "atay",
        "lung", "baga",
        "gizzard", "balun-balunan",
        "kidney",
        "intestine", "bituka",
        "spleen", "lapay",
        "omasum", "librilyo",
        "tendon", "litid",
        "heart", "puso",
        "blood", "dugo",
        # Pork loin = Lomo (Tenderloin) → MEAT_LOW_FAT (FEL 4th Ed. p.40)
        "pork loin", "pork tenderloin",
    ]),
    (FoodGroup.MEAT_HIGH_FAT, [
        "pork belly", "liempo",
        "lechon kawali", "lechon",
        "chorizo", "longganisa", "longanisa",
        "chicharon",
        "pork shoulder", "kasim",
        "pigue", "pork ham",
        "spare rib", "pork ribs", "tadyang",
        "hotdog", "hot dog",   # FEL Selected Food List: all hotdog variants = HF Meat
        "sausage",             # generic sausage link (Vienna/frankfurter type)
        "isaw",                # intestine barbeque (pork/chicken) → HF Meat
        "oxtail", "ox tail",   # beef tail — high fat connective tissue cut
    ]),
    (FoodGroup.MEAT_MED_FAT, [
        # specific fatty cuts — kept here; _PRIORITY_OVERRIDES ensures these
        # fire before MEAT_LOW_FAT's generic "chicken"/"beef" catch-alls above
        "pork chop", "pork pata", "pork leg", "pork",
        "ground pork", "ground beef", "giniling",
        "egg", "itlog",
        "corned beef",
        "tocino", "tapa",
        "ham", "spam", "luncheon meat",
        # Cheese — FEL 4th Ed. puts processed/cheddar cheese in MEAT_MED_FAT
        "cheese", "kesong puti",
    ]),
    # RICE_A must come before FRUIT so that "saging saba" is caught here
    # (via the "saging saba" keyword) before FRUIT's "saging" fires.
    # Rice A — 0g protein / 92 kcal / 23g carbs (FEL 4th Ed. p.33)
    (FoodGroup.RICE_A, [
        "saging saba", "saba banana", "saba",   # starchy plantain — Rice A (not a fruit)
        "cassava", "kamoteng kahoy",
        "misua",                                  # wheat thin noodle — Rice A (FEL p.33)
        "bihon", "rice noodle", "rice vermicelli",
        "sotanghon", "glass noodle",
        "kamote", "sweet potato",               # moved from RICE_C
        "gabi", "taro", "ube",                  # moved from RICE_C
        "sago", "tapioca",
    ]),
    # Rice C — 4g protein / 108 kcal / 23g carbs (FEL 4th Ed. p.47)
    (FoodGroup.RICE_C, [
        "pan de sal", "pandesal",               # moved from RICE_B
        "bread", "tinapay",                     # moved from RICE_B
        "pasta", "spaghetti", "macaroni",       # moved from RICE_B
        "fettuccine", "linguine", "penne",      # common pasta shapes not caught by "pasta"
        "oatmeal", "rolled oats", "oats",       # moved from RICE_B
        "miki", "egg noodle",                   # moved from RICE_B (wheat-based)
        "pancit canton", "canton noodle",       # moved from RICE_B (wheat-based)
        "bibingka",                             # Rice C (wheat/rice flour, higher protein)
        "pancit", "noodle",                     # generic catch-all — wheat noodles
    ]),
    # Rice B — 2g protein / 100 kcal / 23g carbs (FEL 4th Ed. p.40)
    (FoodGroup.RICE_B, [
        "white rice", "kanin", "cooked rice", "steamed rice",
        "brown rice", "bigas",
        "corn kernel", "sweet corn", "corn on cob", "corn grits", "corn cob",
        "mais",
        "corn",    # catch-all for "cobs corn", "whole corn", etc.
                   # "cornstarch"/"corn starch" are in _FREE_FOOD_OVERRIDES below
        "lugaw", "congee", "goto", "siopao",
        "potato", "patatas",
        "puto",
        "suman",
        "rice",
    ]),
    (FoodGroup.FRUIT, [
        "saging", "banana",
        "mangga", "mango",
        "pinya", "pineapple",
        "papaya", "bayabas", "guava",
        "dalandan", "orange", "mandarin",
        "apple", "pakwan", "watermelon",
        "melon", "cantaloupe",
        "lychee", "lanzones",
        "langka", "jackfruit",
        "atis", "santol",
        "grape", "strawberry",
        "rambutan", "mangosteen", "chico",
        "siniguwelas", "duhat",
        "dragon fruit", "guyabano",
        "kiwi", "suha", "pomelo",
        # avocado → FAT (FEL 4th Ed.: ~15g fat/100g, classed as fat exchange)
        # kalamansi/calamansi → free food (condiment, negligible quantity)
        # tablea/cacao → SUGAR (handled below)
    ]),
    (FoodGroup.MILK_LOW_FAT, [
        "low fat milk", "low-fat milk",
        "skim milk", "non-fat milk",
        "evaporated filled milk",
    ]),
    (FoodGroup.MILK_WHOLE, [
        "evaporated milk", "evap milk",
        "condensed milk",
        "fresh milk", "whole milk", "full cream milk",
        # "cheese" moved to MEAT_MED_FAT — FEL 4th Ed. classifies processed/cheddar
        # cheese there.  "kesong puti" also moved: no MILK_WHOLE cheese row exists
        # in food_exchanges so it would fall back to wrong macros if left here.
        "yogurt", "milk",
        # cream/all purpose cream → FAT (very low protein, high fat)
    ]),
    (FoodGroup.FAT, [
        "cooking oil", "mantika",
        "vegetable oil", "canola oil", "corn oil", "sunflower oil",
        "coconut oil", "olive oil",
        "coconut cream", "kakang gata",
        "coconut milk", "gata",
        "butter", "margarine",
        "all purpose cream", "cream",   # moved from Milk Whole
        "avocado",                       # FEL 4th Ed. fat exchange (~15g fat/100g)
        "mayonnaise", "mayo",
        "peanut butter",
        "lard", "shortening",
        "sesame oil", "oil",
        "bacon",                         # FEL 4th Ed.: Bacon — Fat (45 kcal / 1 strip / 10g)
        "latik",                         # FEL 4th Ed.: Coconut cream curd (Latik) — Fat
        "baguio beans", "lima beans", "pop beans",  # FEL 4th Ed.: Fat group legumes
    ]),
    (FoodGroup.SUGAR, [
        "white sugar", "granulated sugar",
        "brown sugar", "muscovado",
        "honey", "pulot",
        "syrup", "molasses",
        "tablea", "cacao",              # cocoa solids — classified as sugar exchange in FEL
        "sugar",
    ]),
]

_COMPILED: List[tuple] = [
    (group, sorted(kws, key=len, reverse=True))
    for group, kws in PATTERNS
]

# Artificial flavoring agents / bouillon products that contain meat keywords
# but are free foods (negligible nutrition, used in small amounts as seasoning).
# Checked before PATTERNS so "beef cube" is never matched as Meat.
_FREE_FOOD_OVERRIDES: List[str] = [
    # Ingredients with "to taste" are always negligible quantities — free food.
    "to taste",
    "bouillon",
    "chicken cube", "beef cube", "pork cube",
    "stock cube", "broth cube",
    "magic sarap", "knorr",
    "seasoning cube", "instant broth",
    "chicken powder", "beef powder",
    "onion powder", "garlic powder",
    # Cornstarch used as thickener in small amounts — free food.
    # Must be listed before the generic "corn" keyword in RICE_B PATTERNS fires.
    "cornstarch", "corn starch", "corn flour",
    # Green onion / scallion — not listed in FEL; used as garnish/aromatic
    "green onion", "spring onion", "scallion", "dahon ng sibuyas", "sibuyas dahon",
    # Processed spreads — condiment use, not a meat exchange
    "liver spread",
    # Canned condensed soups used as cooking sauces (cream of mushroom, etc.)
    "cream of mushroom", "mushroom soup", "cream of chicken soup",
    "peppercorn", "black pepper", "white pepper",
    "pepper to taste", "whole pepper",
    "bay leaf", "bay leaves",
    "star anise", "cinnamon",
    # Tomato-based condiments — used as cooking sauces, not a vegetable exchange
    "tomato sauce", "tomato paste", "tomato puree",
    # Ketchup variants — condiment, not a fruit/vegetable exchange
    # ("banana ketchup" would otherwise match FRUIT via "banana")
    "ketchup", "catsup",
    # Sauce condiments where the base ingredient keyword would misclassify
    # ("oyster sauce" → would hit MEAT_LOW_FAT via "oyster")
    # ("lechon sauce" → would hit MEAT_HIGH_FAT via "lechon")
    "oyster sauce",
    "lechon sauce",
]

# Priority overrides — checked BEFORE the main PATTERNS loop to fix two classes
# of false-positive substring matches:
#
#  1. Chicken fatty cuts: generic "chicken"/"beef" now live in MEAT_LOW_FAT (checked
#     2nd in PATTERNS), so specific fatty cuts must be pinned to MEAT_MED_FAT here
#     before the generic keyword fires.
#
#  2. Starchy potato: the short RICE_A keyword "ube" is a substring of "cubed", so
#     "potato (cubed)" would wrongly land in RICE_A.  Pinning "potato"/"patatas"
#     here routes them to RICE_B before the PATTERNS loop runs.
#
# Sorted longest-first so more-specific keywords always win.
_PRIORITY_OVERRIDES: List[Tuple[str, str]] = sorted([
    # Chicken fatty cuts → MEAT_MED_FAT (fire before generic "chicken")
    ("chicken drumstick", FoodGroup.MEAT_MED_FAT.value),
    ("chicken wings",     FoodGroup.MEAT_MED_FAT.value),
    ("chicken thigh",     FoodGroup.MEAT_MED_FAT.value),
    ("chicken leg",       FoodGroup.MEAT_MED_FAT.value),
    # Chicken breast / white meat → MEAT_LOW_FAT (fire before generic "chicken")
    ("chicken breast",    FoodGroup.MEAT_LOW_FAT.value),
    # Ground chicken → MEAT_MED_FAT (thigh is standard for grinding)
    ("ground chicken",    FoodGroup.MEAT_MED_FAT.value),
    # Generic chicken / manok → MEAT_MED_FAT (legs are the dietetic default
    # for whole/unspecified chicken; specific cuts are caught above)
    ("chicken",           FoodGroup.MEAT_MED_FAT.value),
    ("manok",             FoodGroup.MEAT_MED_FAT.value),
    # Potato/patatas → RICE_B  (prevents false "ube"-in-"cubed" RICE_A match)
    ("patatas",           FoodGroup.RICE_B.value),
    ("potato",            FoodGroup.RICE_B.value),
    # Chicken heart → MEAT_HIGH_FAT (FEL p.47); fire before "chicken" → MEAT_MED_FAT
    ("chicken heart",     FoodGroup.MEAT_HIGH_FAT.value),
    # Puso ng saging is a vegetable (banana blossom) — must beat plain "puso"
    ("puso ng saging",    FoodGroup.VEGETABLE.value),
    # Sardines/canned fish — must fire BEFORE _FREE_FOOD_OVERRIDES because
    # "sardines in tomato sauce" contains "tomato sauce" (a free food keyword)
    # which would otherwise swallow the whole ingredient line.
    ("sardines",          FoodGroup.MEAT_MED_FAT.value),
    ("sardinas",          FoodGroup.MEAT_MED_FAT.value),
    # Tuna — pattern "canned tuna" misses "tuna, canned" (reversed order in DB).
    # Adding plain "tuna" here catches all forms before the PATTERNS loop.
    # FEL 4th Ed.: Tambakol (yellow-fin tuna) and canned tuna in brine are both
    # Meat Low Fat (41 kcal / 8g P / 0g C / 1g F per exchange).
    ("tuna",              FoodGroup.MEAT_LOW_FAT.value),
    # Tripe → MEAT_MED_FAT ("beef tripe" has "beef" which PATTERNS maps to
    # MEAT_LOW_FAT; "tripe"/"goto" as a keyword must win before that fires)
    ("tripe",             FoodGroup.MEAT_MED_FAT.value),
    # Coconut milk / gata → FAT (FEL 4th Ed.: 2 tbsp = 45 kcal Fat exchange)
    # MUST fire before the generic "milk" keyword in MILK_WHOLE patterns,
    # otherwise "coconut milk" is misclassified as Carabao/Whole Milk.
    ("coconut milk",      FoodGroup.FAT.value),
    ("coconut cream",     FoodGroup.FAT.value),
    ("kakang gata",       FoodGroup.FAT.value),
    ("gata",              FoodGroup.FAT.value),
    # Peanut butter → FAT (must precede plain "peanut" → MEAT_HIGH_FAT below)
    ("peanut butter",     FoodGroup.FAT.value),
    # Plain peanuts (roasted, whole) → MEAT_HIGH_FAT (FEL 4th Ed. p.47)
    ("peanut",            FoodGroup.MEAT_HIGH_FAT.value),
    ("mani",              FoodGroup.MEAT_HIGH_FAT.value),
    # Tofu / tokwa → MEAT_MED_FAT (FEL 4th Ed. places them there, not Lean Meat)
    ("tofu",              FoodGroup.MEAT_MED_FAT.value),
    ("tokwa",             FoodGroup.MEAT_MED_FAT.value),
    # Egg noodles → RICE_C (wheat starch, not a protein source).
    # Must fire BEFORE the generic "egg" keyword in MEAT_MED_FAT below, because
    # MEAT_MED_FAT is processed before RICE_C in the _COMPILED patterns loop.
    ("egg noodle",        FoodGroup.RICE_C.value),
    ("miki noodle",       FoodGroup.RICE_C.value),
    # Pig ears / tenga → MEAT_HIGH_FAT (FEL 4th Ed.: Tenga, baboy).
    # "pig" and "tenga" are not in any other pattern so they fall through to
    # free food without this entry.
    ("pig ear",           FoodGroup.MEAT_HIGH_FAT.value),
    ("pork ear",          FoodGroup.MEAT_HIGH_FAT.value),
    ("tenga",             FoodGroup.MEAT_HIGH_FAT.value),
    # Pig / pork snout → MEAT_HIGH_FAT (skin + cartilage, similar fat profile
    # to pig ears; no dedicated FEL item but classified here so it is never
    # treated as a free food).
    ("pig snout",         FoodGroup.MEAT_HIGH_FAT.value),
    ("pork snout",        FoodGroup.MEAT_HIGH_FAT.value),
    ("snout",             FoodGroup.MEAT_HIGH_FAT.value),
    # Longanisa (Filipino pork sausage) — must fire before generic "pork" → MEAT_MED_FAT.
    # Both spellings in common use ("longganisa" already in PATTERNS but must also
    # be here so it beats "pork" in _CANONICAL_FEL lookup path).
    ("longganisa",        FoodGroup.MEAT_HIGH_FAT.value),
    ("longanisa",         FoodGroup.MEAT_HIGH_FAT.value),
    # Oxtail → MEAT_HIGH_FAT (beef tail; high fat connective tissue cut).
    # Not in PATTERNS, falls to free food without this override.
    ("oxtail",            FoodGroup.MEAT_HIGH_FAT.value),
    ("ox tail",           FoodGroup.MEAT_HIGH_FAT.value),
    # Named beef cuts that appear WITHOUT the word "beef" in the ingredient string
    # (e.g. "sirloin steak", "beef brisket" has "beef" but "brisket strips" does not).
    # Without this, classify_ingredient returns None (free food) for these cuts.
    # All are MEAT_LOW_FAT per FEL 4th Ed. unless overridden by a fattier cut entry above.
    ("sirloin",           FoodGroup.MEAT_LOW_FAT.value),
    ("brisket",           FoodGroup.MEAT_LOW_FAT.value),
    ("chuck roast",       FoodGroup.MEAT_LOW_FAT.value),
    ("beef shank",        FoodGroup.MEAT_LOW_FAT.value),
    ("beef flank",        FoodGroup.MEAT_LOW_FAT.value),
    # Filipino cut names that also appear standalone in recipes
    ("tagiliran",         FoodGroup.MEAT_LOW_FAT.value),   # sirloin
    ("solomilyo",         FoodGroup.MEAT_LOW_FAT.value),   # tenderloin
    ("kenchi",            FoodGroup.MEAT_LOW_FAT.value),   # beef shank
    ("camto",             FoodGroup.MEAT_LOW_FAT.value),   # round
], key=lambda x: len(x[0]), reverse=True)


def classify_ingredient(ingredient: str) -> Optional[str]:
    """Map a single ingredient string to its FoodGroup name, or None (free food)."""
    text = ingredient.lower()
    # Stock, broth, and seasoning cubes are always free foods regardless of any
    # protein keyword present (e.g. "chicken stock" contains "chicken" which is
    # in _PRIORITY_OVERRIDES). This pre-check must fire before everything else.
    if any(kw in text for kw in ("stock", "broth", "cube")):
        return None
    # Priority overrides fire FIRST — before free-food check — so that a protein
    # keyword wins even when a free-food keyword also appears in the same string
    # (e.g. "sardines in tomato sauce" must not become a free food).
    for kw, group in _PRIORITY_OVERRIDES:
        if kw in text:
            return group
    for override in _FREE_FOOD_OVERRIDES:
        if override in text:
            return None
    for group, keywords in _COMPILED:
        for kw in keywords:
            if kw in text:
                return group.value
    return None


def classify_recipe(ingredients_raw: List[str]) -> List[str]:
    """Return sorted list of unique FoodGroup names found in a recipe."""
    groups: set = set()
    for ing in ingredients_raw:
        g = classify_ingredient(ing)
        if g:
            groups.add(g)
    return sorted(groups)


def build_ingredient_breakdown(ingredients_raw: List[str]) -> Dict[str, List[str]]:
    """
    Group ingredient strings by their food exchange group.
    Unclassified items (condiments, water, spices) go under 'Free foods'.
    """
    breakdown: Dict[str, List[str]] = {}
    for ing in ingredients_raw:
        group = classify_ingredient(ing) or "Free foods"
        breakdown.setdefault(group, []).append(ing)
    return breakdown
