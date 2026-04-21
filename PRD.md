# KainPo — Product Requirements Document (PRD)

## Project Overview

**KainPo** is a mobile-based platform that digitizes the Nutrition Intervention step of the Nutrition Care Process (NCP). It serves Registered Nutritionist-Dietitians (RNDs), their outpatients, and self-guided individuals seeking evidence-based Filipino meal planning.

**Tech Stack:** React Native (Expo) · FastAPI (Python) · Supabase (Postgres + Auth) · Firebase Cloud Messaging

---

## Current State Summary

The following features are implemented (at least partially):

| Feature | Status | Notes |
|---|---|---|
| Auth (signup/login) | Working | Supabase Auth with role selection |
| Patient onboarding (setup) | Working | BMI now computed and persisted correctly |
| Profile display & edit | Working | BMI now uses shared utilities, no duplication |
| RND verification (PRC scraper) | Partial | Backend scraper exists, needs integration testing |
| Connect patient ↔ RND | Working | Connection request flow with pending/accepted states |
| Constraint Satisfaction Solver | Working | Converts macros → FEL exchanges |
| Genetic Algorithm meal planner | Working | 7-day plan with variety optimization |
| Meal plan API endpoint | Working | `/api/v1/meal-planner/generate` |
| Meal plan UI | Partial | Plans tab exists, needs integration with API |
| Meal logging & adherence | Not started | — |
| Nutrition Education module | Not started | — |
| RND dashboard (patient list) | Not started | — |
| Diet prescription management | Not started | — |
| Monitoring & evaluation charts | Not started | — |

---

## Tasks to Implement & Fix

### P0 — Critical Fixes

#### 1. BMI Computation Fix ✅ (Completed)
- **Problem:** `profile.tsx` duplicated BMI logic inline instead of using `utils/patient.ts` shared utilities. BMI was never persisted to the database. BMI preview rendered above height/weight inputs in onboarding.
- **Fix applied:**
  - `profile.tsx` now imports and uses `calculateBmi`, `classifyBmiAsian`, `getBmiColor`
  - `patient-setup.tsx` now saves `bmi` and `bmi_category` columns to `patients` table
  - `edit-profile.tsx` now updates `bmi` and `bmi_category` on profile edit
  - BMI preview card moved below height/weight inputs for logical UX flow
  - Added input validation bounds (height: 50–300 cm, weight: 10–500 kg)
  - Added backend weight validation in `anthropometrics.py`
  - Created Supabase migration `20260318000000_add_bmi_columns.sql`

#### 2. Activity Level Enum Mismatch
- **Problem:** Frontend uses `"Active"` but backend `ActivityLevel` enum uses `"very_active"` / `"moderate"` etc. The frontend options (`Sedentary`, `Light`, `Moderate`, `Active`, `Very Active`) don't map to backend enum values (`sedentary`, `light`, `moderate`, `very_active`). The DB constraint also uses the frontend casing.
- **Action:** Standardize activity level values across frontend, backend, and database. Either normalize to lowercase snake_case everywhere, or add a mapping layer in the API.

#### 3. Supabase RLS Policies
- **Problem:** RLS is enabled on all tables but no policies are defined in the migration. This means all queries will return empty results unless RLS is bypassed.
- **Action:** Define RLS policies for each table:
  - `user_profiles`: Users can read/update their own profile
  - `patients`: Patients can read/update their own record; connected RNDs can read their patients
  - `rnds`: RNDs can read/update their own record; patients can read their connected RND
  - `prescriptions`: RNDs can CRUD for their patients; patients can read their own
  - `food_exchanges`, `recipes`, `recipe_ingredients`: Public read access
  - `meal_plans`, `meal_plan_items`: Patients can read their own; RNDs can read their patients'

---

### P1 — Core Feature Implementation

#### 4. Meal Plan Generation — Frontend Integration
- **Problem:** Backend API (`/api/v1/meal-planner/generate`) works, but the frontend `plans.tsx` tab doesn't call it.
- **Requirements:**
  - Patient triggers meal plan generation from the Plans tab
  - If patient has an RND prescription → use prescribed macros
  - If self-guided → compute TER from DBW + activity level, then derive default 50/20/30 macro split
  - Display 7-day plan with day tabs, meal cards per meal time
  - Allow "regenerate" for individual days or full week
  - Allow food item swaps within the same FEL group
  - Persist generated meal plans to `meal_plans` + `meal_plan_items` tables

#### 5. Diet Prescription Management (RND Side)
- **Requirements:**
  - RND can view list of connected patients
  - RND can create a new prescription for a patient: target calories, carbs_g, protein_g, fats_g, valid_until
  - RND can view/edit/archive past prescriptions
  - Patient receives notification when new prescription is created
  - Active prescription is used as input to meal plan generation

