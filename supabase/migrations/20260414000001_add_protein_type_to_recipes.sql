-- Add protein_type to recipes for meal plan variety enforcement.
-- Derived from ingredients_raw (more reliable than recipe name alone).
-- ingredients_raw is a JSONB array of strings — cast to text for ILIKE matching.

ALTER TABLE public.recipes
  ADD COLUMN IF NOT EXISTS protein_type TEXT;

UPDATE public.recipes SET protein_type =
  CASE
    -- Chicken — check both English and Filipino terms
    WHEN (ingredients_raw::text ILIKE '%chicken%'
       OR ingredients_raw::text ILIKE '%manok%'
       OR ingredients_raw::text ILIKE '%inasal%')
      THEN 'chicken'

    -- Pork — broadest category, many Filipino dishes
    WHEN (ingredients_raw::text ILIKE '%pork%'
       OR ingredients_raw::text ILIKE '%baboy%'
       OR ingredients_raw::text ILIKE '%liempo%'
       OR ingredients_raw::text ILIKE '%kasim%'
       OR ingredients_raw::text ILIKE '%pigue%'
       OR ingredients_raw::text ILIKE '%lechon%'
       OR ingredients_raw::text ILIKE '%longanisa%'
       OR ingredients_raw::text ILIKE '%longganisa%'
       OR ingredients_raw::text ILIKE '%tocino%'
       OR ingredients_raw::text ILIKE '%chorizo%'
       OR ingredients_raw::text ILIKE '%dinuguan%'
       OR ingredients_raw::text ILIKE '%pork blood%'
       OR ingredients_raw::text ILIKE '%pig%')
      THEN 'pork'

    -- Beef
    WHEN (ingredients_raw::text ILIKE '%beef%'
       OR ingredients_raw::text ILIKE '%baka%'
       OR ingredients_raw::text ILIKE '%bulalo%'
       OR ingredients_raw::text ILIKE '%ox%'
       OR ingredients_raw::text ILIKE '%tripe%'
       OR ingredients_raw::text ILIKE '%callos%')
      THEN 'beef'

    -- Fish — specific species + generic terms
    WHEN (ingredients_raw::text ILIKE '%bangus%'
       OR ingredients_raw::text ILIKE '%tilapia%'
       OR ingredients_raw::text ILIKE '%galunggong%'
       OR ingredients_raw::text ILIKE '%tuna%'
       OR ingredients_raw::text ILIKE '%salmon%'
       OR ingredients_raw::text ILIKE '%dilis%'
       OR ingredients_raw::text ILIKE '%tuyo%'
       OR ingredients_raw::text ILIKE '%daing%'
       OR ingredients_raw::text ILIKE '%tinapa%'
       OR ingredients_raw::text ILIKE '%lapu-lapu%'
       OR ingredients_raw::text ILIKE '%maya-maya%'
       OR ingredients_raw::text ILIKE '%pompano%'
       OR ingredients_raw::text ILIKE '%isda%'
       OR ingredients_raw::text ILIKE '% fish%')
      THEN 'fish'

    -- Seafood (non-fish)
    WHEN (ingredients_raw::text ILIKE '%shrimp%'
       OR ingredients_raw::text ILIKE '%hipon%'
       OR ingredients_raw::text ILIKE '%squid%'
       OR ingredients_raw::text ILIKE '%pusit%'
       OR ingredients_raw::text ILIKE '%crab%'
       OR ingredients_raw::text ILIKE '%alimango%'
       OR ingredients_raw::text ILIKE '%alimasag%'
       OR ingredients_raw::text ILIKE '%tahong%'
       OR ingredients_raw::text ILIKE '%talaba%'
       OR ingredients_raw::text ILIKE '%mussel%'
       OR ingredients_raw::text ILIKE '%clam%'
       OR ingredients_raw::text ILIKE '%oyster%'
       OR ingredients_raw::text ILIKE '%halaan%')
      THEN 'seafood'

    -- Egg
    WHEN (ingredients_raw::text ILIKE '%egg%'
       OR ingredients_raw::text ILIKE '%itlog%')
      THEN 'egg'

    -- Tofu
    WHEN (ingredients_raw::text ILIKE '%tofu%'
       OR ingredients_raw::text ILIKE '%tokwa%')
      THEN 'tofu'

    -- Vegetable-only (no animal protein matched above)
    WHEN (ingredients_raw::text ILIKE '%kangkong%'
       OR ingredients_raw::text ILIKE '%pechay%'
       OR ingredients_raw::text ILIKE '%ampalaya%'
       OR ingredients_raw::text ILIKE '%sitaw%'
       OR ingredients_raw::text ILIKE '%kalabasa%'
       OR ingredients_raw::text ILIKE '%talong%'
       OR ingredients_raw::text ILIKE '%monggo%'
       OR ingredients_raw::text ILIKE '%mung%')
      THEN 'vegetable'

    ELSE NULL
  END
WHERE protein_type IS NULL;
