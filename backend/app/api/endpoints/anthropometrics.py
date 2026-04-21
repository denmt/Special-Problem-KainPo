from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
from typing import Optional
from app.core import anthropometrics
from app.core.constraint_satisfaction import ConstraintSatisfactionSolver
from app.models.domain import ActivityLevel
from app.core.supabase_client import get_supabase_admin

router = APIRouter()

class AnthroRequest(BaseModel):
    height_cm: float
    activity_level: ActivityLevel
    weight_kg: Optional[float] = None   # used for actual BMI only; not needed for DBW

class AnthroResponse(BaseModel):
    # DBW (PDRI BMI method)
    height_m: float
    dbw_kg: float
    dbw_lower_kg: float
    dbw_upper_kg: float
    # TER
    pal_kcal_per_kg: float
    ter_kcal: int
    # Actual BMI (requires weight_kg; null if not provided)
    bmi: Optional[float] = None
    bmi_classification: Optional[str] = None


class PatientOverviewResponse(BaseModel):
    id: str
    first_name: str
    last_name: str
    date_of_birth: Optional[str] = None
    gender: Optional[str] = None
    height_cm: Optional[float] = None
    weight_kg: Optional[float] = None
    activity_level: Optional[str] = None
    email: Optional[str] = None

@router.post("/calculate", response_model=AnthroResponse)
def calculate_anthropometrics(req: AnthroRequest):
    """
    Step 1 — DBW using PDRI BMI method: DBW (kg) = Height (m)² × 22
    Step 2 — TER: DBW × PAL (kcal/kg/day by occupational work intensity)
    """
    dbw = anthropometrics.calculate_dbw(req.height_cm)
    dbw_lower, dbw_upper = anthropometrics.calculate_dbw_range(req.height_cm)
    ter, pal = anthropometrics.calculate_ter(dbw, req.activity_level)

    bmi = None
    classification = None
    if req.weight_kg:
        bmi = round(anthropometrics.calculate_bmi(req.weight_kg, req.height_cm), 2)
        classification = anthropometrics.classify_bmi_asian(bmi)

    return AnthroResponse(
        height_m=round(req.height_cm / 100, 4),
        dbw_kg=round(dbw, 2),
        dbw_lower_kg=round(dbw_lower, 2),
        dbw_upper_kg=round(dbw_upper, 2),
        pal_kcal_per_kg=pal,
        ter_kcal=ter,
        bmi=bmi,
        bmi_classification=classification,
    )


@router.get("/patients/{patient_id}/overview", response_model=PatientOverviewResponse)
def get_patient_overview(patient_id: str):
    supabase = get_supabase_admin()

    patient_result = (
        supabase.table("patients")
        .select("id, first_name, last_name, date_of_birth, gender, height_cm, weight_kg, activity_level, user_id")
        .eq("id", patient_id)
        .single()
        .execute()
    )
    patient = patient_result.data
    if not patient:
        raise HTTPException(status_code=404, detail="Patient not found")

    email = None
    user_id = patient.get("user_id")
    if user_id:
        try:
            user_response = supabase.auth.admin.get_user_by_id(user_id)
            email = getattr(user_response.user, "email", None)
        except Exception:
            email = None

    return PatientOverviewResponse(
        id=patient["id"],
        first_name=patient.get("first_name") or "",
        last_name=patient.get("last_name") or "",
        date_of_birth=patient.get("date_of_birth"),
        gender=patient.get("gender"),
        height_cm=patient.get("height_cm"),
        weight_kg=patient.get("weight_kg"),
        activity_level=patient.get("activity_level"),
        email=email,
    )


# ── Exchange table from macros ────────────────────────────────────────────────

class ExchangeRequest(BaseModel):
    target_kcal: int
    carbs_g: float
    protein_g: float
    fats_g: float

class ExchangeResponse(BaseModel):
    vegetable: float
    fruit: float
    milk: float
    sugar: float
    rice_a: float
    rice_b: float
    rice_c: float
    rice_total: float
    meat_lf: float
    meat_mf: float
    fat: float

@router.post("/exchanges", response_model=ExchangeResponse)
def compute_exchanges(req: ExchangeRequest):
    """
    Given a calorie + macro prescription, return the FEL 4th Ed. food
    exchange breakdown (CSP algorithm).
    """
    csp = ConstraintSatisfactionSolver()
    ex = csp.solve_daily_exchanges(
        target_kcal=req.target_kcal,
        carbs_g=req.carbs_g,
        protein_g=req.protein_g,
        fats_g=req.fats_g,
    )
    return ExchangeResponse(
        vegetable=ex.veg_exchanges,
        fruit=ex.fruit_exchanges,
        milk=ex.milk_exchanges,
        sugar=ex.sugar_exchanges,
        rice_a=ex.rice_a_exchanges,
        rice_b=ex.rice_b_exchanges,
        rice_c=ex.rice_c_exchanges,
        rice_total=ex.rice_exchanges,
        meat_lf=ex.lf_meat_exchanges,
        meat_mf=ex.meat_exchanges,
        fat=ex.fat_exchanges,
    )
