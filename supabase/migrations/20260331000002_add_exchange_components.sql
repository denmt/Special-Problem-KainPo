-- Migration: Add exchange_components JSONB column to food_exchanges
-- Enables multi-exchange foods (e.g. hotdog = 1 HF Meat + 2 Sugar)
--
-- exchange_components format:
--   NULL                          → single exchange of group_name, count 1
--   [{"group":"...", "count":N}]  → N exchanges spread across listed groups
--
-- Macros per group (FEL 4th Ed.):
--   Meat High Fat : P8 C0  F10  122 kcal
--   Sugar         : P0 C5  F0    20 kcal


INSERT INTO food_exchanges
  (group_name, item_name, measure, weight_g, calories, protein_g, carbs_g, fats_g, exchange_components)
VALUES
  -- ─── Rice and Products (Continued from Image 1) ─────────────────────────────
  ('Selected/Special', 'Oatmeal, instant, raw',
   '5 Tbsp', 30, 131, 2, 23, 3,
   '[{"group":"Rice C","count":1},{"group":"Fat","count":0.5}]'),
   
  ('Selected/Special', 'Thick consistency (Oats, instant + 1 cup water)',
   '3/4 cup', 180, 131, 2, 23, 3,
   '[{"group":"Rice C","count":1},{"group":"Fat","count":0.5}]'),
   
  ('Selected/Special', 'Thick consistency (Oats, instant + 1 1/2 cups water)',
   '1 1/4 cups', 255, 131, 2, 23, 3,
   '[{"group":"Rice C","count":1},{"group":"Fat","count":0.5}]'),
   
  ('Selected/Special', 'Oatmeal, rolled, raw',
   '5 Tbsp', 30, 131, 2, 23, 3,
   '[{"group":"Rice C","count":1},{"group":"Fat","count":0.5}]'),
   
  ('Selected/Special', 'Thick consistency (Oats, rolled + 4 cups water)',
   '3/4 cup', 180, 131, 2, 23, 3,
   '[{"group":"Rice C","count":1},{"group":"Fat","count":0.5}]'),
   
  ('Selected/Special', 'Thin consistency (Oats, rolled + 5 1/2 cups water)',
   '1 2/3 cup', 310, 131, 2, 23, 3,
   '[{"group":"Rice C","count":1},{"group":"Fat","count":0.5}]'),
   
  ('Selected/Special', 'Ogoy-ogoy',
   '6 pcs', 30, 133, 2, 26, 3,
   '[{"group":"Rice B","count":1},{"group":"Fat","count":0.5},{"group":"Sugar","count":0.5}]'),
   
  ('Selected/Special', 'Pan de coco',
   '1 pc', 45, 151, 2, 28, 3,
   '[{"group":"Rice C","count":1},{"group":"Fat","count":0.5},{"group":"Sugar","count":1}]'),
   
  ('Selected/Special', 'Pancake',
   '1 pc', 60, 153, 2, 23, 5,
   '[{"group":"Rice C","count":1},{"group":"Fat","count":1}]'),
   
  ('Selected/Special', 'Pilipit',
   '4 pcs', 30, 145, 2, 23, 5,
   '[{"group":"Rice B","count":1},{"group":"Fat","count":1}]'),
   
  ('Selected/Special', 'Pizza, meat topping',
   '1/8 of 14x10x2 cm', 80, 240, 10, 26, 10,
   '[{"group":"Rice C","count":1},{"group":"HF Meat","count":1},{"group":"Sugar","count":0.5}]'),
   
  ('Selected/Special', 'Popcorn, salted',
   '2 cups', 20, 95, 1, 12, 5,
   '[{"group":"Rice B","count":0.5},{"group":"Fat","count":1}]'),
   
  ('Selected/Special', 'Popcorn, sweetened',
   '1 cup', 20, 83, 1, 14, 3,
   '[{"group":"Rice B","count":0.5},{"group":"Fat","count":0.5},{"group":"Sugar","count":0.5}]'),
   
  ('Selected/Special', 'Potato chips (cheese/plain flavor)',
   '2 cups', 45, 245, 2, 26, 15,
   '[{"group":"Rice B","count":1},{"group":"Fat","count":3},{"group":"Sugar","count":0.5}]'),
   
  ('Selected/Special', 'Pretzel, chocolate coated',
   '10 pcs', 30, 145, 2, 23, 5,
   '[{"group":"Rice B","count":1},{"group":"Fat","count":1}]'),
   
  ('Selected/Special', 'Pretzel, sweetened',
   '10 pcs', 30, 133, 2, 26, 3,
   '[{"group":"Rice B","count":1},{"group":"Fat","count":0.5},{"group":"Sugar","count":0.5}]'),
   
  ('Selected/Special', 'Siopao, pork, regular',
   '1 pc', 130, 383, 14, 46, 15,
   '[{"group":"Rice B","count":2},{"group":"HF Meat","count":1.5}]'),
   
  ('Selected/Special', 'Siopao, pork, small',
   '1 pc', 95, 272, 11, 35, 10,
   '[{"group":"Rice B","count":1.5},{"group":"HF Meat","count":1}]'),
   
  ('Selected/Special', 'Spanish bread',
   '1 pc', 45, 163, 2, 26, 5,
   '[{"group":"Rice C","count":1},{"group":"Fat","count":1},{"group":"Sugar","count":0.5}]'),
   
  ('Selected/Special', 'Tortilla (plain and whole wheat)',
   '1 pc', 40, 123, 2, 23, 3,
   '[{"group":"Rice B","count":1},{"group":"Fat","count":0.5}]'),
   
  ('Selected/Special', 'Turon',
   '1 pc', 50, 125, 2, 26, 3,
   '[{"group":"Rice A","count":1},{"group":"Fat","count":0.5},{"group":"Sugar","count":0.5}]'),
   
  ('Selected/Special', 'Wafer',
   '6 pcs', 35, 168, 2, 23, 8,
   '[{"group":"Rice B","count":1},{"group":"Fat","count":1.5}]'),

  -- ─── Meat, Fish, Poultry and Products (Pork & Shells) ───────────────────────
  ('Selected/Special', 'Pork chop',
   '1 slice', 35, 167, 8, 0, 15,
   '[{"group":"HF Meat","count":1},{"group":"Fat","count":1}]'),
   
  ('Selected/Special', 'Pork, back fat',
   '1 slice', 40, 280, 8, 0, 28,
   '[{"group":"HF Meat","count":1},{"group":"Fat","count":3.5}]'),
   
  ('Selected/Special', 'Pork, buntot',
   '1 slice', 35, 280, 8, 0, 28,
   '[{"group":"HF Meat","count":1},{"group":"Fat","count":3.5}]'),
   
  ('Selected/Special', 'Pork, liempo, mataba',
   '1 slice', 60, 257, 8, 0, 25,
   '[{"group":"HF Meat","count":1},{"group":"Fat","count":3}]'),
   
  ('Selected/Special', 'Pork, paypay',
   '2 slices', 60, 212, 8, 0, 20,
   '[{"group":"HF Meat","count":1},{"group":"Fat","count":2}]'),
   
  ('Selected/Special', 'Pork, tagiliran, laman',
   '1 slice', 40, 280, 8, 0, 28,
   '[{"group":"HF Meat","count":1},{"group":"Fat","count":3.5}]'),

  ('Selected/Special', 'Halaan',
   '1/3 cup, shelled', 75, 51, 8, 3, 1,
   '[{"group":"LF Meat","count":1},{"group":"Sugar","count":0.5}]'),
   
  ('Selected/Special', 'Hipon, puti',
   '8 pcs', 70, 71, 8, 8, 1,
   '[{"group":"LF Meat","count":1},{"group":"Sugar","count":1.5}]'),
   
  ('Selected/Special', 'Kuhol, itim',
   '1/3 cup, shelled', 50, 51, 8, 3, 1,
   '[{"group":"LF Meat","count":1},{"group":"Sugar","count":0.5}]'),
   
  ('Selected/Special', 'Susong pilipit',
   '1/2 cup', 75, 91, 8, 13, 1,
   '[{"group":"LF Meat","count":1},{"group":"Sugar","count":2.5}]'),
   
  ('Selected/Special', 'Tahong',
   '1/2 cup, shelled', 130, 41, 4, 5, 1,
   '[{"group":"LF Meat","count":0.5},{"group":"Sugar","count":1}]'),
   
  ('Selected/Special', 'Talaba, fresh',
   '1/2 cup', 75, 41, 4, 5, 1,
   '[{"group":"LF Meat","count":0.5},{"group":"Sugar","count":1}]'),
   
  ('Selected/Special', 'Tulya',
   '3 cups with shell or 1/2 cups shelled', 75, 81, 8, 10, 1,
   '[{"group":"LF Meat","count":1},{"group":"Sugar","count":2}]'),

  -- ─── Processed Meat / Mixed Products ──────────────────────────────────────────
  ('Selected/Special', 'Anchovy, spicy',
   '1/3 cup', 25, 81, 8, 10, 1,
   '[{"group":"LF Meat","count":1},{"group":"Sugar","count":2}]'),
   
  ('Selected/Special', 'Century egg',
   '1 pc', 50, 106, 8, 5, 6,
   '[{"group":"MF Meat","count":1},{"group":"Sugar","count":1}]'),
   
  ('Selected/Special', 'Cheese, filled',
   '1 slice', 50, 142, 8, 5, 10,
   '[{"group":"HF Meat","count":1},{"group":"Sugar","count":1}]'),
   
  ('Selected/Special', 'Cheese, mozzarella',
   '1 slice', 45, 106, 8, 5, 6,
   '[{"group":"MF Meat","count":1},{"group":"Sugar","count":1}]'),
   
  ('Selected/Special', 'Cheese, native (Kesong puti)',
   '1 1/2 slice', 60, 187, 8, 5, 15,
   '[{"group":"HF Meat","count":1},{"group":"Fat","count":1},{"group":"Sugar","count":1}]'),
   
  ('Selected/Special', 'Cheese spread',
   '1/4 cup', 55, 116, 8, 8, 6,
   '[{"group":"MF Meat","count":1},{"group":"Sugar","count":1.5}]'),
   
  ('Selected/Special', 'Chicken spread',
   '3 Tbsp', 45, 81, 4, 5, 5,
   '[{"group":"HF Meat","count":0.5},{"group":"Sugar","count":1}]'),
   
  ('Selected/Special', 'Dumpling (meat/seafood), fried',
   '3 pcs', 70, 214, 10, 23, 10,
   '[{"group":"HF Meat","count":1},{"group":"Rice A","count":1}]'),
   
  ('Selected/Special', 'Dumpling (meat/seafood), steamed',
   '4 pcs', 90, 178, 10, 23, 6,
   '[{"group":"MF Meat","count":1},{"group":"Rice A","count":1}]'),
   
  ('Selected/Special', 'Embotido',
   '1 slice', 60, 106, 8, 5, 6,
   '[{"group":"MF Meat","count":1},{"group":"Sugar","count":1}]'),
   
  ('Selected/Special', 'Fish ball',
   '17 pcs', 95, 133, 10, 23, 1,
   '[{"group":"LF Meat","count":1},{"group":"Rice A","count":1}]'),
   
  ('Selected/Special', 'Hamburger patty',
   '3 pcs', 75, 213, 9, 12, 15,
   '[{"group":"HF Meat","count":1},{"group":"Fat","count":1},{"group":"Rice A","count":0.5}]'),
   
  ('Selected/Special', 'Hotdog, chicken',
   '1 pc', 70, 132, 8, 3, 10,
   '[{"group":"HF Meat","count":1},{"group":"Sugar","count":0.5}]'),
   
  ('Selected/Special', 'Hotdog, cocktail',
   '5 pcs', 70, 162, 8, 10, 10,
   '[{"group":"HF Meat","count":1},{"group":"Sugar","count":2}]'),
   
  ('Selected/Special', 'Hotdog, jumbo',
   '1 pc', 70, 162, 8, 10, 10,
   '[{"group":"HF Meat","count":1},{"group":"Sugar","count":2}]'),
   
  ('Selected/Special', 'Hotdog, regular',
   '2 pcs', 70, 162, 8, 10, 10,
   '[{"group":"HF Meat","count":1},{"group":"Sugar","count":2}]'),
   
  ('Selected/Special', 'Hotdog, jumbo, with cheese',
   '1 pc', 70, 142, 8, 5, 10,
   '[{"group":"HF Meat","count":1},{"group":"Sugar","count":1}]'),
   
  ('Selected/Special', 'Liver spread',
   '1/4 cup', 65, 116, 8, 8, 6,
   '[{"group":"MF Meat","count":1},{"group":"Sugar","count":1.5}]'),
   
  ('Selected/Special', 'Longanisa, baboy',
   '2 pcs', 60, 213, 9, 12, 15,
   '[{"group":"HF Meat","count":1},{"group":"Fat","count":1},{"group":"Rice A","count":0.5}]'),
   
  ('Selected/Special', 'Longanisa, baboy, Chinese',
   '2 pcs', 80, 436, 13, 12, 38,
   '[{"group":"HF Meat","count":1.5},{"group":"Fat","count":4.5},{"group":"Rice B","count":0.5}]'),
   
  ('Selected/Special', 'Longanisa, manok',
   '2 pcs', 70, 142, 8, 5, 10,
   '[{"group":"HF Meat","count":1},{"group":"Sugar","count":1}]'),
   
  ('Selected/Special', 'Luncheon meat, cnd',
   '2 slices', 55, 167, 8, 0, 15,
   '[{"group":"HF Meat","count":1},{"group":"Fat","count":1}]'),
   
  ('Selected/Special', 'Luncheon meat, chicken, low fat, cnd',
   '2 slices', 55, 61, 8, 5, 1,
   '[{"group":"LF Meat","count":1},{"group":"Sugar","count":1}]'),
   
  ('Selected/Special', 'Luncheon meat, chicken, regular fat, cnd',
   '2 slices', 55, 119, 8, 3, 9,
   '[{"group":"MF Meat","count":1},{"group":"Fat","count":0.5},{"group":"Sugar","count":0.5}]'),
   
  ('Selected/Special', 'Meat loaf',
   '2 slices', 70, 106, 8, 5, 6,
   '[{"group":"MF Meat","count":1},{"group":"Sugar","count":1}]'),
   
  ('Selected/Special', 'Peanut cracker',
   '1/3 cup', 35, 188, 9, 17, 10,
   '[{"group":"HF Meat","count":1},{"group":"Rice A","count":0.5},{"group":"Sugar","count":1}]'),
   
  ('Selected/Special', 'Pork, barbeque',
   '2 pcs or 1/4 cup', 40, 165, 8, 10, 13,
   '[{"group":"HF Meat","count":1},{"group":"Sugar","count":2},{"group":"Fat","count":0.5}]'),
   
  ('Selected/Special', 'Potted meat spread, cnd',
   '1/3 cup', 75, 132, 9, 12, 6,
   '[{"group":"MF Meat","count":1},{"group":"Rice A","count":0.5}]'),
   
  ('Selected/Special', 'Sausage, bologna',
   '3 slices', 80, 132, 8, 3, 10,
   '[{"group":"HF Meat","count":1},{"group":"Sugar","count":0.5}]'),
   
  ('Selected/Special', 'Sausage, chorizo, bilbao style',
   '2 pcs', 50, 212, 8, 0, 20,
   '[{"group":"HF Meat","count":1},{"group":"Fat","count":2}]'),
   
  ('Selected/Special', 'Sausage, mortadella',
   '3 slices', 80, 210, 8, 5, 18,
   '[{"group":"HF Meat","count":1},{"group":"Fat","count":1.5},{"group":"Sugar","count":1}]'),
   
  ('Selected/Special', 'Sausage, Vienna',
   '4 pcs', 80, 132, 8, 3, 10,
   '[{"group":"HF Meat","count":1},{"group":"Sugar","count":0.5}]'),
   
  ('Selected/Special', 'Squid, spicy',
   '4 pcs', 25, 81, 8, 10, 1,
   '[{"group":"LF Meat","count":1},{"group":"Sugar","count":2}]'),
   
  ('Selected/Special', 'Squidball',
   '8 pcs', 90, 107, 9, 17, 1,
   '[{"group":"LF Meat","count":1},{"group":"Rice A","count":0.5},{"group":"Sugar","count":1}]'),
   
  ('Selected/Special', 'Tocino, baboy',
   '1 slice', 40, 146, 8, 15, 6,
   '[{"group":"MF Meat","count":1},{"group":"Sugar","count":3}]'),
   
  ('Selected/Special', 'Tocino, baboy, Pampanga',
   '1 slice', 40, 162, 8, 10, 10,
   '[{"group":"HF Meat","count":1},{"group":"Sugar","count":2}]'),

  -- ─── Sugary Products ────────────────────────────────────────────────────────
  ('Selected/Special', 'Candy, Milk Chocolate',
   '3 pcs', 10, 43, 0, 5, 3,
   '[{"group":"Sugar","count":1},{"group":"Fat","count":0.5}]'),
   
  ('Selected/Special', 'Peanut brittle',
   '1 pc', 10, 43, 0, 5, 3,
   '[{"group":"Sugar","count":1},{"group":"Fat","count":0.5}]'),
   
  ('Selected/Special', 'Pili nut candy',
   '1 1/2 Tbsp', 10, 43, 0, 5, 3,
   '[{"group":"Sugar","count":1},{"group":"Fat","count":0.5}]'),
   
  ('Selected/Special', 'Mahareal',
   '1 pc', 10, 43, 0, 5, 3,
   '[{"group":"Sugar","count":1},{"group":"Fat","count":0.5}]');


  INSERT INTO food_exchanges
  (group_name, item_name, measure, weight_g, calories, protein_g, carbs_g, fats_g, exchange_components)
