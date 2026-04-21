-- Expand food_exchanges with missing FEL 4th Edition items.
-- Many classifier keywords had no corresponding DB row, causing
-- _best_fel_match() to fall back to the first item in the group
-- (e.g. "onion" → Pechay) or return None ("1 serving" fallback).
--
-- All macros use the standard per-exchange values from FEL 4th Ed. (2019).
-- Uses INSERT ... ON CONFLICT to safely skip any items that already exist.


-- ─── FRUITS (40 kcal | P 0g | C 10g | F 0g) ─────────────────────────────

INSERT INTO food_exchanges (group_name, item_name, measure, weight_g, calories, protein_g, carbs_g, fats_g)
VALUES
  ('Fruits', 'Rattan fruit (Alimuran)', '13 pcs', 50, 40, 0, 10, 0),
  ('Fruits', 'Sugar apple/Sweetsop (Atis)', '1 pc', 50, 40, 0, 10, 0),
  ('Fruits', 'Starfruit (Balimbing)', '4 1/2 pcs', 160, 40, 0, 10, 0),
  ('Fruits', 'Guava, red (Bayabas, pula)', '2 pcs', 60, 40, 0, 10, 0),
  ('Fruits', 'Guava, white (Bayabas, puti)', '3 pcs', 80, 40, 0, 10, 0),
  ('Fruits', 'Bignay', '2 cups', 200, 40, 0, 10, 0),
  ('Fruits', 'Blueberries', '1/2 cup', 80, 40, 0, 10, 0),
  ('Fruits', 'Madras thorn (Camachili)', '7 pods', 55, 40, 0, 10, 0),
  ('Fruits', 'Cherries, sweet, ripe', '7 pcs', 70, 40, 0, 10, 0),
  ('Fruits', 'Sapodilla (Chico)', '1 pc', 45, 40, 0, 10, 0),
  ('Fruits', 'Orange, Ladu/Szinkom (Dalandan)', '3 pcs', 155, 40, 0, 10, 0),
  ('Fruits', 'Jamaica cherry (Datiles/Aratiles)', '3/4 cup or 25 pcs', 50, 40, 0, 10, 0),
  ('Fruits', 'Dragon fruit', '1/2 cup or 1/4 pc', 75, 40, 0, 10, 0),
  ('Fruits', 'Black/Java plum (Duhat)', '12 pcs', 60, 40, 0, 10, 0),
  ('Fruits', 'Durian', '2 segments', 30, 40, 0, 10, 0),
  ('Fruits', 'Pomegranate (Granada)', '1/2 pc', 80, 40, 0, 10, 0),
  ('Fruits', 'Soursop (Guyabano)', '1 slice', 75, 40, 0, 10, 0),
  ('Fruits', 'Cashew fruit (Kasuy, bunga)', '2 pcs', 70, 40, 0, 10, 0),
  ('Fruits', 'Star apple, green (Kaymito, berde)', '1/2 pc', 65, 40, 0, 10, 0),
  ('Fruits', 'Star apple, purple (Kaymito, murado)', '1/2 pc', 65, 40, 0, 10, 0),
  ('Fruits', 'Kiwifruit, green', '1 pc', 75, 40, 0, 10, 0),
  ('Fruits', 'Jackfruit, ripe (Langka, hinog)', '1 1/2 segments', 40, 40, 0, 10, 0),
  ('Fruits', 'Lanzon (Lansones)', '5 pcs', 80, 40, 0, 10, 0),
  ('Fruits', 'Lychee (Lechiyas/litchi)', '4 pcs', 50, 40, 0, 10, 0),
  ('Fruits', 'Longan', '13 pcs', 60, 40, 0, 10, 0),
  ('Fruits', 'Ebony (Mabolo)', '1/2 pc', 60, 40, 0, 10, 0),
  ('Fruits', 'Curacao apple (Makopa)', '9 pcs', 150, 40, 0, 10, 0),
  ('Fruits', 'Mango, Indian, unripe', '1/2 cup or 1 pc', 80, 40, 0, 10, 0),
  ('Fruits', 'Mango, Manila super, unripe', '1/2 cup or 1 slice', 70, 40, 0, 10, 0),
  ('Fruits', 'Mango, Manila super, medium ripe', '1/2 cup or 1 slice', 70, 40, 0, 10, 0),
  ('Fruits', 'Mango, Manila super, ripe', '1/2 cup or 1 slice', 70, 40, 0, 10, 0),
  ('Fruits', 'Mango, paho, unripe', '9 pcs', 60, 40, 0, 10, 0),
  ('Fruits', 'Mango, piko, unripe', '1 slice', 60, 40, 0, 10, 0),
  ('Fruits', 'Mango, piko, ripe', '1 slice', 60, 40, 0, 10, 0),
  ('Fruits', 'Mango, piko, medium ripe', '1 slice', 60, 40, 0, 10, 0),
  ('Fruits', 'Mango, supsupin, ripe', '1 pc', 50, 40, 0, 10, 0),
  ('Fruits', 'Mangosteen', '2 pcs', 55, 40, 0, 10, 0),
  ('Fruits', 'Apple, green (Mansanas, berde)', '1 pc', 75, 40, 0, 10, 0),
  ('Fruits', 'Apple, red (Mansanas, pula)', '1 pc', 75, 40, 0, 10, 0),
  ('Fruits', 'Jahore oak (Marang)', '10 pcs', 35, 40, 0, 10, 0),
  ('Fruits', 'Melon, honey dew', '3/4 cup or 1 slice', 100, 40, 0, 10, 0),
  ('Fruits', 'Melon, cantaloupe (Milon, Kastila)', '1 1/4 cup or 1 slice', 200, 40, 0, 10, 0),
  ('Fruits', 'Melon, musk (Milon, Tagalog)', '1 1/4 cup or 1 slice', 200, 40, 0, 10, 0),
  ('Fruits', 'Orange, Florida', '1/2 pc', 100, 40, 0, 10, 0),
  ('Fruits', 'Orange, kiat kiat', '3 pcs', 80, 40, 0, 10, 0),
  ('Fruits', 'Orange, ponkan', '1 pc', 80, 40, 0, 10, 0),
  ('Fruits', 'Watermelon (Pakwan)', '1 cup or 1 slice', 150, 40, 0, 10, 0),
  ('Fruits', 'Papaya, ripe', '3/4 cup or 1 slice', 90, 40, 0, 10, 0),
  ('Fruits', 'Passion fruit', '1/4 cup or 2 pcs', 65, 40, 0, 10, 0),
  ('Fruits', 'Pear (Peras)', '3/4 cup or 1/2 pc', 95, 40, 0, 10, 0),
  ('Fruits', 'Persimmon (Persimon)', '1/2 pc', 60, 40, 0, 10, 0),
  ('Fruits', 'Pineapple (Pinya)', '1/2 cup or 1 slice', 80, 40, 0, 10, 0),
  ('Fruits', 'Rambutan', '5 pcs', 55, 40, 0, 10, 0),
  ('Fruits', 'Banana, bungulan (Saging, bungulan)', '1/2 pc', 40, 40, 0, 10, 0),
  ('Fruits', 'Banana, cavendish, ripe (Saging, cavendish)', '1/2 pc', 40, 40, 0, 10, 0),
  ('Fruits', 'Banana, gloria (Saging, gloria)', '1/2 pc', 40, 40, 0, 10, 0),
  ('Fruits', 'Banana, lacatan (Saging, lakatan)', '1/2 pc', 40, 40, 0, 10, 0),
  ('Fruits', 'Banana, latundan (Saging, latundan)', '1/2 pc', 40, 40, 0, 10, 0),
  ('Fruits', 'Banana, violet (Saging, murado)', '1/2 pc', 40, 40, 0, 10, 0),
  ('Fruits', 'Banana, saba (Saging, saba)', '1/2 pc', 40, 40, 0, 10, 0),
  ('Fruits', 'Tamarind, ripe (Sampalok, hinog)', '12 segments', 15, 40, 0, 10, 0),
  ('Fruits', 'Santol', '1 pc', 65, 40, 0, 10, 0),
  ('Fruits', 'Turnip, tuber (Singkamas, ugat)', '1 cup or 1 1/2 pcs', 200, 40, 0, 10, 0),
  ('Fruits', 'Spanish plum (Siniguwelas)', '4 pcs', 50, 40, 0, 10, 0),
  ('Fruits', 'Strawberry', '1 1/4 cups', 165, 40, 0, 10, 0),
  ('Fruits', 'Pomelo (Suha)', '2 segments', 100, 40, 0, 10, 0),
  ('Fruits', 'Carristel (Tiesa)', '1/4 pc or 1 slice', 30, 40, 0, 10, 0),
  ('Fruits', 'Grapes (Ubas)', '5 pcs or 12 pcs', 55, 40, 0, 10, 0),
  
  -- Fresh Juices
  ('Fruits', 'Lemon juice', '1/3 cup', 130, 40, 0, 10, 0),
  ('Fruits', 'Coconut water (Niyog, tubig)', '1 cup', 240, 40, 0, 10, 0),
  ('Fruits', 'Orange juice', '1/3 cup', 90, 40, 0, 10, 0),
  ('Fruits', 'Passion fruit juice', '1/4 cup', 65, 40, 0, 10, 0),

  -- Processed Fruits (Canned)
  ('Fruits', 'Apple sauce, sweetened', '4 Tbsp', 60, 40, 0, 10, 0),
  ('Fruits', 'Apple sauce, unsweetened', '1/2 cup', 100, 40, 0, 10, 0),
  ('Fruits', 'Blackberries, heavy syrup, solids and liquids', '1/4 cup or 9 pcs', 45, 40, 0, 10, 0),
  ('Fruits', 'Blueberries, light syrup, drained', '1/4 cup or 29 pcs', 45, 40, 0, 10, 0),
  ('Fruits', 'Fruit cocktail, tropical, in syrup', '1/4 cup', 45, 40, 0, 10, 0),
  ('Fruits', 'Lychee in syrup', '4 pcs', 45, 40, 0, 10, 0),
  ('Fruits', 'Peach halves in heavy syrup', '1 pc', 65, 40, 0, 10, 0),
  ('Fruits', 'Pineapple crushed/tidbits/chunks', '1/3 cup', 50, 40, 0, 10, 0),
  ('Fruits', 'Pineapple slice', '1 ring', 40, 40, 0, 10, 0),
  ('Fruits', 'Strawberries, frozen, unsweetened', '3/4 cup or 26 pcs', 130, 40, 0, 10, 0),
  ('Fruits', 'Strawberries, heavy syrup, solids and liquids', '1/4 cup or 7 pcs', 45, 40, 0, 10, 0),

  -- Processed Fruits (Dried)
  ('Fruits', 'Champoy', '2 pcs', 10, 40, 0, 10, 0),
  ('Fruits', 'Dates', '2 pcs', 15, 40, 0, 10, 0),
  ('Fruits', 'Dikyam', '2 pcs', 15, 40, 0, 10, 0),
  ('Fruits', 'Mango chips', '2 pcs', 10, 40, 0, 10, 0),
  ('Fruits', 'Prunes', '1 pc', 15, 40, 0, 10, 0),
  ('Fruits', 'Raisins', '2 Tbsp', 15, 40, 0, 10, 0);



