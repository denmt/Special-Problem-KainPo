-- Add fruit juice entries to food_exchanges (Fruit group).
--
-- FEL 4th Ed.: unsweetened fruit juices are Fruit exchanges.
-- Standard serving = ½ cup (120 mL) = 1 Fruit exchange
-- Macros: 0g P · 10g C · 0g F · 40 kcal
--
-- These entries let _best_fel_match correctly resolve "pineapple juice"
-- to "Pineapple Juice (Pinya, katas)" instead of "Pinya (cubed)".

INSERT INTO food_exchanges
  (id, group_name, item_name, measure, weight_g, calories, carbs_g, protein_g, fats_g)
VALUES
-- ── Fruit Juices (unsweetened) ─────────────────────────────────────────────
('00000000-0000-0000-0000-000000000090', 'Fruit', 'Pineapple Juice (Pinya, katas)',    '½ cup (120mL)', 120, 40, 10, 0, 0),
('00000000-0000-0000-0000-000000000091', 'Fruit', 'Orange Juice (Dalandan, katas)',    '½ cup (120mL)', 120, 40, 10, 0, 0),
('00000000-0000-0000-0000-000000000092', 'Fruit', 'Mango Juice (Mangga, katas)',       '½ cup (120mL)', 120, 40, 10, 0, 0),
('00000000-0000-0000-0000-000000000093', 'Fruit', 'Guava Juice (Bayabas, katas)',      '½ cup (120mL)', 120, 40, 10, 0, 0),
('00000000-0000-0000-0000-000000000094', 'Fruit', 'Watermelon Juice (Pakwan, katas)',  '½ cup (120mL)', 120, 40, 10, 0, 0),
('00000000-0000-0000-0000-000000000095', 'Fruit', 'Papaya Juice (Papaya, katas)',      '½ cup (120mL)', 120, 40, 10, 0, 0),
('00000000-0000-0000-0000-000000000096', 'Fruit', 'Banana Shake (Saging, katas)',      '½ cup (120mL)', 120, 40, 10, 0, 0),
('00000000-0000-0000-0000-000000000097', 'Fruit', 'Calamansi Juice (unsweetened)',     '½ cup (120mL)', 120, 40, 10, 0, 0),
('00000000-0000-0000-0000-000000000098', 'Fruit', 'Coconut Water (Niyog Tubig)',       '1 cup (240mL)', 240, 40, 10, 0, 0)
ON CONFLICT (id) DO NOTHING;
