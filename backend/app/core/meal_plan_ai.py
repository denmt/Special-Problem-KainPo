"""
meal_plan_ai.py — AI-assisted recipe selection for weekly Filipino meal plans.

The AI acts as a consultant RND: given up to 5 nutritionally valid candidates
per meal slot (pre-filtered by the greedy CSP+scoring pass), it picks the
week-level combination that is most culturally coherent for a Filipino diet,
AND chooses the best side dish for each slot in a single request.

Slot key convention: "{day_idx}_{MealTime}"
  e.g.  "0_Breakfast", "1_Lunch", "6_Dinner"
  Day 0 = today, Day 6 = today + 6 days.
"""

import json
import logging
from typing import Dict, List, Optional, Any

from app.core.llm_client import call_llm, is_llm_available

logger = logging.getLogger(__name__)

# ── System prompt ─────────────────────────────────────────────────────────────

_SYSTEM_PROMPT = """\
You are a Filipino Registered Nutritionist-Dietitian (RND) selecting a 7-day \
meal plan from pre-approved, nutritionally valid recipe candidates, and pairing \
each main dish with the most culturally fitting side items.

Each slot in the input has:
  "recipes"        — up to 5 candidate main dishes (id, name, protein, groups)
  "side_candidates"— available FEL side items per food group that the main dish \
may not cover; pick the one that complements the main dish best

RULES — follow every rule:
1. PROTEIN VARIETY — do not put the same protein type on back-to-back days \
for the same meal time (Breakfast, Lunch, Dinner).
2. NO CONSECUTIVE REPEATS — never pick the same recipe_id for the same meal \
time on two consecutive days.
3. BREAKFAST STYLE — prefer silog-style meals (sinangag + itlog + meat), \
champorado, arroz caldo, or lugaw/goto. Avoid heavy stews at breakfast.
4. LUNCH / DINNER STYLE — prefer classic Filipino mains: sinigang, adobo, \
pakbet, kaldereta, pinakbet, bistek, tinola, laing, lechon, kare-kare, pares. \
A sabaw/soup dish at one of the two is ideal; guisado at the other.
5. CULTURAL COHERENCE — pair recipes that make sense together across the week \
(e.g., do not repeat sinigang baboy three times in one week).
6. SIDE PAIRING — for each slot, look at the chosen recipe's "groups" (food \
groups it already covers). Only pick sides for groups NOT already in "groups". \
Choose the side item that pairs best with the main dish (e.g., ensaladang talong \
with adobo, plain rice with sinigang, pandesal with champorado).
7. NO INGREDIENT FAMILY REPEATS — never pair two items from the same ingredient \
family across side groups, e.g. do not pair banana (Fruit) with plantains (Rice B), \
or cassava cake (Rice B) with cassava (Rice A), or kamote (Fruit) with kamote cue \
(Sugar). They are the same ingredient in different forms.
7. OUTPUT FORMAT — return ONLY a valid JSON object. No markdown, no explanation.

Output schema (one entry per slot):
{
  "<slot_key>": {
    "recipe_id": "<uuid of chosen recipe>",
    "sides": { "<group_name>": "<chosen item name from side_candidates>" }
  }
}

Example:
{
  "0_Breakfast": { "recipe_id": "3fa85f64-...", "sides": { "Fruit": "Banana" } },
  "0_Lunch":     { "recipe_id": "7cb9e6f0-...", "sides": { "Vegetable": "Pinakbet" } }
}
"""


# ── Public API ────────────────────────────────────────────────────────────────

class MealAIResult:
    """Holds both recipe picks and side picks from a single LLM call."""
    def __init__(
        self,
        recipe_picks: Dict[str, str],
        side_picks: Dict[str, Dict[str, str]],
    ):
        self.recipe_picks = recipe_picks   # {slot_key: recipe_id}
        self.side_picks   = side_picks     # {slot_key: {group: item_name}}


