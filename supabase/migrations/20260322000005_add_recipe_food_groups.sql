-- Stores the pre-classified food exchange groups present in each recipe's ingredients.
-- Populated by the POST /api/v1/education/classify-recipes background job.
ALTER TABLE public.recipes
    ADD COLUMN IF NOT EXISTS food_groups TEXT[] DEFAULT ARRAY[]::TEXT[];

-- Index for array overlap queries (used by the meal planner)
CREATE INDEX IF NOT EXISTS idx_recipes_food_groups
    ON public.recipes USING GIN (food_groups);
