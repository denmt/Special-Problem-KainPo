import math
from app.models.domain import DailyExchangePrescription, FoodGroup


def _round_half(x: float) -> float:
    """Round to nearest 0.5 exchange (practical clinical portioning)."""
    return math.floor(x * 2) / 2.0


class ConstraintSatisfactionSolver:
    """
    Translates a diet prescription (kcal, carbs, protein, fat) into food
    exchange counts following the FEL 4th Ed. Section 4 algorithm exactly.

    Step 1 — Base carbohydrate-furnishing foods (Vegetable, Fruit, Milk, Sugar)
    Step 2 — Rice exchanges  (remaining carbs ÷ 23 g)
    Step 3 — Meat exchanges  (remaining protein ÷ 8 g), split LF + MF
    Step 4 — Fat exchanges   (remaining fat ÷ 5 g)
    """

    # Macros per 1 exchange: (carbs_g, protein_g, fat_g, kcal)
    # FEL 4th Ed. Table 1.5 reference values
    MACROS = {
        FoodGroup.VEGETABLE:      (3,  1,  0,  16),
        FoodGroup.FRUIT:          (10, 0,  0,  40),
        FoodGroup.MILK_WHOLE:     (12, 8,  10, 170),
        FoodGroup.RICE_A:         (23, 0,  0,  92),
        FoodGroup.RICE_B:         (23, 2,  0,  100),
        FoodGroup.RICE_C:         (23, 4,  0,  108),
        FoodGroup.MEAT_LOW_FAT:   (0,  8,  1,  41),
        FoodGroup.MEAT_MED_FAT:   (0,  8,  6,  86),
        FoodGroup.FAT:            (0,  0,  5,  45),
        FoodGroup.SUGAR:          (5,  0,  0,  20),
    }

    def solve_daily_exchanges(
        self,
        target_kcal: int,
        carbs_g: float,
        protein_g: float,
        fats_g: float,
    ) -> DailyExchangePrescription:

        # ── Step 1: Base allocations ─────────────────────────────────────────
        # FEL guidelines: Veg 3-5, Fruit 3-5, Milk ≥1, Sugar 3-6
        veg_ex   = 5
        fruit_ex = 5 if target_kcal >= 1500 else 3
        milk_ex  = 1
        sugar_ex = 3 if target_kcal < 1800 else (4 if target_kcal < 2200 else 5)

        def macros(fg: FoodGroup, n: float):
            c, p, f, _ = self.MACROS[fg]
            return c * n, p * n, f * n

        vc, vp, vf = macros(FoodGroup.VEGETABLE,  veg_ex)
        fc, fp, ff = macros(FoodGroup.FRUIT,       fruit_ex)
        mc, mp, mf = macros(FoodGroup.MILK_WHOLE,  milk_ex)
        sc, sp, sf = macros(FoodGroup.SUGAR,       sugar_ex)

        carb_partial   = vc + fc + mc + sc   # Step 1 carb sum
        protein_partial = vp + fp + mp + sp  # Step 1 protein sum
        fat_partial     = vf + ff + mf + sf  # Step 1 fat sum

        # ── Step 2: Rice exchanges ───────────────────────────────────────────
        # total rice = (prescribed carbs − carb_partial) ÷ 23
        remaining_c = max(0.0, carbs_g - carb_partial)
        rice_total  = _round_half(remaining_c / 23.0)

        # Distribute rice across types proportionally — the FEL algorithm only
        # prescribes a total rice count; the A/B/C split reflects meal variety:
        #   Rice A (~20%): root crops / cassava / sago / bihon / sotanghon
        #   Rice C (~25%): bread / pasta / noodles at Breakfast, Lunch, Dinner
        #   Rice B (remainder): plain rice at main meals
        #
        # All values rounded to nearest 0.5 (clinical half-exchange increments).
        # Example: 13 total → Rice A=2.5, Rice C=3, Rice B=7.5
        #           8 total → Rice A=1.5, Rice C=2, Rice B=4.5
        rice_a = _round_half(max(0.0, rice_total * 0.20)) if rice_total >= 2 else 0.0
        rice_c_raw = _round_half(rice_total * 0.25)
        rice_c = max(1.0 if rice_total >= 3 else 0.0, rice_c_raw)
        rice_c = min(_round_half(rice_c), 4.0)  # cap so Rice B stays majority
        rice_b = max(0.0, rice_total - rice_a - rice_c)

        # Protein contributed by rice
        _, rbc_p, *_ = self.MACROS[FoodGroup.RICE_B]
        _, rcc_p, *_ = self.MACROS[FoodGroup.RICE_C]
        rice_protein = rice_b * rbc_p + rice_c * rcc_p  # Rice A has 0 protein

        # ── Step 3: Meat exchanges ───────────────────────────────────────────
        # remaining protein = prescribed − step-1 partial − rice protein
        remaining_p = max(0.0, protein_g - protein_partial - rice_protein)
        meat_total  = _round_half(remaining_p / 8.0)

        # Split LF (breakfast) and MF (lunch) approximately evenly
        # LF gets the larger half so breakfast is better covered
        lf_meat = _round_half(math.ceil(meat_total * 2) / 4.0)  # ≈ ceil(total/2)
        mf_meat = max(0.0, _round_half(meat_total - lf_meat))

        # Fat contributed by meat (index 2 = fat_g)
        lf_fat = lf_meat * self.MACROS[FoodGroup.MEAT_LOW_FAT][2]
        mf_fat = mf_meat * self.MACROS[FoodGroup.MEAT_MED_FAT][2]

        # ── Step 4: Fat exchanges ────────────────────────────────────────────
        remaining_f = max(0.0, fats_g - fat_partial - lf_fat - mf_fat)
        fat_ex      = _round_half(remaining_f / 5.0)

        return DailyExchangePrescription(
            veg_exchanges     = veg_ex,
            fruit_exchanges   = fruit_ex,
            milk_group        = FoodGroup.MILK_WHOLE,
            milk_exchanges    = milk_ex,
            rice_a_exchanges  = rice_a,
            rice_b_exchanges  = rice_b,
            rice_c_exchanges  = rice_c,
            rice_exchanges    = rice_total,
            lf_meat_exchanges = lf_meat,
            meat_group        = FoodGroup.MEAT_MED_FAT,
            meat_exchanges    = mf_meat,
            fat_exchanges     = fat_ex,
            sugar_exchanges   = sugar_ex,
        )
