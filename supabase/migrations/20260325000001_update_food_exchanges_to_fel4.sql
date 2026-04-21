-- ============================================================
-- Updates food_exchanges seed data to FNRI FEL 4th Edition (2019)
-- Key changes:
--   • Vegetables A + B → single "Vegetable" group (16 kcal / 3g C / 1g P)
--   • Fruit: 60→40 kcal, 15→10g carbs
--   • Milk Whole: 150→170 kcal, 8→10g fat
--   • Milk Low Fat: 120→125 kcal
--   • Rice Low Protein → "Rice A": 80→92 kcal, 18→23g carbs, 1→0g protein
--   • Rice Medium Protein → "Rice B": 80→100 kcal, 15→23g carbs
--   • Rice High Protein → "Rice C": 80→108 kcal, 12→23g carbs
--   • Meat Low Fat: 55→41 kcal, 7→8g protein, 3→1g fat
--   • Meat Medium Fat: 75→86 kcal, 7→8g protein, 5→6g fat
--   • Meat High Fat: 100→122 kcal, 7→8g protein, 7→10g fat
-- Also updates recipes.food_groups array values to match renamed groups.
-- ============================================================

-- ─── VEGETABLE (was Vegetables A: 25 kcal / 5g carbs / 2g protein) ──────────
UPDATE public.food_exchanges
SET group_name  = 'Vegetable',
    calories    = 16,
    carbs_g     = 3,
    protein_g   = 1,
    fats_g      = 0,
    updated_at  = NOW()
WHERE group_name = 'Vegetables A';

-- ─── VEGETABLE (was Vegetables B: 50 kcal / 10g carbs / 2g protein) ─────────
UPDATE public.food_exchanges
SET group_name  = 'Vegetable',
    calories    = 16,
    carbs_g     = 3,
    protein_g   = 1,
    fats_g      = 0,
    updated_at  = NOW()
WHERE group_name = 'Vegetables B';

-- ─── FRUIT (60 kcal / 15g carbs → 40 kcal / 10g carbs) ──────────────────────
UPDATE public.food_exchanges
SET calories    = 40,
    carbs_g     = 10,
    updated_at  = NOW()
WHERE group_name = 'Fruit';

-- ─── MILK WHOLE (150 kcal / 8g fat → 170 kcal / 10g fat) ───────────────────
UPDATE public.food_exchanges
SET calories    = 170,
    fats_g      = 10,
    updated_at  = NOW()
WHERE group_name = 'Milk Whole';

-- ─── MILK LOW FAT (120 kcal → 125 kcal) ─────────────────────────────────────
UPDATE public.food_exchanges
SET calories    = 125,
    updated_at  = NOW()
WHERE group_name = 'Milk Low Fat';

-- ─── RICE A (was Rice Low Protein: 80 kcal / 18g carbs / 1g protein) ────────
UPDATE public.food_exchanges
SET group_name  = 'Rice A',
    calories    = 92,
    carbs_g     = 23,
    protein_g   = 0,
    updated_at  = NOW()
WHERE group_name = 'Rice Low Protein';

-- ─── RICE B (was Rice Medium Protein: 80 kcal / 15g carbs / 2g protein) ─────
UPDATE public.food_exchanges
SET group_name  = 'Rice B',
    calories    = 100,
    carbs_g     = 23,
    updated_at  = NOW()
WHERE group_name = 'Rice Medium Protein';

-- ─── RICE C (was Rice High Protein: 80 kcal / 12g carbs / 4g protein) ───────
UPDATE public.food_exchanges
SET group_name  = 'Rice C',
    calories    = 108,
    carbs_g     = 23,
    updated_at  = NOW()
WHERE group_name = 'Rice High Protein';

-- ─── MEAT LOW FAT (55 kcal / 7g protein / 3g fat → 41 kcal / 8g protein / 1g fat) ──
UPDATE public.food_exchanges
SET calories    = 41,
    protein_g   = 8,
    fats_g      = 1,
    updated_at  = NOW()
WHERE group_name = 'Meat Low Fat';

-- ─── MEAT MEDIUM FAT (75 kcal / 7g protein / 5g fat → 86 kcal / 8g protein / 6g fat) ──
UPDATE public.food_exchanges
SET calories    = 86,
    protein_g   = 8,
    fats_g      = 6,
    updated_at  = NOW()
WHERE group_name = 'Meat Medium Fat';

-- ─── MEAT HIGH FAT (100 kcal / 7g protein / 7g fat → 122 kcal / 8g protein / 10g fat) ──
UPDATE public.food_exchanges
SET calories    = 122,
    protein_g   = 8,
    fats_g      = 10,
    updated_at  = NOW()
WHERE group_name = 'Meat High Fat';


-- ─── UPDATE recipes.food_groups array (Tier 2 scraped recipes) ───────────────
-- Replace old group name strings stored in the food_groups TEXT[] column.

UPDATE public.recipes
SET food_groups = array_replace(food_groups, 'Vegetables A', 'Vegetable')
WHERE food_groups IS NOT NULL AND 'Vegetables A' = ANY(food_groups);

UPDATE public.recipes
SET food_groups = array_replace(food_groups, 'Vegetables B', 'Vegetable')
WHERE food_groups IS NOT NULL AND 'Vegetables B' = ANY(food_groups);

UPDATE public.recipes
SET food_groups = array_replace(food_groups, 'Rice Low Protein', 'Rice A')
WHERE food_groups IS NOT NULL AND 'Rice Low Protein' = ANY(food_groups);

UPDATE public.recipes
SET food_groups = array_replace(food_groups, 'Rice Medium Protein', 'Rice B')
WHERE food_groups IS NOT NULL AND 'Rice Medium Protein' = ANY(food_groups);

UPDATE public.recipes
SET food_groups = array_replace(food_groups, 'Rice High Protein', 'Rice C')
WHERE food_groups IS NOT NULL AND 'Rice High Protein' = ANY(food_groups);
