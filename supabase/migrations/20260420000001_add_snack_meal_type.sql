-- Add "Snack" to the meal_time enum so scraped snack/dessert recipes
-- can be stored as "Snack" and routed to both AM Snack and PM Snack pools.
ALTER TYPE meal_time ADD VALUE IF NOT EXISTS 'Snack';
