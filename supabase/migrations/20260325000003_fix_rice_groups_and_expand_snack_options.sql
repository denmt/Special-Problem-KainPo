-- ============================================================
-- Corrects rice-group assignments per FNRI FEL 4th Edition p.33/47:
--
--   Rice A (0g protein / 92 kcal / 23g carbs):
--     Kamote, Gabi, Saging Saba ← moved from Rice C / new
--   Rice C (4g protein / 108 kcal / 23g carbs):
--     Pan de Sal, Oatmeal ← moved from Rice B
--
-- Also adds:
--   • 19 new FEL fruit food_exchanges (IDs 059–077)
--   • Saging Saba nilaga – Rice A (ID 078)
--   • Puto puti        – Rice B (ID 079)
--   • Suman sa ibos    – Rice B (ID 080)
-- ============================================================

-- ─── FIX: Kamote (ID 035) — Rice C → Rice A ──────────────────────────────────
UPDATE public.food_exchanges
SET group_name  = 'Rice A',
    calories    = 92,
    carbs_g     = 23,
    protein_g   = 0,
    fats_g      = 0,
    measure     = '1 medium',
    weight_g    = 60,
    updated_at  = NOW()
WHERE id = '00000000-0000-0000-0000-000000000035';

-- ─── FIX: Gabi (ID 036) — Rice C → Rice A ────────────────────────────────────
UPDATE public.food_exchanges
SET group_name  = 'Rice A',
    calories    = 92,
    carbs_g     = 23,
    protein_g   = 0,
    fats_g      = 0,
    measure     = '⅓ cup boiled',
    weight_g    = 60,
    updated_at  = NOW()
WHERE id = '00000000-0000-0000-0000-000000000036';

-- ─── FIX: Pan de Sal (ID 032) — Rice B → Rice C ──────────────────────────────
UPDATE public.food_exchanges
SET group_name  = 'Rice C',
    calories    = 108,
    carbs_g     = 23,
    protein_g   = 4,
    updated_at  = NOW()
WHERE id = '00000000-0000-0000-0000-000000000032';

-- ─── FIX: Oatmeal (ID 034) — Rice B → Rice C ─────────────────────────────────
UPDATE public.food_exchanges
SET group_name  = 'Rice C',
    calories    = 108,
    carbs_g     = 23,
    protein_g   = 4,
    updated_at  = NOW()
WHERE id = '00000000-0000-0000-0000-000000000034';

-- ─── UPDATE Tier 2 recipe food_groups arrays ─────────────────────────────────
-- Old 'Rice C' = Kamote/Gabi (now Rice A).  Safe to bulk-replace because
-- Pan de Sal/Oatmeal were Rice B (→ Rice C) — they carried 'Rice B' tags
-- and will be re-classified on the next scraper run.
UPDATE public.recipes
SET food_groups = array_replace(food_groups, 'Rice C', 'Rice A')
WHERE food_groups IS NOT NULL AND 'Rice C' = ANY(food_groups);


-- ─── ADD: New FEL Fruit exchanges (IDs 059–077) ──────────────────────────────
-- All fruits: 40 kcal · 10g carbs · 0g protein · 0g fat (FEL 4th Ed. p.24–27)

INSERT INTO public.food_exchanges
    (id, group_name, item_name, measure, weight_g, calories, carbs_g, protein_g, fats_g)
