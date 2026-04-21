-- Add source tracking and raw ingredients to recipes table
ALTER TABLE public.recipes
    ADD COLUMN IF NOT EXISTS source_url TEXT,
    ADD COLUMN IF NOT EXISTS ingredients_raw TEXT[] DEFAULT ARRAY[]::TEXT[];
