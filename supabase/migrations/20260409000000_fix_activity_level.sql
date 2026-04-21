-- Add activity_level to user_profiles (it was dropped from patients in 20260318000001).
-- Backend enum values: bedrest, sedentary, light, moderate, very_active.
ALTER TABLE public.user_profiles
  ADD COLUMN IF NOT EXISTS activity_level TEXT
    CHECK (activity_level IN ('bedrest', 'sedentary', 'light', 'moderate', 'very_active'));
