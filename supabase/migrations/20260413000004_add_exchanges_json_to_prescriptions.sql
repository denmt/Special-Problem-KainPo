-- Restore exchanges_json column that was dropped in the flatten migration.
-- Stores per-food-group exchange targets set by the RND (e.g. rice_a: 3, vegetable: 2).
ALTER TABLE public.prescriptions
  ADD COLUMN IF NOT EXISTS exchanges_json JSONB;
