-- Prevent duplicate checklist check-offs for the same FEL ingredient
-- on the same patient / date / meal in daily_food_logs.

CREATE UNIQUE INDEX IF NOT EXISTS daily_food_logs_plan_item_uniq
    ON public.daily_food_logs (patient_id, log_date, meal_time, food_exchange_id)
    WHERE food_exchange_id IS NOT NULL;

CREATE INDEX IF NOT EXISTS daily_food_logs_patient_date_idx
    ON public.daily_food_logs (patient_id, log_date);
