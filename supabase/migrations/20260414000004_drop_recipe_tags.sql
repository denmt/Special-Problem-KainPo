-- Drop meal_role from recipes — side-dish selection moved to
-- food_exchanges.meal_context (FEL item level).
-- flavor_profile and texture_type are kept for display / future use.
-- protein_type is kept — used by the diversity scoring algorithm.

ALTER TABLE public.recipes
  DROP COLUMN IF EXISTS meal_role;

DROP INDEX IF EXISTS idx_recipes_meal_role;
