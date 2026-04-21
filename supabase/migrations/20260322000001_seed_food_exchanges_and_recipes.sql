-- ============================================================
-- SEED: FNRI Food Exchange List (FEL) + Filipino Recipes
-- group_name values MUST match FoodGroup enum in domain.py:
--   "Vegetables A", "Vegetables B", "Fruit",
--   "Milk Whole", "Milk Low Fat", "Milk Non-fat",
--   "Rice Low Protein", "Rice Medium Protein", "Rice High Protein",
--   "Meat Low Fat", "Meat Medium Fat", "Meat High Fat",
--   "Fat", "Sugar"
--
-- UUID scheme:
--   Food exchanges : 00000000-0000-0000-0000-0000000000XX (01–56)
--   Recipes        : 00000000-0000-0000-0001-0000000000XX (01–15)
-- ============================================================


-- ─── FOOD EXCHANGES ─────────────────────────────────────────────────────────
-- Standard FNRI FEL 2000 nutritional values per exchange.

INSERT INTO public.food_exchanges
    (id, group_name, subgroup, item_name, measure, weight_g, calories, carbs_g, protein_g, fats_g)
VALUES

-- ── Vegetables A  (1 exchange = 1 cup raw / ½ cup cooked)
-- 25 kcal · 5g carbs · 2g protein · 0g fat
('00000000-0000-0000-0000-000000000001', 'Vegetables A', NULL, 'Pechay (Bok Choy)',        '1 cup',     60,  25,  5, 2, 0),
('00000000-0000-0000-0000-000000000002', 'Vegetables A', NULL, 'Kangkong (Water Spinach)', '1 cup',     60,  25,  5, 2, 0),
('00000000-0000-0000-0000-000000000003', 'Vegetables A', NULL, 'Toge (Bean Sprouts)',      '1 cup',     60,  25,  5, 2, 0),
('00000000-0000-0000-0000-000000000004', 'Vegetables A', NULL, 'Ampalaya (Bitter Gourd)',  '1 cup',     60,  25,  5, 2, 0),
('00000000-0000-0000-0000-000000000005', 'Vegetables A', NULL, 'Kamatis (Tomato)',         '1 cup',    100,  25,  5, 2, 0),
('00000000-0000-0000-0000-000000000006', 'Vegetables A', NULL, 'Pipino (Cucumber)',        '1 cup',     60,  25,  5, 2, 0),
('00000000-0000-0000-0000-000000000007', 'Vegetables A', NULL, 'Malunggay (Moringa) Leaves','1 cup',   30,  25,  5, 2, 0),
('00000000-0000-0000-0000-000000000008', 'Vegetables A', NULL, 'Labanos (Radish)',         '1 cup',     60,  25,  5, 2, 0),
('00000000-0000-0000-0000-000000000009', 'Vegetables A', NULL, 'Repolyo (Cabbage)',        '1 cup',     70,  25,  5, 2, 0),

-- ── Vegetables B  (1 exchange = ½ cup cooked)
-- 50 kcal · 10g carbs · 2g protein · 0g fat
('00000000-0000-0000-0000-000000000010', 'Vegetables B', NULL, 'Sitaw (String Beans)',     '½ cup',     60,  50, 10, 2, 0),
('00000000-0000-0000-0000-000000000011', 'Vegetables B', NULL, 'Kalabasa (Squash)',        '½ cup',     60,  50, 10, 2, 0),
('00000000-0000-0000-0000-000000000012', 'Vegetables B', NULL, 'Patola (Luffa)',           '½ cup',     60,  50, 10, 2, 0),
('00000000-0000-0000-0000-000000000013', 'Vegetables B', NULL, 'Upo (Bottle Gourd)',       '½ cup',     60,  50, 10, 2, 0),

