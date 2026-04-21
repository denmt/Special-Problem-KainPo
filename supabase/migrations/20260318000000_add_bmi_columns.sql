-- Add BMI and BMI category columns to patients table
-- BMI is computed from height_cm and weight_kg using the standard formula: weight / (height_m^2)
-- BMI category uses Asia-Pacific (WHO) cut-offs for Filipino population

ALTER TABLE public.patients
    ADD COLUMN bmi NUMERIC,
    ADD COLUMN bmi_category TEXT CHECK (bmi_category IN ('Underweight', 'Normal', 'Overweight', 'Obese'));

-- Backfill existing rows
UPDATE public.patients
SET
    bmi = ROUND(weight_kg / POWER(height_cm / 100.0, 2), 2),
    bmi_category = CASE
        WHEN weight_kg / POWER(height_cm / 100.0, 2) < 18.5 THEN 'Underweight'
        WHEN weight_kg / POWER(height_cm / 100.0, 2) <= 22.9 THEN 'Normal'
        WHEN weight_kg / POWER(height_cm / 100.0, 2) <= 24.9 THEN 'Overweight'
        ELSE 'Obese'
    END
WHERE bmi IS NULL AND height_cm > 0;
