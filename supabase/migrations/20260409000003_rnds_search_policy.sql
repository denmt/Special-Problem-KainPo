-- Allow any authenticated user to search / read the rnds table.
-- Required so patients can look up an RND by license number in ConnectRndModal.
-- The existing "rnds_manage_own" policy covers INSERT/UPDATE/DELETE for the RND themselves.
CREATE POLICY "authenticated_read_rnds"
  ON public.rnds
  FOR SELECT
  USING (auth.uid() IS NOT NULL);
