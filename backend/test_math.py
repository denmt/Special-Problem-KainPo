import sys
import os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from app.core.anthropometrics import calculate_dbw, calculate_ter
from app.models.domain import ActivityLevel
from app.core.constraint_satisfaction import ConstraintSatisfactionSolver
from app.core.genetic_algorithm import MealPlanGeneratorGA

def main():
    print("===========================================")
    print("Testing Anthropometrics")
    print("===========================================")
    height_cm = 160 # For a typical Asian
    dbw = calculate_dbw(height_cm)
    ter = calculate_ter(dbw, ActivityLevel.MODERATE)
    print(f"Height: {height_cm}cm -> DBW: {dbw} kg -> TER (Moderate): {ter} kcal")

    print("\n===========================================")
    print("Testing Constraint Satisfaction Solver")
    print("===========================================")
    solver = ConstraintSatisfactionSolver()
    # Typical 1500 kcal diet: 50% Carbs (188g), 20% Pro (75g), 30% Fat (50g)
    prescription = solver.solve_daily_exchanges(1500, 188.0, 75.0, 50.0)
    
    print("Prescribed Macros: 1500 kcal, 188 C, 75 P, 50 F")
    print(f"Exchanges -> {prescription}")

    print("\n===========================================")
    print("Testing Genetic Algorithm Meal Planner")
    print("===========================================")
    ga = MealPlanGeneratorGA(target_prescription=prescription)
    best_plan = ga.run(generations=100)
    
    print("Successfully generated 7-day meal plan prioritizing variety.\n")
    for i, day in enumerate(best_plan):
        print(f"--- Day {i+1} ---")
        for group, items in day.items():
            if items:
                names = [item.item_name for item in items]
                print(f"  {group.value}: {names}")

if __name__ == "__main__":
    main()
