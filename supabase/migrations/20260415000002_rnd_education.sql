-- RND-authored educational content
-- RNDs can post article links / video links for their connected patients.
-- rnd_id = null  → general library article (seeded by admin)
-- rnd_id = <id>  → created by that RND; visible to all their connected patients

ALTER TABLE public.nutrition_articles
  ADD COLUMN IF NOT EXISTS rnd_id UUID REFERENCES public.rnds(id) ON DELETE CASCADE;

-- RNDs can insert their own articles
CREATE POLICY "rnds_insert_articles" ON public.nutrition_articles
  FOR INSERT
  WITH CHECK (
    rnd_id IN (SELECT id FROM public.rnds WHERE user_id = auth.uid())
  );

-- RNDs can update/delete only their own articles
CREATE POLICY "rnds_manage_own_articles" ON public.nutrition_articles
  FOR ALL
  USING (
    rnd_id IN (SELECT id FROM public.rnds WHERE user_id = auth.uid())
  );

-- Patients can read articles assigned by their RND
-- (general library articles already covered by existing SELECT policy)
CREATE POLICY "patients_read_rnd_articles" ON public.nutrition_articles
  FOR SELECT
  USING (
    rnd_id IS NULL  -- library article
    OR rnd_id IN (
      SELECT r.id FROM public.rnds r
      JOIN public.patients p ON p.rnd_id = r.id
      WHERE p.user_id = auth.uid()
    )
  );
