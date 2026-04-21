-- ============================================================
-- Comprehensive snack recipes aligned with FEL 4th Ed. Table 1.6:
--   AM Snack = Rice B (1 ex) + Fruit (1 ex)
--   PM Snack = Rice A (1 ex) + Sugar (2 ex)
--
-- Food exchange UUID references (same fixed IDs):
--   Existing fruits:
--     Saging Lakatan  → ...000014    Bayabas        → ...000018
--     Saging Latundan → ...000015    Pakwan         → ...000019
--     Papaya          → ...000016    Dalandan       → ...000020
--     Manggang Hinog  → ...000017
--   Sugar:
--     White Sugar     → ...000056    Brown Sugar    → ...000057
--     Honey           → ...000058
--   Rice A (rootcrops):
--     Kamote          → ...000035    Gabi           → ...000036
--     Saging Saba     → ...000078
--   Rice B (snack):
--     Puto Puti       → ...000079    Suman sa Ibos  → ...000080
--   New fruits (IDs 059–077):
--     Mansanas=059  Pinya=060   Atis=061     Rambutan=062
--     Lansones=063  Santol=064  Mangosteen=065  Chico=066
--     Siniguwelas=067  Ubas=068  Presa=069   Suha=070
--     Niyog Tubig=071  Dragon Fruit=072  Guyabano=073
--     Bayabas Puti=074  Kiwifruit=075  Duhat=076  Melon=077
-- ============================================================


-- ─── PART 1: Standalone new-fruit AM Snack recipes (R029–R047) ───────────────
-- Food group: Fruit only.  Meal planner _suggest_additions will append Puto
-- or Suman to complete the Rice B requirement.

INSERT INTO public.recipes (id, name, meal_type, instructions)
VALUES
('00000000-0000-0000-0001-000000000029', 'Mansanas',
 'AM Snack',
 'Wash 1 small-medium apple. Core and slice into wedges. Serve fresh.'),

('00000000-0000-0000-0001-000000000030', 'Pinya na Hiwa-hiwa',
 'AM Snack',
 'Peel and core fresh pineapple. Cut ½ cup into bite-sized chunks. Serve chilled.'),

('00000000-0000-0000-0001-000000000031', 'Atis na Sariwa',
 'AM Snack',
 'Wash 1 small atis. Cut in half and scoop out the sweet flesh with a spoon. Discard seeds.'),

('00000000-0000-0000-0001-000000000032', 'Rambutan na Sariwa',
 'AM Snack',
 'Peel the skin of 5 rambutan. Remove the seed from each. Serve the sweet flesh fresh.'),

('00000000-0000-0000-0001-000000000033', 'Lansones',
 'AM Snack',
 'Peel 5 lansones and remove seeds. Serve fresh.'),

('00000000-0000-0000-0001-000000000034', 'Santol na Sariwa',
 'AM Snack',
 'Wash 1 santol. Score around the middle and twist to open. Scoop out the flesh and discard the seeds.'),

('00000000-0000-0000-0001-000000000035', 'Mangosteen na Sariwa',
 'AM Snack',
 'Gently score the base of 2 mangosteens and peel. Remove the white segments and serve fresh.'),

('00000000-0000-0000-0001-000000000036', 'Chico na Sariwa',
 'AM Snack',
 'Wash 1 chico. Peel and slice, removing seeds. Serve fresh.'),

('00000000-0000-0000-0001-000000000037', 'Siniguwelas',
 'AM Snack',
 'Wash 4 siniguwelas. Eat fresh around the pit.'),

('00000000-0000-0000-0001-000000000038', 'Ubas na Sariwa',
 'AM Snack',
 'Wash 12 grapes and remove from stems. Serve chilled.'),

('00000000-0000-0000-0001-000000000039', 'Presa (Strawberry)',
 'AM Snack',
 'Wash 1¼ cups strawberries. Remove hulls. Serve fresh or sliced.'),

('00000000-0000-0000-0001-000000000040', 'Suha (Pomelo)',
 'AM Snack',
 'Peel 2 segments of suha. Remove the membrane from each segment and serve the flesh.'),

('00000000-0000-0000-0001-000000000041', 'Niyog Tubig (Coconut Water)',
 'AM Snack',
 'Chill 1 cup of fresh coconut water. Pour into a glass and serve cold.'),

