import logging
logging.basicConfig(level=logging.INFO)

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import RedirectResponse
from app.api.endpoints import anthropometrics, meal_planner, verification, education

app = FastAPI(
    title="KainPo backend",
    description="Backend API for the KainPo Nutrition App handling Anthropometrics and Meal Planning using GA.",
    version="1.0.0"
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"], # Allow all origins for local dev
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.get("/", include_in_schema=False)
def root_redirect():
    return RedirectResponse(url="/docs")

app.include_router(anthropometrics.router, prefix="/api/v1/anthro", tags=["Anthropometrics"])
app.include_router(meal_planner.router, prefix="/api/v1/meal-plan", tags=["Meal Planning"])
app.include_router(verification.router, prefix="/api/v1", tags=["Verification"])
app.include_router(education.router, prefix="/api/v1/education", tags=["Education"])
