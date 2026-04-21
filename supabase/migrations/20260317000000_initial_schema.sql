-- KainPo Supabase Schema Migration

-- Enable pgcrypto for UUID generation
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Create Enums
CREATE TYPE public.user_role AS ENUM ('patient', 'rnd');
CREATE TYPE public.meal_time AS ENUM ('Breakfast', 'AM Snack', 'Lunch', 'PM Snack', 'Dinner');

-- Note: In Supabase, the auth.users table is managed by the system.
-- We create a user_profiles table that links 1-to-1 with auth.users via user_id.

-- User Profiles Table
CREATE TABLE public.user_profiles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL UNIQUE REFERENCES auth.users(id) ON DELETE CASCADE,
    role public.user_role NOT NULL,
    first_name TEXT NOT NULL,
    last_name TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- RNDs Table (Registered Nutritionist-Dietitians)
CREATE TABLE public.rnds (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id UUID NOT NULL UNIQUE REFERENCES public.user_profiles(id) ON DELETE CASCADE,
    license_number TEXT NOT NULL UNIQUE,
    clinic_name TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Patients Table
CREATE TABLE public.patients (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id UUID NOT NULL UNIQUE REFERENCES public.user_profiles(id) ON DELETE CASCADE,
    rnd_id UUID REFERENCES public.rnds(id) ON DELETE SET NULL, -- Patient can be unassigned
    date_of_birth DATE NOT NULL,
    gender TEXT CHECK (gender IN ('Male', 'Female')),
    height_cm NUMERIC NOT NULL,
    weight_kg NUMERIC NOT NULL,
    activity_level TEXT CHECK (activity_level IN ('Sedentary', 'Light', 'Moderate', 'Active', 'Very Active')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Prescriptions Table (Issued by RND to Patient)
CREATE TABLE public.prescriptions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    patient_id UUID NOT NULL REFERENCES public.patients(id) ON DELETE CASCADE,
    rnd_id UUID NOT NULL REFERENCES public.rnds(id) ON DELETE CASCADE,
    target_calories INTEGER NOT NULL,
    carbs_g NUMERIC NOT NULL,
    protein_g NUMERIC NOT NULL,
    fats_g NUMERIC NOT NULL,
    valid_until TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Food Exchanges Table (FNRI FEL Data)
CREATE TABLE public.food_exchanges (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    group_name TEXT NOT NULL, -- e.g., 'Veg A', 'Rice', 'Meat'
    subgroup TEXT,            -- e.g., 'Low Fat', 'High Fat'
    item_name TEXT NOT NULL,  -- e.g., 'Chicken Breast'
    measure TEXT NOT NULL,    -- e.g., '1 slice'
    weight_g NUMERIC,
    calories INTEGER NOT NULL,
    carbs_g NUMERIC NOT NULL,
    protein_g NUMERIC NOT NULL,
    fats_g NUMERIC NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Recipes Table
CREATE TABLE public.recipes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    meal_type public.meal_time NOT NULL,
    instructions TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Recipe Ingredients Mapping (Many-to-Many Recipe to Food Exchanges)
CREATE TABLE public.recipe_ingredients (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    recipe_id UUID NOT NULL REFERENCES public.recipes(id) ON DELETE CASCADE,
    food_exchange_id UUID NOT NULL REFERENCES public.food_exchanges(id) ON DELETE CASCADE,
    quantity NUMERIC DEFAULT 1, -- Number of exchanges
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Meal Plans Table
CREATE TABLE public.meal_plans (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    patient_id UUID NOT NULL REFERENCES public.patients(id) ON DELETE CASCADE,
    prescription_id UUID REFERENCES public.prescriptions(id) ON DELETE SET NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Meal Plan Items Table
CREATE TABLE public.meal_plan_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    meal_plan_id UUID NOT NULL REFERENCES public.meal_plans(id) ON DELETE CASCADE,
    day_of_week INTEGER CHECK (day_of_week BETWEEN 1 AND 7), -- 1=Monday, 7=Sunday
    meal_type public.meal_time NOT NULL,
    recipe_id UUID REFERENCES public.recipes(id) ON DELETE CASCADE,
    food_exchange_id UUID REFERENCES public.food_exchanges(id) ON DELETE CASCADE,
    -- Ensure exactly one is set, not both or neither
    CONSTRAINT recipe_or_exchange CHECK (
        (recipe_id IS NOT NULL AND food_exchange_id IS NULL) OR 
        (recipe_id IS NULL AND food_exchange_id IS NOT NULL)
    ),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Row Level Security (RLS) Setup Draft

-- Enable RLS on all tables
ALTER TABLE public.user_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.rnds ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.patients ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.prescriptions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.food_exchanges ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.recipes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.recipe_ingredients ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.meal_plans ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.meal_plan_items ENABLE ROW LEVEL SECURITY;

-- Note: Add RLS Policies here based on exact read/write perms (e.g. Users can read their own profile, RNDs can read assigned patients).
