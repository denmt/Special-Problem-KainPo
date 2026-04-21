-- Fix Meat exchange macros and corned beef measure to match FEL 4th Ed. Table 2.6
--
-- FEL Table 2.6 — Meat: Energy and macronutrient content per exchange
--   Low Fat Meat    : 8g P · 1g F · 0g C · 41 kcal
--   Medium Fat Meat : 8g P · 6g F · 0g C · 86 kcal
--   High Fat Meat   : 8g P · 10g F · 0g C · 122 kcal
--
-- Previous seed had 7g P / 5g F for Medium Fat (incorrect).

-- ── Meat Low Fat ───────────────────────────────────────────────────────────────
UPDATE food_exchanges
SET    protein_g = 8,
       fats_g    = 1,
       carbs_g   = 0,
       calories  = 41
WHERE  group_name = 'Meat Low Fat';

-- ── Meat Medium Fat ────────────────────────────────────────────────────────────
UPDATE food_exchanges
SET    protein_g = 8,
       fats_g    = 6,
       carbs_g   = 0,
       calories  = 86
WHERE  group_name = 'Meat Medium Fat';

-- ── Meat High Fat ──────────────────────────────────────────────────────────────
UPDATE food_exchanges
SET    protein_g = 8,
       fats_g    = 10,
       carbs_g   = 0,
       calories  = 122
WHERE  group_name = 'Meat High Fat';

-- ── Corned beef measure (FEL: ¼ cup / 45g for canned corned beef) ──────────────
-- FEL lists "Karne norte, de lata" as ¼ cup = 45g under Meat Medium Fat.
UPDATE food_exchanges
SET    measure  = '¼ cup',
       weight_g = 45
WHERE  group_name = 'Meat Medium Fat'
  AND  (item_name ILIKE '%corned beef%' OR item_name ILIKE '%karne norte%');
