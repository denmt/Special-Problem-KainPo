-- Add additions JSONB column to meal_plan_items.
-- Each row with a recipe_id may have an array of suggested side items
-- (ExchangeItem objects) that were calculated when the plan was generated
-- or when the recipe was swapped. Persisting here prevents random re-generation.

ALTER TABLE public.meal_plan_items
  ADD COLUMN IF NOT EXISTS additions JSONB NOT NULL DEFAULT '[]';

-- Drop the old meal_plan_daily_additions workaround table if it exists.
DROP TABLE IF EXISTS public.meal_plan_daily_additions;