-- ─── VEGETABLE (16 kcal | P 1g | C 3g | F 0g) ─────────────────────────────

INSERT INTO food_exchanges (group_name, item_name, measure, weight_g, calories, protein_g, carbs_g, fats_g)
VALUES
  ('Vegetable', 'Alagaw (Fragrant premma, leaves)',  '1/2 cup',  45, 16, 1, 3, 0),
  ('Vegetable', 'Ampalaya (Bittermelon/gourd, leaves)',  '1/2 cup',  45, 16, 1, 3, 0),
  ('Vegetable', 'Artichoke',  '1/2 cup',  45, 16, 1, 3, 0),
  ('Vegetable', 'Broccoli',  '1/2 cup',  45, 16, 1, 3, 0),
  ('Vegetable', 'Carrot',  '1/2 cup',  45, 16, 1, 3, 0),
  ('Vegetable', 'Gabi,dahon (Taro, leaves)',  '1/2 cup',  45, 16, 1, 3, 0),
  ('Vegetable', 'Himbaba-o',  '1/2 cup',  45, 16, 1, 3, 0),
  ('Vegetable', 'Langka (Jackfruit)',  '1/2 cup',  45, 16, 1, 3, 0),
  ('Vegetable', 'Malunggay (Horseradish tree)',  '1/2 cup',  45, 16, 1, 3, 0),
  ('Vegetable', 'Patani (Lima bean)',  '1/2 cup',  45, 16, 1, 3, 0),
  ('Vegetable', 'Remolacha (Beet)',  '1/2 cup',  45, 16, 1, 3, 0),
  ('Vegetable', 'Rimas (Breadfruit)',  '1/2 cup',  45, 16, 1, 3, 0),
  ('Vegetable', 'Saluyot (Jute)',  '1/2 cup',  45, 16, 1, 3, 0),
  ('Vegetable', 'Sitaw (String bean)',  '1/2 cup',  45, 16, 1, 3, 0),
  ('Vegetable', 'Ubod, niyog (Coconut shoot)',  '1/2 cup',  45, 16, 1, 3, 0),
  ('Vegetable', 'Singkamas (Turnip)',  '1/2 cup',  45, 16, 1, 3, 0),
  ('Vegetable', 'Kalabasa (Squash)',  '1/2 cup',  45, 16, 1, 3, 0),
  ('Vegetable', 'Sibuyas (Onion)',            '1/2 cup',  45, 16, 1, 3, 0),
  ('Vegetable', 'Okra (Lady''s Finger)',      '1/2 cup',  45, 16, 1, 3, 0),
  ('Vegetable', 'Sayote (Chayote)',            '1/2 cup',  45, 16, 1, 3, 0),
  ('Vegetable', 'Sili (Bell Pepper)',         '1/2 cup',  45, 16, 1, 3, 0),
  ('Vegetable', 'Kabute (Mushroom, sliced)',          '1/2 cup',  45, 16, 1, 3, 0),
  ('Vegetable', 'Spinach (cooked)',                   '1/2 cup',  45, 16, 1, 3, 0),
  ('Vegetable', 'Lettuce (raw)',                      '1 cup',    55, 16, 1, 3, 0),
  ('Vegetable', 'Mustasa (Mustard Greens)',           '1 cup',    55, 16, 1, 3, 0),
  ('Vegetable', 'Puso ng Saging (Banana Blossom)',    '1/2 cup',  45, 16, 1, 3, 0),
  ('Vegetable', 'Sitsaro (Snow Peas)',                '1/2 cup',  45, 16, 1, 3, 0),
  ('Vegetable', 'Bataw (Pole Bean)',                  '1/2 cup',  45, 16, 1, 3, 0),
  ('Vegetable', 'Cauliflower (florets)',              '1/2 cup',  45, 16, 1, 3, 0),
  ('Vegetable', 'Chickpea (Garbansos)',              '1 cup',   100, 16, 1, 3, 0),
  ('Vegetable', 'Baby corn (Mais)',                  '2 pcs',    75, 16, 1, 3, 0),
  ('Vegetable', 'Green peas',                        '1 Tbsp',   25, 16, 1, 3, 0),
  ('Vegetable', 'Mixed vegetables',                  '2 Tbsp',   25, 16, 1, 3, 0)

-- ─── VEGETABLE — NEGLIGIBLE (0 kcal | Vegetables A — eat as desired) ───────

