-- RLS policies for meal_plans and meal_plan_items
-- Patients can read their own meal plans; backend service role handles inserts.

DROP POLICY IF EXISTS "Patients can read own meal plans" ON public.meal_plans;
CREATE POLICY "Patients can read own meal plans"
  ON public.meal_plans FOR SELECT
  USING (
    patient_id IN (
      SELECT p.id FROM public.patients p
      JOIN public.user_profiles up ON p.profile_id = up.id
      WHERE up.user_id = auth.uid()
    )
  );

DROP POLICY IF EXISTS "Patients can read own meal plan items" ON public.meal_plan_items;
CREATE POLICY "Patients can read own meal plan items"
  ON public.meal_plan_items FOR SELECT
  USING (
    meal_plan_id IN (
      SELECT mp.id FROM public.meal_plans mp
      JOIN public.patients p ON mp.patient_id = p.id
      JOIN public.user_profiles up ON p.profile_id = up.id
      WHERE up.user_id = auth.uid()
    )
  );

-- Ensure food_exchanges is readable by authenticated users (may already exist)
DROP POLICY IF EXISTS "Food exchanges are publicly readable" ON public.food_exchanges;
CREATE POLICY "Food exchanges are publicly readable"
  ON public.food_exchanges FOR SELECT
  USING (auth.role() = 'authenticated');
