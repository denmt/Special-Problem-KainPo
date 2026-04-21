-- Allow RNDs to read meal plans and meal plan items for their own patients.
-- Without this policy, the Meal Plan tab in rnd-patient/[id].tsx returns no rows
-- because the existing policies only grant access to the patient themselves.

DROP POLICY IF EXISTS "RNDs can read their patients meal plans" ON public.meal_plans;
CREATE POLICY "RNDs can read their patients meal plans"
  ON public.meal_plans FOR SELECT
  USING (
    patient_id IN (
      SELECT p.id
      FROM public.patients p
      JOIN public.rnds r ON p.rnd_id = r.id
      WHERE r.user_id = auth.uid()
    )
  );

DROP POLICY IF EXISTS "RNDs can read their patients meal plan items" ON public.meal_plan_items;
CREATE POLICY "RNDs can read their patients meal plan items"
  ON public.meal_plan_items FOR SELECT
  USING (
    meal_plan_id IN (
      SELECT mp.id
      FROM public.meal_plans mp
      JOIN public.patients p ON mp.patient_id = p.id
      JOIN public.rnds r ON p.rnd_id = r.id
      WHERE r.user_id = auth.uid()
    )
  );