-- ── Fruit  (1 exchange)
-- 60 kcal · 15g carbs · 0g protein · 0g fat
('00000000-0000-0000-0000-000000000014', 'Fruit', NULL, 'Saging Lakatan (Banana)',     '1 medium',     80,  60, 15, 0, 0),
('00000000-0000-0000-0000-000000000015', 'Fruit', NULL, 'Saging Latundan (Banana)',    '1 medium',     80,  60, 15, 0, 0),
('00000000-0000-0000-0000-000000000016', 'Fruit', NULL, 'Papaya (fresh, cubed)',       '¾ cup',       120,  60, 15, 0, 0),
('00000000-0000-0000-0000-000000000017', 'Fruit', NULL, 'Manggang Hinog (Ripe Mango)','½ medium',      80,  60, 15, 0, 0),
('00000000-0000-0000-0000-000000000018', 'Fruit', NULL, 'Guava',                       '1 medium',     90,  60, 15, 0, 0),
('00000000-0000-0000-0000-000000000019', 'Fruit', NULL, 'Pakwan (Watermelon, cubed)',  '1¼ cups',     200,  60, 15, 0, 0),
('00000000-0000-0000-0000-000000000020', 'Fruit', NULL, 'Dalandan (Orange)',           '1 medium',    120,  60, 15, 0, 0),

-- ── Milk Whole  (1 exchange)
-- 150 kcal · 12g carbs · 8g protein · 8g fat
('00000000-0000-0000-0000-000000000021', 'Milk Whole', NULL, 'Evaporated Milk (full fat)', '½ cup', 125, 150, 12, 8, 8),
('00000000-0000-0000-0000-000000000022', 'Milk Whole', NULL, 'Fresh Whole Milk',           '1 cup', 240, 150, 12, 8, 8),

-- ── Milk Low Fat  (1 exchange)
-- 120 kcal · 12g carbs · 8g protein · 5g fat
('00000000-0000-0000-0000-000000000023', 'Milk Low Fat', NULL, 'Evaporated Filled Milk (low fat)', '½ cup', 125, 120, 12, 8, 5),
('00000000-0000-0000-0000-000000000024', 'Milk Low Fat', NULL, 'Fresh Low-fat Milk',                '1 cup', 240, 120, 12, 8, 5),

-- ── Milk Non-fat  (1 exchange)
-- 80 kcal · 12g carbs · 8g protein · 0g fat
('00000000-0000-0000-0000-000000000025', 'Milk Non-fat', NULL, 'Skim Milk (liquid)',        '1 cup', 240, 80, 12, 8, 0),
('00000000-0000-0000-0000-000000000026', 'Milk Non-fat', NULL, 'Non-fat Dry Milk Powder',  '3 tbsp',  25, 80, 12, 8, 0),

-- ── Rice Low Protein  (1 exchange)
-- 80 kcal · 18g carbs · 1g protein · 0g fat
('00000000-0000-0000-0000-000000000027', 'Rice Low Protein', NULL, 'Cassava (Kamoteng Kahoy, boiled)', '⅓ cup', 50, 80, 18, 1, 0),
('00000000-0000-0000-0000-000000000028', 'Rice Low Protein', NULL, 'Bihon / Rice Noodles (cooked)',    '½ cup', 60, 80, 18, 1, 0),
('00000000-0000-0000-0000-000000000029', 'Rice Low Protein', NULL, 'Sago (Tapioca, cooked)',           '2 tbsp',30, 80, 18, 1, 0),

-- ── Rice Medium Protein  (1 exchange)
-- 80 kcal · 15g carbs · 2g protein · 0g fat
('00000000-0000-0000-0000-000000000030', 'Rice Medium Protein', NULL, 'White Rice (cooked)',       '⅓ cup',  50, 80, 15, 2, 0),
('00000000-0000-0000-0000-000000000031', 'Rice Medium Protein', NULL, 'Brown Rice (cooked)',       '⅓ cup',  50, 80, 15, 2, 0),
('00000000-0000-0000-0000-000000000032', 'Rice Medium Protein', NULL, 'Pan de Sal',               '1 piece', 28, 80, 15, 2, 0),
('00000000-0000-0000-0000-000000000033', 'Rice Medium Protein', NULL, 'Corn Kernels (boiled)',     '⅓ cup',  50, 80, 15, 2, 0),
('00000000-0000-0000-0000-000000000034', 'Rice Medium Protein', NULL, 'Oatmeal (cooked)',          '½ cup', 120, 80, 15, 2, 0),