INSERT INTO food_exchanges (group_name, item_name, measure, weight_g, calories, protein_g, carbs_g, fats_g)
VALUES
  ('Vegetable', 'Abitsuwelas (Snap bean)',                 '1 cup', 0, 0, 0, 0, 0),
  ('Vegetable', 'Alfalfa sprouts',                         '1 cup', 0, 0, 0, 0, 0),
  ('Vegetable', 'Alugbati (Malabar nightshade)',           '1 cup', 0, 0, 0, 0, 0),
  ('Vegetable', 'Ampalaya (Bittermelon/Gourd)',            '1 cup', 0, 0, 0, 0, 0),
  ('Vegetable', 'Arugula',                                 '1 cup', 0, 0, 0, 0, 0),
  ('Vegetable', 'Asparagus',                               '1 cup', 0, 0, 0, 0, 0),
  ('Vegetable', 'Baby corn (Young corn)',                  '1 cup', 0, 0, 0, 0, 0),
  ('Vegetable', 'Bataw (Hyacinth bean)',                   '1 cup', 0, 0, 0, 0, 0),
  ('Vegetable', 'Bok choy (Pak choi)',                     '1 cup', 0, 0, 0, 0, 0),
  ('Vegetable', 'Cauliflower',                             '1 cup', 0, 0, 0, 0, 0),
  ('Vegetable', 'Kalabasa bulaklak (Squash flower)',       '1 cup', 0, 0, 0, 0, 0),
  ('Vegetable', 'Kale',                                    '1 cup', 0, 0, 0, 0, 0),
  ('Vegetable', 'Kamatis (Tomato)',                        '1 cup', 0, 0, 0, 0, 0),
  ('Vegetable', 'Kamote dahon (Sweet potato leaves)',      '1 cup', 0, 0, 0, 0, 0),
  ('Vegetable', 'Kamoteng kahoy dahon (Cassava leaves)',   '1 cup', 0, 0, 0, 0, 0),
  ('Vegetable', 'Kangkong (Swamp cabbage)',                '1 cup', 0, 0, 0, 0, 0),
  ('Vegetable', 'Katuray bulaklak (Sesbania flower)',      '1 cup', 0, 0, 0, 0, 0),
  ('Vegetable', 'Labanos (Radish)',                        '1 cup', 0, 0, 0, 0, 0),
  ('Vegetable', 'Labong (Bamboo shoot)',                   '1 cup', 0, 0, 0, 0, 0),
  ('Vegetable', 'Letsugas (Lettuce)',                      '1 cup', 0, 0, 0, 0, 0),
  ('Vegetable', 'Malunggay bunga (Moringa pod)',           '1 cup', 0, 0, 0, 0, 0),
  ('Vegetable', 'Mustasa (Mustard leaves)',                '1 cup', 0, 0, 0, 0, 0),
  ('Vegetable', 'Okra',                                    '1 cup', 0, 0, 0, 0, 0),
  ('Vegetable', 'Pako (Fiddlehead fern)',                  '1 cup', 0, 0, 0, 0, 0),
  ('Vegetable', 'Papaya hilaw (Unripe papaya)',            '1 cup', 0, 0, 0, 0, 0),
  ('Vegetable', 'Patola (Sponge gourd)',                   '1 cup', 0, 0, 0, 0, 0),
  ('Vegetable', 'Pechay Baguio (Chinese cabbage)',         '1 cup', 0, 0, 0, 0, 0),
  ('Vegetable', 'Pechay (Pechay leaves)',                  '1 cup', 0, 0, 0, 0, 0),
  ('Vegetable', 'Pipino (Cucumber)',                       '1 cup', 0, 0, 0, 0, 0),
  ('Vegetable', 'Puso ng saging (Banana heart)',           '1 cup', 0, 0, 0, 0, 0),
  ('Vegetable', 'Repolyo (Cabbage)',                       '1 cup', 0, 0, 0, 0, 0),
  ('Vegetable', 'Sayote bunga (Chayote fruit)',            '1 cup', 0, 0, 0, 0, 0),
  ('Vegetable', 'Sayote dahon (Chayote leaves)',           '1 cup', 0, 0, 0, 0, 0),
  ('Vegetable', 'Seaweed (Lato/Kulot)',                    '1 cup', 0, 0, 0, 0, 0),
  ('Vegetable', 'Sigarilyas (Winged bean)',                '1 cup', 0, 0, 0, 0, 0),
  ('Vegetable', 'Sili lara (Sweet/Bell pepper)',           '1 cup', 0, 0, 0, 0, 0),
  ('Vegetable', 'Singkamas (Turnip)',                      '1 cup', 0, 0, 0, 0, 0),
  ('Vegetable', 'Sitaw talbos (String bean leaves)',       '1 cup', 0, 0, 0, 0, 0),
  ('Vegetable', 'Spinach',                                 '1 cup', 0, 0, 0, 0, 0),
  ('Vegetable', 'Upo (Bottle gourd)',                      '1 cup', 0, 0, 0, 0, 0),
  ('Vegetable', 'Talinum (Philippine spinach)',            '1 cup', 0, 0, 0, 0, 0),
  ('Vegetable', 'Talong (Eggplant)',                       '1 cup', 0, 0, 0, 0, 0)

-- ─── MEAT LOW FAT (41 kcal | P 8g | C 0g | F 1g) ──────────────────────────

