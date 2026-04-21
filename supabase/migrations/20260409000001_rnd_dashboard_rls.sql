-- RLS policies required for the RND dashboard.
--
-- Gaps in the previous migration:
--   1. No SELECT/UPDATE policy on connection_requests for RNDs.
--   2. No UPDATE policy on patients so an RND can set rnd_id on accept.
--   3. No SELECT policy on user_profiles (RNDs need to read patient names).

-- 1. RNDs can read connection requests addressed to them (any status).
CREATE POLICY "rnds_read_connection_requests" ON public.connection_requests
  FOR SELECT
  USING (
    rnd_id IN (
      SELECT r.id
      FROM   public.rnds r
      JOIN   public.user_profiles up ON up.id = r.profile_id
      WHERE  up.user_id = auth.uid()
    )
  );

-- 2. RNDs can update (accept/reject) their connection requests.
CREATE POLICY "rnds_update_connection_requests" ON public.connection_requests
  FOR UPDATE
  USING (
    rnd_id IN (
      SELECT r.id
      FROM   public.rnds r
      JOIN   public.user_profiles up ON up.id = r.profile_id
      WHERE  up.user_id = auth.uid()
    )
  );

-- 3. RNDs can update patients that have sent them a connection request
--    (needed to set patients.rnd_id when accepting).
CREATE POLICY "rnds_link_patient" ON public.patients
  FOR UPDATE
  USING (
    profile_id IN (
      SELECT cr.patient_profile_id
      FROM   public.connection_requests cr
      JOIN   public.rnds r  ON r.id  = cr.rnd_id
      JOIN   public.user_profiles up ON up.id = r.profile_id
      WHERE  up.user_id = auth.uid()
    )
  );

-- 4. Any authenticated user can read user_profiles.
--    user_profiles holds only name and role — not sensitive clinical data.
CREATE POLICY "users_read_any_profile" ON public.user_profiles
  FOR SELECT
  USING (auth.uid() IS NOT NULL);
