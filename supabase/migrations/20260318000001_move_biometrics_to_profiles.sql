-- Move biometric/diet columns from patients to user_profiles
-- Remove gender and activity_level (no longer needed)

-- 1. Add new columns to user_profiles
ALTER TABLE public.user_profiles
    ADD COLUMN IF NOT EXISTS date_of_birth DATE,
    ADD COLUMN IF NOT EXISTS height_cm NUMERIC,
    ADD COLUMN IF NOT EXISTS weight_kg NUMERIC,
    ADD COLUMN IF NOT EXISTS bmi NUMERIC,
    ADD COLUMN IF NOT EXISTS bmi_category TEXT CHECK (bmi_category IN ('Underweight', 'Normal', 'Overweight', 'Obese')),
    ADD COLUMN IF NOT EXISTS food_allergies TEXT[] DEFAULT ARRAY[]::TEXT[],
    ADD COLUMN IF NOT EXISTS dietary_preferences TEXT[] DEFAULT ARRAY[]::TEXT[];

-- 2. Migrate existing data from patients to user_profiles (only base columns that exist)
UPDATE public.user_profiles up
SET
    date_of_birth = p.date_of_birth,
    height_cm = p.height_cm,
    weight_kg = p.weight_kg,
    bmi = CASE WHEN p.height_cm > 0 THEN ROUND(p.weight_kg / POWER(p.height_cm / 100.0, 2), 2) ELSE NULL END,
    bmi_category = CASE
        WHEN p.height_cm > 0 AND p.weight_kg / POWER(p.height_cm / 100.0, 2) < 18.5 THEN 'Underweight'
        WHEN p.height_cm > 0 AND p.weight_kg / POWER(p.height_cm / 100.0, 2) <= 22.9 THEN 'Normal'
        WHEN p.height_cm > 0 AND p.weight_kg / POWER(p.height_cm / 100.0, 2) <= 24.9 THEN 'Overweight'
        WHEN p.height_cm > 0 THEN 'Obese'
        ELSE NULL
    END
FROM public.patients p
WHERE p.profile_id = up.id;

-- 3. Make patients columns nullable (keep for backward compat, but no longer required)
ALTER TABLE public.patients
    ALTER COLUMN date_of_birth DROP NOT NULL,
    ALTER COLUMN height_cm DROP NOT NULL,
    ALTER COLUMN weight_kg DROP NOT NULL;

-- 4. Drop gender and activity_level columns from patients
ALTER TABLE public.patients
    DROP COLUMN IF EXISTS gender,
    DROP COLUMN IF EXISTS activity_level;

-- 5. Allow authenticated users to update their own profile
CREATE POLICY "Users can update own profile"
    ON public.user_profiles
    FOR UPDATE
    USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

-- 6. Allow authenticated users to insert into patients
CREATE POLICY "Patients can insert own record"
    ON public.patients
    FOR INSERT
    WITH CHECK (
        auth.uid() = (SELECT user_id FROM public.user_profiles WHERE id = profile_id)
    );

-- 7. Allow patients to read their own record
CREATE POLICY "Patients can read own record"
    ON public.patients
    FOR SELECT
    USING (
        auth.uid() = (SELECT user_id FROM public.user_profiles WHERE id = profile_id)
    );
