import httpx
import re
from datetime import datetime

# Try old portal first (may not enforce reCAPTCHA), falls back to new
PRC_BASE_URL_OLD = "https://online.prc.gov.ph"
PRC_BASE_URL = "https://verification.prc.gov.ph"
VERIFY_LIC_URL = f"{PRC_BASE_URL}/Verification/verifyLic"
VERIFY_NA_URL_OLD = f"{PRC_BASE_URL_OLD}/Verification"

# Profession code for Nutritionist-Dietitian on PRC portal
NUTRITIONIST_DIETITIAN_CODE = "68"

async def verify_prc_license(
    first_name: str,
    last_name: str,
    license_number: str,
    date_of_birth: str,  # Expected format: YYYY-MM-DD (ISO) — converted to MM/DD/YYYY for PRC
) -> dict:
    """
    Verifies a PRC license using the official PRC Verification portal
    via the /Verification/verifyLic endpoint (verification by license number + birthday).

    Args:
        first_name (str): The RND's first name.
        last_name (str): The RND's last name.
        license_number (str): The RND's PRC license number.
        date_of_birth (str): Date of birth in YYYY-MM-DD format.

    Returns:
        dict: {'is_valid': bool, 'message': str}
    """

    # Convert YYYY-MM-DD → MM/DD/YYYY (format PRC portal expects)
    try:
        dob_dt = datetime.strptime(date_of_birth.strip(), "%Y-%m-%d")
        dob_formatted = dob_dt.strftime("%m/%d/%Y")
    except ValueError:
        return {
            "is_valid": False,
            "message": "Invalid date of birth format. Use YYYY-MM-DD.",
        }

    clean_license = re.sub(r"[^0-9A-Za-z\-]", "", license_number.strip())

    payload = {
        "Prof":       NUTRITIONIST_DIETITIAN_CODE,
        "License":    clean_license,
        "Bdate":      dob_formatted,
        "reCaptcha":  "",   # portal requires this; empty = likely blocked by reCAPTCHA
    }

    headers = {
        "User-Agent": (
            "Mozilla/5.0 (Windows NT 10.0; Win64; x64) "
            "AppleWebKit/537.36 (KHTML, like Gecko) "
            "Chrome/124.0.0.0 Safari/537.36"
        ),
        "Accept": "application/json, text/javascript, */*; q=0.01",
        "Content-Type": "application/x-www-form-urlencoded; charset=UTF-8",
        "X-Requested-With": "XMLHttpRequest",
        "Origin":  PRC_BASE_URL,
        "Referer": f"{PRC_BASE_URL}/Verification",
    }

    try:
        async with httpx.AsyncClient(
            timeout=20.0,
            follow_redirects=True,
        ) as client:
            # Hit the landing page first to pick up any session cookies
            await client.get(f"{PRC_BASE_URL}/Verification", headers=headers)

            response = await client.post(
                VERIFY_LIC_URL,
                data=payload,
                headers=headers,
            )

            print(f"[PRC] verifyLic status={response.status_code} body={response.text[:500]}")

            if response.status_code != 200:
                return {
                    "is_valid": False,
                    "message": f"PRC portal returned status {response.status_code}. Try again later.",
                }

            body = response.text.strip()

            # Portal returns JSON array like [{"RegistrantNo":...,"Name":...}] or "[]" / ""
            if not body or body in ("[]", "null", "false", "0"):
                return {
                    "is_valid": False,
                    "message": "No PRC record found for that license number and date of birth.",
                }

            # Check if name matches (portal may return a list)
            import json
            try:
                records = json.loads(body)
            except json.JSONDecodeError:
                # Some portals return raw HTML or a status string
                if "no record" in body.lower():
                    return {
                        "is_valid": False,
                        "message": "No PRC record found for that license number and date of birth.",
                    }
                # Treat non-empty non-JSON as unverifiable
                return {
                    "is_valid": False,
                    "message": "Unexpected response from PRC portal. Please try again later.",
                }

            if not records:
                return {
                    "is_valid": False,
                    "message": "No PRC record found for that license number and date of birth.",
                }

            # At least one record returned — optionally cross-check the name
            record = records[0] if isinstance(records, list) else records
            record_name = str(record.get("Name", "") or record.get("FullName", "")).upper()
            provided_last  = last_name.strip().upper()
            provided_first = first_name.strip().upper()

            if record_name and provided_last and provided_last not in record_name:
                return {
                    "is_valid": False,
                    "message": (
                        f"License found but name does not match PRC records "
                        f"(found: {record_name.title()})."
                    ),
                }

            return {
                "is_valid": True,
                "message": "PRC license verified successfully.",
            }

    except httpx.TimeoutException:
        return {
            "is_valid": False,
            "message": "PRC verification portal timed out. Please try again later.",
        }
    except Exception as e:
        print(f"[PRC] Verification error: {e}")
        return {
            "is_valid": False,
            "message": "PRC verification portal is currently unreachable. Please try again later.",
        }
