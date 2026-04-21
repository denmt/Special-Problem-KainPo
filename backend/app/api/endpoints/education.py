"""
Education endpoints — trigger nutrition article and recipe scraping, save to Supabase.
Recipe scraping runs as a background task (can take several minutes for 500+ recipes).
"""

import asyncio
from fastapi import APIRouter, BackgroundTasks, HTTPException, status
from pydantic import BaseModel
from app.core.nutrition_scraper import scrape_all
from app.core.recipe_scraper import scrape_panlasang_pinoy, SNACK_CATEGORIES
from app.core.recipe_classifier import classify_recipe
from app.core.supabase_client import get_supabase_admin
import logging

router = APIRouter()
logger = logging.getLogger(__name__)

# ─── Simple in-memory job status tracker ─────────────────────────────────────
# Stores the result of the most recent recipe scrape job.
_recipe_job: dict = {"status": "idle", "scraped": 0, "inserted": 0, "skipped": 0, "message": "No job run yet."}


class ScrapeResult(BaseModel):
    scraped: int
    inserted: int
    skipped: int
    message: str


class JobStatus(BaseModel):
    status: str   # idle | running | done | error
    scraped: int
    inserted: int
    skipped: int
    message: str


# ─── Article scraping (fast — runs synchronously) ────────────────────────────

@router.post("/scrape", response_model=ScrapeResult)
async def scrape_and_save_articles():
    """
    Scrapes nutrition articles from FNRI-DOST and NNC Philippines,
    then upserts results into nutrition_articles. Skips duplicate titles.
    """
    try:
        articles = await scrape_all()
    except Exception as e:
        logger.error(f"Article scraping failed: {e}")
        raise HTTPException(status_code=status.HTTP_502_BAD_GATEWAY,
                            detail=f"Failed to scrape articles: {str(e)}")

    if not articles:
        return ScrapeResult(scraped=0, inserted=0, skipped=0,
                            message="No articles found. Sources may be temporarily unavailable.")

    try:
        supabase = get_supabase_admin()
    except RuntimeError as e:
        raise HTTPException(status_code=status.HTTP_500_INTERNAL_SERVER_ERROR, detail=str(e))

    existing = {r["title"].lower().strip()
                for r in (supabase.table("nutrition_articles").select("title").execute().data or [])}

    to_insert = [a for a in articles if a["title"].lower().strip() not in existing]

    inserted = 0
    if to_insert:
        inserted = len(supabase.table("nutrition_articles").insert(to_insert).execute().data or [])

    skipped = len(articles) - len(to_insert)
    logger.info(f"Article scrape done: {inserted} inserted, {skipped} skipped")

    return ScrapeResult(scraped=len(articles), inserted=inserted, skipped=skipped,
                        message=f"Scraped {len(articles)} articles. Inserted {inserted} new, skipped {skipped} duplicates.")


# ─── Recipe scraping (slow — runs in background) ─────────────────────────────

async def _run_recipe_scrape():
    """Background worker: scrapes Panlasang Pinoy and saves to DB."""
    global _recipe_job
    _recipe_job = {"status": "running", "scraped": 0, "inserted": 0, "skipped": 0,
                   "message": "Scraping in progress…"}

    def on_progress(count: int):
        _recipe_job["scraped"] = count
        _recipe_job["message"] = f"Scraping in progress… {count} recipes found so far."

    try:
        recipes = await scrape_panlasang_pinoy(on_progress=on_progress)
    except Exception as e:
        logger.error(f"Recipe scraping failed: {e}")
        _recipe_job = {"status": "error", "scraped": 0, "inserted": 0, "skipped": 0,
                       "message": f"Scraping error: {str(e)}"}
        return

    if not recipes:
        _recipe_job = {"status": "done", "scraped": 0, "inserted": 0, "skipped": 0,
                       "message": "No recipes found. Panlasang Pinoy may be temporarily unavailable."}
        return

    try:
        supabase = get_supabase_admin()
    except RuntimeError as e:
        _recipe_job = {"status": "error", "scraped": len(recipes), "inserted": 0, "skipped": 0,
                       "message": str(e)}
        return

    existing = {r["name"].lower().strip()
                for r in (supabase.table("recipes").select("name").execute().data or [])}

    to_insert = [r for r in recipes if r["name"].lower().strip() not in existing]

    inserted = 0
    # Insert in batches of 50 to avoid payload limits
    for i in range(0, len(to_insert), 50):
        batch = to_insert[i:i + 50]
        result = supabase.table("recipes").insert(batch).execute()
        inserted += len(result.data or [])

    skipped = len(recipes) - len(to_insert)
    logger.info(f"Recipe scrape done: {inserted} inserted, {skipped} skipped")

    _recipe_job = {
        "status": "done",
        "scraped": len(recipes),
        "inserted": inserted,
        "skipped": skipped,
        "message": f"Done. Scraped {len(recipes)} recipes — {inserted} inserted, {skipped} duplicates skipped.",
    }


