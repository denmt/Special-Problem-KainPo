-- PDRI 2015 (Philippine Dietary Reference Intakes) Seed Data
-- Source: DOST-FNRI, Revised September 2018
-- https://www.fnri.dost.gov.ph/images/sources/PDRI-Tables.pdf
-- Adults only (app restricts signup to 18+)

-- 0. Add gender column to user_profiles
ALTER TABLE public.user_profiles
    ADD COLUMN IF NOT EXISTS gender TEXT CHECK (gender IN ('male', 'female'));

-- 1. Create the PDRI reference table
CREATE TABLE public.pdri_reference (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    life_stage TEXT NOT NULL,          -- 'Adults', 'Pregnant', 'Lactating'
    age_group TEXT NOT NULL,           -- e.g. '19-29 y', '70+ y'
    age_min_months INT NOT NULL,       -- lower bound in months (for programmatic lookup)
    age_max_months INT NOT NULL,       -- upper bound in months (inclusive)
    sex TEXT NOT NULL CHECK (sex IN ('male', 'female')),
    ref_weight_kg NUMERIC NOT NULL,
    energy_kcal INT NOT NULL,
    protein_g NUMERIC NOT NULL,
    -- Acceptable Macronutrient Distribution Range (% of total energy)
    amdr_carbs_min_pct NUMERIC NOT NULL DEFAULT 55,
    amdr_carbs_max_pct NUMERIC NOT NULL DEFAULT 75,
    amdr_protein_min_pct NUMERIC NOT NULL DEFAULT 10,
    amdr_protein_max_pct NUMERIC NOT NULL DEFAULT 15,
    amdr_fat_min_pct NUMERIC NOT NULL DEFAULT 15,
    amdr_fat_max_pct NUMERIC NOT NULL DEFAULT 30,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable RLS
ALTER TABLE public.pdri_reference ENABLE ROW LEVEL SECURITY;

-- Public read access (reference data)
CREATE POLICY "PDRI reference is publicly readable"
    ON public.pdri_reference
    FOR SELECT
    USING (auth.role() = 'authenticated');

-- 2. Seed Recommended Energy Intakes (REI) and Protein (RNI) for Adults
-- Data from PDRI 2015, DOST-FNRI

INSERT INTO public.pdri_reference (life_stage, age_group, age_min_months, age_max_months, sex, ref_weight_kg, energy_kcal, protein_g) VALUES
('Adults', '19-29 y', 228, 359, 'male',   60.5, 2530, 71),
('Adults', '19-29 y', 228, 359, 'female', 52.5, 1930, 62),
('Adults', '30-49 y', 360, 599, 'male',   60.5, 2420, 71),
('Adults', '30-49 y', 360, 599, 'female', 52.5, 1870, 62),
('Adults', '50-59 y', 600, 719, 'male',   60.5, 2420, 71),
('Adults', '50-59 y', 600, 719, 'female', 52.5, 1870, 62),
('Adults', '60-69 y', 720, 839, 'male',   60.5, 2140, 71),
('Adults', '60-69 y', 720, 839, 'female', 52.5, 1610, 62),
('Adults', '70+ y',   840, 1440, 'male',  60.5, 1960, 71),
('Adults', '70+ y',   840, 1440, 'female',52.5, 1540, 62);

-- Pregnant: +300 kcal/day (2nd & 3rd trimester)
-- Lactating: +500 kcal/day
INSERT INTO public.pdri_reference (life_stage, age_group, age_min_months, age_max_months, sex, ref_weight_kg, energy_kcal, protein_g) VALUES
('Pregnant',  '19-29 y', 228, 359, 'female', 52.5, 2230, 71),
('Pregnant',  '30-49 y', 360, 599, 'female', 52.5, 2170, 71),
('Lactating', '19-29 y', 228, 359, 'female', 52.5, 2430, 76),
('Lactating', '30-49 y', 360, 599, 'female', 52.5, 2370, 76);

-- 3. Create index for efficient age-based lookups
CREATE INDEX idx_pdri_age_sex ON public.pdri_reference (sex, age_min_months, age_max_months);
CREATE INDEX idx_pdri_life_stage ON public.pdri_reference (life_stage);