-- ── Rice High Protein  (1 exchange)
-- 80 kcal · 12g carbs · 4g protein · 0g fat
('00000000-0000-0000-0000-000000000035', 'Rice High Protein', NULL, 'Kamote (Sweet Potato, boiled)', '½ medium', 60, 80, 12, 4, 0),
('00000000-0000-0000-0000-000000000036', 'Rice High Protein', NULL, 'Gabi (Taro, boiled)',           '⅓ cup',    50, 80, 12, 4, 0),

-- ── Meat Low Fat  (1 exchange = 1 oz / ~30g)
-- 55 kcal · 0g carbs · 7g protein · 3g fat
('00000000-0000-0000-0000-000000000037', 'Meat Low Fat', NULL, 'Chicken Breast (boiled, skinless)', '1 slice',  30, 55, 0, 7, 3),
('00000000-0000-0000-0000-000000000038', 'Meat Low Fat', NULL, 'Bangus Fillet (steamed)',           '1 slice',  30, 55, 0, 7, 3),
('00000000-0000-0000-0000-000000000039', 'Meat Low Fat', NULL, 'Tilapia Fillet (steamed)',          '1 slice',  30, 55, 0, 7, 3),
('00000000-0000-0000-0000-000000000040', 'Meat Low Fat', NULL, 'Galunggong (boiled)',               '1 piece',  30, 55, 0, 7, 3),
('00000000-0000-0000-0000-000000000041', 'Meat Low Fat', NULL, 'Tofu (firm)',                       '¼ cup',    60, 55, 0, 7, 3),
('00000000-0000-0000-0000-000000000042', 'Meat Low Fat', NULL, 'Monggo / Mung Beans (boiled)',      '¼ cup',    50, 55, 3, 7, 1),
('00000000-0000-0000-0000-000000000043', 'Meat Low Fat', NULL, 'Dilis (Dried Anchovies)',           '1 tbsp',   10, 55, 0, 7, 3),

-- ── Meat Medium Fat  (1 exchange)
-- 75 kcal · 0g carbs · 7g protein · 5g fat
('00000000-0000-0000-0000-000000000044', 'Meat Medium Fat', NULL, 'Pork Loin (boiled)',                '1 slice',  30, 75, 0, 7, 5),
('00000000-0000-0000-0000-000000000045', 'Meat Medium Fat', NULL, 'Beef (lean, boiled)',               '1 slice',  30, 75, 0, 7, 5),
('00000000-0000-0000-0000-000000000046', 'Meat Medium Fat', NULL, 'Sardinas sa Tomato (canned, drained)','1 piece',30,75, 0, 7, 5),
('00000000-0000-0000-0000-000000000047', 'Meat Medium Fat', NULL, 'Itlog (Whole Egg)',                 '1 medium', 50, 75, 0, 7, 5),
('00000000-0000-0000-0000-000000000048', 'Meat Medium Fat', NULL, 'Chicken Thigh (boiled, skinless)',  '1 slice',  30, 75, 0, 7, 5),

-- ── Meat High Fat  (1 exchange)
-- 100 kcal · 0g carbs · 7g protein · 7g fat
('00000000-0000-0000-0000-000000000049', 'Meat High Fat', NULL, 'Liempo / Pork Belly (boiled)',  '1 slice', 30, 100, 0, 7, 7),
('00000000-0000-0000-0000-000000000050', 'Meat High Fat', NULL, 'Chicken Thigh (with skin)',     '1 slice', 30, 100, 0, 7, 7),
('00000000-0000-0000-0000-000000000051', 'Meat High Fat', NULL, 'Pork Liver (sautéed)',          '1 slice', 30, 100, 3, 7, 7),

-- ── Fat  (1 exchange = 1 tsp)
-- 45 kcal · 0g carbs · 0g protein · 5g fat
('00000000-0000-0000-0000-000000000052', 'Fat', NULL, 'Mantika (Cooking Oil)',        '1 tsp',   5,  45, 0, 0, 5),
('00000000-0000-0000-0000-000000000053', 'Fat', NULL, 'Margarine',                   '1 tsp',   5,  45, 0, 0, 5),
('00000000-0000-0000-0000-000000000054', 'Fat', NULL, 'Gata (Coconut Cream)',        '1 tbsp', 15,  45, 1, 0, 5),
('00000000-0000-0000-0000-000000000055', 'Fat', NULL, 'Peanut Butter',               '1 tsp',   5,  45, 2, 2, 5),

