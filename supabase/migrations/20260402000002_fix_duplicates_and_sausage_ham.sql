-- Fix two issues introduced by migration 20260331000002_add_exchange_components:
--
-- 1. Duplicate rows: the migration had two identical INSERT blocks for hotdog
--    and sausage items, so those items now have 2 rows each in the DB.
--    Keep the row with the lowest id for each (item_name, group_name) pair.
--
-- 2. "Meat Products, Sausage, ham" was removed by an earlier over-broad DELETE
--    (WHERE item_name ILIKE '%sausage%ham%').  Restore the legitimate FEL item.

-- Remove duplicates: for each (item_name, group_name) pair keep the physically
-- earliest row (lowest ctid) and delete any later duplicates.
DELETE FROM food_exchanges a
USING food_exchanges b
WHERE a.item_name  = b.item_name
  AND a.group_name = b.group_name
  AND a.ctid > b.ctid;

-- Restore the FEL Meat Medium Fat sausage/ham item that was incorrectly deleted
INSERT INTO food_exchanges
  (group_name, item_name, measure, weight_g, calories, protein_g, carbs_g, fats_g)
VALUES
  ('Meat Medium Fat', 'Meat Products, Sausage, ham', '2 pcs', 55, 86, 8, 0, 6)
ON CONFLICT DO NOTHING;
