-- Add flavor/texture tagging columns to recipes.
-- These are populated by the LLM batch-tagging workflow and kept for
-- display purposes and potential future use.
-- protein_type (added in 000001) drives the weekly diversity scoring.

ALTER TABLE public.recipes
  ADD COLUMN IF NOT EXISTS flavor_profile TEXT,   -- 'savory' | 'sweet' | 'sour' | 'spicy' | 'bland'
  ADD COLUMN IF NOT EXISTS texture_type   TEXT;   -- 'soupy' | 'saucy' | 'dry' | 'crispy'

-- Note: meal_role was considered but dropped — see 000004.
-- Side-dish intelligence lives in food_exchanges.meal_context instead.