-- ── Sugar  (1 exchange = 1 tsp)
-- 20 kcal · 5g carbs · 0g protein · 0g fat
('00000000-0000-0000-0000-000000000056', 'Sugar', NULL, 'White Sugar',  '1 tsp',  4, 20, 5, 0, 0),
('00000000-0000-0000-0000-000000000057', 'Sugar', NULL, 'Brown Sugar',  '1 tsp',  4, 20, 5, 0, 0),
('00000000-0000-0000-0000-000000000058', 'Sugar', NULL, 'Honey',        '¾ tsp',  4, 20, 5, 0, 0);


-- ─── RECIPES ────────────────────────────────────────────────────────────────

INSERT INTO public.recipes (id, name, meal_type, instructions)
VALUES

-- Breakfast
('00000000-0000-0000-0001-000000000001', 'Sinangag (Garlic Fried Rice)',
 'Breakfast',
 'Heat oil in pan over medium heat. Sauté minced garlic until golden. Add cold cooked rice and stir-fry for 5–7 minutes until heated through. Season with a pinch of salt. Serve hot.'),

('00000000-0000-0000-0001-000000000002', 'Arroz Caldo (Chicken Rice Porridge)',
 'Breakfast',
 'Sauté garlic, onion, and ginger in oil until fragrant. Add chicken pieces and cook until lightly browned. Add washed glutinous rice and stir. Pour in chicken broth or water (6–8 cups). Simmer over low heat, stirring occasionally, for 30–40 minutes until porridge consistency. Season with fish sauce (patis) and pepper. Garnish with green onions, calamansi, and hard-boiled egg.'),

('00000000-0000-0000-0001-000000000003', 'Champorado (Chocolate Rice Porridge)',
 'Breakfast',
 'Rinse glutinous rice and cook with water (1:6 ratio) over medium heat. Once rice starts to soften (about 10 minutes), add tablea (native chocolate discs) and sugar. Stir constantly until chocolate is fully dissolved and porridge thickens (about 15–20 minutes). Serve topped with evaporated milk.'),

('00000000-0000-0000-0001-000000000004', 'Oatmeal Lugaw (Oatmeal Porridge)',
 'Breakfast',
 'Bring water or low-fat milk to a boil. Add rolled oats and stir well. Cook for 3–5 minutes until desired consistency. Sweeten with a small amount of brown sugar or honey. Top with sliced banana.'),

-- AM Snack
('00000000-0000-0000-0001-000000000005', 'Saging at Mani (Banana with Peanuts)',
 'AM Snack',
 'Peel 1 medium banana (lakatan or latundan). Serve alongside 1 tsp peanut butter or a small handful (about 10 pieces) of roasted peanuts.'),

-- Lunch
('00000000-0000-0000-0001-000000000006', 'Sinigang na Bangus (Milkfish in Tamarind Broth)',
 'Lunch',
 'Bring water to a boil with tomatoes and onion. Add tamarind mix or fresh tamarind (sampalok). Add bangus pieces and cook for 8–10 minutes. Add sitaw and radish; cook 3 minutes. Add kangkong or pechay last and cook 1 minute. Season with fish sauce and salt. Serve hot with steamed rice.'),

('00000000-0000-0000-0001-000000000007', 'Adobong Manok (Chicken Adobo)',
 'Lunch',
 'Marinate chicken pieces in soy sauce, vinegar, garlic, bay leaves, and pepper for at least 30 minutes. Transfer to a pot and bring to a boil. Reduce heat and simmer uncovered for 30–40 minutes until chicken is tender and sauce reduces. Optional: pan-fry chicken briefly for color. Serve with steamed rice.'),

('00000000-0000-0000-0001-000000000008', 'Ginisang Monggo (Sautéed Mung Beans)',
 'Lunch',
 'Soak mung beans overnight or boil from dry until soft (about 30–40 minutes). In a separate pan, sauté garlic, onion, and tomatoes in oil. Add the boiled monggo and mix well. Add a small amount of pork (optional) or dilis (dried anchovies) for flavor. Simmer for 10 minutes. Add malunggay leaves or pechay at the end. Season with fish sauce. Serve with rice.'),