('00000000-0000-0000-0001-000000000042', 'Dragon Fruit na Hiwa-hiwa',
 'AM Snack',
 'Slice a dragon fruit in half. Scoop ½ cup of flesh into cubes with a melon baller or spoon. Serve chilled.'),

('00000000-0000-0000-0001-000000000043', 'Guyabano na Hiwa',
 'AM Snack',
 'Chill guyabano. Cut a thin slice (about 75g). Remove seeds before eating.'),

('00000000-0000-0000-0001-000000000044', 'Bayabas Puti',
 'AM Snack',
 'Wash 3 small white guavas. Serve whole or quartered.'),

('00000000-0000-0000-0001-000000000045', 'Kiwifruit',
 'AM Snack',
 'Wash 1 kiwifruit. Peel and slice into rounds, or halve and scoop the flesh with a spoon.'),

('00000000-0000-0000-0001-000000000046', 'Duhat (Black Plum)',
 'AM Snack',
 'Wash 12 duhat. Serve fresh.'),

('00000000-0000-0000-0001-000000000047', 'Melon na Hiwa-hiwa',
 'AM Snack',
 'Slice melon and remove seeds. Scoop ¾ cup of cubed flesh. Serve chilled.')

ON CONFLICT (id) DO NOTHING;


-- ─── PART 2: Rice B + Fruit combo AM Snack recipes (R048–R062) ───────────────
-- These directly satisfy MEAL_GROUPS["AM Snack"] = {Rice B, Fruit}.

INSERT INTO public.recipes (id, name, meal_type, instructions)
VALUES
-- Puto Puti combos
('00000000-0000-0000-0001-000000000048', 'Puto Puti at Saging Lakatan',
 'AM Snack',
 'Steam 3 pieces of puto puti until cooked through. Serve warm alongside 1 peeled medium lakatan banana.'),

('00000000-0000-0000-0001-000000000049', 'Puto Puti at Saging Latundan',
 'AM Snack',
 'Steam 3 pieces of puto puti until cooked through. Serve warm alongside 1 peeled medium latundan banana.'),

('00000000-0000-0000-0001-000000000050', 'Puto Puti at Papaya',
 'AM Snack',
 'Steam 3 pieces of puto puti. Serve warm with ¾ cup chilled papaya cubes on the side.'),

('00000000-0000-0000-0001-000000000051', 'Puto Puti at Manggang Hinog',
 'AM Snack',
 'Steam 3 pieces of puto puti. Serve with ½ medium ripe mango, peeled and sliced.'),

('00000000-0000-0000-0001-000000000052', 'Puto Puti at Bayabas',
 'AM Snack',
 'Steam 3 pieces of puto puti. Serve alongside 1 medium guava, washed and quartered.'),

('00000000-0000-0000-0001-000000000053', 'Puto Puti at Pakwan',
 'AM Snack',
 'Steam 3 pieces of puto puti. Serve with 1¼ cups of chilled watermelon cubes.'),

('00000000-0000-0000-0001-000000000054', 'Puto Puti at Dalandan',
 'AM Snack',
 'Steam 3 pieces of puto puti. Serve alongside 1 medium dalandan, peeled and segmented.'),

('00000000-0000-0000-0001-000000000055', 'Puto Puti at Mansanas',
 'AM Snack',
 'Steam 3 pieces of puto puti. Serve with 1 sliced apple on the side.'),

('00000000-0000-0000-0001-000000000056', 'Puto Puti at Pinya',
 'AM Snack',
 'Steam 3 pieces of puto puti. Serve with ½ cup chilled pineapple chunks.'),

('00000000-0000-0000-0001-000000000057', 'Puto Puti at Niyog Tubig',
 'AM Snack',
 'Steam 3 pieces of puto puti. Serve warm with 1 cup of chilled fresh coconut water. (FEL Table 1.7 sample snack.)'),

-- Suman sa Ibos combos
('00000000-0000-0000-0001-000000000058', 'Suman sa Ibos at Saging Lakatan',
 'AM Snack',
 'Unwrap 1 piece of suman sa ibos. Serve with 1 medium lakatan banana.'),

('00000000-0000-0000-0001-000000000059', 'Suman sa Ibos at Papaya',
 'AM Snack',
 'Unwrap 1 piece of suman sa ibos. Serve with ¾ cup fresh papaya cubes.'),

