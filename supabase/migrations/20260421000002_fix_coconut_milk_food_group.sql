-- Coconut milk (Gata) belongs to Fat group, not Milk.
-- Correct values: Fat group, 2 tbsp serving, 30g weight, 45 kcal, 0 carbs, 0 protein, 5g fat

-- Update existing entry if it exists (any food group)
UPDATE public.food_exchanges
SET
  food_group   = 'Fat',
  measure      = '2 tbsp',
  weight_g     = 30,
  calories     = 45,
  carbs_g      = 0,
  protein_g    = 0,
  fat_g        = 5
WHERE LOWER(name) LIKE '%coconut milk%'
   OR LOWER(name) LIKE '%gata%';

-- Insert if it doesn't exist yet
INSERT INTO public.food_exchanges (food_group, name, measure, weight_g, calories, carbs_g, protein_g, fat_g)
SELECT 'Fat', 'Coconut Milk (Gata)', '2 tbsp', 30, 45, 0, 0, 5
WHERE NOT EXISTS (
  SELECT 1 FROM public.food_exchanges
  WHERE LOWER(name) LIKE '%coconut milk%' OR LOWER(name) LIKE '%gata%'
);