('00000000-0000-0000-0001-000000000009', 'Tinolang Manok (Ginger Chicken Soup)',
 'Lunch',
 'Sauté ginger, garlic, and onion in oil until fragrant. Add chicken pieces and cook until browned. Pour in water or chicken broth (6 cups). Bring to a boil and simmer for 20 minutes. Add green papaya or sayote (chayote) wedges; cook 10 minutes. Add malunggay leaves and season with fish sauce. Simmer 2 more minutes. Serve hot with rice.'),

('00000000-0000-0000-0001-000000000010', 'Paksiw na Tilapia (Tilapia in Vinegar Broth)',
 'Lunch',
 'Place tilapia pieces in a pot. Add vinegar, water, garlic, ginger, onion, and a few green finger chilies. Season with salt. Bring to a boil then simmer uncovered for 10–15 minutes. Do not stir; just swirl the pot occasionally. Serve with steamed rice.'),

-- Dinner
('00000000-0000-0000-0001-000000000011', 'Pinakbet (Mixed Vegetable Stew)',
 'Dinner',
 'Sauté garlic, onion, and tomatoes in oil. Add small pork pieces and cook briefly. Add kalabasa and cook 3 minutes. Add sitaw, ampalaya, and upo. Add bagoong (fermented shrimp paste) or fish sauce and a small amount of water. Cover and steam-cook for 8–10 minutes, stirring gently once. Avoid over-mixing to keep vegetables intact.'),

('00000000-0000-0000-0001-000000000012', 'Nilagang Baka (Boiled Beef Soup)',
 'Dinner',
 'Boil beef (shanks or brisket) in water for 1.5–2 hours until tender, skimming foam as it forms. Add onion, peppercorns, and salt. Add potatoes or kamote and cook 10 minutes. Add repolyo (cabbage) wedges and pechay; cook 3–5 minutes until tender. Adjust seasoning. Serve hot with rice and a small dish of fish sauce with calamansi.'),

('00000000-0000-0000-0001-000000000013', 'Chopsuey',
 'Dinner',
 'Sauté garlic and onion in oil. Add chicken breast slices and cook until white. Add carrots and cook 2 minutes. Add sitaw, cauliflower or broccoli (if available), and bell pepper. Season with soy sauce, oyster sauce, and a pinch of salt and pepper. Add a small amount of cornstarch dissolved in water if a thicker sauce is desired. Cook until vegetables are tender-crisp. Serve with steamed rice.'),

('00000000-0000-0000-0001-000000000014', 'Ginisang Pechay at Tofu (Sautéed Bok Choy with Tofu)',
 'Dinner',
 'Pan-fry firm tofu cubes in a small amount of oil until golden on all sides. Set aside. In the same pan, sauté garlic and onion. Add pechay and cook for 2–3 minutes until wilted. Return tofu to the pan. Season with soy sauce and pepper. Toss gently to combine. Serve immediately with steamed rice.'),

-- PM Snack
('00000000-0000-0000-0001-000000000015', 'Boiled Kamote (Sweet Potato)',
 'PM Snack',
 'Wash and scrub kamote thoroughly. Place whole in a pot and cover with water. Bring to a boil and cook for 20–25 minutes until tender (a fork should pierce easily). Drain and let cool slightly. Peel before eating or eat with skin on for extra fiber.');


-- ─── RECIPE INGREDIENTS ─────────────────────────────────────────────────────
-- quantity = number of exchanges per serving
-- food_exchange_id references food_exchanges.id above

INSERT INTO public.recipe_ingredients (recipe_id, food_exchange_id, quantity)
VALUES

-- R001 Sinangag (serves 1)
-- 2 rice exchanges + 1 fat exchange
('00000000-0000-0000-0001-000000000001', '00000000-0000-0000-0000-000000000030', 2),   -- White Rice
('00000000-0000-0000-0001-000000000001', '00000000-0000-0000-0000-000000000052', 1),   -- Cooking Oil

