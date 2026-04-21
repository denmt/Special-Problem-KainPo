-- Fix education module RLS recursion and make policies robust for nested reads.

-- Helper functions to avoid policy-to-policy recursion.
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

-- Recreate assignment policies using helper functions.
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

-- Keep materials policies explicit and idempotent.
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