('00000000-0000-0000-0001-000000000060', 'Suman sa Ibos at Manggang Hinog',
 'AM Snack',
 'Unwrap 1 piece of suman sa ibos. Serve alongside ½ medium ripe mango, peeled and sliced.'),

('00000000-0000-0000-0001-000000000061', 'Suman sa Ibos at Pinya',
 'AM Snack',
 'Unwrap 1 piece of suman sa ibos. Serve alongside ½ cup chilled pineapple chunks.'),

('00000000-0000-0000-0001-000000000062', 'Suman sa Ibos at Niyog Tubig',
 'AM Snack',
 'Unwrap 1 piece of suman sa ibos. Serve with 1 cup of chilled fresh coconut water.')

ON CONFLICT (id) DO NOTHING;


-- ─── PART 3: Rice A + Sugar PM Snack recipes (R063–R070) ─────────────────────
-- FEL Table 1.6 PM Snack = Rice A (1 ex) + Sugar (2 ex)
-- FEL Table 1.7 example: Boiled kamote + 2 tsp brown sugar

INSERT INTO public.recipes (id, name, meal_type, instructions)
VALUES
('00000000-0000-0000-0001-000000000063', 'Kamote na may Puting Asukal',
 'PM Snack',
 'Boil 1 medium kamote until fork-tender (20-25 min). Drain and cool slightly. Peel. Sprinkle 2 tsp white sugar over the kamote before serving.'),

('00000000-0000-0000-0001-000000000064', 'Kamote na may Kayumanggi na Asukal',
 'PM Snack',
 'Boil 1 medium kamote until fork-tender (20-25 min). Drain and cool slightly. Peel. Sprinkle 2 tsp brown sugar over the kamote before serving. (FEL Table 1.7 sample snack.)'),

('00000000-0000-0000-0001-000000000065', 'Kamote na may Pulot-pukyutan',
 'PM Snack',
 'Boil 1 medium kamote until fork-tender (20-25 min). Drain, cool slightly, and peel. Drizzle with 1½ tsp honey before serving.'),

('00000000-0000-0000-0001-000000000066', 'Nilagang Gabi na may Puting Asukal',
 'PM Snack',
 'Peel gabi and cut into pieces. Boil until soft and creamy (20-25 min). Drain and cool. Sprinkle 2 tsp white sugar before serving.'),

('00000000-0000-0000-0001-000000000067', 'Nilagang Gabi na may Kayumanggi na Asukal',
 'PM Snack',
 'Peel gabi and cut into pieces. Boil until soft and creamy (20-25 min). Drain and cool. Sprinkle 2 tsp brown sugar before serving.'),

('00000000-0000-0000-0001-000000000068', 'Nilagang Gabi na may Pulot-pukyutan',
 'PM Snack',
 'Peel gabi and cut into pieces. Boil until soft and creamy (20-25 min). Drain and cool slightly. Drizzle with 1½ tsp honey before serving.'),

('00000000-0000-0000-0001-000000000069', 'Saging Saba Nilaga na may Kayumanggi na Asukal',
 'PM Snack',
 'Boil 1 medium saging saba with skin on for 10-15 minutes until tender. Peel and serve with 2 tsp brown sugar sprinkled on top.'),

('00000000-0000-0000-0001-000000000070', 'Saging Saba Nilaga na may Pulot-pukyutan',
 'PM Snack',
 'Boil 1 medium saging saba with skin on for 10-15 minutes until tender. Peel and drizzle with 1½ tsp honey before serving.')

ON CONFLICT (id) DO NOTHING;


-- ─── RECIPE INGREDIENTS ──────────────────────────────────────────────────────

INSERT INTO public.recipe_ingredients (recipe_id, food_exchange_id, quantity)
VALUES

-- ─── Part 1: Standalone new fruit AM snacks (1 Fruit exchange each) ──────────

