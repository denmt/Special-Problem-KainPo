"""
Panlasang Pinoy Recipe Scraper
Extracts Filipino recipes using JSON-LD (schema.org/Recipe) structured data.
Source: https://panlasangpinoy.com

Ingredients are scaled to a single serving by dividing quantities by
recipeYield (e.g. a recipe "for 4" → each ingredient quantity ÷ 4).
This makes ingredients_raw comparable to FNRI FEL exchange values,
which are always expressed per-exchange / per-serving.
"""

import asyncio
import json
import logging
import re
from fractions import Fraction
from typing import Optional

import httpx
from bs4 import BeautifulSoup

logger = logging.getLogger(__name__)

# ─── Ingredient scaling helpers ───────────────────────────────────────────────

# Unicode fraction characters and their Fraction equivalents
_UNICODE_TO_FRAC = {
    '½': Fraction(1, 2), '⅓': Fraction(1, 3), '⅔': Fraction(2, 3),
    '¼': Fraction(1, 4), '¾': Fraction(3, 4), '⅛': Fraction(1, 8),
    '⅜': Fraction(3, 8), '⅝': Fraction(5, 8), '⅞': Fraction(7, 8),
}
_FRAC_TO_UNICODE = {v: k for k, v in _UNICODE_TO_FRAC.items()}


def _parse_iso_duration(duration) -> int:
    """Parse ISO 8601 duration string to total minutes. e.g. 'PT1H30M' → 90."""
    if not duration or not isinstance(duration, str):
        return 0
    m = re.match(r'PT(?:(\d+)H)?(?:(\d+)M)?', duration.strip())
    if not m:
        return 0
    return int(m.group(1) or 0) * 60 + int(m.group(2) or 0)


def _parse_servings(yield_val) -> int:
    """Extract integer serving count from recipeYield (e.g. '4 servings' → 4)."""
    if isinstance(yield_val, (int, float)):
        return max(1, int(yield_val))
    if isinstance(yield_val, list):
        yield_val = yield_val[0] if yield_val else "1"
    m = re.search(r'\d+', str(yield_val))
    return max(1, int(m.group())) if m else 1


def _parse_leading_quantity(text: str) -> tuple:
    """
    Extract the numeric quantity at the start of an ingredient string.
    Returns (Fraction | None, remaining_string).
    Handles: integers, decimals, ASCII fractions (1/2), unicode fractions (½),
             and mixed numbers (1 ½  or  1 1/2).
    """
    # Substitute unicode fractions with ASCII equivalents for uniform parsing
    normalised = text
    for char, val in _UNICODE_TO_FRAC.items():
        normalised = normalised.replace(char, f" {val.numerator}/{val.denominator} ")

    normalised = normalised.strip()

    # Mixed number: "1 1/2"
    m = re.match(r'^(\d+)\s+(\d+)/(\d+)', normalised)
    if m:
        qty = Fraction(int(m.group(1))) + Fraction(int(m.group(2)), int(m.group(3)))
        return qty, text[m.end():].strip()

    # ASCII fraction: "1/2"
    m = re.match(r'^(\d+)/(\d+)', normalised)
    if m:
        return Fraction(int(m.group(1)), int(m.group(2))), text[m.end():].strip()

    # Decimal: "2.5"
    m = re.match(r'^(\d+\.\d+)', normalised)
    if m:
        return Fraction(m.group(1)), text[m.end():].strip()

    # Integer: "2"
    m = re.match(r'^(\d+)', normalised)
    if m:
        return Fraction(int(m.group(1))), text[m.end():].strip()

    return None, text


def _format_quantity(qty: Fraction) -> str:
    """Format a Fraction back into a readable cooking measurement string."""
    if qty <= 0:
        return ""

    whole = int(qty)
    frac  = qty - whole

    # Round fractional part to nearest 1/8 for practical measurement
    frac = Fraction(round(float(frac) * 8), 8)

    frac_str = _FRAC_TO_UNICODE.get(frac, "")
    if not frac_str and frac != 0:
        # Fall back to decimal for unusual fractions
        return f"{float(qty):.2g}"

    if whole == 0:
        return frac_str or f"{float(qty):.2g}"
    if frac == 0:
        return str(whole)
    return f"{whole} {frac_str}"


def scale_ingredient(ingredient: str, servings: int) -> str:
    """
    Divide the leading quantity of an ingredient string by `servings`.
    e.g. scale_ingredient("2 lbs chicken", 4) → "½ lbs chicken"
    If the quantity cannot be parsed the original string is returned unchanged.
    """
    if servings <= 1:
        return ingredient

    qty, rest = _parse_leading_quantity(ingredient)
    if qty is None:
        return ingredient  # "salt to taste", "a pinch of…", etc.

    scaled    = qty / servings
    # Round to nearest 1/8 for practical household measures
    scaled    = Fraction(round(float(scaled) * 8), 8)
    formatted = _format_quantity(scaled)

    return f"{formatted} {rest}".strip() if formatted else rest.strip()


