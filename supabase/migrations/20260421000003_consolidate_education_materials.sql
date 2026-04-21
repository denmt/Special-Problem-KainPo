-- Consolidate nutrition_articles into education_materials.
-- General library items: rnd_id = NULL (seeded by admin, visible to all patients).
-- RND materials:         rnd_id = <id> (uploaded by that RND, assigned per patient).

-- 1. Extend education_materials to support general library articles
ALTER TABLE public.education_materials
  ALTER COLUMN rnd_id    DROP NOT NULL,
  ALTER COLUMN file_name DROP NOT NULL,
  ADD COLUMN IF NOT EXISTS category     TEXT,
  ADD COLUMN IF NOT EXISTS source       TEXT,
  ADD COLUMN IF NOT EXISTS content_type TEXT
    CHECK (content_type IN ('article', 'infographic', 'video'));

-- 2. RLS: any authenticated user can read general library materials (rnd_id IS NULL)
DROP POLICY IF EXISTS "patients_read_general_library" ON public.education_materials;
CREATE POLICY "patients_read_general_library"
  ON public.education_materials
  FOR SELECT
  USING (rnd_id IS NULL);

-- 3. Seed the 8 general nutrition articles
INSERT INTO public.education_materials
  (rnd_id, title, description, category, content_type, source, source_url, material_kind)
VALUES
  (
    NULL,
    'Pinggang Pinoy Adults',
    'The official Philippine food guide showing recommended food group portions for Filipino adults using a plate model.',
    'Filipino Nutrition Guidelines',
    'infographic',
    'FNRI-DOST',
    'https://fnri.dost.gov.ph/images/sources/PinggangPinoy-Adult.pdf',
    'link'
  ),
  (
    NULL,
    'A "10 Kumainments" Series',
    'The 10 nutritional commandments for Filipinos — a fun and practical guide to healthy eating based on the Nutritional Guidelines for Filipinos.',
    'Filipino Nutrition Guidelines',
    'article',
    'NNC Visayas',
    'https://nnc.gov.ph/visayas-region/a-10-kumainments-series/',
    'link'
  ),
  (
    NULL,
    'PDRI Basics',
    'Philippine Dietary Reference Intakes (PDRI) reference tables for energy, macronutrients, and micronutrients across different age groups and life stages.',
    'Dietary Reference Intakes',
    'infographic',
    'FNRI-DOST',
    'https://www.fnri.dost.gov.ph/images/sources/PDRI-Tables.pdf',
    'link'
  ),
  (
    NULL,
    'Nutritional Guidelines for Filipinos: A Prescription to Good Nutrition',
    'An overview of the evidence-based nutritional guidelines developed for Filipinos, covering key dietary recommendations for health and disease prevention.',
    'Filipino Nutrition Guidelines',
    'article',
    'FNRI-DOST',
    'https://www.fnri.dost.gov.ph/index.php/publications/writers-pool-corner/57-food-and-nutrition/204-nutritional-guidelines-for-filipinos-a-prescription-to-good-nutrition',
    'link'
  ),
  (
    NULL,
    '7 Healthier Versions of Classic Filipino Merienda',
    'Discover nutritious twists on beloved Filipino snacks — practical ideas for enjoying merienda without compromising your health goals.',
    'Healthy Eating Tips',
    'article',
    'Recepedia PH',
    'https://www.recepedia.com/ph/articles/diet-healthy-lifestyle/diet-nutrition/healthy-filipino-merienda.html',
    'link'
  ),
  (
    NULL,
    'How to Read Nutritional Facts and Product Labels',
    'A practical guide for Filipino consumers on understanding food labels — serving sizes, nutrients, % daily values, and how to make smarter choices at the grocery.',
    'Healthy Eating Tips',
    'article',
    'Nutrifoods PH',
    'https://www.nutrifoods.com.ph/how-to-read-nutritional-facts-and-product-labels-a-guide-for-smarter-food-choices-in-the-philippines/stories/',
    'link'
  ),
  (
    NULL,
    'DOH Food Safety Guide',
    'A comprehensive food safety reference from the Department of Health — covering safe food handling, storage, preparation, and preventing foodborne illness.',
    'Food Safety',
    'article',
    'DOH-CAR',
    'https://caro.doh.gov.ph/wp-content/uploads/2014/09/food-safety.pdf',
    'link'
  ),
  (
    NULL,
    'WASH: Water, Sanitation and Hygiene Guidelines',
    'WHO guidelines on Water, Sanitation, and Hygiene (WASH) — covering safe water access, proper sanitation practices, and hygiene habits that directly impact nutrition and health outcomes.',
    'Food Safety',
    'article',
    'World Health Organization (WHO)',
    'https://www.who.int/health-topics/water-sanitation-and-hygiene-wash#tab=tab_1',
    'link'
  )
ON CONFLICT DO NOTHING;

-- 4. Drop nutrition_articles — education_materials is now the single source of truth
DROP TABLE IF EXISTS public.nutrition_articles CASCADE;