-- R029 Mansanas
('00000000-0000-0000-0001-000000000029', '00000000-0000-0000-0000-000000000059', 1),
-- R030 Pinya
('00000000-0000-0000-0001-000000000030', '00000000-0000-0000-0000-000000000060', 1),
-- R031 Atis
('00000000-0000-0000-0001-000000000031', '00000000-0000-0000-0000-000000000061', 1),
-- R032 Rambutan
('00000000-0000-0000-0001-000000000032', '00000000-0000-0000-0000-000000000062', 1),
-- R033 Lansones
('00000000-0000-0000-0001-000000000033', '00000000-0000-0000-0000-000000000063', 1),
-- R034 Santol
('00000000-0000-0000-0001-000000000034', '00000000-0000-0000-0000-000000000064', 1),
-- R035 Mangosteen
('00000000-0000-0000-0001-000000000035', '00000000-0000-0000-0000-000000000065', 1),
-- R036 Chico
('00000000-0000-0000-0001-000000000036', '00000000-0000-0000-0000-000000000066', 1),
-- R037 Siniguwelas
('00000000-0000-0000-0001-000000000037', '00000000-0000-0000-0000-000000000067', 1),
-- R038 Ubas
('00000000-0000-0000-0001-000000000038', '00000000-0000-0000-0000-000000000068', 1),
-- R039 Presa
('00000000-0000-0000-0001-000000000039', '00000000-0000-0000-0000-000000000069', 1),
-- R040 Suha
('00000000-0000-0000-0001-000000000040', '00000000-0000-0000-0000-000000000070', 1),
-- R041 Niyog Tubig
('00000000-0000-0000-0001-000000000041', '00000000-0000-0000-0000-000000000071', 1),
-- R042 Dragon Fruit
('00000000-0000-0000-0001-000000000042', '00000000-0000-0000-0000-000000000072', 1),
-- R043 Guyabano
('00000000-0000-0000-0001-000000000043', '00000000-0000-0000-0000-000000000073', 1),
-- R044 Bayabas Puti
('00000000-0000-0000-0001-000000000044', '00000000-0000-0000-0000-000000000074', 1),
-- R045 Kiwifruit
('00000000-0000-0000-0001-000000000045', '00000000-0000-0000-0000-000000000075', 1),
-- R046 Duhat
('00000000-0000-0000-0001-000000000046', '00000000-0000-0000-0000-000000000076', 1),
-- R047 Melon
('00000000-0000-0000-0001-000000000047', '00000000-0000-0000-0000-000000000077', 1),

-- ─── Part 2: Puto Puti + Fruit combos (1 Rice B + 1 Fruit each) ──────────────

-- R048 Puto Puti at Saging Lakatan
('00000000-0000-0000-0001-000000000048', '00000000-0000-0000-0000-000000000079', 1),
('00000000-0000-0000-0001-000000000048', '00000000-0000-0000-0000-000000000014', 1),
-- R049 Puto Puti at Saging Latundan
('00000000-0000-0000-0001-000000000049', '00000000-0000-0000-0000-000000000079', 1),
('00000000-0000-0000-0001-000000000049', '00000000-0000-0000-0000-000000000015', 1),
-- R050 Puto Puti at Papaya
('00000000-0000-0000-0001-000000000050', '00000000-0000-0000-0000-000000000079', 1),
('00000000-0000-0000-0001-000000000050', '00000000-0000-0000-0000-000000000016', 1),
-- R051 Puto Puti at Manggang Hinog
('00000000-0000-0000-0001-000000000051', '00000000-0000-0000-0000-000000000079', 1),
('00000000-0000-0000-0001-000000000051', '00000000-0000-0000-0000-000000000017', 1),
-- R052 Puto Puti at Bayabas
('00000000-0000-0000-0001-000000000052', '00000000-0000-0000-0000-000000000079', 1),
('00000000-0000-0000-0001-000000000052', '00000000-0000-0000-0000-000000000018', 1),
-- R053 Puto Puti at Pakwan
('00000000-0000-0000-0001-000000000053', '00000000-0000-0000-0000-000000000079', 1),
('00000000-0000-0000-0001-000000000053', '00000000-0000-0000-0000-000000000019', 1),
-- R054 Puto Puti at Dalandan
('00000000-0000-0000-0001-000000000054', '00000000-0000-0000-0000-000000000079', 1),
('00000000-0000-0000-0001-000000000054', '00000000-0000-0000-0000-000000000020', 1),
-- R055 Puto Puti at Mansanas
('00000000-0000-0000-0001-000000000055', '00000000-0000-0000-0000-000000000079', 1),
('00000000-0000-0000-0001-000000000055', '00000000-0000-0000-0000-000000000059', 1),
-- R056 Puto Puti at Pinya
('00000000-0000-0000-0001-000000000056', '00000000-0000-0000-0000-000000000079', 1),
('00000000-0000-0000-0001-000000000056', '00000000-0000-0000-0000-000000000060', 1),
-- R057 Puto Puti at Niyog Tubig
('00000000-0000-0000-0001-000000000057', '00000000-0000-0000-0000-000000000079', 1),
('00000000-0000-0000-0001-000000000057', '00000000-0000-0000-0000-000000000071', 1),

