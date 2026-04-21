-- Targeted education file sharing + read tracking
-- Stores files in Supabase Storage and assignment metadata in Postgres.

-- 1) Storage bucket for uploaded education files
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'education-materials',
  'education-materials',
  false,
  10485760,
  ARRAY[
    'application/pdf',
    'image/png',
    'image/jpeg',
    'image/webp',
    'video/mp4',
    'video/webm',
    'video/quicktime',
    'video/x-msvideo',
    'video/3gpp',
    'video/3gpp2',
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'application/msword'
  ]
)
ON CONFLICT (id) DO UPDATE
SET
  public = EXCLUDED.public,
  file_size_limit = EXCLUDED.file_size_limit,
  allowed_mime_types = EXCLUDED.allowed_mime_types;

-- 2) File metadata table
CREATE TABLE IF NOT EXISTS public.education_materials (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  rnd_id UUID NOT NULL REFERENCES public.rnds(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  description TEXT,
  material_kind TEXT NOT NULL DEFAULT 'file',
  source_url TEXT,
  bucket_name TEXT NOT NULL DEFAULT 'education-materials',
  file_path TEXT,
  file_name TEXT NOT NULL,
  mime_type TEXT,
  file_size BIGINT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (bucket_name, file_path)
);

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint
    WHERE conname = 'education_materials_kind_check'
  ) THEN
    ALTER TABLE public.education_materials
      ADD CONSTRAINT education_materials_kind_check
      CHECK (material_kind IN ('file', 'link'));
  END IF;
END $$;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint
    WHERE conname = 'education_materials_file_link_check'
  ) THEN
    ALTER TABLE public.education_materials
      ADD CONSTRAINT education_materials_file_link_check
      CHECK (
        (material_kind = 'file' AND file_path IS NOT NULL)
        OR (material_kind = 'link' AND source_url IS NOT NULL)
      );
  END IF;
END $$;

-- 3) Assignment + read-receipt table (material -> specific patient)
CREATE TABLE IF NOT EXISTS public.patient_education_materials (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  material_id UUID NOT NULL REFERENCES public.education_materials(id) ON DELETE CASCADE,
  patient_id UUID NOT NULL REFERENCES public.patients(id) ON DELETE CASCADE,
  assigned_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  is_read BOOLEAN NOT NULL DEFAULT false,
  read_at TIMESTAMPTZ,
  UNIQUE (material_id, patient_id)
);

CREATE INDEX IF NOT EXISTS idx_education_materials_rnd_id
  ON public.education_materials (rnd_id, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_patient_education_materials_patient_id
  ON public.patient_education_materials (patient_id, assigned_at DESC);

CREATE INDEX IF NOT EXISTS idx_patient_education_materials_material_id
  ON public.patient_education_materials (material_id);

ALTER TABLE public.education_materials ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.patient_education_materials ENABLE ROW LEVEL SECURITY;

-- Helper functions to avoid RLS recursion between education tables
CREATE OR REPLACE FUNCTION public.rnd_owns_education_material(p_material_id UUID)
RETURNS BOOLEAN
LANGUAGE sql
SECURITY DEFINER
STABLE
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.education_materials em
    JOIN public.rnds r ON r.id = em.rnd_id
    WHERE em.id = p_material_id
      AND r.user_id = auth.uid()
  );
$$;

CREATE OR REPLACE FUNCTION public.rnd_manages_patient(p_patient_id UUID)
RETURNS BOOLEAN
LANGUAGE sql
SECURITY DEFINER
STABLE
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.patients p
    JOIN public.rnds r ON r.id = p.rnd_id
    WHERE p.id = p_patient_id
      AND r.user_id = auth.uid()
  );
$$;

-- 4) RLS for file metadata
DROP POLICY IF EXISTS "rnds_manage_education_materials" ON public.education_materials;
CREATE POLICY "rnds_manage_education_materials"
  ON public.education_materials
  FOR ALL
  USING (
    rnd_id IN (SELECT id FROM public.rnds WHERE user_id = auth.uid())
  )
  WITH CHECK (
    rnd_id IN (SELECT id FROM public.rnds WHERE user_id = auth.uid())
  );

DROP POLICY IF EXISTS "patients_read_assigned_education_materials" ON public.education_materials;
CREATE POLICY "patients_read_assigned_education_materials"
  ON public.education_materials
  FOR SELECT
  USING (
    EXISTS (
      SELECT 1
      FROM public.patient_education_materials pem
      JOIN public.patients p ON p.id = pem.patient_id
      WHERE pem.material_id = education_materials.id
        AND p.user_id = auth.uid()
    )
  );