VALUES
  -- ─── Rice and Products (Continued from Image 1) ─────────────────────────────
  ('Selected/Special', 'Oatmeal, instant, raw',
   '5 Tbsp', 30, 131, 2, 23, 3,
   '[{"group":"Rice C","count":1},{"group":"Fat","count":0.5}]'),
   
  ('Selected/Special', 'Thick consistency (Oats, instant + 1 cup water)',
   '3/4 cup', 180, 131, 2, 23, 3,
   '[{"group":"Rice C","count":1},{"group":"Fat","count":0.5}]'),
   
  ('Selected/Special', 'Thick consistency (Oats, instant + 1 1/2 cups water)',
   '1 1/4 cups', 255, 131, 2, 23, 3,
   '[{"group":"Rice C","count":1},{"group":"Fat","count":0.5}]'),
   
  ('Selected/Special', 'Oatmeal, rolled, raw',
   '5 Tbsp', 30, 131, 2, 23, 3,
   '[{"group":"Rice C","count":1},{"group":"Fat","count":0.5}]'),
   
  ('Selected/Special', 'Thick consistency (Oats, rolled + 4 cups water)',
   '3/4 cup', 180, 131, 2, 23, 3,
   '[{"group":"Rice C","count":1},{"group":"Fat","count":0.5}]'),
   
  ('Selected/Special', 'Thin consistency (Oats, rolled + 5 1/2 cups water)',
   '1 2/3 cup', 310, 131, 2, 23, 3,
   '[{"group":"Rice C","count":1},{"group":"Fat","count":0.5}]'),
   
  ('Selected/Special', 'Ogoy-ogoy',
   '6 pcs', 30, 133, 2, 26, 3,
   '[{"group":"Rice B","count":1},{"group":"Fat","count":0.5},{"group":"Sugar","count":0.5}]'),
   
  ('Selected/Special', 'Pan de coco',
   '1 pc', 45, 151, 2, 28, 3,
   '[{"group":"Rice C","count":1},{"group":"Fat","count":0.5},{"group":"Sugar","count":1}]'),
   
  ('Selected/Special', 'Pancake',
   '1 pc', 60, 153, 2, 23, 5,
   '[{"group":"Rice C","count":1},{"group":"Fat","count":1}]'),
   
  ('Selected/Special', 'Pilipit',
   '4 pcs', 30, 145, 2, 23, 5,
   '[{"group":"Rice B","count":1},{"group":"Fat","count":1}]'),
   
  ('Selected/Special', 'Pizza, meat topping',
   '1/8 of 14x10x2 cm', 80, 240, 10, 26, 10,
   '[{"group":"Rice C","count":1},{"group":"HF Meat","count":1},{"group":"Sugar","count":0.5}]'),
   
  ('Selected/Special', 'Popcorn, salted',
   '2 cups', 20, 95, 1, 12, 5,
   '[{"group":"Rice B","count":0.5},{"group":"Fat","count":1}]'),
   
  ('Selected/Special', 'Popcorn, sweetened',
   '1 cup', 20, 83, 1, 14, 3,
   '[{"group":"Rice B","count":0.5},{"group":"Fat","count":0.5},{"group":"Sugar","count":0.5}]'),
   
  ('Selected/Special', 'Potato chips (cheese/plain flavor)',
   '2 cups', 45, 245, 2, 26, 15,
   '[{"group":"Rice B","count":1},{"group":"Fat","count":3},{"group":"Sugar","count":0.5}]'),
   
  ('Selected/Special', 'Pretzel, chocolate coated',
   '10 pcs', 30, 145, 2, 23, 5,
   '[{"group":"Rice B","count":1},{"group":"Fat","count":1}]'),
   
  ('Selected/Special', 'Pretzel, sweetened',
   '10 pcs', 30, 133, 2, 26, 3,
   '[{"group":"Rice B","count":1},{"group":"Fat","count":0.5},{"group":"Sugar","count":0.5}]'),
   
  ('Selected/Special', 'Siopao, pork, regular',
   '1 pc', 130, 383, 14, 46, 15,
   '[{"group":"Rice B","count":2},{"group":"HF Meat","count":1.5}]'),
   
  ('Selected/Special', 'Siopao, pork, small',
   '1 pc', 95, 272, 11, 35, 10,
   '[{"group":"Rice B","count":1.5},{"group":"HF Meat","count":1}]'),
   
  ('Selected/Special', 'Spanish bread',
   '1 pc', 45, 163, 2, 26, 5,
   '[{"group":"Rice C","count":1},{"group":"Fat","count":1},{"group":"Sugar","count":0.5}]'),
   
  ('Selected/Special', 'Tortilla (plain and whole wheat)',
   '1 pc', 40, 123, 2, 23, 3,
   '[{"group":"Rice B","count":1},{"group":"Fat","count":0.5}]'),
   
  ('Selected/Special', 'Turon',
   '1 pc', 50, 125, 2, 26, 3,
   '[{"group":"Rice A","count":1},{"group":"Fat","count":0.5},{"group":"Sugar","count":0.5}]'),
   
  ('Selected/Special', 'Wafer',
   '6 pcs', 35, 168, 2, 23, 8,
   '[{"group":"Rice B","count":1},{"group":"Fat","count":1.5}]'),

  -- ─── Meat, Fish, Poultry and Products (Pork & Shells) ───────────────────────
  ('Selected/Special', 'Pork chop',
   '1 slice', 35, 167, 8, 0, 15,
   '[{"group":"HF Meat","count":1},{"group":"Fat","count":1}]'),
   
  ('Selected/Special', 'Pork, back fat',
   '1 slice', 40, 280, 8, 0, 28,
   '[{"group":"HF Meat","count":1},{"group":"Fat","count":3.5}]'),
   
  ('Selected/Special', 'Pork, buntot',
   '1 slice', 35, 280, 8, 0, 28,
   '[{"group":"HF Meat","count":1},{"group":"Fat","count":3.5}]'),
   
  ('Selected/Special', 'Pork, liempo, mataba',
   '1 slice', 60, 257, 8, 0, 25,
   '[{"group":"HF Meat","count":1},{"group":"Fat","count":3}]'),
   
  ('Selected/Special', 'Pork, paypay',
   '2 slices', 60, 212, 8, 0, 20,
   '[{"group":"HF Meat","count":1},{"group":"Fat","count":2}]'),
   
  ('Selected/Special', 'Pork, tagiliran, laman',
   '1 slice', 40, 280, 8, 0, 28,
   '[{"group":"HF Meat","count":1},{"group":"Fat","count":3.5}]'),

  ('Selected/Special', 'Halaan',
   '1/3 cup, shelled', 75, 51, 8, 3, 1,
   '[{"group":"LF Meat","count":1},{"group":"Sugar","count":0.5}]'),
   
  ('Selected/Special', 'Hipon, puti',
   '8 pcs', 70, 71, 8, 8, 1,
   '[{"group":"LF Meat","count":1},{"group":"Sugar","count":1.5}]'),
   
  ('Selected/Special', 'Kuhol, itim',
   '1/3 cup, shelled', 50, 51, 8, 3, 1,
   '[{"group":"LF Meat","count":1},{"group":"Sugar","count":0.5}]'),
   
  ('Selected/Special', 'Susong pilipit',
   '1/2 cup', 75, 91, 8, 13, 1,
   '[{"group":"LF Meat","count":1},{"group":"Sugar","count":2.5}]'),
   
  ('Selected/Special', 'Tahong',
   '1/2 cup, shelled', 130, 41, 4, 5, 1,
   '[{"group":"LF Meat","count":0.5},{"group":"Sugar","count":1}]'),
   
  ('Selected/Special', 'Talaba, fresh',
   '1/2 cup', 75, 41, 4, 5, 1,
   '[{"group":"LF Meat","count":0.5},{"group":"Sugar","count":1}]'),
   
  ('Selected/Special', 'Tulya',
   '3 cups with shell or 1/2 cups shelled', 75, 81, 8, 10, 1,
   '[{"group":"LF Meat","count":1},{"group":"Sugar","count":2}]'),

  -- ─── Processed Meat / Mixed Products ──────────────────────────────────────────
  ('Selected/Special', 'Anchovy, spicy',
   '1/3 cup', 25, 81, 8, 10, 1,
   '[{"group":"LF Meat","count":1},{"group":"Sugar","count":2}]'),
   
  ('Selected/Special', 'Century egg',
   '1 pc', 50, 106, 8, 5, 6,
   '[{"group":"MF Meat","count":1},{"group":"Sugar","count":1}]'),
   
  ('Selected/Special', 'Cheese, filled',
   '1 slice', 50, 142, 8, 5, 10,
   '[{"group":"HF Meat","count":1},{"group":"Sugar","count":1}]'),
   
  ('Selected/Special', 'Cheese, mozzarella',
   '1 slice', 45, 106, 8, 5, 6,
   '[{"group":"MF Meat","count":1},{"group":"Sugar","count":1}]'),
   
  ('Selected/Special', 'Cheese, native (Kesong puti)',
   '1 1/2 slice', 60, 187, 8, 5, 15,
   '[{"group":"HF Meat","count":1},{"group":"Fat","count":1},{"group":"Sugar","count":1}]'),
   
  ('Selected/Special', 'Cheese spread',
   '1/4 cup', 55, 116, 8, 8, 6,
   '[{"group":"MF Meat","count":1},{"group":"Sugar","count":1.5}]'),
   
  ('Selected/Special', 'Chicken spread',
   '3 Tbsp', 45, 81, 4, 5, 5,
   '[{"group":"HF Meat","count":0.5},{"group":"Sugar","count":1}]'),
   
  ('Selected/Special', 'Dumpling (meat/seafood), fried',
   '3 pcs', 70, 214, 10, 23, 10,
   '[{"group":"HF Meat","count":1},{"group":"Rice A","count":1}]'),
   
  ('Selected/Special', 'Dumpling (meat/seafood), steamed',
   '4 pcs', 90, 178, 10, 23, 6,
   '[{"group":"MF Meat","count":1},{"group":"Rice A","count":1}]'),
   
  ('Selected/Special', 'Embotido',
   '1 slice', 60, 106, 8, 5, 6,
   '[{"group":"MF Meat","count":1},{"group":"Sugar","count":1}]'),
   
  ('Selected/Special', 'Fish ball',
   '17 pcs', 95, 133, 10, 23, 1,
   '[{"group":"LF Meat","count":1},{"group":"Rice A","count":1}]'),
   
  ('Selected/Special', 'Hamburger patty',
   '3 pcs', 75, 213, 9, 12, 15,
   '[{"group":"HF Meat","count":1},{"group":"Fat","count":1},{"group":"Rice A","count":0.5}]'),
   
  ('Selected/Special', 'Hotdog, chicken',
   '1 pc', 70, 132, 8, 3, 10,
   '[{"group":"HF Meat","count":1},{"group":"Sugar","count":0.5}]'),
   
  ('Selected/Special', 'Hotdog, cocktail',
   '5 pcs', 70, 162, 8, 10, 10,
   '[{"group":"HF Meat","count":1},{"group":"Sugar","count":2}]'),
   
  ('Selected/Special', 'Hotdog, jumbo',
   '1 pc', 70, 162, 8, 10, 10,
   '[{"group":"HF Meat","count":1},{"group":"Sugar","count":2}]'),
   
  ('Selected/Special', 'Hotdog, regular',
   '2 pcs', 70, 162, 8, 10, 10,
   '[{"group":"HF Meat","count":1},{"group":"Sugar","count":2}]'),
   
  ('Selected/Special', 'Hotdog, jumbo, with cheese',
   '1 pc', 70, 142, 8, 5, 10,
   '[{"group":"HF Meat","count":1},{"group":"Sugar","count":1}]'),
   
  ('Selected/Special', 'Liver spread',
   '1/4 cup', 65, 116, 8, 8, 6,
   '[{"group":"MF Meat","count":1},{"group":"Sugar","count":1.5}]'),
   
  ('Selected/Special', 'Longanisa, baboy',
   '2 pcs', 60, 213, 9, 12, 15,
   '[{"group":"HF Meat","count":1},{"group":"Fat","count":1},{"group":"Rice A","count":0.5}]'),
   
  ('Selected/Special', 'Longanisa, baboy, Chinese',
   '2 pcs', 80, 436, 13, 12, 38,
   '[{"group":"HF Meat","count":1.5},{"group":"Fat","count":4.5},{"group":"Rice B","count":0.5}]'),
   
  ('Selected/Special', 'Longanisa, manok',
   '2 pcs', 70, 142, 8, 5, 10,
   '[{"group":"HF Meat","count":1},{"group":"Sugar","count":1}]'),
   
  ('Selected/Special', 'Luncheon meat, cnd',
   '2 slices', 55, 167, 8, 0, 15,
   '[{"group":"HF Meat","count":1},{"group":"Fat","count":1}]'),
   
  ('Selected/Special', 'Luncheon meat, chicken, low fat, cnd',
   '2 slices', 55, 61, 8, 5, 1,
   '[{"group":"LF Meat","count":1},{"group":"Sugar","count":1}]'),
   
  ('Selected/Special', 'Luncheon meat, chicken, regular fat, cnd',
   '2 slices', 55, 119, 8, 3, 9,
   '[{"group":"MF Meat","count":1},{"group":"Fat","count":0.5},{"group":"Sugar","count":0.5}]'),
   
  ('Selected/Special', 'Meat loaf',
   '2 slices', 70, 106, 8, 5, 6,
   '[{"group":"MF Meat","count":1},{"group":"Sugar","count":1}]'),
   
  ('Selected/Special', 'Peanut cracker',
   '1/3 cup', 35, 188, 9, 17, 10,
   '[{"group":"HF Meat","count":1},{"group":"Rice A","count":0.5},{"group":"Sugar","count":1}]'),
   
  ('Selected/Special', 'Pork, barbeque',
   '2 pcs or 1/4 cup', 40, 165, 8, 10, 13,
   '[{"group":"HF Meat","count":1},{"group":"Sugar","count":2},{"group":"Fat","count":0.5}]'),
   
  ('Selected/Special', 'Potted meat spread, cnd',
   '1/3 cup', 75, 132, 9, 12, 6,
   '[{"group":"MF Meat","count":1},{"group":"Rice A","count":0.5}]'),
   
  ('Selected/Special', 'Sausage, bologna',
   '3 slices', 80, 132, 8, 3, 10,
   '[{"group":"HF Meat","count":1},{"group":"Sugar","count":0.5}]'),
   
  ('Selected/Special', 'Sausage, chorizo, bilbao style',
   '2 pcs', 50, 212, 8, 0, 20,
   '[{"group":"HF Meat","count":1},{"group":"Fat","count":2}]'),
   
  ('Selected/Special', 'Sausage, mortadella',
   '3 slices', 80, 210, 8, 5, 18,
   '[{"group":"HF Meat","count":1},{"group":"Fat","count":1.5},{"group":"Sugar","count":1}]'),
   
  ('Selected/Special', 'Sausage, Vienna',
   '4 pcs', 80, 132, 8, 3, 10,
   '[{"group":"HF Meat","count":1},{"group":"Sugar","count":0.5}]'),
   
  ('Selected/Special', 'Squid, spicy',
   '4 pcs', 25, 81, 8, 10, 1,
   '[{"group":"LF Meat","count":1},{"group":"Sugar","count":2}]'),
   
  ('Selected/Special', 'Squidball',
   '8 pcs', 90, 107, 9, 17, 1,
   '[{"group":"LF Meat","count":1},{"group":"Rice A","count":0.5},{"group":"Sugar","count":1}]'),
   
  ('Selected/Special', 'Tocino, baboy',
   '1 slice', 40, 146, 8, 15, 6,
   '[{"group":"MF Meat","count":1},{"group":"Sugar","count":3}]'),
   
  ('Selected/Special', 'Tocino, baboy, Pampanga',
   '1 slice', 40, 162, 8, 10, 10,
   '[{"group":"HF Meat","count":1},{"group":"Sugar","count":2}]'),

  -- ─── Sugary Products ────────────────────────────────────────────────────────
  ('Selected/Special', 'Candy, Milk Chocolate',
   '3 pcs', 10, 43, 0, 5, 3,
   '[{"group":"Sugar","count":1},{"group":"Fat","count":0.5}]'),
   
  ('Selected/Special', 'Peanut brittle',
   '1 pc', 10, 43, 0, 5, 3,
   '[{"group":"Sugar","count":1},{"group":"Fat","count":0.5}]'),
   
  ('Selected/Special', 'Pili nut candy',
   '1 1/2 Tbsp', 10, 43, 0, 5, 3,
   '[{"group":"Sugar","count":1},{"group":"Fat","count":0.5}]'),
   
  ('Selected/Special', 'Mahareal',
   '1 pc', 10, 43, 0, 5, 3,
   '[{"group":"Sugar","count":1},{"group":"Fat","count":0.5}]');