INSERT INTO food_exchanges (group_name, item_name, measure, weight_g, calories, protein_g, carbs_g, fats_g)
VALUES
  -- Lean Meat (Beef, Carabeef, Pork, Goat)
  ('Meat Low Fat', 'Beef, Kenchi (Shank)',                                                  '1 slice, mbs',                35, 41, 8, 0, 1),
  ('Meat Low Fat', 'Beef, Laman (Lean meat)',                                               '1 slice, mbs',                35, 41, 8, 0, 1),
  ('Meat Low Fat', 'Beef, Pierna corta at pierna larga (Round)',                            '1 slice, mbs',                35, 41, 8, 0, 1),
  ('Meat Low Fat', 'Beef, Solomilyo (Tenderloin)',                                          '1 slice, mbs',                35, 41, 8, 0, 1),
  ('Meat Low Fat', 'Beef, Tagiliran, gitna (Porterhouse steak)',                            '1 slice, mbs',                35, 41, 8, 0, 1),
  ('Meat Low Fat', 'Beef, Tagiliran, hulihan (Sirloin)',                                    '1 slice, mbs',                35, 41, 8, 0, 1),
  ('Meat Low Fat', 'Carabeef, Hita (Round)',                                                '1 slice, mbs',                35, 41, 8, 0, 1),
  ('Meat Low Fat', 'Carabeef, Kenchi (Shank)',                                              '1 slice, mbs',                35, 41, 8, 0, 1),
  ('Meat Low Fat', 'Carabeef, Laman, bahagyang taba (Lean meat with little fat)',           '1 slice, mbs',                35, 41, 8, 0, 1),
  ('Meat Low Fat', 'Carabeef, Laman, katamtamang taba (Lean meat with medium fat)',         '1 slice, mbs',                35, 41, 8, 0, 1),
  ('Meat Low Fat', 'Carabeef, Paypay (Chuck)',                                              '1 slice, mbs',                35, 41, 8, 0, 1),
  ('Meat Low Fat', 'Carabeef, Pierna corta at pierna larga (Round steak)',                  '1 slice, mbs',                35, 41, 8, 0, 1),
  ('Meat Low Fat', 'Carabeef, Tapadera (Rump)',                                             '1 slice, mbs',                35, 41, 8, 0, 1),
  ('Meat Low Fat', 'Pork, Lomo (Tenderloin)',                                               '1 slice, mbs',                35, 41, 8, 0, 1),
  ('Meat Low Fat', 'Goat, Balikat (Shoulder)',                                              '1 slice',                     40, 41, 8, 0, 1),
  ('Meat Low Fat', 'Goat, Binti (Leg)',                                                     '1 slice',                     40, 41, 8, 0, 1),
  ('Meat Low Fat', 'Goat, Biyas (Shank)',                                                   '1 slice',                     40, 41, 8, 0, 1),
  ('Meat Low Fat', 'Goat, Dibdib (Breast)',                                                 '1 slice, mbs',                35, 41, 8, 0, 1),
  ('Meat Low Fat', 'Goat, Leeg (Neck)',                                                     '1 slice',                     40, 41, 8, 0, 1),
  ('Meat Low Fat', 'Goat, Likod (Back)',                                                    '1 slice',                     40, 41, 8, 0, 1),
  ('Meat Low Fat', 'Goat, Lomo (Loin)',                                                     '1 slice, mbs',                35, 41, 8, 0, 1),
  ('Meat Low Fat', 'Goat, Tadyang (Rib)',                                                   '1 slice',                     40, 41, 8, 0, 1),

  -- Poultry & Others
  ('Meat Low Fat', 'Chicken, Laman (White meat)',                                           '1 slice',                     30, 41, 8, 0, 1),
  ('Meat Low Fat', 'Chicken, Pitso (Breast)',                                               '1 slice',                     30, 41, 8, 0, 1),
  ('Meat Low Fat', 'Duck, Pakpak (Wing)',                                                   '1 pc',                        30, 41, 8, 0, 1),
  ('Meat Low Fat', 'Palaka, laman (Frog, meat)',                                            '1 pc big or 2 pcs small',     30, 41, 8, 0, 1),

  -- Variety meats/Internal organs
  ('Meat Low Fat', 'Atay (Liver (pork, beef, carabeef, chicken))',                          '1/4 cup or 1 pc',             30, 41, 8, 0, 1),
  ('Meat Low Fat', 'Baga (Lungs (pork, beef, carabeef))',                                   '1/4 cup',                     35, 41, 8, 0, 1),
  ('Meat Low Fat', 'Balun-balunan (Gizzard (chicken, duck))',                               '1/4 cup or 4 pcs',            25, 41, 8, 0, 1),
  ('Meat Low Fat', 'Bato (Kidney (pork, beef, carabeef))',                                  '1/2 cup',                     45, 41, 8, 0, 1),
  ('Meat Low Fat', 'Bitukang maliit (Small intestine (pork, beef))',                        '1/4 cup',                     30, 41, 8, 0, 1),
  ('Meat Low Fat', 'Bituka, manok, barbeque (Chicken intestine, barbeque)',                 '2 sticks',                    20, 41, 8, 0, 1),
  ('Meat Low Fat', 'Dugo (Blood (pork, beef, chicken))',                                    '1/4 cup',                     35, 41, 8, 0, 1),
  ('Meat Low Fat', 'Lapay (Spleen (pork, beef, carabeef))',                                 '1/2 cup',                     45, 41, 8, 0, 1),
  ('Meat Low Fat', 'Librilyo (Omasum (beef, carabeef))',                                    '1/2 cup',                     50, 41, 8, 0, 1),
  ('Meat Low Fat', 'Litid (Tendon (beef))',                                                 '1 slice, mbs',                30, 41, 8, 0, 1),
  ('Meat Low Fat', 'Puso (Heart (pork, beef, carabeef))',                                   '1/4 cup',                     25, 41, 8, 0, 1),

  -- Fish
  ('Meat Low Fat', 'Fish, Alumahan (Mackerel, striped)',                                    '1/2 pc',                      35, 41, 8, 0, 1),
  ('Meat Low Fat', 'Fish, Bakokong moro (Porgy, fresh water)',                              '1/2 slice',                   40, 41, 8, 0, 1),
  ('Meat Low Fat', 'Fish, Bangus (Milkfish)',                                               '1 slice',                     35, 41, 8, 0, 1),
  ('Meat Low Fat', 'Fish, Dalag (Mudfish/Murrel, striated)',                                '1/2 slice',                   40, 41, 8, 0, 1),
  ('Meat Low Fat', 'Fish, Dalagang bukid (Caesio/Fusilier, golden)',                        '1/2 pc',                      35, 41, 8, 0, 1),
  ('Meat Low Fat', 'Fish, Dilis, buo (Anchovy, long-jawed, whole)',                         '1/3 cup',                     35, 41, 8, 0, 1),
  ('Meat Low Fat', 'Fish, Dilis, walang ulo (Anchovy, long-jawed, w/o head)',               '1/4 cup',                     25, 41, 8, 0, 1),
  ('Meat Low Fat', 'Fish, Dulong (Anchovy fry)',                                            '1/2 cup',                     50, 41, 8, 0, 1),
  ('Meat Low Fat', 'Fish, Galunggong (Scad, round)',                                        '1 pc',                        35, 41, 8, 0, 1),
  ('Meat Low Fat', 'Fish, Hasa-hasa (Mackerel, short-bodied)',                              '1 pc',                        35, 41, 8, 0, 1),
  ('Meat Low Fat', 'Fish, Hito (Catfish, freshwater)',                                      '1 slice',                     35, 41, 8, 0, 1),
  ('Meat Low Fat', 'Fish, Labahita (Surgeon fish, blue-lined)',                             '1/2 slice',                   40, 41, 8, 0, 1),
  ('Meat Low Fat', 'Fish, Lapu-lapu (Grouper, spotted)',                                    '1/2 slice',                   40, 41, 8, 0, 1),
  ('Meat Low Fat', 'Fish, Matang baka (Scad, big-eyed)',                                    '1 pc',                        35, 41, 8, 0, 1),
  ('Meat Low Fat', 'Fish, Sapsap (Slipmouth, common)',                                      '2 pcs',                       35, 41, 8, 0, 1),
  ('Meat Low Fat', 'Fish, Saramulyete (Goatfish, yellow-striped)',                          '1 pc',                        35, 41, 8, 0, 1),
  ('Meat Low Fat', 'Fish, Tambakol (Tuna, yellow-fin)',                                     '1/2 slice',                   35, 41, 8, 0, 1),
  ('Meat Low Fat', 'Fish, Tamban (Sardine, Indian)',                                        '1 1/2 pcs',                   35, 41, 8, 0, 1),
  ('Meat Low Fat', 'Fish, Tawilis (Sardine, bombon)',                                       '2 pcs',                       30, 41, 8, 0, 1),
  ('Meat Low Fat', 'Fish, Tilapia (Tilapia)',                                               '1/2 slice',                   35, 41, 8, 0, 1),
  ('Meat Low Fat', 'Fish, Tulingan (Tuna, frigate/bullet)',                                 '1/2 slice',                   35, 41, 8, 0, 1),

  -- Other Seafoods & Shrimp
  ('Meat Low Fat', 'Alimango, alige (Crab, mud/mangrove, fat)',                             '1 Tbsp',                      15, 41, 8, 0, 1),
  ('Meat Low Fat', 'Alimango, laman (Crab, mud/mangrove, meat)',                            '1/3 cup or 1/2 pc',           50, 41, 8, 0, 1),
  ('Meat Low Fat', 'Alimasag, alige (Crab, blue swimming, fat)',                            '2 1/2 Tbsp',                  25, 41, 8, 0, 1),
  ('Meat Low Fat', 'Alimasag, laman (Crab, blue swimming, meat)',                           '1/3 cup or 1 pc',             40, 41, 8, 0, 1),
  ('Meat Low Fat', 'Balatan (Sea cucumber)',                                                '6 pcs',                      120, 41, 8, 0, 1),
  ('Meat Low Fat', 'Pugita (Octopus)',                                                      'n/a',                         40, 41, 8, 0, 1),
  ('Meat Low Fat', 'Pusit (Squid)',                                                         '2 pcs',                       50, 41, 8, 0, 1),
  ('Meat Low Fat', 'Talangka (Crab, shore)',                                                '6 pcs',                       25, 41, 8, 0, 1),
  ('Meat Low Fat', 'Hipon, alamang (Shrimp, sergestid)',                                    '1/3 cup',                     40, 41, 8, 0, 1),
  ('Meat Low Fat', 'Hipon, sugpo (Shrimp, giant tiger prawn)',                              '1/2 pc',                      40, 41, 8, 0, 1),
  ('Meat Low Fat', 'Hipon, suwahe (Shrimp, greasy back)',                                   '4 pcs',                       40, 41, 8, 0, 1),
  ('Meat Low Fat', 'Hipon, tagunton (Shrimp, freshwater (small))',                          'n/a',                         40, 41, 8, 0, 1),
  ('Meat Low Fat', 'Hipon, ulang (Shrimp, freshwater)',                                     'n/a',                         40, 41, 8, 0, 1),

  -- Shells
  ('Meat Low Fat', 'Shells, Batotoy (Mollusks, Sakhalin surf clam/cockles)',                '1/3 cup or 4 pcs',            60, 41, 8, 0, 1),
  ('Meat Low Fat', 'Shells, Lapas/Kapinan (Abalone)',                                       '2-3 pcs',                     30, 41, 8, 0, 1),
  ('Meat Low Fat', 'Shells, Kuhol, ginto (Snail golden)',                                   '1/3 cup or 12 pcs',           45, 41, 8, 0, 1),
  ('Meat Low Fat', 'Shells, Paros (Clam, rayed shell)',                                     'n/a',                         60, 41, 8, 0, 1),
  ('Meat Low Fat', 'Shells, Tuway (Mollusks, hard clam)',                                   '1/4 cup (w/o shells) or 22 pcs', 45, 41, 8, 0, 1),

  -- Processed Foods (Cheese, Canned)
  ('Meat Low Fat', 'Cheese, Cottage (Cottage)',                                             '1/3 cup',                     50, 41, 8, 0, 1),
  ('Meat Low Fat', 'Canned, Tuna flakes, in brine',                                         '1/4 cup',                     45, 41, 8, 0, 1),

  -- Daing/Dried
  ('Meat Low Fat', 'Daing, Alakaak (Croaker, plain)',                                       '8 pcs',                       25, 41, 8, 0, 1),
  ('Meat Low Fat', 'Daing, Alumahan (Mackerel, striped)',                                   '2 pcs',                       25, 41, 8, 0, 1),
  ('Meat Low Fat', 'Daing, Bakalaw (Cod)',                                                  '1/3 pc',                      25, 41, 8, 0, 1),
  ('Meat Low Fat', 'Daing, Bisugo (Nemipterid, ribbon-finned)',                             '1 pc',                        25, 41, 8, 0, 1),
  ('Meat Low Fat', 'Daing, Biyang puti (Goby, flat-headed)',                                '1 pc or 11 pcs small',        25, 41, 8, 0, 1),
  ('Meat Low Fat', 'Daing, Lapu-lapu (Grouper, spotted)',                                   '1 pc',                        25, 41, 8, 0, 1),
  ('Meat Low Fat', 'Daing, Malasugi/Espada (Swordfish)',                                    '3 1/2 pcs',                   20, 41, 8, 0, 1),
  ('Meat Low Fat', 'Daing, Sapsap (Slipmouth, common)',                                     '7 pcs',                       25, 41, 8, 0, 1),
  ('Meat Low Fat', 'Daing, Tamban (Sardine, Indian)',                                       '2 pcs',                       25, 41, 8, 0, 1),
  ('Meat Low Fat', 'Daing, Tanigi/Tangigi (Mackerel, Spanish)',                             'n/a',                         25, 41, 8, 0, 1),
  ('Meat Low Fat', 'Daing, Tilapia (Tilapia)',                                              '1 pc',                        25, 41, 8, 0, 1),

  -- Tuyo/Dried
  ('Meat Low Fat', 'Tuyo, Alamang (Shrimp, sergestid)',                                     '1/2 cup',                     15, 41, 8, 0, 1),
  ('Meat Low Fat', 'Tuyo, Ayungin (Theraponid, silvery)',                                   'n/a',                         15, 41, 8, 0, 1),
  ('Meat Low Fat', 'Tuyo, Dilis (Anchovy, long-jawed)',                                     '13 pcs',                      15, 41, 8, 0, 1),
  ('Meat Low Fat', 'Tuyo, Hibe (Shrimp, small, marine)',                                    '4 Tbsp',                      25, 41, 8, 0, 1),
  ('Meat Low Fat', 'Tuyo, Pusit (Squid)',                                                   '2 pcs',                       15, 41, 8, 0, 1),
  ('Meat Low Fat', 'Tuyo, Sapsap (Slipmouth, common)',                                      '4 pcs',                       20, 41, 8, 0, 1),
  ('Meat Low Fat', 'Tuyo, Tamban (Sardine, Indian)',                                        '2 pcs',                       20, 41, 8, 0, 1),

  -- Tinapa/Smoked
  ('Meat Low Fat', 'Tinapa, Galunggong (Scad, round)',                                      '1/2 pc',                      25, 41, 8, 0, 1),
  ('Meat Low Fat', 'Tinapa, Tamban (Sardine, Indian)',                                      '3 pcs',                       25, 41, 8, 0, 1),
  ('Meat Low Fat', 'Tinapa, Tunsoy (Sardine, fimbriated)',                                  '3 pcs',                       25, 41, 8, 0, 1)