@router.post("/scrape-recipes")
async def scrape_and_save_recipes(background_tasks: BackgroundTasks):
    """
    Starts a background job that scrapes up to 500 Filipino recipes from
    Panlasang Pinoy and inserts them into the recipes table.
    Returns immediately — poll GET /scrape-recipes/status for progress.
    """
    if _recipe_job.get("status") == "running":
        return {"message": "A scrape job is already running. Check /api/v1/education/scrape-recipes/status."}

    background_tasks.add_task(_run_recipe_scrape)
    return {"message": "Recipe scraping started in the background. Poll /api/v1/education/scrape-recipes/status for updates."}


@router.get("/scrape-recipes/status", response_model=JobStatus)
async def get_recipe_scrape_status():
    """Returns the status of the most recent recipe scrape job."""
    return JobStatus(**_recipe_job)


@router.post("/scrape-snack-recipes")
async def scrape_and_save_snack_recipes(background_tasks: BackgroundTasks):
    """
    Scrapes ONLY the snack and dessert categories from Panlasang Pinoy.
    Safe to run even if breakfast/lunch/dinner recipes are already in the DB
    — deduplicates by name so nothing is inserted twice.
    Poll GET /scrape-recipes/status for progress.
    """
    if _recipe_job.get("status") == "running":
        return {"message": "A scrape job is already running. Check /api/v1/education/scrape-recipes/status."}

    async def _run_snack_scrape():
        global _recipe_job
        _recipe_job = {"status": "running", "scraped": 0, "inserted": 0, "skipped": 0,
                       "message": "Scraping snack/dessert recipes…"}

        def on_progress(count: int):
            _recipe_job["scraped"] = count
            _recipe_job["message"] = f"Scraping snack/dessert recipes… {count} found so far."

        try:
            recipes = await scrape_panlasang_pinoy(
                max_total=60,
                on_progress=on_progress,
                categories=SNACK_CATEGORIES,
            )
        except Exception as e:
            logger.error(f"Snack recipe scraping failed: {e}")
            _recipe_job = {"status": "error", "scraped": 0, "inserted": 0, "skipped": 0,
                           "message": f"Error: {e}"}
            return

        # Classify ingredients → food_groups before inserting
        for r in recipes:
            if not r.get("food_groups"):
                r["food_groups"] = classify_recipe(r.get("ingredients_raw") or [])

        supabase = get_supabase_admin()
        existing = {r["name"].lower().strip()
                    for r in (supabase.table("recipes").select("name").execute().data or [])}
        to_insert = [r for r in recipes if r["name"].lower().strip() not in existing]

        inserted = 0
        for i in range(0, len(to_insert), 50):
            result = supabase.table("recipes").insert(to_insert[i:i + 50]).execute()
            inserted += len(result.data or [])

        skipped = len(recipes) - len(to_insert)
        _recipe_job = {
            "status": "done", "scraped": len(recipes), "inserted": inserted, "skipped": skipped,
            "message": f"Done. {inserted} snack recipes inserted, {skipped} duplicates skipped.",
        }

    background_tasks.add_task(_run_snack_scrape)
    return {"message": "Snack recipe scraping started. Poll /api/v1/education/scrape-recipes/status for updates."}


# ─── Image backfill (updates existing recipes missing image_url) ──────────────

_image_job: dict = {"status": "idle", "updated": 0, "total": 0, "message": "No job run yet."}