INSERT INTO food_exchanges
  (group_name, item_name, measure, weight_g, calories, protein_g, carbs_g, fats_g, exchange_components)
VALUES
  -- ─── Nuts, Beans and Seeds ──────────────────────────────────────────────────
  ('Selected/Special', 'Almond nuts, with or without skin, roasted, salted',
   '34 pcs or 1/4 cup', 40, 242, 8, 8, 20,
   '[{"group":"HF Meat","count":1},{"group":"Fat","count":2},{"group":"Sugar","count":1.5}]'),

  ('Selected/Special', 'Cashew nut, roasted',
   '1/3 cup', 40, 232, 8, 5, 20,
   '[{"group":"HF Meat","count":1},{"group":"Fat","count":2},{"group":"Sugar","count":1}]'),

  ('Selected/Special', 'Cow pea seeds (paayap, buto)',
   '1/2 cup', 75, 133, 10, 23, 1,
   '[{"group":"LF Meat","count":1},{"group":"Rice A","count":1}]'),

  ('Selected/Special', 'Garbansos, tuyo',
   '1/2 cup', 75, 123, 6, 26, 1,
   '[{"group":"LF Meat","count":0.5},{"group":"Rice A","count":1},{"group":"Sugar","count":0.5}]'),

  ('Selected/Special', 'Hazelnut, with or without skin, raw, unsalted',
   '1/3 cup', 55, 357, 8, 3, 35,
   '[{"group":"HF Meat","count":1},{"group":"Fat","count":5},{"group":"Sugar","count":0.5}]'),

  ('Selected/Special', 'Kidney/Snap bean seed, white, dried',
   '1/3 cup', 75, 87, 5, 17, 1,
   '[{"group":"LF Meat","count":0.5},{"group":"Rice A","count":0.5},{"group":"Sugar","count":1}]'),

  ('Selected/Special', 'Lentils, mature seeds',
   '1 cup', 160, 149, 10, 23, 1,
   '[{"group":"LF Meat","count":1},{"group":"Rice C","count":1}]'),

  ('Selected/Special', 'Lima beans, seeds, dried',
   '1/2 cup', 75, 107, 9, 17, 1,
   '[{"group":"LF Meat","count":1},{"group":"Rice A","count":0.5},{"group":"Sugar","count":1}]'),

  ('Selected/Special', 'Macadamia nuts, roasted, salted',
   '1/3 cup', 45, 331, 4, 0, 35,
   '[{"group":"HF Meat","count":0.5},{"group":"Fat","count":6}]'),

  ('Selected/Special', 'Mixed nuts, dried fruit and seeds (trail mix), with peanuts',
   '1/2 cup', 70, 324, 10, 28, 20,
   '[{"group":"HF Meat","count":1},{"group":"Rice A","count":1},{"group":"Fat","count":2},{"group":"Sugar","count":1}]'),

  ('Selected/Special', 'Mixed nuts, peanut and 3 more other nuts, salted',
   '1/3 cup', 45, 290, 8, 3, 28,
   '[{"group":"HF Meat","count":1},{"group":"Fat","count":3.5},{"group":"Sugar","count":0.5}]'),

  ('Selected/Special', 'Munggo (berde, dilaw, pula)',
   '1/2 cup', 75, 87, 9, 12, 1,
   '[{"group":"LF Meat","count":1},{"group":"Rice A","count":0.5}]'),

  ('Selected/Special', 'Peanut with shell, boiled',
   '6 Tbsp', 60, 187, 8, 5, 15,
   '[{"group":"HF Meat","count":1},{"group":"Fat","count":1},{"group":"Sugar","count":1}]'),

  ('Selected/Special', 'Pecan nut, raw, unsalted',
   '1/3 cup', 40, 286, 4, 0, 30,
   '[{"group":"HF Meat","count":0.5},{"group":"Fat","count":5}]'),

  ('Selected/Special', 'Pigeon pea seed, dried',
   '1/2 cup', 75, 77, 5, 14, 1,
   '[{"group":"LF Meat","count":0.5},{"group":"Rice A","count":0.5},{"group":"Sugar","count":0.5}]'),

  ('Selected/Special', 'Pistachio nut, roasted, salted',
   '1/4 cup', 40, 232, 8, 5, 20,
   '[{"group":"HF Meat","count":1},{"group":"Fat","count":2},{"group":"Sugar","count":1}]'),

  ('Selected/Special', 'Pumpkin seed, hulled and dried, unsalted',
   '1/4 cup shelled or 1 cup with shell', 25, 78, 0, 5, 8,
   '[{"group":"Fat","count":1.5},{"group":"Sugar","count":1}]'),

  ('Selected/Special', 'Soy bean seed, black, dried',
   '1/2 cup', 75, 152, 9, 17, 6,
   '[{"group":"MF Meat","count":1},{"group":"Rice A","count":0.5},{"group":"Sugar","count":1}]'),

  ('Selected/Special', 'Soy bean seed, yellow, dried',
   '1/2 cup', 75, 178, 10, 23, 6,
   '[{"group":"MF Meat","count":1},{"group":"Rice A","count":1}]'),

  ('Selected/Special', 'Sunflower seed, unsalted',
   '1/4 cup', 30, 167, 8, 0, 15,
   '[{"group":"HF Meat","count":1},{"group":"Fat","count":1}]'),

  ('Selected/Special', 'Taho, plain',
   '1/2 cup', 130, 41, 4, 5, 1,
   '[{"group":"LF Meat","count":0.5},{"group":"Sugar","count":1}]'),

  ('Selected/Special', 'Walnut, raw, unsalted',
   '1/2 cup', 55, 380, 8, 3, 38,
   '[{"group":"HF Meat","count":1},{"group":"Fat","count":5.5},{"group":"Sugar","count":0.5}]'),

  ('Selected/Special', 'Watermelon seed kernel, dried',
   '1/3 cup', 30, 177, 8, 3, 15,
   '[{"group":"HF Meat","count":1},{"group":"Fat","count":1},{"group":"Sugar","count":0.5}]');