def ai_select_meals(
    candidates: Dict[str, List[dict]],
    side_candidates: Optional[Dict[str, Dict[str, List[str]]]] = None,
) -> MealAIResult:
    """
    Single LLM call that picks the best recipe AND side items for every slot.

    Parameters
    ----------
    candidates : {slot_key: [recipe_dict, ...]}
        Each recipe_dict must have: id, name, protein_type, food_groups.
    side_candidates : {slot_key: {group_name: [item_name, ...]}}
        Available side items per food group per slot (pre-filtered by meal time
        context rules).  Pass None or {} to skip side AI selection.

    Returns
    -------
    MealAIResult
        .recipe_picks  {slot_key: recipe_id}
        .side_picks    {slot_key: {group: item_name}}
    """
    if not candidates:
        return MealAIResult({}, {})

    # Greedy baseline — used as fallback for failed/missing AI picks
    greedy: Dict[str, str] = {
        key: str(rows[0]["id"])
        for key, rows in candidates.items()
        if rows
    }

    if not is_llm_available():
        logger.info("LLM not configured — using greedy meal selection")
        return MealAIResult(greedy, {})

    # Build compact payload: recipes + side_candidates merged per slot
    compact: Dict[str, dict] = {}
    for key, rows in candidates.items():
        if not rows:
            continue
        compact[key] = {
            "recipes": [
                {
                    "id":      str(r["id"]),
                    "name":    r.get("name", ""),
                    "protein": r.get("protein_type") or "none",
                    "groups":  r.get("food_groups") or [],
                }
                for r in rows
            ],
            "side_candidates": (side_candidates or {}).get(key, {}),
        }

    user_prompt = (
        "Choose one recipe and the best side items per slot to form the most "
        "culturally coherent 7-day Filipino meal plan. Follow all rules.\n\n"
        f"Slots:\n{json.dumps(compact, ensure_ascii=False, indent=2)}"
    )

    logger.info(
        f"Calling LLM for meal + side selection "
        f"({len(compact)} slots, ~{len(user_prompt) // 4} tokens estimated)"
    )

    raw = call_llm(_SYSTEM_PROMPT, user_prompt, json_mode=True, temperature=0.5)

    if not raw:
        logger.warning("LLM returned empty response — using greedy fallback")
        return MealAIResult(greedy, {})

    try:
        picks: dict = json.loads(raw)
    except json.JSONDecodeError as exc:
        logger.warning(f"LLM returned invalid JSON ({exc}) — using greedy fallback")
        return MealAIResult(greedy, {})

    recipe_result: Dict[str, str]            = {}
    side_result:   Dict[str, Dict[str, str]] = {}
    greedy_fallbacks = 0

    for key, rows in candidates.items():
        if not rows:
            continue
        valid_ids = {str(r["id"]) for r in rows}
        slot_pick = picks.get(key)

        # Extract recipe_id — handle both flat string (old format) and dict (new format)
        if isinstance(slot_pick, dict):
            ai_recipe_id = str(slot_pick.get("recipe_id", ""))
        elif isinstance(slot_pick, str):
            ai_recipe_id = slot_pick
        else:
            ai_recipe_id = ""

        if ai_recipe_id and ai_recipe_id in valid_ids:
            recipe_result[key] = ai_recipe_id
        else:
            if ai_recipe_id:
                logger.debug(
                    f"LLM recipe pick {ai_recipe_id!r} for slot {key!r} "
                    f"not in candidate set — using greedy"
                )
            recipe_result[key] = greedy[key]
            greedy_fallbacks += 1

        # Validate side picks — each chosen item must be in the candidate list
        if isinstance(slot_pick, dict):
            ai_sides = slot_pick.get("sides", {})
            slot_side_candidates = (side_candidates or {}).get(key, {})
            validated_sides: Dict[str, str] = {}
            for group, chosen in (ai_sides or {}).items():
                candidate_list = slot_side_candidates.get(group, [])
                if chosen in candidate_list:
                    validated_sides[group] = chosen
                else:
                    logger.debug(
                        f"LLM side pick '{chosen}' for group '{group}' slot '{key}' "
                        f"not in candidate list — skipping"
                    )
            if validated_sides:
                side_result[key] = validated_sides

    matched_greedy = sum(1 for k in recipe_result if recipe_result[k] == greedy.get(k))
    logger.info(
        f"LLM selected {len(recipe_result)} slots: "
        f"{len(recipe_result) - greedy_fallbacks} AI picks, "
        f"{greedy_fallbacks} greedy fallbacks, "
        f"{matched_greedy} matched greedy, "
        f"{len(side_result)} slots with AI side picks"
    )
    return MealAIResult(recipe_result, side_result)
