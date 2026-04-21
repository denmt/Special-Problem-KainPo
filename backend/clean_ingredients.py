"""
clean_ingredients.py - Clean ingredients_raw in the recipes table.
Run: venv/Scripts/python clean_ingredients.py --dry-run
Then: venv/Scripts/python clean_ingredients.py
"""
import argparse, os, re, sys
from typing import List, Tuple
import httpx
from dotenv import load_dotenv

load_dotenv(os.path.join(os.path.dirname(__file__), ".env"))
SUPABASE_URL = os.environ["SUPABASE_URL"]
SUPABASE_KEY = os.environ["SUPABASE_SERVICE_ROLE_KEY"]
HEADERS = {
    "apikey": SUPABASE_KEY,
    "Authorization": f"Bearer {SUPABASE_KEY}",
    "Content-Type": "application/json",
    "Prefer": "return=minimal",
}

_QTY_PREFIX = re.compile(
    r'^[\d\u00bd\u00bc\u00be\u2153\u2154\u215b\u215c\u215d\u215e\u2159\u2155]'
    r'[\d\s\u00bd\u00bc\u00be\u2153\u2154\u215b\u215c\u215d\u215e\u2159\u2155./]*'
    r'(?:lbs?\.?|oz\.?|ounces?|cups?|tbsps?\.?|tsps?\.?|teaspoons?|tablespoons?|'
    r'pieces?|pcs?\.?|g\b|kg\b|ml\b|cloves?|stalks?|heads?|bunches?|slices?|'
    r'cans?|sachets?|large|medium|small|whole)?\s*',
    re.IGNORECASE,
)
_PARENS = re.compile(r'\s*\([^)]*\)')
_PREP_WORDS = [
    "extra firm",
    "diced","cubed","sliced","chopped","minced","shredded","grated",
    "julienned","beaten","mashed","crushed","blanched","boiled","fried",
    "sauteed","sauteed","roasted","toasted","melted","softened","deveined",
    "trimmed","peeled","pitted","seeded","deboned","boneless",
    "washed","rinsed","drained","thawed","cooked","uncooked",
    "firm","silken","soft","frozen","regular",
]
_sorted = sorted(_PREP_WORDS, key=len, reverse=True)
_LEAD = re.compile(r'^(?:' + '|'.join(re.escape(w) for w in _sorted) + r')\s+', re.IGNORECASE)
_TAIL = re.compile(r'\s+(?:' + '|'.join(re.escape(w) for w in _sorted) + r')$', re.IGNORECASE)

def clean_ingredient(raw):
    s = raw.strip()
    if not s:
        return s
    s = _QTY_PREFIX.sub("", s, count=1).strip()
    s = _PARENS.sub("", s).strip()
    prev = None
    while prev != s:
        prev = s; s = _LEAD.sub("", s).strip()
    prev = None
    while prev != s:
        prev = s; s = _TAIL.sub("", s).strip()
    s = re.sub(r'\s+', ' ', s).strip(" ,-")
    return s

def clean_recipe(ingredients):
    return [clean_ingredient(i) for i in ingredients]

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()

    with httpx.Client(timeout=30) as client:
        resp = client.get(f"{SUPABASE_URL}/rest/v1/recipes",
                          params={"select": "id,name,ingredients_raw"}, headers=HEADERS)
        resp.raise_for_status()
        rows = resp.json()

    print(f"Loaded {len(rows)} recipes\n")
    changes = []
    for row in rows:
        old = row.get("ingredients_raw") or []
        if not old:
            continue
        new = clean_recipe(old)
        if new != old:
            changes.append((str(row["id"]), row["name"], old, new))

    print(f"Recipes with changes: {len(changes)} / {len(rows)}\n")
    print("=" * 70)
    for rid, name, old, new in changes:
        print(f"\n>> {name}")
        for o, n in zip(old, new):
            if o != n:
                print(f"  - {repr(o)}")
                print(f"  + {repr(n)}")

    if args.dry_run:
        print("\n[DRY RUN] No changes written.")
        return

    if not changes:
        print("Nothing to update.")
        return

    print(f"\nApplying {len(changes)} recipe updates...")
    with httpx.Client(timeout=30) as client:
        for rid, name, old, new in changes:
            r = client.patch(f"{SUPABASE_URL}/rest/v1/recipes",
                             params={"id": f"eq.{rid}"},
                             headers=HEADERS, json={"ingredients_raw": new})
            r.raise_for_status()
            print(f"  + {name}")
    print("\nDone.")

if __name__ == "__main__":
    main()