async def _run_image_backfill():
    """Fetches image_url for all recipes that have source_url but no image_url."""
    global _image_job

    try:
        supabase = get_supabase_admin()
    except RuntimeError as e:
        _image_job = {"status": "error", "updated": 0, "total": 0, "message": str(e)}
        return

    # Fetch recipes missing image_url
    rows = supabase.table("recipes") \
        .select("id, source_url") \
        .is_("image_url", "null") \
        .not_.is_("source_url", "null") \
        .execute().data or []

    total = len(rows)
    _image_job = {"status": "running", "updated": 0, "total": total,
                  "message": f"Backfilling images for {total} recipes…"}

    if total == 0:
        _image_job = {"status": "done", "updated": 0, "total": 0,
                      "message": "All recipes already have images."}
        return

    import httpx
    from bs4 import BeautifulSoup
    from app.core.recipe_scraper import _find_recipe_jsonld, HEADERS

    updated = 0
    async with httpx.AsyncClient(headers=HEADERS, timeout=20, follow_redirects=True) as client:
        for row in rows:
            url = row.get("source_url")
            if not url:
                continue
            try:
                resp = await client.get(url)
                resp.raise_for_status()
                soup = BeautifulSoup(resp.text, "html.parser")
                data = _find_recipe_jsonld(soup)
                if not data:
                    continue

                image_raw = data.get("image")
                if isinstance(image_raw, str):
                    image_url = image_raw
                elif isinstance(image_raw, dict):
                    image_url = image_raw.get("url") or image_raw.get("@id")
                elif isinstance(image_raw, list) and image_raw:
                    first = image_raw[0]
                    image_url = first if isinstance(first, str) else (first.get("url") if isinstance(first, dict) else None)
                else:
                    image_url = None

                if image_url:
                    supabase.table("recipes").update({"image_url": image_url}).eq("id", row["id"]).execute()
                    updated += 1
                    _image_job["updated"] = updated
                    _image_job["message"] = f"Backfilling… {updated}/{total} updated."
                    logger.info(f"[image backfill] ({updated}/{total}) updated {row['id']}")

            except Exception as e:
                logger.warning(f"[image backfill] failed for {url}: {e}")

            await asyncio.sleep(0.3)

    _image_job = {"status": "done", "updated": updated, "total": total,
                  "message": f"Done. Updated {updated} of {total} recipes with images."}
    logger.info(f"Image backfill complete: {updated}/{total}")


@router.post("/backfill-images")
async def backfill_recipe_images(background_tasks: BackgroundTasks):
    """
    Background job: fetches and saves image_url for all recipes
    that have a source_url but no image_url yet.
    """
    if _image_job.get("status") == "running":
        return {"message": "Backfill already running. Check /api/v1/education/backfill-images/status."}
    background_tasks.add_task(_run_image_backfill)
    return {"message": "Image backfill started. Poll /api/v1/education/backfill-images/status for progress."}


@router.get("/backfill-images/status")
async def get_backfill_status():
    """Returns the status of the most recent image backfill job."""
    return _image_job


# ─── Prep time backfill (extracts prepTime + cookTime from each recipe page) ──

_preptime_job: dict = {"status": "idle", "updated": 0, "total": 0, "message": "No job run yet."}


async def _run_preptime_backfill():
    """Re-fetches each recipe's source_url to extract prepTime + cookTime from JSON-LD."""
    global _preptime_job

    try:
        supabase = get_supabase_admin()
    except RuntimeError as e:
        _preptime_job = {"status": "error", "updated": 0, "total": 0, "message": str(e)}
        return

    rows = supabase.table("recipes") \
        .select("id, source_url") \
        .is_("prep_time_min", "null") \
        .not_.is_("source_url", "null") \
        .execute().data or []

    total = len(rows)
    _preptime_job = {"status": "running", "updated": 0, "total": total,
                     "message": f"Backfilling prep times for {total} recipes…"}
    print(f"[preptime] Found {total} recipes to backfill.")

    if total == 0:
        _preptime_job = {"status": "done", "updated": 0, "total": 0,
                         "message": "All recipes already have prep times."}
        return

    import httpx
    from bs4 import BeautifulSoup
    from app.core.recipe_scraper import _find_recipe_jsonld, _parse_iso_duration, HEADERS

    updated = 0
    async with httpx.AsyncClient(headers=HEADERS, timeout=20, follow_redirects=True) as client:
        for row in rows:
            url = row.get("source_url")
            if not url:
                continue
            try:
                resp = await client.get(url)
                resp.raise_for_status()
                soup = BeautifulSoup(resp.text, "html.parser")
                data = _find_recipe_jsonld(soup)
                if not data:
                    continue

                prep_min = _parse_iso_duration(data.get("prepTime"))
                cook_min = _parse_iso_duration(data.get("cookTime"))
                total_min = prep_min + cook_min

                if total_min > 0:
                    supabase.table("recipes") \
                        .update({"prep_time_min": total_min}) \
                        .eq("id", row["id"]).execute()
                    updated += 1
                    _preptime_job["updated"] = updated
                    _preptime_job["message"] = f"Backfilling… {updated}/{total} updated."
                    if updated % 50 == 0:
                        print(f"[preptime] {updated}/{total} updated.")

            except Exception as e:
                logger.warning(f"[preptime backfill] failed for {url}: {e}")

            await asyncio.sleep(0.3)

    _preptime_job = {"status": "done", "updated": updated, "total": total,
                     "message": f"Done. Updated {updated} of {total} recipes with prep times."}
    print(f"[preptime] DONE. {updated}/{total} recipes updated.")