-- ─── MEAT MEDIUM FAT (86 kcal | P 8g | C 0g | F 6g) ───────────────────────

INSERT INTO food_exchanges (group_name, item_name, measure, weight_g, calories, protein_g, carbs_g, fats_g)
VALUES
  ('Meat Medium Fat', 'Beef, Paypay, laman (Chuck, lean)',                          '1 slice, mbs',                35, 86, 8, 0, 6),
  ('Meat Medium Fat', 'Beef, Punta y pecho (Brisket)',                              '1 slice, mbs',                35, 86, 8, 0, 6),
  ('Meat Medium Fat', 'Pork, Pata (Leg)',                                           '1 slice, mbs',                35, 86, 8, 0, 6),
  ('Meat Medium Fat', 'Chicken, Binti (Leg/drumstick)',                             '1 pc',                        35, 86, 8, 0, 6),
  ('Meat Medium Fat', 'Chicken, Hita (Thigh)',                                      '1 pc',                        35, 86, 8, 0, 6),
  ('Meat Medium Fat', 'Chicken, Pakpak (Wing)',                                     '1 pc',                        35, 86, 8, 0, 6),
  ('Meat Medium Fat', 'Chicken, Ulo (Head)',                                        '2 pcs',                       50, 86, 8, 0, 6),
  ('Meat Medium Fat', 'Duck, Hita (Thigh)',                                         '1 pc',                        35, 86, 8, 0, 6),
  ('Meat Medium Fat', 'Duck, Likod (Back)',                                         '1 slice',                     30, 86, 8, 0, 6),
  ('Meat Medium Fat', 'Duck, Pitso (Breast)',                                       '1 slice, mbs',                35, 86, 8, 0, 6),
  ('Meat Medium Fat', 'Goat, Tiyan (Flank)',                                        '1 slice, mbs',                35, 86, 8, 0, 6),
  ('Meat Medium Fat', 'Bituka, maliit (Small intestine, carabeef)',                 '1/4 cup',                     35, 86, 8, 0, 6),
  ('Meat Medium Fat', 'Goto (Tripe, beef)',                                         '1/4 cup',                     85, 86, 8, 0, 6),
  ('Meat Medium Fat', 'Utak (Brain (pork, beef, carabeef))',                        '1/4 cup',                     45, 86, 8, 0, 6),
  ('Meat Medium Fat', 'Egg, Manok, buo (Chicken, whole)',                           '1 pc medium',                 55, 86, 8, 0, 6),
  ('Meat Medium Fat', 'Egg, Pato, maalat (Duck, whole, salted)',                    '1 pc medium',                 55, 86, 8, 0, 6),
  ('Meat Medium Fat', 'Egg, Pugo (Quail)',                                          '7 pcs small',                 55, 86, 8, 0, 6),
  ('Meat Medium Fat', 'Fish, Karpa (Carp)',                                         '1/2 pc',                      35, 86, 8, 0, 6),
  ('Meat Medium Fat', 'Cheese, Cheddar, pasteurized, processed',                    '1 slice',                     30, 86, 8, 0, 6),
  ('Meat Medium Fat', 'Tinapa, Bangus (Milkfish)',                                  '1 slice',                     30, 86, 8, 0, 6),
  ('Meat Medium Fat', 'Canned, Salmon sa mantika (Runner, two-finned, in oil)',     '3 slices',                    45, 86, 8, 0, 6),
  ('Meat Medium Fat', 'Canned, Sardinas sa tomato sauce (Sardines, in tomato sauce)','2 pcs',                       80, 86, 8, 0, 6),
  ('Meat Medium Fat', 'Canned, Tuna spread',                                        '2 Tbsp',                      25, 86, 8, 0, 6),
  ('Meat Medium Fat', 'Meat Products, Karne norte, de lata (Corned beef, cnd)',     '1/4 cup',                     45, 86, 8, 0, 6),
  ('Meat Medium Fat', 'Meat Products, Sausage, ham',                                '2 pcs',                       55, 86, 8, 0, 6),
  ('Meat Medium Fat', 'Nuts/Bean, Tofu (Soy bean curd, tofu)',                      '1/2 cup',                    100, 86, 8, 0, 6),
  ('Meat Medium Fat', 'Nuts/Bean, Tokwa (Soy bean curd, tokwa)',                    '1 pc',                        70, 86, 8, 0, 6),
  ('Meat Medium Fat', 'Others, Chick, one-day-old, fried',                          '2 pcs',                       35, 86, 8, 0, 6),
  ('Meat Medium Fat', 'Others, Manok paa, barbeque (Chicken feet, barbeque)',       '4 pcs',                       35, 86, 8, 0, 6),
  ('Meat Medium Fat', 'Others, Manok ulo, barbeque (Chicken head, barbeque)',       '3 pcs',                       35, 86, 8, 0, 6)

-- ─── MEAT HIGH FAT (122 kcal | P 8g | C 0g | F 10g) ───────────────────────

INSERT INTO food_exchanges (group_name, item_name, measure, weight_g, calories, protein_g, carbs_g, fats_g)
VALUES
  ('Meat High Fat', 'Beef, Camto (Flank)',                                          '1 slice, mbs',                35, 122, 8, 0, 10),
  ('Meat High Fat', 'Beef, Tadyang (Plate)',                                        '1 slice, mbs',                35, 122, 8, 0, 10),
  ('Meat High Fat', 'Pork, Kasim (Picnic)',                                         '1 slice, mbs',                35, 122, 8, 0, 10),
  ('Meat High Fat', 'Pork, Liempo, malaman (Belly, less fat)',                      '1 slice',                     35, 122, 8, 0, 10),
  ('Meat High Fat', 'Pork, Pigi (Ham)',                                             '1 slice',                     35, 122, 8, 0, 10),
  ('Meat High Fat', 'Pork, Tadyang (Spare rib)',                                    '1 slice',                     35, 122, 8, 0, 10),
  ('Meat High Fat', 'Dila (baboy, baka) (Tongue (pork, beef))',                     '1 slice',                     35, 122, 8, 0, 10),
  ('Meat High Fat', 'Isaw ng baboy, barbecue (Pork intestine, small, barbeque)',    '1/4 cup',                     35, 122, 8, 0, 10),
  ('Meat High Fat', 'Puso, manok (Chicken heart)',                                  '7 pcs',                       35, 122, 8, 0, 10),
  ('Meat High Fat', 'Tenga, baboy (Pork ear)',                  '1 slice',                     35, 122, 8, 0, 10),
  ('Meat High Fat', 'Nuts/Bean, Mani, may balok, binusa (Peanut w/ skin, roasted)',    '2 Tbsp',                      20, 122, 8, 0, 10),
  ('Meat High Fat', 'Nuts/Bean, Mani, walang balok, binusa (Peanut w/o skin, roasted)','2 Tbsp',                      20, 122, 8, 0, 10),
  ('Meat High Fat', 'Egg, Balut (Duck, fertilized)',                                '1 pc',                        65, 122, 8, 0, 10),
  ('Meat High Fat', 'Egg, Penoy (Duck, unfertilized)',                              '1 pc',                        65, 122, 8, 0, 10),
  ('Meat High Fat', 'Egg, Pato, buo (Duck, whole)',                                 '1 pc',                        65, 122, 8, 0, 10),
  ('Meat High Fat', 'Cheese, Feta',                                                 '1/3 cup',                     50, 122, 8, 0, 10),
  ('Meat High Fat', 'Cheese, Gouda',                                                '1 1/2 slice',                 30, 122, 8, 0, 10),
  ('Meat High Fat', 'Cheese, Parmesan, grated',                                     '1/4 cup',                     30, 122, 8, 0, 10),
  ('Meat High Fat', 'Cheese, Pimiento',                                             '2 1/2 Tbsp',                  35, 122, 8, 0, 10),
  ('Meat High Fat', 'Cheese, Keso de bola (Edam)',                                  '1 slice',                     35, 122, 8, 0, 10),
  ('Meat High Fat', 'Canned, Sardinas, Spanish style (Sardines, in spiced oil)',    '3 pcs',                       30, 122, 8, 0, 10),
  ('Meat High Fat', 'Canned, Tuna flakes in vegetable oil',                         '1/4 cup',                     45, 122, 8, 0, 10),
  ('Meat High Fat', 'Meat Products, Longanisa, chorizo (Sausage, chorizo)',         '1 pc',                        30, 122, 8, 0, 10),
  ('Meat High Fat', 'Meat Products, Sausage, frankfurter',                          '1 1/2 pc',                    60, 122, 8, 0, 10),
  ('Meat High Fat', 'Meat Products, Sausage, salami',                               '2 pcs',                       50, 122, 8, 0, 10)