-- ─── Suman sa Ibos + Fruit combos ────────────────────────────────────────────

-- R058 Suman sa Ibos at Saging Lakatan
('00000000-0000-0000-0001-000000000058', '00000000-0000-0000-0000-000000000080', 1),
('00000000-0000-0000-0001-000000000058', '00000000-0000-0000-0000-000000000014', 1),
-- R059 Suman sa Ibos at Papaya
('00000000-0000-0000-0001-000000000059', '00000000-0000-0000-0000-000000000080', 1),
('00000000-0000-0000-0001-000000000059', '00000000-0000-0000-0000-000000000016', 1),
-- R060 Suman sa Ibos at Manggang Hinog
('00000000-0000-0000-0001-000000000060', '00000000-0000-0000-0000-000000000080', 1),
('00000000-0000-0000-0001-000000000060', '00000000-0000-0000-0000-000000000017', 1),
-- R061 Suman sa Ibos at Pinya
('00000000-0000-0000-0001-000000000061', '00000000-0000-0000-0000-000000000080', 1),
('00000000-0000-0000-0001-000000000061', '00000000-0000-0000-0000-000000000060', 1),
-- R062 Suman sa Ibos at Niyog Tubig
('00000000-0000-0000-0001-000000000062', '00000000-0000-0000-0000-000000000080', 1),
('00000000-0000-0000-0001-000000000062', '00000000-0000-0000-0000-000000000071', 1),

-- ─── Part 3: PM Snack recipes (1 Rice A + 2 Sugar exchanges) ─────────────────

-- R063 Kamote na may Puting Asukal: 1 Rice A (Kamote) + 2 Sugar (White Sugar)
('00000000-0000-0000-0001-000000000063', '00000000-0000-0000-0000-000000000035', 1),
('00000000-0000-0000-0001-000000000063', '00000000-0000-0000-0000-000000000056', 2),

-- R064 Kamote na may Kayumanggi na Asukal: 1 Rice A + 2 Sugar (Brown Sugar)
('00000000-0000-0000-0001-000000000064', '00000000-0000-0000-0000-000000000035', 1),
('00000000-0000-0000-0001-000000000064', '00000000-0000-0000-0000-000000000057', 2),

-- R065 Kamote na may Pulot: 1 Rice A + 2 Sugar (Honey)
('00000000-0000-0000-0001-000000000065', '00000000-0000-0000-0000-000000000035', 1),
('00000000-0000-0000-0001-000000000065', '00000000-0000-0000-0000-000000000058', 2),

-- R066 Nilagang Gabi na may Puting Asukal: 1 Rice A (Gabi) + 2 Sugar
('00000000-0000-0000-0001-000000000066', '00000000-0000-0000-0000-000000000036', 1),
('00000000-0000-0000-0001-000000000066', '00000000-0000-0000-0000-000000000056', 2),

-- R067 Nilagang Gabi na may Kayumanggi na Asukal
('00000000-0000-0000-0001-000000000067', '00000000-0000-0000-0000-000000000036', 1),
('00000000-0000-0000-0001-000000000067', '00000000-0000-0000-0000-000000000057', 2),

-- R068 Nilagang Gabi na may Pulot
('00000000-0000-0000-0001-000000000068', '00000000-0000-0000-0000-000000000036', 1),
('00000000-0000-0000-0001-000000000068', '00000000-0000-0000-0000-000000000058', 2),

-- R069 Saging Saba Nilaga na may Kayumanggi na Asukal
('00000000-0000-0000-0001-000000000069', '00000000-0000-0000-0000-000000000078', 1),
('00000000-0000-0000-0001-000000000069', '00000000-0000-0000-0000-000000000057', 2),

-- R070 Saging Saba Nilaga na may Pulot
('00000000-0000-0000-0001-000000000070', '00000000-0000-0000-0000-000000000078', 1),
('00000000-0000-0000-0001-000000000070', '00000000-0000-0000-0000-000000000058', 2)

ON CONFLICT DO NOTHING;