INSERT INTO food_exchanges
  (group_name, item_name, measure, weight_g, calories, protein_g, carbs_g, fats_g, exchange_components)
VALUES
  -- ─── Fruit-Flavored Drink (Concentrate) ─────────────────────────────────────
  ('Beverage', 'Calamansi (Concentrate)', '2 tsp', 10, 20, 0, 5, 0, '[{"group":"Sugar","count":1}]'),
  ('Beverage', 'Grape (Concentrate)', '2 tsp', 10, 20, 0, 5, 0, '[{"group":"Sugar","count":1}]'),
  ('Beverage', 'Grapefruit (Concentrate)', '2 tsp', 10, 20, 0, 5, 0, '[{"group":"Sugar","count":1}]'),
  ('Beverage', 'Guyabano (Concentrate)', '4 tsp', 20, 20, 0, 5, 0, '[{"group":"Sugar","count":1}]'),
  ('Beverage', 'Mango (Concentrate)', '5 tsp', 35, 20, 0, 5, 0, '[{"group":"Sugar","count":1}]'),
  ('Beverage', 'Orange (Concentrate)', '2 tsp', 10, 20, 0, 5, 0, '[{"group":"Sugar","count":1}]'),
  ('Beverage', 'Strawberry (Concentrate)', '2 tsp', 10, 30, 0, 8, 0, '[{"group":"Sugar","count":1.5}]'),
  ('Beverage', 'Powder (all flavors)', '1 tsp', 5, 20, 0, 5, 0, '[{"group":"Sugar","count":1}]'),

  -- ─── Fruit-Flavored Drink (Tetrabrick/polyfoil/bottled) ─────────────────────
  ('Beverage', 'Apple, Fruit-flavored tea, Grapes, Mango, Melon, Orange, Pineapple, Strawberry (Tetrabrick/bottled)', '1 tetrabrick/bottle', 235, 110, 0, 28, 0, '[{"group":"Sugar","count":5.5}]'),
  ('Beverage', 'Apple, Fruit-flavored tea, Grapes, Mango, Melon, Orange, Pineapple, Strawberry (Tetrabrick/bottled)', '1 tetrabrick/bottle', 250, 120, 0, 30, 0, '[{"group":"Sugar","count":6}]'),
  ('Beverage', 'Apple, Fruit-flavored tea, Grapes, Mango, Melon, Orange, Pineapple, Strawberry (Tetrabrick/bottled)', '1 tetrabrick/bottle', 350, 180, 0, 45, 0, '[{"group":"Sugar","count":9}]'),

  -- ─── Fruit-Flavored Drink (Canned) ──────────────────────────────────────────
  ('Beverage', 'Apple (Canned)', '1 can', 163, 100, 0, 25, 0, '[{"group":"Sugar","count":5}]'),
  ('Beverage', 'Orange (Canned)', '1 can', 240, 110, 0, 28, 0, '[{"group":"Sugar","count":5.5}]'),
  ('Beverage', 'Pineapple and Grapefruit (Canned)', '1 can', 240, 150, 0, 35, 0, '[{"group":"Sugar","count":7}]'),
  ('Beverage', 'Pineapple (Canned)', '1 can', 240, 150, 0, 35, 0, '[{"group":"Sugar","count":7}]'),

  -- ─── Soda/softdrinks ────────────────────────────────────────────────────────
  ('Beverage', 'Cola (Soda/softdrinks)', '1 bottle', 250, 100, 0, 25, 0, '[{"group":"Sugar","count":5}]'),
  ('Beverage', 'Lemon-lime (Soda/softdrinks)', '1 bottle', 250, 100, 0, 25, 0, '[{"group":"Sugar","count":5}]'),
  ('Beverage', 'Orange (Soda/softdrinks)', '1 bottle', 250, 120, 0, 30, 0, '[{"group":"Sugar","count":6}]'),
  ('Beverage', 'Rootbeer (Soda/softdrinks)', '1 bottle', 250, 100, 0, 25, 0, '[{"group":"Sugar","count":5}]'),

  -- ─── Flavored Milk Drink (ready to drink) & Yogurt ──────────────────────────
  ('Beverage', 'Banana (Flavored Milk Drink)', '1 ttb', 200, 153, 5, 22, 5, NULL),
  ('Beverage', 'Chocolate (Flavored Milk Drink)', '1 ttb', 250, 193, 8, 29, 5, NULL),
  ('Beverage', 'Coffee, iced, mocha', '1 can', 250, 150, 4, 29, 2, NULL),
  ('Beverage', 'Coffee, sweetened', '1 can', 250, 175, 5, 32, 3, NULL),
  ('Beverage', 'Fruit-flavored yogurt drink', '1 ttb', 180, 159, 4, 29, 3, NULL),
  ('Beverage', 'Strawberry (Flavored Milk Drink)', '1 ttb', 250, 163, 7, 27, 3, NULL),
  ('Beverage', 'Berries, Fruit salad, Mango bits (Fruit Flavored Yogurt)', '1/2 cup', 125, 116, 5, 15, 4, NULL),

  -- ─── Milk Alternatives ──────────────────────────────────────────────────────
  ('Beverage', 'Almond milk, sweetened, vanilla flavor', '1 glass', 250, 91, 1, 15, 3, NULL),
  ('Beverage', 'Almond milk, unsweetened', '1 glass', 250, 34, 1, 3, 2, NULL),
  ('Beverage', 'Almond milk, choco', '1 glass', 250, 123, 2, 22, 3, NULL),
  ('Beverage', 'Rice Milk, unsweetened', '1 glass', 250, 110, 1, 22, 2, NULL),
  ('Beverage', 'Soybean milk drink', '1 bottle', 330, 163, 9, 25, 3, NULL),
  ('Beverage', 'Soybean milk drink, choc-flavor', '1 bottle', 330, 241, 7, 51, 1, NULL),

  -- ─── Probiotic Drinks ───────────────────────────────────────────────────────
  ('Beverage', 'Probiotic Drink, Regular', '1 bottle', 80, 56, 1, 13, 0, NULL),
  ('Beverage', 'Probiotic Drink, Light/non-fat', '1 bottle', 80, 28, 1, 6, 0, NULL),

  -- ─── Powdered Drink ─────────────────────────────────────────────────────────
  ('Beverage', 'Cocoa, powder (local, imported)', '1 Tbsp', 5, 21, 1, 2, 1, NULL),
  ('Beverage', 'Choc-flavor food milk, powder', '4 Tbsp', 25, 93, 5, 16, 1, NULL),
  ('Beverage', 'Choc-flavor, energy drink, fortified (granules/powder)', '4 Tbsp', 25, 98, 3, 17, 2, NULL),
  ('Beverage', 'Coffee, creamer and sugar (3-in-1)', '1 packet', 28, 108, 1, 26, 0, NULL),
  ('Beverage', 'Milk Tea (Powdered)', '1 packet', 12, 48, 1, 11, 0, NULL),

  -- ─── Cereal Drink ───────────────────────────────────────────────────────────
  ('Beverage', 'Cereal Drink, Chocolate, sweet corn, vanilla', '1 bottle', 250, 192, 8, 31, 4, NULL),
  ('Beverage', 'Cereal Drink, Chocolate, sweet corn, vanilla', '1 bottle', 280, 204, 9, 33, 4, NULL),

  -- ─── Sports Drink ───────────────────────────────────────────────────────────
  ('Beverage', 'Sports Drink (ready to drink)', '1 bottle', 350, 77, 0, 20, 0, NULL);