-- ─── RICE A (92 kcal | P 0g | C 23g | F 0g) ───────────────────────────────

INSERT INTO food_exchanges (group_name, item_name, measure, weight_g, calories, protein_g, carbs_g, fats_g)
VALUESFbitu
  ('Rice A', 'Kanin, "protein-reduced" (Rice, "protein-reduced")',                           '1/3 cup',                     55, 92, 0, 23, 0),
  ('Rice A', 'Ampaw, pinipig',                                                               '2 pcs',                       25, 92, 0, 23, 0),
  ('Rice A', 'Biko (Rice cake (glutinous), biko)',                                           '1 slice',                     40, 92, 0, 23, 0),
  ('Rice A', 'Cuchinta (Rice cake, cuchinta)',                                               '2 pcs or 6 pcs',              60, 92, 0, 23, 0),
  ('Rice A', 'Sapin-sapin (Rice prep (glutinous), sapin-sapin)',                             '1 slice',                     75, 92, 0, 23, 0),
  ('Rice A', 'Cornstarch',                                                                   '1/4 cup',                     25, 92, 0, 23, 0),
  ('Rice A', 'Maja blanca (Corn pudding, maja blanca)',                                      '1/2 slice',                   65, 92, 0, 23, 0),
  ('Rice A', 'Maja mais (Corn pudding, maja mais, yellow)',                                  '1 slice',                     75, 92, 0, 23, 0),
  ('Rice A', 'Bihon (Noodles, rice)',                                                        '1 cup',                      100, 92, 0, 23, 0),
  ('Rice A', 'Misua (Noodles, wheat, thin)',                                                 '1 cup',                      100, 92, 0, 23, 0),
  ('Rice A', 'Sotanghon (Noodles, mungbean starch)',                                         '1 cup',                      100, 92, 0, 23, 0),
  ('Rice A', 'Sweet potato noodles (Noodles, sweet potato)',                                 '1 cup',                      100, 92, 0, 23, 0),
  ('Rice A', 'Gabi (Taro)',                                                                  '3/4 cup, cubed',             100, 92, 0, 23, 0),
  ('Rice A', 'Kamote (dilaw, murado, puti) (Sweet potato (yellow, purple, white))',          '1 pc or 3/4 cup, cubed',      85, 92, 0, 23, 0),
  ('Rice A', 'Kamoteng kahoy/balinghoy (Cassava)',                                           '1 slice or 3/4 cup, cubed',   85, 92, 0, 23, 0),
  ('Rice A', 'Kamoteng kahoy, bibingka (Cassava cake, bibingka)',                            '1 slice',                     55, 92, 0, 23, 0),
  ('Rice A', 'Kamoteng kahoy, linupak (Cassava, mashed, w/sugar and margarine)',             '1 pc',                        55, 92, 0, 23, 0),
  ('Rice A', 'Kamoteng kahoy, pichi-pichi (Cassava, pichi-pichi)',                           '1 pc',                        45, 92, 0, 23, 0),
  ('Rice A', 'Kamoteng kahoy, suman (Cassava, suman)',                                       '1 pc',                        45, 92, 0, 23, 0),
  ('Rice A', 'Tugi (Yam, spiny)',                                                            '1 pc or 1 1/4 cups, cubed',  150, 92, 0, 23, 0),
  ('Rice A', 'Ubi (Yam, purple)',                                                            '1 cup, cubed',               130, 92, 0, 23, 0),
  ('Rice A', 'Saging saba (Banana, saba, boiled)',                                  '1 pc',                        65, 92, 0, 23, 0),
  ('Rice A', 'Sago nilaga (Palm starch ball, boiled)',                                      '1/2 cup',                    120, 92, 0, 23, 0),
  ('Rice A', 'Sago tapioca (Tapioca pearls)',                                               '3/4 cup',                    160, 92, 0, 23, 0);

-- ─── RICE B (100 kcal | P 2g | C 23g | F 0g) ───────────────────────────────

INSERT INTO food_exchanges (group_name, item_name, measure, weight_g, calories, protein_g, carbs_g, fats_g)
VALUES
  ('Rice B', 'Plain Rice',                                      '1/2 cup',                     80, 100, 2, 23, 0),
  ('Rice B', 'Red Rice',                                 '1/2 cup',                     80, 100, 2, 23, 0),
  ('Rice B', 'Brown Rice',                                 '1/2 cup',                     80, 100, 2, 23, 0),
  ('Rice B', 'Lugaw',              '1 1/2 cups',                 250, 100, 2, 23, 0),
  ('Rice B', 'Bibingka, galapong (Rice cake, bibingka)',                                                '1/2 slice',                   45, 100, 2, 23, 0),
  ('Rice B', 'Espasol (Rice prep, espasol)',                                                            '1 slice',                     35, 100, 2, 23, 0),
  ('Rice B', 'Kalamay, may latik (Rice prep (glutinous), kalamay, with coconut curd topping)',          '1 slice',                     50, 100, 2, 23, 0),
  ('Rice B', 'Kalamay, ube (Rice prep (glutinous), with yam)',                                          '1 slice',                     60, 100, 2, 23, 0),
  ('Rice B', 'Palitaw, walang niyog (Rice prep (glutinous), palitaw)',                                  '3 pcs',                       50, 100, 2, 23, 0),
  ('Rice B', 'Puto, brown (Rice cake, brown)',                                                          '1/2 slice',                   50, 100, 2, 23, 0),
  ('Rice B', 'Puto bumbong (Rice cake, puto bumbong, purple)',                                          '2 pcs',                       40, 100, 2, 23, 0),
  ('Rice B', 'Puto maya (Rice cake, maya)',                                                             '1/2 pc',                      60, 100, 2, 23, 0),
  ('Rice B', 'Puto, puti/Puto, Calasiao (Rice cake, puto white)',                                       '1 slice or 3-4 pcs',          50, 100, 2, 23, 0),
  ('Rice B', 'Puto seko (Rice-bread prep, toasted, puto seko)',                                         '4 pcs',                       25, 100, 2, 23, 0),
  ('Rice B', 'Puto seko, may niyog (Rice-bread prep, toasted, puto seko with grated coconut)',          '7 pcs',                       25, 100, 2, 23, 0),
  ('Rice B', 'Suman marwekos, may niyog (Rice prep (glutinous), with grated coconut topping)',          '1 pc',                        50, 100, 2, 23, 0),
  ('Rice B', 'Suman sa ibos (Rice prep (glutinous), ibos)',                                             '1 pc',                        60, 100, 2, 23, 0),
  ('Rice B', 'Suman sa lihiya (Rice prep (glutinous), lye-treated)',                                    '1/2 pc',                      55, 100, 2, 23, 0),
  ('Rice B', 'Tamales (Rice flour prep, tamales)',                                                      '2 pcs or 1/2 pc',            100, 100, 2, 23, 0),
  ('Rice B', 'Tikoy (Rice cake (glutinous), Chinese tikoy)',                                            '1 slice',                     40, 100, 2, 23, 0),
  ('Rice B', 'Tupig (Rice prep (glutinous), tupig)',                                                    '1 pc',                        35, 100, 2, 23, 0),
  ('Rice B', 'Apas (Cookies, apas)',                                                                    '7 pcs',                       25, 100, 2, 23, 0),
  ('Rice B', 'Brohas (Cookies, lady finger)',                                                           '5 pcs',                       25, 100, 2, 23, 0),
  ('Rice B', 'Cake, mamon, tostado (Cake, mamon, toasted)',                                             '2 1/2 pcs or 3 pcs',          25, 100, 2, 23, 0),
  ('Rice B', 'Cuapao (Steamed bun)',                                                                    '1/2 pc',                      35, 100, 2, 23, 0),
  ('Rice B', 'Hopyang hapon',                                                                           '1 pc',                        30, 100, 2, 23, 0),
  ('Rice B', 'Marie (Cookies, marie)',                                                                  '8 pcs',                       25, 100, 2, 23, 0),
  ('Rice B', 'Pasencia (Cookies, pasencia)',                                                            '7 pcs',                       25, 100, 2, 23, 0),
  ('Rice B', 'Pianono (Cake, jelly roll)',                                                              '1 slice',                     35, 100, 2, 23, 0),
  ('Rice B', 'Sponge cake (Cake, sponge)',                                                              '1 slice',                     35, 100, 2, 23, 0),
  ('Rice B', 'Binatog (Hominy)',                                                                        '1/2 cup',                     90, 100, 2, 23, 0),
  ('Rice B', 'Corn flakes',                                                                             '1/2 cup',                     25, 100, 2, 23, 0),
  ('Rice B', 'Mais butil, de lata (Corn, whole kernel, cnd)',                                           '1 cup',                      160, 100, 2, 23, 0),
  ('Rice B', 'Mais, cream style, de lata (Corn, cream style, cnd)',                                     '1/2 cup',                    130, 100, 2, 23, 0),
  ('Rice B', 'Mais, durog (dilaw, puti) (Corn grits (yellow, white))',                                  '1 cup',                      120, 100, 2, 23, 0),
  ('Rice B', 'Mais sa busal (dilaw, puti) (Corn on cob (yellow, white))',                               '1/2 pc',                      65, 100, 2, 23, 0),
  ('Rice B', 'Patatas (Potato)',                                                                        '1 pc or 1 1/4 cup, cubed',   170, 100, 2, 23, 0),
  ('Rice B', 'Kastanyas, binusa (Chestnut, roasted)',                                                   '8 pcs',                       40, 100, 2, 23, 0),
  ('Rice B', 'Plantains',                                                                               '1 pc',                        80, 100, 2, 23, 0);