-- 5) RLS for assignment rows
DROP POLICY IF EXISTS "rnds_manage_patient_education_assignments" ON public.patient_education_materials;
CREATE POLICY "rnds_manage_patient_education_assignments"
  ON public.patient_education_materials
  FOR ALL
  USING (
    public.rnd_manages_patient(patient_education_materials.patient_id)
    AND public.rnd_owns_education_material(patient_education_materials.material_id)
  )
  WITH CHECK (
    public.rnd_manages_patient(patient_education_materials.patient_id)
    AND public.rnd_owns_education_material(patient_education_materials.material_id)
  );

DROP POLICY IF EXISTS "patients_read_own_education_assignments" ON public.patient_education_materials;
CREATE POLICY "patients_read_own_education_assignments"
  ON public.patient_education_materials
  FOR SELECT
  USING (
    patient_id IN (SELECT id FROM public.patients WHERE user_id = auth.uid())
  );

-- 6) Backend function used by frontend file-view event to mark read receipts
CREATE OR REPLACE FUNCTION public.mark_patient_material_read(p_material_id UUID)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_patient_id UUID;
BEGIN
  SELECT id
    INTO v_patient_id
  FROM public.patients
  WHERE user_id = auth.uid();

  IF v_patient_id IS NULL THEN
    RAISE EXCEPTION 'Patient profile not found for current user';
  END IF;

  UPDATE public.patient_education_materials
     SET is_read = true,
         read_at = COALESCE(read_at, NOW())
   WHERE material_id = p_material_id
     AND patient_id = v_patient_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Material is not assigned to this patient';
  END IF;
END;
$$;

REVOKE ALL ON FUNCTION public.mark_patient_material_read(UUID) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.mark_patient_material_read(UUID) TO authenticated;

-- 7) Storage object policies for secure file access
DROP POLICY IF EXISTS "rnds_insert_education_files" ON storage.objects;
CREATE POLICY "rnds_insert_education_files"
  ON storage.objects
  FOR INSERT
  TO authenticated
  WITH CHECK (
    bucket_id = 'education-materials'
    AND split_part(name, '/', 1) = 'rnd'
    AND split_part(name, '/', 2) IN (
      SELECT id::text FROM public.rnds WHERE user_id = auth.uid()
    )
  );

DROP POLICY IF EXISTS "rnds_update_education_files" ON storage.objects;
CREATE POLICY "rnds_update_education_files"
  ON storage.objects
  FOR UPDATE
  TO authenticated
  USING (
    bucket_id = 'education-materials'
    AND split_part(name, '/', 1) = 'rnd'
    AND split_part(name, '/', 2) IN (
      SELECT id::text FROM public.rnds WHERE user_id = auth.uid()
    )
  )
  WITH CHECK (
    bucket_id = 'education-materials'
    AND split_part(name, '/', 1) = 'rnd'
    AND split_part(name, '/', 2) IN (
      SELECT id::text FROM public.rnds WHERE user_id = auth.uid()
    )
  );

DROP POLICY IF EXISTS "rnds_delete_education_files" ON storage.objects;
CREATE POLICY "rnds_delete_education_files"
  ON storage.objects
  FOR DELETE
  TO authenticated
  USING (
    bucket_id = 'education-materials'
    AND split_part(name, '/', 1) = 'rnd'
    AND split_part(name, '/', 2) IN (
      SELECT id::text FROM public.rnds WHERE user_id = auth.uid()
    )
  );

DROP POLICY IF EXISTS "education_files_read_for_rnd_and_assigned_patients" ON storage.objects;
CREATE POLICY "education_files_read_for_rnd_and_assigned_patients"
  ON storage.objects
  FOR SELECT
  TO authenticated
  USING (
    bucket_id = 'education-materials'
    AND (
      (
        split_part(name, '/', 1) = 'rnd'
        AND split_part(name, '/', 2) IN (
          SELECT id::text FROM public.rnds WHERE user_id = auth.uid()
        )
      )
      OR EXISTS (
        SELECT 1
        FROM public.education_materials em
        JOIN public.patient_education_materials pem ON pem.material_id = em.id
        JOIN public.patients p ON p.id = pem.patient_id
        WHERE em.bucket_name = storage.objects.bucket_id
          AND em.file_path = storage.objects.name
          AND p.user_id = auth.uid()
      )
    )
  );
