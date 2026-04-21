# KainPo

Mobile nutrition app for Registered Nutritionist-Dietitians (RNDs) and patients. Digitizes the Nutrition Care Process (NCP) Nutrition Intervention step using evidence-based Filipino meal planning.

## Stack
- **Frontend**: React Native + Expo 55 (Expo Router, TypeScript) — `frontend/`
- **Backend**: FastAPI + Python — `backend/`
- **DB**: Supabase (Postgres) with RLS, Auth, real-time
- **Algorithms**: Genetic Algorithm (GA) + Constraint Satisfaction Problem (CSP) for meal planning

## Key Directories
```
frontend/app/          # Expo Router screens — (auth), (tabs), (onboarding) groups
frontend/components/   # Reusable RN components (MealCard, MacrosBar, etc.)
frontend/utils/        # Shared logic: AuthContext, supabase.ts, api.ts, patient.ts
backend/app/api/       # FastAPI route handlers by domain
backend/app/core/      # Algorithms: genetic_algorithm.py, constraint_satisfaction.py
backend/app/models/    # Pydantic schemas and domain enums (domain.py)
supabase/migrations/   # Sequential SQL migrations (timestamped)
```

## Run Commands
```bash
# Frontend
cd frontend && npx expo start

# Backend
cd backend && uvicorn app.main:app --reload

# Supabase (local)
npx supabase start
```

## Architecture Notes
- Frontend calls Supabase JS directly for CRUD; uses Axios for backend API calls
- Backend API base: `/api/v1/` — routes: `anthro/`, `meal-plan/`, `verify/`, `education/`
- Meal plan flow: CSP computes food group exchanges from macros → GA selects/optimizes recipes
- Auth via Supabase Auth; role-based (user_role enum: `patient` | `rnd`)

## Known Issues / Active Work (as of 2026-03)
- **RLS policies not defined** — Supabase tables have RLS enabled but no policies yet (blocks all queries)
- **Activity level enum mismatch** — frontend sends `"Active"`, backend expects `"very_active"`
- **Meal plan UI not integrated** — backend works, frontend `(tabs)/plans.tsx` doesn't call the API yet
- **Not started**: meal logging, RND dashboard, education module

## Domain Enums (backend `domain.py`)
- `UserRole`: patient, rnd
- `Gender`: male, female
- `ActivityLevel`: sedentary, lightly_active, moderately_active, very_active, extra_active
- `MealTime`: breakfast, am_snack, lunch, pm_snack, dinner
- `FoodGroup`: staple, vegetable, fruit, milk, meat_fish_poultry_egg, fat_oil, sugar_sweets

## PRD
Full product requirements: `/PRD.md`
