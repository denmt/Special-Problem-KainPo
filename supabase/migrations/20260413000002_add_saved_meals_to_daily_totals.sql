-- Track which meal slots have been saved/locked for the day.
-- Stored as a text array on daily_totals so no extra table is needed.
ALTER TABLE public.daily_totals
  ADD COLUMN IF NOT EXISTS saved_meals text[] NOT NULL DEFAULT '{}';