-- R002 Arroz Caldo (serves 1)
-- 1.5 rice exchanges (glutinous) + 2 meat exchanges (chicken) + 0.5 fat
('00000000-0000-0000-0001-000000000002', '00000000-0000-0000-0000-000000000030', 1.5), -- White Rice (approx glutinous)
('00000000-0000-0000-0001-000000000002', '00000000-0000-0000-0000-000000000037', 2),   -- Chicken Breast
('00000000-0000-0000-0001-000000000002', '00000000-0000-0000-0000-000000000047', 1),   -- Whole Egg (garnish)
('00000000-0000-0000-0001-000000000002', '00000000-0000-0000-0000-000000000052', 0.5), -- Cooking Oil

-- R003 Champorado (serves 1)
-- 2 rice exchanges + 1 sugar exchange + 0.5 milk exchange
('00000000-0000-0000-0001-000000000003', '00000000-0000-0000-0000-000000000030', 2),   -- White Rice
('00000000-0000-0000-0001-000000000003', '00000000-0000-0000-0000-000000000056', 2),   -- White Sugar
('00000000-0000-0000-0001-000000000003', '00000000-0000-0000-0000-000000000021', 0.5), -- Evaporated Milk

-- R004 Oatmeal Lugaw (serves 1)
-- 2 rice exchanges (oatmeal) + 1 fruit exchange (banana) + 1 sugar exchange
('00000000-0000-0000-0001-000000000004', '00000000-0000-0000-0000-000000000034', 2),   -- Oatmeal
('00000000-0000-0000-0001-000000000004', '00000000-0000-0000-0000-000000000014', 1),   -- Saging Lakatan
('00000000-0000-0000-0001-000000000004', '00000000-0000-0000-0000-000000000057', 1),   -- Brown Sugar

-- R005 Saging at Mani (serves 1)
-- 1 fruit exchange + 1 fat exchange (peanut butter)
('00000000-0000-0000-0001-000000000005', '00000000-0000-0000-0000-000000000014', 1),   -- Saging Lakatan
('00000000-0000-0000-0001-000000000005', '00000000-0000-0000-0000-000000000055', 1),   -- Peanut Butter

-- R006 Sinigang na Bangus (serves 1)
-- 3 meat exchanges (bangus) + 1 veg A (kangkong) + 1 veg B (sitaw) + 1 veg A (kamatis)
('00000000-0000-0000-0001-000000000006', '00000000-0000-0000-0000-000000000038', 3),   -- Bangus Fillet
('00000000-0000-0000-0001-000000000006', '00000000-0000-0000-0000-000000000002', 1),   -- Kangkong
('00000000-0000-0000-0001-000000000006', '00000000-0000-0000-0000-000000000010', 1),   -- Sitaw
('00000000-0000-0000-0001-000000000006', '00000000-0000-0000-0000-000000000005', 1),   -- Kamatis

-- R007 Adobong Manok (serves 1)
-- 3 meat exchanges (chicken) + 0.5 fat exchange
('00000000-0000-0000-0001-000000000007', '00000000-0000-0000-0000-000000000037', 3),   -- Chicken Breast
('00000000-0000-0000-0001-000000000007', '00000000-0000-0000-0000-000000000052', 0.5), -- Cooking Oil

-- R008 Ginisang Monggo (serves 1)
-- 3 meat exchanges (monggo) + 1 veg A (pechay) + 1 veg A (kamatis) + 1 fat
('00000000-0000-0000-0001-000000000008', '00000000-0000-0000-0000-000000000042', 3),   -- Monggo
('00000000-0000-0000-0001-000000000008', '00000000-0000-0000-0000-000000000001', 1),   -- Pechay
('00000000-0000-0000-0001-000000000008', '00000000-0000-0000-0000-000000000005', 1),   -- Kamatis
('00000000-0000-0000-0001-000000000008', '00000000-0000-0000-0000-000000000052', 1),   -- Cooking Oil

-- R009 Tinolang Manok (serves 1)
-- 3 meat (chicken) + 1 veg B (kalabasa/papaya) + 1 veg A (malunggay) + 0.5 fat
('00000000-0000-0000-0001-000000000009', '00000000-0000-0000-0000-000000000037', 3),   -- Chicken Breast
('00000000-0000-0000-0001-000000000009', '00000000-0000-0000-0000-000000000011', 1),   -- Kalabasa
('00000000-0000-0000-0001-000000000009', '00000000-0000-0000-0000-000000000007', 1),   -- Malunggay Leaves
('00000000-0000-0000-0001-000000000009', '00000000-0000-0000-0000-000000000052', 0.5), -- Cooking Oil