HEADERS = {
    "User-Agent": "KainPo/1.0 (Filipino Nutrition Research; CMSC 190 Thesis)"
}

# Category URL → (meal_type, protein_type)
# protein_type is stored on the recipe for variety enforcement during meal planning.
CATEGORIES = [
    ("https://panlasangpinoy.com/categories/breakfast-recipes/", "Breakfast", None),
    ("https://panlasangpinoy.com/categories/fish-recipes/",       "Lunch",    "fish"),
    ("https://panlasangpinoy.com/categories/vegetable-recipes/",  "Lunch",    "vegetable"),
    ("https://panlasangpinoy.com/categories/chicken-recipes/",    "Lunch",    "chicken"),
    ("https://panlasangpinoy.com/categories/pork-recipes/",       "Dinner",   "pork"),
    ("https://panlasangpinoy.com/categories/beef-recipes/",       "Dinner",   "beef"),
    ("https://panlasangpinoy.com/categories/shrimp-recipes/",     "Dinner",   "seafood"),
    ("https://panlasangpinoy.com/categories/soup-recipes/",       "Dinner",   None),
    ("https://panlasangpinoy.com/categories/salad-recipes/",      "Lunch",    "vegetable"),
    ("https://panlasangpinoy.com/categories/snacks/",             "Snack", None),
    ("https://panlasangpinoy.com/categories/recipes/dessert-and-pastry-recipes/", "Snack", None),
    ("https://panlasangpinoy.com/categories/noodles/",            "Lunch",    None),
    ("https://panlasangpinoy.com/categories/egg-recipes/",        "Breakfast","egg"),
    ("https://panlasangpinoy.com/categories/tofu-recipes/",       "Dinner",   "tofu"),
]

MAX_PAGES_PER_CATEGORY = 10  # pages of listing results per category
MAX_RECIPES_TOTAL       = 600  # increased to accommodate dessert category


# ─── JSON-LD helpers ─────────────────────────────────────────────────────────

def _find_recipe_jsonld(soup: BeautifulSoup) -> Optional[dict]:
    """
    Locate and return the first schema.org/Recipe JSON-LD object on the page.
    Handles direct objects, @graph arrays, and bare lists.
    """
    for script in soup.find_all("script", type="application/ld+json"):
        try:
            data = json.loads(script.string or "")
        except (json.JSONDecodeError, AttributeError):
            continue

        # @graph pattern (common in WordPress themes)
        if isinstance(data, dict):
            if data.get("@type") == "Recipe":
                return data
            for item in data.get("@graph", []):
                if isinstance(item, dict) and item.get("@type") == "Recipe":
                    return item

        # Bare list of LD objects
        if isinstance(data, list):
            for item in data:
                if isinstance(item, dict) and item.get("@type") == "Recipe":
                    return item

    return None


def _parse_instructions(raw) -> str:
    """
    Convert recipeInstructions (string, list of strings, or HowToStep list)
    into a numbered plain-text string.
    """
    if isinstance(raw, str):
        return raw.strip()

    if isinstance(raw, list):
        steps = []
        for i, step in enumerate(raw, 1):
            if isinstance(step, str):
                steps.append(f"{i}. {step.strip()}")
            elif isinstance(step, dict):
                text = step.get("text", "").strip()
                if text:
                    steps.append(f"{i}. {text}")
        return "\n".join(steps)

    return ""


# ─── Page-level scraping ─────────────────────────────────────────────────────

async def _get_recipe_links(client: httpx.AsyncClient, url: str) -> list[str]:
    """Return unique recipe page URLs found on a category listing page."""
    try:
        resp = await client.get(url)
        resp.raise_for_status()
        soup = BeautifulSoup(resp.text, "html.parser")
    except Exception as e:
        logger.warning(f"Could not fetch listing page {url}: {e}")
        return []

    links = set()
    # Panlasang Pinoy uses <article> cards with <a> links to individual recipes
    for article in soup.select("article"):
        for a in article.select("a[href]"):
            href: str = a["href"]
            # Skip pagination, category, and tag links
            if not href.startswith("http"):
                continue
            if any(x in href for x in ["/categories/", "/tag/", "/page/", "#"]):
                continue
            if "panlasangpinoy.com" in href:
                links.add(href)

    return list(links)