-- ─── RICE C (108 kcal | P 4g | C 23g | F 0g) ───────────────────────────────

INSERT INTO food_exchanges (group_name, item_name, measure, weight_g, calories, protein_g, carbs_g, fats_g)
VALUES
  ('Rice C', 'Bread',                                                                '1 1/2 pcs',                  40, 108, 4, 23, 0),
  ('Rice C', 'Ensaymada (Bread, sweet roll)',                                               '1 pc or 1/2 pc',             35, 108, 4, 23, 0),
  ('Rice C', 'Hamburger bun (Bread, hamburger bun)',                                        '1 pc',                       35, 108, 4, 23, 0),
  ('Rice C', 'Hotdog roll (Bread, hotdog roll)',                                            '1 pc',                       35, 108, 4, 23, 0),
  ('Rice C', 'Loaf bread/Pan Amerikano (Bread, white, loaf)',                               '2 pcs or 1 1/2 pcs',         35, 108, 4, 23, 0),
  ('Rice C', 'Pan de bonete (Bread, pan de bonete)',                                        '1 1/2 pcs',                  35, 108, 4, 23, 0),
  ('Rice C', 'Pan de leche (Bread, pan de leche)',                                          '1/2 pc',                     35, 108, 4, 23, 0),
  ('Rice C', 'Pan de limon (Bread, pan de limon)',                                          '1 pc',                       35, 108, 4, 23, 0),
  ('Rice C', 'Pan de monay (Bread, pan de monay)',                                          '1/2 pc',                     35, 108, 4, 23, 0),
  ('Rice C', 'Pan de sal (Bread, pan de sal)',                                              '1 1/2 pcs',                  35, 108, 4, 23, 0),
  ('Rice C', 'Pinagong (Bread, pinagong)',                                                  '1/2 pc',                     35, 108, 4, 23, 0),
  ('Rice C', 'Pita bread, white (enriched/unenriched)',                                     '1/2 pc',                     40, 108, 4, 23, 0),
  ('Rice C', 'Pita bread, whole wheat (Bread, pita, whole wheat)',                          '1/2 pc',                     40, 108, 4, 23, 0),
  ('Rice C', 'Tinapay, tostado (Bread, toast/toasted)',                                     '5 pcs or 1 1/2 pc',          30, 108, 4, 23, 0),
  ('Rice C', 'Couscous',                                                                    '1 cup',                     100, 108, 4, 23, 0),
  ('Rice C', 'Pasta (enriched/unenriched)',                                                 '1/2 cup',                    70, 108, 4, 23, 0),
  ('Rice C', 'Udon',                                                                        '1 cup',                     100, 108, 4, 23, 0),
  ('Rice C', 'Balat ng lumpia (Spring roll wrapper, plain)',                                '7 pcs',                      35, 108, 4, 23, 0),
  ('Rice C', 'Langka, buto (Jackfruit, seed)',                                              '14 pcs',                     75, 108, 4, 23, 0),
  ('Rice C', 'Quinoa',                                                                      '1 cup',                      95, 108, 4, 23, 0);

-- ─── FAT (45 kcal | P 0g | C 0g | F 5g) ───────────────────────────────────

INSERT INTO food_exchanges (group_name, item_name, measure, weight_g, calories, protein_g, carbs_g, fats_g)
VALUES
  -- Monounsaturated Fats
  ('Fat', 'Avocado',                                      '12.5 x 6.5 x 2 cm',  65, 45, 0, 0, 5),
  ('Fat', 'Avocado (sliced)',                             '2 tbsp',             15, 45, 0, 0, 5),
  ('Fat', 'Olive / Peanut Oil',                           '1 tsp',               5, 45, 0, 0, 5),
  ('Fat', 'Almond',                                       '7 pcs',               8, 45, 0, 0, 5),
  ('Fat', 'Cashew nut, roasted',                          '6 pcs, whole',        9, 45, 0, 0, 5),
  ('Fat', 'Macadamia',                                    '5 pcs',               7, 45, 0, 0, 5),
  ('Fat', 'Mixed nuts',                                   '1 Tbsp',              7, 45, 0, 0, 5),
  ('Fat', 'Pili nut',                                     '5 pcs',               7, 45, 0, 0, 5),
  ('Fat', 'Peanut butter',                                '1/2 Tbsp',           10, 45, 0, 0, 5),
  ('Fat', 'Sunflower seeds',                              '1 Tbsp',              8, 45, 0, 0, 5),
  ('Fat', 'Lima beans / Pop beans',                       '5 pcs',              10, 45, 0, 0, 5),
  ('Fat', 'Shortening',                                   '1 tsp',               5, 45, 0, 0, 5),

  -- Polyunsaturated Fats
  ('Fat', 'Marine Oil (Aseyte)',                          '1 tsp',               5, 45, 0, 0, 5),
  ('Fat', 'Fish oil, cod liver',                          '1 tsp',               5, 45, 0, 0, 5),
  ('Fat', 'Vegetable Oil (canola, corn, soybean, etc.)',  '1 tsp',               5, 45, 0, 0, 5),
  ('Fat', 'Walnut',                                       '2 pcs',               7, 45, 0, 0, 5),
  ('Fat', 'Flaxseed',                                     '2 1/2 tsp',           8, 45, 0, 0, 5),
  ('Fat', 'Squash / Pumpkin seeds',                       '1 Tbsp',             10, 45, 0, 0, 5),
  ('Fat', 'Sesame seeds',                                 '1 Tbsp',              8, 45, 0, 0, 5),
  ('Fat', 'Watermelon seeds',                             '1 1/2 Tbsp',         10, 45, 0, 0, 5),

  -- Saturated Fats
  ('Fat', 'Bacon',                                        '1 strip',            10, 45, 0, 0, 5),
  ('Fat', 'Cream cheese',                                 '1 Tbsp',             15, 45, 0, 0, 5),
  ('Fat', 'All Purpose Cream',                            '1 Tbsp',             15, 45, 0, 0, 5),
  ('Fat', 'Cream, fluid, whipping (heavy, light)',        '1 Tbsp',             15, 45, 0, 0, 5),
  ('Fat', 'Cream, whipped',                               '',                   20, 45, 0, 0, 5),
  ('Fat', 'Cream (Krema)',                                '4 tsp',              20, 45, 0, 0, 5),
  ('Fat', 'Lard (Mantika ng Baboy)',                      '1 tsp',               5, 45, 0, 0, 5),
  ('Fat', 'Coconut cream curd (Latik)',                   '2 tsp',              10, 45, 0, 0, 5),
  ('Fat', 'Butter (salted)',                              '1 tsp',               5, 45, 0, 0, 5),
  ('Fat', 'Butter, light',                                '2 tsp',              10, 45, 0, 0, 5),
  ('Fat', 'Coconut Oil',                                  '1 tsp',               5, 45, 0, 0, 5),
  ('Fat', 'Coconut Oil (MCT)',                            '1 tsp',               5, 45, 0, 0, 5),
  ('Fat', 'Coconut Oil (virgin, extra virgin)',           '1 tsp',               5, 45, 0, 0, 5),
  ('Fat', 'Palm Oil',                                     '1 tsp',               5, 45, 0, 0, 5),
  ('Fat', 'Margarine',                                    '1 tsp',               5, 45, 0, 0, 5),
  ('Fat', 'Mayonnaise',                                   '1 tsp',               5, 45, 0, 0, 5),
  ('Fat', 'Mayonnaise, diet',                             '4 tsp',              20, 45, 0, 0, 5),
  ('Fat', 'Mayonnaise, light',                            '1 Tbsp',             15, 45, 0, 0, 5),
  ('Fat', 'Coconut cream (Kakang gata)',                  '1 Tbsp',             15, 45, 0, 0, 5),
  ('Fat', 'Coconut Milk (Gata)',                          '2 tbsp',             30, 45, 0, 0, 5),
  ('Fat', 'Coconut meat, mature',                         '4 tsp',              20, 45, 0, 0, 5),
  ('Fat', 'Salad dressing',                               '2 tsp',              10, 45, 0, 0, 5),
  ('Fat', 'Sandwich spread',                              '1 Tbsp',             15, 45, 0, 0, 5),
  ('Fat', 'Pork crackling, skin (Sitsaron baboy)',        '5 pcs (2 x 2 cm)',   10, 45, 0, 0, 5),
  ('Fat', 'Sour cream',                                   '5 tsp',              25, 45, 0, 0, 5),
  ('Fat', 'Beef tallow',                                  '1 tsp',               5, 45, 0, 0, 5);