-- R010 Paksiw na Tilapia (serves 1)
-- 3 meat exchanges (tilapia) [vinegar/garlic = seasoning, no exchanges]
('00000000-0000-0000-0001-000000000010', '00000000-0000-0000-0000-000000000039', 3),   -- Tilapia Fillet

-- R011 Pinakbet (serves 1)
-- 1 meat high fat (pork belly) + 1 veg B (kalabasa) + 1 veg B (sitaw) + 1 veg A (ampalaya) + 1 fat
('00000000-0000-0000-0001-000000000011', '00000000-0000-0000-0000-000000000049', 1),   -- Liempo
('00000000-0000-0000-0001-000000000011', '00000000-0000-0000-0000-000000000011', 1),   -- Kalabasa
('00000000-0000-0000-0001-000000000011', '00000000-0000-0000-0000-000000000010', 1),   -- Sitaw
('00000000-0000-0000-0001-000000000011', '00000000-0000-0000-0000-000000000004', 1),   -- Ampalaya
('00000000-0000-0000-0001-000000000011', '00000000-0000-0000-0000-000000000052', 1),   -- Cooking Oil

-- R012 Nilagang Baka (serves 1)
-- 3 meat medium fat (beef) + 1 rice high protein (kamote) + 1 veg A (pechay) + 1 veg A (repolyo)
('00000000-0000-0000-0001-000000000012', '00000000-0000-0000-0000-000000000045', 3),   -- Beef
('00000000-0000-0000-0001-000000000012', '00000000-0000-0000-0000-000000000035', 1),   -- Kamote
('00000000-0000-0000-0001-000000000012', '00000000-0000-0000-0000-000000000001', 1),   -- Pechay
('00000000-0000-0000-0001-000000000012', '00000000-0000-0000-0000-000000000009', 1),   -- Repolyo

-- R013 Chopsuey (serves 1)
-- 2 meat low fat (chicken) + 1 veg B (sitaw) + 1 veg A (pechay) + 1 fat
('00000000-0000-0000-0001-000000000013', '00000000-0000-0000-0000-000000000037', 2),   -- Chicken Breast
('00000000-0000-0000-0001-000000000013', '00000000-0000-0000-0000-000000000010', 1),   -- Sitaw
('00000000-0000-0000-0001-000000000013', '00000000-0000-0000-0000-000000000001', 1),   -- Pechay
('00000000-0000-0000-0001-000000000013', '00000000-0000-0000-0000-000000000052', 1),   -- Cooking Oil

-- R014 Ginisang Pechay at Tofu (serves 1)
-- 2 meat low fat (tofu) + 2 veg A (pechay) + 1 fat
('00000000-0000-0000-0001-000000000014', '00000000-0000-0000-0000-000000000041', 2),   -- Tofu
('00000000-0000-0000-0001-000000000014', '00000000-0000-0000-0000-000000000001', 2),   -- Pechay
('00000000-0000-0000-0001-000000000014', '00000000-0000-0000-0000-000000000052', 1),   -- Cooking Oil

-- R015 Boiled Kamote (serves 1)
-- 2 rice high protein exchanges (kamote)
('00000000-0000-0000-0001-000000000015', '00000000-0000-0000-0000-000000000035', 2);   -- Kamote


-- ─── RLS POLICIES ────────────────────────────────────────────────────────────
-- Allow all authenticated users to read food exchanges, recipes, and ingredients
-- (public reference data — same as nutrition_articles)

CREATE POLICY "Food exchanges are publicly readable"
    ON public.food_exchanges FOR SELECT
    USING (auth.role() = 'authenticated');

CREATE POLICY "Recipes are publicly readable"
    ON public.recipes FOR SELECT
    USING (auth.role() = 'authenticated');

CREATE POLICY "Recipe ingredients are publicly readable"
    ON public.recipe_ingredients FOR SELECT
    USING (auth.role() = 'authenticated');