def _infer_protein_type(ingredients: list[str]) -> Optional[str]:
    """
    Derive protein type from ingredient strings using keyword matching.
    Priority order matters — chicken before pork so 'chicken with pork' → chicken.
    Returns None if no protein keyword is found.
    """
    text = " ".join(ingredients).lower()
    checks = [
        ("chicken",   ["chicken", "manok"]),
        ("pork",      ["pork", "baboy", "liempo", "kasim", "lechon", "longanisa",
                        "tocino", "chorizo", "pork blood", "pig"]),
        ("beef",      ["beef", "baka", "bulalo", "ox", "tripe"]),
        ("fish",      ["bangus", "tilapia", "galunggong", "tuna", "salmon", "dilis",
                        "tuyo", "daing", "tinapa", "lapu-lapu", "isda", " fish"]),
        ("seafood",   ["shrimp", "hipon", "squid", "pusit", "crab", "alimango",
                        "tahong", "talaba", "mussel", "clam", "oyster", "halaan"]),
        ("egg",       ["egg", "itlog"]),
        ("tofu",      ["tofu", "tokwa"]),
    ]
    for protein, keywords in checks:
        if any(kw in text for kw in keywords):
            return protein
    return None


async def _scrape_recipe(
    client: httpx.AsyncClient, url: str, meal_type: str, protein_type: Optional[str] = None
) -> Optional[dict]:
    """Fetch and parse a single Panlasang Pinoy recipe page."""
    try:
        resp = await client.get(url)
        resp.raise_for_status()
        soup = BeautifulSoup(resp.text, "html.parser")
    except Exception as e:
        logger.warning(f"Could not fetch recipe {url}: {e}")
        return None

    data = _find_recipe_jsonld(soup)
    if not data:
        return None

    name = (data.get("name") or "").strip()
    if not name:
        return None

    raw_ingredients: list[str] = data.get("recipeIngredient") or []
    instructions = _parse_instructions(data.get("recipeInstructions", ""))

    if not raw_ingredients or not instructions:
        return None

    # Scale ingredients to 1 serving
    servings = _parse_servings(data.get("recipeYield", 1))
    ingredients = [scale_ingredient(ing, servings) for ing in raw_ingredients]

    # Extract image URL — JSON-LD image can be a string, dict, or list
    image_raw = data.get("image")
    if isinstance(image_raw, str):
        image_url = image_raw
    elif isinstance(image_raw, dict):
        image_url = image_raw.get("url") or image_raw.get("@id")
    elif isinstance(image_raw, list) and image_raw:
        first = image_raw[0]
        image_url = first if isinstance(first, str) else (first.get("url") if isinstance(first, dict) else None)
    else:
        image_url = None

    prep_min = _parse_iso_duration(data.get("prepTime"))
    cook_min = _parse_iso_duration(data.get("cookTime"))
    prep_time_min = prep_min + cook_min if (prep_min or cook_min) else None

    # If category URL didn't give a protein type (soup, noodles, breakfast, snacks),
    # derive it from the ingredient list so we still get variety tracking.
    if protein_type is None:
        protein_type = _infer_protein_type(ingredients)

    return {
        "name":            name,
        "meal_type":       meal_type,
        "protein_type":    protein_type,
        "instructions":    instructions,
        "ingredients_raw": ingredients,
        "servings":        servings,
        "source_url":      url,
        "image_url":       image_url,
        "prep_time_min":   prep_time_min,
    }


# ─── Main entry point ────────────────────────────────────────────────────────

SNACK_CATEGORIES = [
    ("https://panlasangpinoy.com/categories/snacks/", "Snack", None),
    ("https://panlasangpinoy.com/categories/recipes/dessert-and-pastry-recipes/", "Snack", None),
]


async def scrape_panlasang_pinoy(
    max_total: int = MAX_RECIPES_TOTAL,
    on_progress=None,  # optional callback(count: int) called after each recipe
    categories=None,   # override which categories to scrape; defaults to CATEGORIES
) -> list[dict]:
    """
    Crawl Panlasang Pinoy category pages and scrape individual recipes.
    Returns a list of recipe dicts ready for DB insertion.
    """
    recipes: list[dict] = []
    seen_urls: set[str] = set()
    _categories = categories if categories is not None else CATEGORIES

    async with httpx.AsyncClient(
        headers=HEADERS, timeout=30, follow_redirects=True
    ) as client:
        for base_url, meal_type, protein_type in _categories:
            if len(recipes) >= max_total:
                break

            for page_num in range(1, MAX_PAGES_PER_CATEGORY + 1):
                if len(recipes) >= max_total:
                    break

                page_url = (
                    base_url if page_num == 1
                    else f"{base_url}page/{page_num}/"
                )

                links = await _get_recipe_links(client, page_url)
                if not links:
                    break  # no more pages in this category

                for link in links:
                    if link in seen_urls or len(recipes) >= max_total:
                        continue
                    seen_urls.add(link)

                    recipe = await _scrape_recipe(client, link, meal_type, protein_type)
                    if recipe:
                        recipes.append(recipe)
                        logger.info(f"[recipe scraper] ({len(recipes)}) {recipe['name']}")
                        if on_progress:
                            on_progress(len(recipes))

                    await asyncio.sleep(0.3)  # polite crawl delay

    logger.info(f"Panlasang Pinoy scrape complete: {len(recipes)} recipes")
    return recipes