#### 6. Meal Logging & Adherence Tracking
- **Requirements:**
  - Patient can log meals eaten (select from meal plan or search food database)
  - Log captures: food item, quantity (exchanges), meal time, date
  - Daily summary shows: target vs actual calories, carbs, protein, fats
  - Weekly adherence score: % of days where logged intake is within ±10% of targets
  - RND can view patient's meal logs and adherence trends

#### 7. RND Dashboard
- **Requirements:**
  - RND sees list of connected patients with summary cards (name, BMI, latest adherence %, active prescription status)
  - RND can tap a patient to view detailed profile, prescription history, meal logs, and adherence charts
  - RND can accept/reject pending connection requests

---

### P2 — Enhancement Features

#### 8. Nutrition Education Module
- **Requirements:**
  - Curated library of articles/tips tagged by NCPT diagnostic codes
  - RND can assign specific articles to a patient
  - Patient sees personalized education feed based on their diagnosis/goals
  - Content sourced from DOH, NNC, FNRI, and peer-reviewed materials

#### 9. Monitoring & Evaluation Charts
- **Requirements:**
  - Interactive charts (using Plotly.js/react-native charting library) showing:
    - Weight trend over time
    - BMI trend over time
    - Daily caloric intake vs target
    - Macronutrient distribution (pie/bar)
    - Weekly adherence trend
  - Available to both patient and RND (RND sees for their patients)

#### 10. Notification System
- **Requirements:**
  - Push notifications via Firebase Cloud Messaging for:
    - New prescription from RND
    - Connection request accepted
    - Daily meal plan reminder
    - Missed meal log reminder
  - In-app notification feed

#### 11. Expand Food Database
- **Requirements:**
  - Digitize full FNRI Food Composition Table (currently using mock data)
  - Web-scrape Filipino recipes from popular local recipe sites
  - Map scraped recipes to FEL groups and compute nutritional values
  - Admin interface or script for data ingestion

#### 12. Genetic Algorithm Improvements
- **Current limitations:**
  - Only uses `MOCK_FOOD_DB` (11 items)
  - Fitness function only considers variety, not user preferences or nutrient penalty
  - No meal-time assignment (breakfast vs lunch vs dinner)
  - No snack slots (AM Snack, PM Snack)
- **Requirements:**
  - Connect GA to real Supabase food_exchanges data
  - Implement full fitness function from paper: `F(x) = w1·P(x) + w2·V(x) - w3·ΔNutrient(x)`
  - Add preference scoring based on user ratings and dietary preferences
  - Add nutrient penalty (Euclidean distance from targets)
  - Assign foods to appropriate meal times
  - Add snack distribution
  - Implement knowledge-based post-filtering (no soup for breakfast, etc.)

---

### P3 — Polish & Evaluation

#### 13. PDRI-Based Self-Guided Defaults
- **Requirements:**
  - When no RND prescription exists, compute baseline targets from PDRI tables
  - Use age, sex, and activity level to look up recommended energy and nutrient intakes
  - Store PDRI reference data in database (currently not seeded)

#### 14. Input Improvements
  - Date of birth picker (replace raw text input with date picker component)
  - Unit conversion support (feet/inches, lbs)
  - Profile photo upload

#### 15. MAUQ Usability Evaluation
- **Requirements:**
  - Implement in-app feedback survey using the 21-item MAUQ questionnaire
  - 7-point Likert scale for each item
  - Three subscales: Ease of Use, System Information Arrangement, Usefulness
  - Calculate and display aggregate scores
  - Target: average score ≥ 5.0 for viable clinical deployment

---

## Database Migration Checklist

| Migration | Status |
|---|---|
| `20260317000000_initial_schema.sql` | Applied |
| `20260317000001_auth_triggers.sql` | Applied |
| `20260317000002_connection_requests.sql` | Applied |
| `20260317000003_patient_preferences.sql` | Applied |
| `20260318000000_add_bmi_columns.sql` | **NEW — Needs to be applied** |
| RLS policies migration | **TODO** |
| PDRI seed data migration | **TODO** |
| FNRI FCT seed data migration | **TODO** |

---

## Architecture Notes

- **Frontend:** React Native with Expo Router (file-based routing)
- **Backend:** FastAPI at `http://127.0.0.1:8000/api/v1/`
- **Database:** Supabase (hosted Postgres) — frontend queries directly via Supabase JS client for CRUD; backend API used for compute-heavy operations (meal plan generation, PRC verification)
- **Auth:** Supabase Auth with `user_profiles` table linked via `user_id`
