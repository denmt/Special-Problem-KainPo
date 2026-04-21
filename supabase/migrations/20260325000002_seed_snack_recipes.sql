-- ============================================================
-- Adds FEL-aligned snack recipes so the meal planner has
-- enough variety for a full 7-day plan without repeating snots.
--
-- AM Snack target groups: Fruit + Sugar  (8 recipes total w/ existing R005)
-- PM Snack target groups: Fruit + Rice C (7 recipes total w/ existing R015)
--
-- Food exchange UUIDs reference 20260324000000 (same fixed IDs):
--   Saging Lakatan  → ...000000000014    Dalandan        → ...000000000020
--   Saging Latundan → ...000000000015    Brown Sugar     → ...000000000057
--   Papaya          → ...000000000016    Honey           → ...000000000058
--   Manggang Hinog  → ...000000000017    Kamote          → ...000000000035
--   Guava           → ...000000000018    Gabi            → ...000000000036
--   Pakwan          → ...000000000019
-- ============================================================

-- ─── AM SNACK RECIPES ────────────────────────────────────────────────────────

INSERT INTO public.recipes (id, name, meal_type, instructions)
VALUES
('00000000-0000-0000-0001-000000000016', 'Saging Lakatan na Sariwa',
 'AM Snack',
 'Peel 1 medium lakatan banana. Serve fresh as a quick snack.'),

('00000000-0000-0000-0001-000000000017', 'Hinog na Papaya',
 'AM Snack',
 'Scoop out seeds from a small papaya. Slice ¾ cup into bite-sized pieces. Serve chilled.'),

('00000000-0000-0000-0001-000000000018', 'Manggang Hinog',
 'AM Snack',
 'Peel and slice ½ medium ripe mango. Serve fresh.'),

('00000000-0000-0000-0001-000000000019', 'Bayabas with Honey',
 'AM Snack',
 'Wash 1 medium guava. Quarter and drizzle lightly with ¾ tsp honey before serving.'),

('00000000-0000-0000-0001-000000000020', 'Pakwan na Pula',
 'AM Snack',
 'Cut 1¼ cups watermelon into cubes. Remove seeds. Serve chilled.'),

('00000000-0000-0000-0001-000000000021', 'Dalandan',
 'AM Snack',
 'Peel 1 medium dalandan (Philippine orange) and separate into segments. Serve fresh.'),

('00000000-0000-0000-0001-000000000022', 'Saging Latundan',
 'AM Snack',
 'Peel 1 medium latundan banana. Serve as a quick snack.')

ON CONFLICT (id) DO NOTHING;


-- ─── PM SNACK RECIPES ────────────────────────────────────────────────────────

INSERT INTO public.recipes (id, name, meal_type, instructions)
VALUES
('00000000-0000-0000-0001-000000000023', 'Kamote at Saging Latundan',
 'PM Snack',
 'Boil 1 medium kamote until tender (20-25 min). Drain and cool slightly. Serve with 1 medium latundan banana.'),

('00000000-0000-0000-0001-000000000024', 'Nilagang Gabi at Mangga',
 'PM Snack',
 'Boil gabi pieces until soft and creamy (20-25 min). Drain. Serve alongside ½ medium ripe mango.'),

('00000000-0000-0000-0001-000000000025', 'Kamote at Papaya',
 'PM Snack',
 'Boil 1 medium kamote until fork-tender. Cool slightly and peel. Serve with ¾ cup fresh papaya cubes.'),

('00000000-0000-0000-0001-000000000026', 'Nilagang Gabi at Saging Lakatan',
 'PM Snack',
 'Boil gabi pieces until soft (20-25 min). Drain and let cool. Serve with 1 medium lakatan banana.'),

('00000000-0000-0000-0001-000000000027', 'Kamote at Pakwan',
 'PM Snack',
 'Boil 1 medium kamote until tender. Cool and peel. Serve alongside 1¼ cups chilled watermelon cubes.'),

('00000000-0000-0000-0001-000000000028', 'Nilagang Gabi at Dalandan',
 'PM Snack',
 'Boil gabi pieces until creamy (20-25 min). Drain. Serve with 1 peeled dalandan.')

ON CONFLICT (id) DO NOTHING;


-- ─── RECIPE INGREDIENTS ──────────────────────────────────────────────────────

INSERT INTO public.recipe_ingredients (recipe_id, food_exchange_id, quantity)
VALUES
-- R016 Saging Lakatan na Sariwa: 1 Fruit exchange
('00000000-0000-0000-0001-000000000016', '00000000-0000-0000-0000-000000000014', 1),

-- R017 Hinog na Papaya: 1 Fruit exchange
('00000000-0000-0000-0001-000000000017', '00000000-0000-0000-0000-000000000016', 1),

-- R018 Manggang Hinog: 1 Fruit exchange
('00000000-0000-0000-0001-000000000018', '00000000-0000-0000-0000-000000000017', 1),

-- R019 Bayabas with Honey: 1 Fruit + 1 Sugar exchange
('00000000-0000-0000-0001-000000000019', '00000000-0000-0000-0000-000000000018', 1),
('00000000-0000-0000-0001-000000000019', '00000000-0000-0000-0000-000000000058', 1),

-- R020 Pakwan na Pula: 1 Fruit exchange
('00000000-0000-0000-0001-000000000020', '00000000-0000-0000-0000-000000000019', 1),

-- R021 Dalandan: 1 Fruit exchange
('00000000-0000-0000-0001-000000000021', '00000000-0000-0000-0000-000000000020', 1),

-- R022 Saging Latundan: 1 Fruit exchange
('00000000-0000-0000-0001-000000000022', '00000000-0000-0000-0000-000000000015', 1),

-- R023 Kamote at Saging Latundan: 1 Rice C + 1 Fruit
('00000000-0000-0000-0001-000000000023', '00000000-0000-0000-0000-000000000035', 1),
('00000000-0000-0000-0001-000000000023', '00000000-0000-0000-0000-000000000015', 1),

-- R024 Nilagang Gabi at Mangga: 1 Rice C + 1 Fruit
('00000000-0000-0000-0001-000000000024', '00000000-0000-0000-0000-000000000036', 1),
('00000000-0000-0000-0001-000000000024', '00000000-0000-0000-0000-000000000017', 1),

-- R025 Kamote at Papaya: 1 Rice C + 1 Fruit
('00000000-0000-0000-0001-000000000025', '00000000-0000-0000-0000-000000000035', 1),
('00000000-0000-0000-0001-000000000025', '00000000-0000-0000-0000-000000000016', 1),

-- R026 Nilagang Gabi at Saging Lakatan: 1 Rice C + 1 Fruit
('00000000-0000-0000-0001-000000000026', '00000000-0000-0000-0000-000000000036', 1),
('00000000-0000-0000-0001-000000000026', '00000000-0000-0000-0000-000000000014', 1),

-- R027 Kamote at Pakwan: 1 Rice C + 1 Fruit
('00000000-0000-0000-0001-000000000027', '00000000-0000-0000-0000-000000000035', 1),
('00000000-0000-0000-0001-000000000027', '00000000-0000-0000-0000-000000000019', 1),

-- R028 Nilagang Gabi at Dalandan: 1 Rice C + 1 Fruit
('00000000-0000-0000-0001-000000000028', '00000000-0000-0000-0000-000000000036', 1),
('00000000-0000-0000-0001-000000000028', '00000000-0000-0000-0000-000000000020', 1)

ON CONFLICT DO NOTHING;