@router.post("/backfill-prep-times")
async def backfill_prep_times(background_tasks: BackgroundTasks):
    """
    Background job: re-fetches each recipe's source_url to extract
    prepTime + cookTime from JSON-LD and saves to prep_time_min.
    """
    if _preptime_job.get("status") == "running":
        return {"message": "Prep time backfill already running. Check status."}
    background_tasks.add_task(_run_preptime_backfill)
    return {"message": "Prep time backfill started. Poll /api/v1/education/backfill-prep-times/status."}


@router.get("/backfill-prep-times/status")
async def get_preptime_backfill_status():
    return _preptime_job


# ─── Recipe ingredient classification ────────────────────────────────────────

_classify_job: dict = {"status": "idle", "processed": 0, "total": 0, "message": "No job run yet."}


async def _run_classify_recipes():
    """
    Background job: classifies each recipe's ingredients_raw into food exchange
    groups and saves the result to the recipes.food_groups column.
    """
    global _classify_job
    _classify_job = {"status": "running", "processed": 0, "total": 0,
                     "message": "Starting classification…"}
    print("[classify] Job started.")
    try:
        supabase = get_supabase_admin()
    except RuntimeError as e:
        _classify_job = {"status": "error", "processed": 0, "total": 0, "message": str(e)}
        print(f"[classify] ERROR: {e}")
        return

    # Fetch all recipes that have ingredients
    try:
        rows = supabase.table("recipes") \
            .select("id, ingredients_raw, food_groups") \
            .not_.is_("ingredients_raw", "null") \
            .execute().data or []
        print(f"[classify] DB query returned {len(rows)} rows with ingredients_raw.")
    except Exception as e:
        # food_groups column may not exist yet — fall back to selecting without it
        print(f"[classify] WARNING: query with food_groups failed ({e}), retrying without it.")
        rows = supabase.table("recipes") \
            .select("id, ingredients_raw") \
            .not_.is_("ingredients_raw", "null") \
            .execute().data or []
        print(f"[classify] Fallback query returned {len(rows)} rows.")

    # Only process recipes without food_groups (or with empty array)
    to_classify = [r for r in rows if not r.get("food_groups")]
    total = len(to_classify)
    _classify_job["total"] = total
    print(f"[classify] Found {total} recipes to classify (skipping {len(rows) - total} already classified).")

    if total == 0:
        _classify_job = {"status": "done", "processed": 0, "total": 0,
                         "message": "All recipes already classified."}
        print("[classify] Nothing to do — all recipes already classified.")
        return

    processed = 0
    no_groups = 0
    for row in to_classify:
        ingredients = row.get("ingredients_raw") or []
        groups = classify_recipe(ingredients)
        if groups:
            supabase.table("recipes") \
                .update({"food_groups": groups}) \
                .eq("id", row["id"]).execute()
        else:
            no_groups += 1
        processed += 1
        _classify_job["processed"] = processed
        _classify_job["message"] = f"Classifying… {processed}/{total} recipes done."
        if processed % 50 == 0 or processed == total:
            print(f"[classify] {processed}/{total} classified | {no_groups} unrecognized so far — last: {row['id']} → {groups}")

    _classify_job = {
        "status": "done",
        "processed": processed,
        "total": total,
        "message": f"Done. Classified {processed} of {total} recipes.",
    }
    print(f"[classify] DONE. {processed}/{total} recipes classified.")


