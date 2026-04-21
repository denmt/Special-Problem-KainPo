-- Add specific Filipino meat cuts missing from food_exchanges.
-- These ensure _best_fel_match finds the correct named FEL entry
-- instead of falling back to the first item in the group.
--
-- Measures are FEL 4th Ed. Meat Medium Fat unless noted.
-- UPDATE the measure/weight_g if you have the exact FEL page reference.

INSERT INTO food_exchanges
  (id, group_name, item_name, measure, weight_g, calories, carbs_g, protein_g, fats_g)
VALUES
-- ── Pork cuts — Medium Fat ────────────────────────────────────────────────────
('00000000-0000-0000-0000-000000000101', 'Meat Medium Fat', 'Kasim (Pork Shoulder, boiled)',   '1 slice',  30, 86, 0, 8, 6),
('00000000-0000-0000-0000-000000000102', 'Meat Medium Fat', 'Pigue (Pork Leg, boiled)',         '1 slice',  30, 86, 0, 8, 6),
('00000000-0000-0000-0000-000000000103', 'Meat Medium Fat', 'Ground Pork (Giniling, cooked)',   '2 tbsp',   30, 86, 0, 8, 6),
('00000000-0000-0000-0000-000000000104', 'Meat Medium Fat', 'Ground Beef (Giniling, cooked)',   '2 tbsp',   30, 86, 0, 8, 6),
-- ── Beef cuts — Medium Fat ────────────────────────────────────────────────────
('00000000-0000-0000-0000-000000000105', 'Meat Medium Fat', 'Beef Brisket (Pecho, boiled)',     '1 slice',  30, 86, 0, 8, 6),
('00000000-0000-0000-0000-000000000106', 'Meat Medium Fat', 'Beef Shank (Bulalo, boiled)',      '1 slice',  30, 86, 0, 8, 6),
-- ── Chicken cuts — Medium Fat ─────────────────────────────────────────────────
('00000000-0000-0000-0000-000000000107', 'Meat Medium Fat', 'Chicken Thigh (boiled, skinless)', '1 slice',  30, 86, 0, 8, 6),
('00000000-0000-0000-0000-000000000108', 'Meat Medium Fat', 'Chicken Leg (boiled, skinless)',   '1 slice',  30, 86, 0, 8, 6),
-- ── Processed meats — Medium Fat ─────────────────────────────────────────────
('00000000-0000-0000-0000-000000000109', 'Meat Medium Fat', 'Ham (sliced)',                     '1 slice',  30, 86, 0, 8, 6),
('00000000-0000-0000-0000-000000000110', 'Meat Medium Fat', 'Luncheon Meat (Spam)',             '1 slice',  30, 86, 0, 8, 6),
('00000000-0000-0000-0000-000000000111', 'Meat Medium Fat', 'Hotdog (boiled)',                  '1 piece',  50, 86, 0, 8, 6),
('00000000-0000-0000-0000-000000000112', 'Meat Medium Fat', 'Tocino (cured pork, cooked)',      '1 slice',  30, 86, 0, 8, 6),
('00000000-0000-0000-0000-000000000113', 'Meat Medium Fat', 'Tapa (cured beef, cooked)',        '1 slice',  30, 86, 0, 8, 6),
-- ── High Fat cuts ─────────────────────────────────────────────────────────────
('00000000-0000-0000-0000-000000000114', 'Meat High Fat',   'Liempo (Pork Belly, boiled)',      '1 slice',  30, 122, 0, 8, 10),
('00000000-0000-0000-0000-000000000115', 'Meat High Fat',   'Longganisa (cooked)',              '1 piece',  35, 122, 0, 8, 10),
('00000000-0000-0000-0000-000000000116', 'Meat High Fat',   'Chorizo (cooked)',                 '1 piece',  35, 122, 0, 8, 10)
ON CONFLICT (id) DO NOTHING;
