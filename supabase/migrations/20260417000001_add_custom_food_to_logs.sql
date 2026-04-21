-- Add support for manually entered (custom) food items in daily_food_logs.
-- Custom items have no food_exchange_id (NULL) so we need is_custom to
-- distinguish them from plan-recipe log rows (which also have NULL exchange id).
-- note is visible to the RND in the patient dashboard.

ALTER TABLE public.daily_food_logs
    ADD COLUMN IF NOT EXISTS is_custom BOOLEAN NOT NULL DEFAULT FALSE,
    ADD COLUMN IF NOT EXISTS note      TEXT;