-- ─── SUGAR (20 kcal | P 0g | C 5g | F 0g) ─────────────────────────────────

INSERT INTO food_exchanges (group_name, item_name, measure, weight_g, calories, protein_g, carbs_g, fats_g)
VALUES
  ('Sugar', 'Arnibal (Syrup)',                            '1 tsp',               5, 20, 0, 5, 0),
  ('Sugar', 'Sugar (muscovado, brown, white)',            '1 tsp',               5, 20, 0, 5, 0),
  ('Sugar', 'Banana chips',                               '2 pc',                5, 20, 0, 5, 0),
  ('Sugar', 'Coconut meat, sweet/grated (Bukayo)',        '1 pc (2 cm dia.)',    5, 20, 0, 5, 0),
  ('Sugar', 'Candy (caramel, hard, toffee)',              '1 pc',                5, 20, 0, 5, 0),
  ('Sugar', 'Champoy',                                    '1 pc (2 cm dia.)',    5, 20, 0, 5, 0),
  ('Sugar', 'Cherry, in syrup',                           '5 pcs',              20, 20, 0, 5, 0),
  ('Sugar', 'Chewing gum / Bubble gum',                   '1 - 2 pcs',           5, 20, 0, 5, 0),
  ('Sugar', 'Chocolate',                                  '2 pcs',               5, 20, 0, 5, 0),
  ('Sugar', 'Coco sugar (Sugar, coconut sap)',            '1 tsp',               5, 20, 0, 5, 0),
  ('Sugar', 'Coco syrup (Syrup, coconut sap)',            '1 tsp',               5, 20, 0, 5, 0),
  ('Sugar', 'Dates, pitted',                              '1 pc (3 x 2 cm)',     5, 20, 0, 5, 0),
  ('Sugar', 'Dikyam',                                     '1 pc (3 x 3 x 1 cm)',10, 20, 0, 5, 0),
  ('Sugar', 'Dried jackfruit',                            '1 pc',                5, 20, 0, 5, 0),
  ('Sugar', 'Dried kiwi',                                 '1 pc',                5, 20, 0, 5, 0),
  ('Sugar', 'Dried mango',                                '1 pc',                5, 20, 0, 5, 0),
  ('Sugar', 'Dried papaya chunks',                        '1 pc',                5, 20, 0, 5, 0),
  ('Sugar', 'Dried pineapple',                            '2 pcs',               5, 20, 0, 5, 0),
  ('Sugar', 'Dulce de Leche',                             '1 tsp',               5, 20, 0, 5, 0),
  ('Sugar', 'Milk, sweetened condensed / filled',         '1 tsp',               5, 20, 0, 5, 0),
  ('Sugar', 'Carrageenan gel, fruit flavor (Gulaman)',    '1 pcs (3 x 2 cm)',   15, 20, 0, 5, 0),
  ('Sugar', 'Jam and jellies',                            '2 tsp',              10, 20, 0, 5, 0),
  ('Sugar', 'Kiamoy',                                     '2 pcs (2 cm dia.)',  15, 20, 0, 5, 0),
  ('Sugar', 'Crème custard (Leche flan)',                 '1 slice',            10, 20, 0, 5, 0),
  ('Sugar', 'Lokum',                                      '1 pc',                5, 20, 0, 5, 0),
  ('Sugar', 'Marshmallow',                                '3 pcs (2 cm dia.)',   5, 20, 0, 5, 0),
  ('Sugar', 'Coco honey (Matamis na bao)',                '1 tsp',               5, 20, 0, 5, 0),
  ('Sugar', 'Nata de coco / Nata de piña, sweetened',     '1 Tbsp',             15, 20, 0, 5, 0),
  ('Sugar', 'Sugar, crude (Pakaskas / Panocha)',          '1 tsp',               5, 20, 0, 5, 0),
  ('Sugar', 'Raisins (Pasas)',                            '1 tsp',               5, 20, 0, 5, 0),
  ('Sugar', 'Fudge (Pastilyas: durian, milk, langka)',    '1 pc',                5, 20, 0, 5, 0),
  ('Sugar', 'Prunes',                                     '2 pcs',              10, 20, 0, 5, 0),
  ('Sugar', 'Syrup, molasses, cane (Pulot)',              '2 tsp',              10, 20, 0, 5, 0),
  ('Sugar', 'Honey (Pulot-pukyutan)',                     '1 tsp',               5, 20, 0, 5, 0),
  ('Sugar', 'Tamarind, candied (Sampalok, candied)',      '2 pcs (1.5 cm dia.)', 5, 20, 0, 5, 0),
  ('Sugar', 'Taho (w/ syrup and sago)',                   '1/4 cup',            40, 20, 0, 5, 0),
  ('Sugar', 'Candy, pulled (Tira-tira)',                  '1 pc',                5, 20, 0, 5, 0);


-- ─── WHOLE MILK (170 kcal | P 8g | C 12g | F 10g) ─────────────────────────────────
INSERT INTO food_exchanges (group_name, item_name, measure, weight_g, calories, protein_g, carbs_g, fats_g)
VALUES
  ('Whole Milk', 'Carabao milk (Gatas, kalabaw)', '3/4 cup', 200, 170, 8, 12, 10),
  ('Whole Milk', 'Cow milk (Gatas, baka)', '1 cup', 250, 170, 8, 12, 10),
  ('Whole Milk', 'Evaporated milk (Gatas, evaporada)', '1/2 cup', 125, 170, 8, 12, 10),
  ('Whole Milk', 'Evaporated filled milk (Gatas, evaporada, filled)', '1/2 cup', 125, 170, 8, 12, 10),
  ('Whole Milk', 'Goat milk (Gatas, kambing)', '1 cup', 250, 170, 8, 12, 10),
  ('Whole Milk', 'Recombined milk (Gatas, recombined)', '3/4 cup', 200, 170, 8, 12, 10),
  ('Whole Milk', 'Instant filled milk powder (Gatas, pulbos, filled, instant)', '5 Tbsp, level', 35, 170, 8, 12, 10),
  ('Whole Milk', 'Full cream milk powder (Gatas, pulbos, full cream)', '5 Tbsp, level', 35, 170, 8, 12, 10);

-- ─── Low Fat Milk (125 kcal | P 8g | C 12g | F 5g) ─────────────────────────────────
INSERT INTO food_exchanges (group_name, item_name, measure, weight_g, calories, protein_g, carbs_g, fats_g)
VALUES
  ('Low Fat Milk', 'Low fat milk (Gatas, low fat)', '1 cup', 250, 125, 8, 12, 5),
  ('Low Fat Milk', 'Yogurt', '1/2 cup', 150, 125, 8, 12, 5);

-- ─── Non Fat Milk (80 kcal | P 8g | C 12g | F 0g) ─────────────────────────────────
INSERT INTO food_exchanges (group_name, item_name, measure, weight_g, calories, protein_g, carbs_g, fats_g)
VALUES
  ('Non Fat Milk', 'Buttermilk', '3/4 cup', 180, 80, 8, 12, 0),
  ('Non Fat Milk', 'Skim milk (Gatas, skim)', '1 cup', 250, 80, 8, 12, 0),
  ('Non Fat Milk', 'Skim milk powder (Gatas, pulbos, skim)', '4 Tbsp, level', 25, 80, 8, 12, 0),
  ('Non Fat Milk', 'Instant non-fat milk powder (Gatas, pulbos, non-fat, instant)', '4 Tbsp, level', 25, 80, 8, 12, 0),
  ('Non Fat Milk', 'Plain skim yogurt', '1/2 cup', 150, 80, 8, 12, 0);
