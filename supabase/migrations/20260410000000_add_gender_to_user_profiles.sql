-- patient-setup saves gender to user_profiles but the column was never added there.
-- The migration 20260318000001 dropped gender from patients but forgot to add it to user_profiles.
-- This caused the entire user_profiles update in patient-setup to fail silently,
-- meaning weight, height, DOB, activity_level were never saved either.

ALTER TABLE public.user_profiles
  ADD COLUMN IF NOT EXISTS gender TEXT CHECK (gender IN ('male', 'female'));
