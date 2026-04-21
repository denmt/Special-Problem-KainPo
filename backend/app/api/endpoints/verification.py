from fastapi import APIRouter, HTTPException, status
from pydantic import BaseModel
from app.core.prc_scraper import verify_prc_license

router = APIRouter()

class PRCVerificationRequest(BaseModel):
    first_name: str
    last_name: str
    license_number: str
    date_of_birth: str  # ISO format: YYYY-MM-DD

class PRCVerificationResponse(BaseModel):
    is_valid: bool
    message: str

@router.post("/verify/prc", response_model=PRCVerificationResponse)
async def verify_rnd_license(payload: PRCVerificationRequest):
    """
    Verifies if the provided name and license number correspond to a valid RND
    using the official Philippine PRC online verification portal.
    """
    try:
        result = await verify_prc_license(
            first_name=payload.first_name,
            last_name=payload.last_name,
            license_number=payload.license_number,
            date_of_birth=payload.date_of_birth,
        )
        return PRCVerificationResponse(
            is_valid=result["is_valid"],
            message=result["message"]
        )
    except Exception as e:
        # Catch unexpected errors to ensure the API doesn't crash completely
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error verifying PRC license: {str(e)}"
        )
