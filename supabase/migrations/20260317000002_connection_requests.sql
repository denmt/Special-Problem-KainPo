-- Supabase Migration #3: Patient-RND Connection Request System
-- Patients can search for an RND by license number and send a connection request.
-- The request stays 'pending' until the RND accepts or rejects it.

CREATE TYPE public.connection_status AS ENUM ('pending', 'accepted', 'rejected');

CREATE TABLE public.connection_requests (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    patient_profile_id UUID NOT NULL REFERENCES public.user_profiles(id) ON DELETE CASCADE,
    rnd_id UUID NOT NULL REFERENCES public.rnds(id) ON DELETE CASCADE,
    status public.connection_status DEFAULT 'pending',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    -- A patient can only have one active request per RND
    UNIQUE(patient_profile_id, rnd_id)
);

ALTER TABLE public.connection_requests ENABLE ROW LEVEL SECURITY;

-- Patients can create connection requests
CREATE POLICY "Patients can create connection requests"
  ON public.connection_requests
  FOR INSERT
  WITH CHECK (
    auth.uid() = (SELECT user_id FROM public.user_profiles WHERE id = patient_profile_id)
  );

-- Patients can view their own connection requests
CREATE POLICY "Patients can view own requests"
  ON public.connection_requests
  FOR SELECT
  USING (
    auth.uid() = (SELECT user_id FROM public.user_profiles WHERE id = patient_profile_id)
  );

-- RNDs can view connection requests sent to them
CREATE POLICY "RNDs can view requests sent to them"
  ON public.connection_requests
  FOR SELECT
  USING (
    auth.uid() = (
      SELECT up.user_id FROM public.rnds r
      JOIN public.user_profiles up ON r.profile_id = up.id
      WHERE r.id = rnd_id
    )
  );

-- RNDs can update (accept/reject) connection requests sent to them
CREATE POLICY "RNDs can update requests sent to them"
  ON public.connection_requests
  FOR UPDATE
  USING (
    auth.uid() = (
      SELECT up.user_id FROM public.rnds r
      JOIN public.user_profiles up ON r.profile_id = up.id
      WHERE r.id = rnd_id
    )
  );

-- Allow authenticated users to read RNDs table (so patients can search by license)
CREATE POLICY "Authenticated users can search RNDs"
  ON public.rnds
  FOR SELECT
  USING (auth.role() = 'authenticated');

-- Allow authenticated users to read user_profiles for RND names
CREATE POLICY "Authenticated users can read profiles for RND lookup"
  ON public.user_profiles
  FOR SELECT
  USING (auth.role() = 'authenticated');
