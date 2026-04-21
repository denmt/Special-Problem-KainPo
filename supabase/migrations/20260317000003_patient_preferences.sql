-- Supabase Migration #4: Patient Dietary Preferences and Allergies
-- Add columns to capture food preferences and allergies for the meal planning generation.

ALTER TABLE public.patients 
ADD COLUMN IF NOT EXISTS food_allergies TEXT[] DEFAULT ARRAY[]::TEXT[],
ADD COLUMN IF NOT EXISTS dietary_preferences TEXT[] DEFAULT ARRAY[]::TEXT[];