@router.post("/classify-recipes")
async def classify_recipes(background_tasks: BackgroundTasks):
    """
    Background job: scans each recipe's ingredients_raw and saves the matched
    FNRI FEL food exchange groups to recipes.food_groups.
    Run this once after scraping so the meal planner can match recipes to
    nutritional exchange targets.
    """
    if _classify_job.get("status") == "running":
        print("[classify] Already running — ignoring duplicate request.")
        return {"message": "Classification already running. Check /api/v1/education/classify-recipes/status."}
    print("[classify] POST /classify-recipes received — queuing background task.")
    background_tasks.add_task(_run_classify_recipes)
    return {"message": "Classification started. Poll /api/v1/education/classify-recipes/status for progress."}


@router.get("/classify-recipes/status")
async def get_classify_status():
    """Returns the status of the most recent recipe classification job."""
    return _classify_job


# ─── Ingredient rescaling (divide existing ingredients by 4 servings) ─────────

_rescale_job: dict = {"status": "idle", "updated": 0, "total": 0, "message": "No job run yet."}


async def _run_rescale_ingredients():
    """
    Divides all scraped recipe ingredient quantities by 4 (standard Panlasang Pinoy
    serving size) so ingredients_raw reflects a single-person portion, making them
    comparable to FNRI FEL exchange values.
    Only processes recipes that have not been rescaled yet (servings IS NULL or != 4).
    """
    global _rescale_job
    _rescale_job = {"status": "running", "updated": 0, "total": 0, "message": "Starting…"}
    print("[rescale] Job started.")

    try:
        supabase = get_supabase_admin()
    except RuntimeError as e:
        _rescale_job = {"status": "error", "updated": 0, "total": 0, "message": str(e)}
        print(f"[rescale] ERROR: {e}")
        return

    from app.core.recipe_scraper import scale_ingredient

    # Only rescale recipes that haven't been scaled to single-person portions yet
    # (servings IS NULL or servings != 4 — DEFAULT 1 means existing rows won't be NULL)
    rows = supabase.table("recipes") \
        .select("id, ingredients_raw") \
        .neq("servings", 4) \
        .not_.is_("ingredients_raw", "null") \
        .execute().data or []

    total = len(rows)
    _rescale_job["total"] = total
    print(f"[rescale] Found {total} recipes to rescale.")

    if total == 0:
        _rescale_job = {"status": "done", "updated": 0, "total": 0,
                        "message": "All recipes already rescaled."}
        print("[rescale] Nothing to do — all recipes already have servings=4.")
        return

    updated = 0
    BATCH = 100
    batch_updates = []

    for row in rows:
        ings = row.get("ingredients_raw") or []
        scaled = [scale_ingredient(ing, 4) for ing in ings]
        batch_updates.append({"id": row["id"], "ingredients_raw": scaled, "servings": 4})

        if len(batch_updates) >= BATCH:
            for item in batch_updates:
                supabase.table("recipes") \
                    .update({"ingredients_raw": item["ingredients_raw"], "servings": item["servings"]}) \
                    .eq("id", item["id"]).execute()
            updated += len(batch_updates)
            batch_updates = []
            _rescale_job["updated"] = updated
            _rescale_job["message"] = f"Rescaling… {updated}/{total} done."
            print(f"[rescale] {updated}/{total} recipes updated.")

    # Flush remaining
    for item in batch_updates:
        supabase.table("recipes") \
            .update({"ingredients_raw": item["ingredients_raw"], "servings": item["servings"]}) \
            .eq("id", item["id"]).execute()
    updated += len(batch_updates)

    _rescale_job = {
        "status": "done", "updated": updated, "total": total,
        "message": f"Done. Rescaled {updated} recipes to 1-person portions (÷4).",
    }
    print(f"[rescale] DONE. {updated}/{total} recipes rescaled to single-person portions.")


@router.post("/rescale-ingredients")
async def rescale_ingredients(background_tasks: BackgroundTasks):
    """
    Background job: divides all scraped recipe ingredient quantities by 4
    so they represent a single serving, matching FNRI FEL exchange portions.
    Safe to run once — skips recipes already marked servings=4.
    """
    if _rescale_job.get("status") == "running":
        print("[rescale] Already running — ignoring duplicate request.")
        return {"message": "Rescale already running. Check /api/v1/education/rescale-ingredients/status."}
    print("[rescale] POST /rescale-ingredients received — queuing background task.")
    background_tasks.add_task(_run_rescale_ingredients)
    return {"message": "Rescale started. Poll /api/v1/education/rescale-ingredients/status for progress."}


@router.get("/rescale-ingredients/status")
async def get_rescale_status():
    return _rescale_job
