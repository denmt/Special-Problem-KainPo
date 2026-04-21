ALTER TABLE public.recipes ADD COLUMN IF NOT EXISTS prep_time_min INTEGER;

-- Curated recipe prep times (prep + cook combined, in minutes)
UPDATE public.recipes SET prep_time_min = 10  WHERE id = '00000000-0000-0000-0001-000000000001'; -- Sinangag
UPDATE public.recipes SET prep_time_min = 50  WHERE id = '00000000-0000-0000-0001-000000000002'; -- Arroz Caldo
UPDATE public.recipes SET prep_time_min = 25  WHERE id = '00000000-0000-0000-0001-000000000003'; -- Champorado
UPDATE public.recipes SET prep_time_min = 10  WHERE id = '00000000-0000-0000-0001-000000000004'; -- Oatmeal Lugaw
UPDATE public.recipes SET prep_time_min = 5   WHERE id = '00000000-0000-0000-0001-000000000005'; -- Saging at Mani
UPDATE public.recipes SET prep_time_min = 25  WHERE id = '00000000-0000-0000-0001-000000000006'; -- Sinigang na Bangus
UPDATE public.recipes SET prep_time_min = 50  WHERE id = '00000000-0000-0000-0001-000000000007'; -- Adobong Manok
UPDATE public.recipes SET prep_time_min = 50  WHERE id = '00000000-0000-0000-0001-000000000008'; -- Ginisang Monggo
UPDATE public.recipes SET prep_time_min = 35  WHERE id = '00000000-0000-0000-0001-000000000009'; -- Tinolang Manok
UPDATE public.recipes SET prep_time_min = 20  WHERE id = '00000000-0000-0000-0001-000000000010'; -- Paksiw na Tilapia
UPDATE public.recipes SET prep_time_min = 25  WHERE id = '00000000-0000-0000-0001-000000000011'; -- Pinakbet
UPDATE public.recipes SET prep_time_min = 120 WHERE id = '00000000-0000-0000-0001-000000000012'; -- Nilagang Baka
UPDATE public.recipes SET prep_time_min = 20  WHERE id = '00000000-0000-0000-0001-000000000013'; -- Chopsuey
UPDATE public.recipes SET prep_time_min = 15  WHERE id = '00000000-0000-0000-0001-000000000014'; -- Ginisang Pechay at Tofu
UPDATE public.recipes SET prep_time_min = 30  WHERE id = '00000000-0000-0000-0001-000000000015'; -- Boiled Kamote
