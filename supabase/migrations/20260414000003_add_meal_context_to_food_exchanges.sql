-- Add meal_context to food_exchanges so the meal planner can filter
-- to items that are appropriate standalone side dishes / additions.
--
-- Values:
--   'side'       -- standalone side dish (cooked vegetable, whole fruit, glass of
--                   milk, pandesal, fish fillet, egg) — appears in ADD ON THE SIDE
--   'snack'      -- appropriate as a between-meal snack (kakanin, banana chips, taho,
--                   candy) — used by the snack slot builder
--   'drink'      -- drinkable form (milk, juice) — may also appear as side for Breakfast
--   'ingredient' -- cooking ingredient / condiment (oil, raw sugar, vinegar, spices)
--                   — NEVER appears as a side suggestion
--   NULL         -- untagged; falls back to keyword-preferred random selection

ALTER TABLE public.food_exchanges
  ADD COLUMN IF NOT EXISTS meal_context TEXT;

-- ── Auto-tag obvious cooking ingredients ─────────────────────────────────────
-- These should never appear as "add on the side" regardless of group.
UPDATE public.food_exchanges
SET meal_context = 'ingredient'
WHERE meal_context IS NULL
  AND (
    item_name ILIKE '%oil%'
    OR item_name ILIKE '%lard%'
    OR item_name ILIKE '%shortening%'
    OR item_name ILIKE '%margarine%'
    OR item_name ILIKE '%sugar%'
    OR item_name ILIKE '%syrup%'
    OR item_name ILIKE '%honey%'
    OR item_name ILIKE '%arnibal%'
    OR item_name ILIKE '%molasses%'
    OR item_name ILIKE '%jam%'
    OR item_name ILIKE '%jell%'
    OR item_name ILIKE '%condensed%'
    OR item_name ILIKE '%evaporated%'
    OR item_name ILIKE '%vinegar%'
    OR item_name ILIKE '%sauce%'
    OR item_name ILIKE '%paste%'
    OR item_name ILIKE '%powder%'
    OR item_name ILIKE '%raw%'
    OR item_name ILIKE '%leaves%'
    OR item_name ILIKE '%dried%'
    OR item_name ILIKE '%flour%'
  );

-- ── Auto-tag obvious standalone side foods ────────────────────────────────────

-- Fresh whole fruits → side
UPDATE public.food_exchanges
SET meal_context = 'side'
WHERE meal_context IS NULL
  AND group_name = 'Fruit'
  AND item_name NOT ILIKE '%juice%'
  AND item_name NOT ILIKE '%canned%'
  AND item_name NOT ILIKE '%dried%'
  AND item_name NOT ILIKE '%champoy%'
  AND item_name NOT ILIKE '%raisins%'
  AND item_name NOT ILIKE '%prunes%';

-- Remaining fruits (juice, canned) → drink or snack
UPDATE public.food_exchanges
SET meal_context = 'drink'
WHERE meal_context IS NULL
  AND group_name = 'Fruit'
  AND item_name ILIKE '%juice%';

-- Milk (drinkable forms) → drink
UPDATE public.food_exchanges
SET meal_context = 'drink'
WHERE meal_context IS NULL
  AND group_name IN ('Milk Whole', 'Milk Low Fat', 'Milk Non-fat')
  AND item_name NOT ILIKE '%condensed%'
  AND item_name NOT ILIKE '%evaporated%'
  AND item_name NOT ILIKE '%cream%';

-- Bread / pandesal / biscuits → side (breakfast accompaniment)
UPDATE public.food_exchanges
SET meal_context = 'side'
WHERE meal_context IS NULL
  AND group_name = 'Rice C'
  AND (
    item_name ILIKE '%pan de sal%'
    OR item_name ILIKE '%pandesal%'
    OR item_name ILIKE '%bread%'
    OR item_name ILIKE '%biscuit%'
    OR item_name ILIKE '%cracker%'
    OR item_name ILIKE '%ensaymada%'
    OR item_name ILIKE '%mamon%'
    OR item_name ILIKE '%monay%'
    OR item_name ILIKE '%tinapay%'
  );

-- Rice B (plain rice, cooked rice) → side for main meals
UPDATE public.food_exchanges
SET meal_context = 'side'
WHERE meal_context IS NULL
  AND group_name = 'Rice B'
  AND (
    item_name ILIKE '%plain rice%'
    OR item_name ILIKE '%white rice%'
    OR item_name ILIKE '%cooked rice%'
    OR item_name ILIKE '%kanin%'
    OR item_name ILIKE '%red rice%'
    OR item_name ILIKE '%brown rice%'
  );

-- Rice A / kakanin / root crops → snack
UPDATE public.food_exchanges
SET meal_context = 'snack'
WHERE meal_context IS NULL
  AND group_name = 'Rice A'
  AND (
    item_name ILIKE '%kamote%'
    OR item_name ILIKE '%gabi%'
    OR item_name ILIKE '%cassava%'
    OR item_name ILIKE '%sago%'
    OR item_name ILIKE '%saging saba%'
    OR item_name ILIKE '%noodle%'
    OR item_name ILIKE '%bihon%'
    OR item_name ILIKE '%sotanghon%'
  );

-- Rice B kakanin → snack
UPDATE public.food_exchanges
SET meal_context = 'snack'
WHERE meal_context IS NULL
  AND group_name = 'Rice B'
  AND (
    item_name ILIKE '%puto%'
    OR item_name ILIKE '%suman%'
    OR item_name ILIKE '%bibingka%'
    OR item_name ILIKE '%espasol%'
    OR item_name ILIKE '%palitaw%'
    OR item_name ILIKE '%biko%'
    OR item_name ILIKE '%sapin%'
    OR item_name ILIKE '%maja%'
    OR item_name ILIKE '%kutsinta%'
    OR item_name ILIKE '%kakanin%'
  );

-- Sugar group: candy, chips, taho → snack; rest are ingredients
UPDATE public.food_exchanges
SET meal_context = 'snack'
WHERE meal_context IS NULL
  AND group_name = 'Sugar'
  AND (
    item_name ILIKE '%candy%'
    OR item_name ILIKE '%taho%'
    OR item_name ILIKE '%banana chips%'
    OR item_name ILIKE '%chicharon%'
    OR item_name ILIKE '%polvoron%'
    OR item_name ILIKE '%yema%'
    OR item_name ILIKE '%pastillas%'
    OR item_name ILIKE '%ube jam%'
  );

-- Meat / fish / seafood as standalone cooked proteins → side
UPDATE public.food_exchanges
SET meal_context = 'side'
WHERE meal_context IS NULL
  AND group_name IN ('Meat Low Fat', 'Meat Medium Fat', 'Meat High Fat')
  AND calories > 0;

-- Cooked vegetables (non-raw, non-aromatic) → side
UPDATE public.food_exchanges
SET meal_context = 'side'
WHERE meal_context IS NULL
  AND group_name = 'Vegetable'
  AND calories > 0
  AND item_name NOT ILIKE '%raw%'
  AND item_name NOT ILIKE '%leaves%'
  AND item_name NOT ILIKE '%onion%'
  AND item_name NOT ILIKE '%garlic%'
  AND item_name NOT ILIKE '%leek%'
  AND item_name NOT ILIKE '%celery%'
  AND item_name NOT ILIKE '%shallot%';

-- Everything remaining with 0 calories → ingredient (free food)
UPDATE public.food_exchanges
SET meal_context = 'ingredient'
WHERE meal_context IS NULL
  AND calories = 0;