VALUES
-- 059 Mansanas (Apple)
('00000000-0000-0000-0000-000000000059', 'Fruit', 'Mansanas (Apple)',                  '1 small-medium',  75,  40, 10, 0, 0),
-- 060 Pinya (Pineapple)
('00000000-0000-0000-0000-000000000060', 'Fruit', 'Pinya (Pineapple, cubed)',           '½ cup',           80,  40, 10, 0, 0),
-- 061 Atis (Sugar Apple)
('00000000-0000-0000-0000-000000000061', 'Fruit', 'Atis (Sugar Apple)',                 '1 piece',         50,  40, 10, 0, 0),
-- 062 Rambutan
('00000000-0000-0000-0000-000000000062', 'Fruit', 'Rambutan',                           '5 pieces',        55,  40, 10, 0, 0),
-- 063 Lansones (Lanzones)
('00000000-0000-0000-0000-000000000063', 'Fruit', 'Lansones (Lanzones)',                '5 pieces',        80,  40, 10, 0, 0),
-- 064 Santol
('00000000-0000-0000-0000-000000000064', 'Fruit', 'Santol',                             '1 piece',         65,  40, 10, 0, 0),
-- 065 Mangosteen
('00000000-0000-0000-0000-000000000065', 'Fruit', 'Mangosteen',                         '2 pieces',        55,  40, 10, 0, 0),
-- 066 Chico (Sapodilla)
('00000000-0000-0000-0000-000000000066', 'Fruit', 'Chico (Sapodilla)',                  '1 piece',         45,  40, 10, 0, 0),
-- 067 Siniguwelas (Spanish Plum)
('00000000-0000-0000-0000-000000000067', 'Fruit', 'Siniguwelas (Spanish Plum)',         '4 pieces',        50,  40, 10, 0, 0),
-- 068 Ubas (Grapes)
('00000000-0000-0000-0000-000000000068', 'Fruit', 'Ubas (Grapes)',                      '12 pieces',       55,  40, 10, 0, 0),
-- 069 Presa (Strawberry)
('00000000-0000-0000-0000-000000000069', 'Fruit', 'Presa (Strawberry)',                 '1¼ cups',        165,  40, 10, 0, 0),
-- 070 Suha (Pomelo)
('00000000-0000-0000-0000-000000000070', 'Fruit', 'Suha (Pomelo)',                      '2 segments',     100,  40, 10, 0, 0),
-- 071 Niyog Tubig (Coconut Water)
('00000000-0000-0000-0000-000000000071', 'Fruit', 'Niyog Tubig (Coconut Water)',        '1 cup',          240,  40, 10, 0, 0),
-- 072 Dragon Fruit (Pitahaya)
('00000000-0000-0000-0000-000000000072', 'Fruit', 'Dragon Fruit (Pitahaya, cubed)',     '½ cup',           75,  40, 10, 0, 0),
-- 073 Guyabano (Soursop)
('00000000-0000-0000-0000-000000000073', 'Fruit', 'Guyabano (Soursop)',                 '1 slice',         75,  40, 10, 0, 0),
-- 074 Bayabas Puti (White Guava)
('00000000-0000-0000-0000-000000000074', 'Fruit', 'Bayabas Puti (White Guava)',         '3 pieces small',  80,  40, 10, 0, 0),
-- 075 Kiwifruit
('00000000-0000-0000-0000-000000000075', 'Fruit', 'Kiwifruit',                          '1 piece',         75,  40, 10, 0, 0),
-- 076 Duhat (Black Plum / Java Plum)
('00000000-0000-0000-0000-000000000076', 'Fruit', 'Duhat (Black Plum)',                 '12 pieces',       60,  40, 10, 0, 0),
-- 077 Melon / Cantaloupe
('00000000-0000-0000-0000-000000000077', 'Fruit', 'Melon (Cantaloupe, cubed)',          '¾ cup',          200,  40, 10, 0, 0)

ON CONFLICT (id) DO NOTHING;


-- ─── ADD: Rice A & Rice B snack food_exchanges (IDs 078–080) ─────────────────

INSERT INTO public.food_exchanges
    (id, group_name, item_name, measure, weight_g, calories, carbs_g, protein_g, fats_g)
VALUES
-- 078 Saging Saba nilaga — Rice A (0g protein / 92 kcal)
('00000000-0000-0000-0000-000000000078', 'Rice A',
 'Saging Saba (Cardaba Banana, boiled)', '1 medium', 50, 92, 23, 0, 0),

-- 079 Puto puti — Rice B (2g protein / 100 kcal)
('00000000-0000-0000-0000-000000000079', 'Rice B',
 'Puto Puti (White Rice Cake)',          '3 pieces',  50, 100, 23, 2, 0),

-- 080 Suman sa ibos — Rice B (2g protein / 100 kcal)
('00000000-0000-0000-0000-000000000080', 'Rice B',
 'Suman sa Ibos (Glutinous Rice Cake)', '1 piece',   60, 100, 23, 2, 0)

ON CONFLICT (id) DO NOTHING;
