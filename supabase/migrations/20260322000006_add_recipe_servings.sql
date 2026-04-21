-- Stores how many servings a scraped recipe makes.
-- Used to scale ingredients_raw down to 1-person portions (÷ servings)
-- so they can be meaningfully compared to FNRI FEL exchange values.
ALTER TABLE public.recipes
    ADD COLUMN IF NOT EXISTS servings INTEGER DEFAULT 1;
