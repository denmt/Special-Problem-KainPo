from app.models.domain import ActivityLevel, Gender

def calculate_bmi(weight_kg: float, height_cm: float) -> float:
    if weight_kg <= 0:
        raise ValueError("Weight must be greater than 0")
    height_m = height_cm / 100.0
    if height_m <= 0:
        raise ValueError("Height must be greater than 0")
    return weight_kg / (height_m ** 2)

def classify_bmi_asian(bmi: float) -> str:
    """Classifies BMI using the WHO Asian cut-offs."""
    if bmi < 18.5:
        return "Underweight"
    elif 18.5 <= bmi <= 22.9:
        return "Normal"
    elif 23.0 <= bmi <= 24.9:
        return "Overweight"
    else:
        return "Obese"

def calculate_dbw(height_cm: float) -> float:
    """
    Calculates Desirable Body Weight using the BMI method (Philippine PDRI standard).
    DBW (kg) = Height (m)² × 22
    Reference: PDRI Technical Working Group; BMI of 22 for Filipinos.
    """
    height_m = height_cm / 100.0
    return height_m ** 2 * 22.0

def calculate_dbw_range(height_cm: float) -> tuple[float, float]:
    """
    Returns the normal DBW range based on the Asian BMI normal range (18.5–24.9).
    Lower (kg) = Height (m)² × 18.5
    Upper (kg) = Height (m)² × 24.9
    """
    height_m = height_cm / 100.0
    h2 = height_m ** 2
    return h2 * 18.5, h2 * 24.9

def calculate_ter(dbw: float, activity: ActivityLevel) -> tuple[int, float]:
    """
    Calculates Total Energy Requirement (TER).
    TER (kcal) = DBW × PAL (kcal/kg/day by occupational work intensity, Table 1.1 PDRI)
    Returns (ter_kcal rounded to nearest 50, pal_used).
    """
    pal_table = {
        ActivityLevel.BEDREST:    27.5,
        ActivityLevel.SEDENTARY:  30.0,
        ActivityLevel.LIGHT:      35.0,
        ActivityLevel.MODERATE:   40.0,
        ActivityLevel.VERY_ACTIVE: 45.0,
    }
    pal = pal_table[activity]
    raw_ter = dbw * pal
    # Round to nearest 50 kcal (standard clinical practice)
    rounded_ter = round(raw_ter / 50) * 50
    return int(max(rounded_ter, 1000)), pal
