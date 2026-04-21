"""
llm_client.py — Lightweight provider-agnostic wrapper for text LLMs.

Default provider: Google Gemini via AI Studio (free tier).
Alternatives: Vertex AI (Gemini 2.5 Flash), Groq (free tier), Ollama (local).

Environment variables
---------------------
LLM_PROVIDER                    gemini | vertex | groq | ollama  (default: gemini)

-- Gemini AI Studio --
GEMINI_API_KEY                  from https://aistudio.google.com/app/apikey

-- Vertex AI --
VERTEX_PROJECT                  your GCP project ID
VERTEX_LOCATION                 us-central1  (default)
VERTEX_MODEL                    gemini-2.5-flash-preview-04-17  (default)
GOOGLE_APPLICATION_CREDENTIALS  path to your service_account.json

-- Groq --
GROQ_API_KEY                    from https://console.groq.com
GROQ_MODEL                      llama-3.3-70b-versatile  (default)

-- Ollama --
OLLAMA_BASE_URL                 http://localhost:11434  (default)
OLLAMA_MODEL                    llama3.2:3b  (default)
"""

import json
import logging
import os
from typing import Optional

logger = logging.getLogger(__name__)

_PROVIDER = os.getenv("LLM_PROVIDER", "gemini").lower()


def is_llm_available() -> bool:
    """Return True if the configured LLM provider appears to be set up."""
    if _PROVIDER == "gemini":
        key = os.getenv("GEMINI_API_KEY", "")
        return bool(key and key not in ("", "your_gemini_api_key_here"))
    if _PROVIDER == "vertex":
        return bool(os.getenv("VERTEX_PROJECT", ""))
    if _PROVIDER == "groq":
        return bool(os.getenv("GROQ_API_KEY", ""))
    if _PROVIDER == "ollama":
        return True  # assume local server is running
    return False


def call_llm(
    system_prompt: str,
    user_prompt: str,
    *,
    json_mode: bool = False,
    temperature: float = 0.4,
) -> Optional[str]:
    """
    Send a prompt to the configured LLM and return the raw text response.
    Returns None on any error so callers can fall back to greedy logic.
    """
    try:
        if _PROVIDER == "gemini":
            return _call_gemini(system_prompt, user_prompt,
                                json_mode=json_mode, temperature=temperature)
        if _PROVIDER == "vertex":
            return _call_vertex(system_prompt, user_prompt,
                                json_mode=json_mode, temperature=temperature)
        if _PROVIDER == "groq":
            return _call_groq(system_prompt, user_prompt,
                              json_mode=json_mode, temperature=temperature)
        if _PROVIDER == "ollama":
            return _call_ollama(system_prompt, user_prompt,
                                json_mode=json_mode, temperature=temperature)
        logger.warning(f"Unknown LLM provider: {_PROVIDER!r}")
    except Exception as exc:
        logger.warning(f"LLM call failed ({_PROVIDER}): {exc}")
    return None


# ── Gemini AI Studio ──────────────────────────────────────────────────────────

def _call_gemini(
    system_prompt: str,
    user_prompt: str,
    *,
    json_mode: bool,
    temperature: float,
) -> Optional[str]:
    try:
        from google import genai  # type: ignore
        from google.genai import types  # type: ignore
    except ImportError:
        logger.warning(
            "google-genai not installed. "
            "Run: pip install google-genai"
        )
        return None

    api_key = os.getenv("GEMINI_API_KEY", "")
    if not api_key or api_key == "your_gemini_api_key_here":
        logger.warning("GEMINI_API_KEY is not set — skipping AI selection")
        return None

    client = genai.Client(api_key=api_key)

    config = types.GenerateContentConfig(
        system_instruction=system_prompt,
        temperature=temperature,
        max_output_tokens=8192,
        response_mime_type="application/json" if json_mode else "text/plain",
        # Disable thinking for structured JSON tasks — thinking tokens eat
        # into the output budget and cause truncated responses.
        thinking_config=types.ThinkingConfig(thinking_budget=0),
    )

    response = client.models.generate_content(
        model=os.getenv("GEMINI_MODEL", "gemini-3.1-flash-lite-preview"),
        contents=user_prompt,
        config=config,
    )
    return response.text


# ── Vertex AI (via google-genai unified SDK) ──────────────────────────────────

def _call_vertex(
    system_prompt: str,
    user_prompt: str,
    *,
    json_mode: bool,
    temperature: float,
) -> Optional[str]:
    try:
        from google import genai  # type: ignore
        from google.genai import types  # type: ignore
    except ImportError:
        logger.warning(
            "google-genai not installed. "
            "Run: pip install google-genai"
        )
        return None

    project  = os.getenv("VERTEX_PROJECT", "")
    location = os.getenv("VERTEX_LOCATION", "us-central1")
    model_id = os.getenv("VERTEX_MODEL", "gemini-2.5-flash-preview-04-17")

    if not project:
        logger.warning("VERTEX_PROJECT is not set — skipping AI selection")
        return None

    # GOOGLE_APPLICATION_CREDENTIALS env var is picked up automatically
    # by google-auth when set to the path of your service_account.json
    client = genai.Client(
        vertexai=True,
        project=project,
        location=location,
    )

    config = types.GenerateContentConfig(
        system_instruction=system_prompt,
        temperature=temperature,
        max_output_tokens=2048,
        response_mime_type="application/json" if json_mode else "text/plain",
    )

    response = client.models.generate_content(
        model=model_id,
        contents=user_prompt,
        config=config,
    )
    return response.text


# ── Groq ──────────────────────────────────────────────────────────────────────

def _call_groq(
    system_prompt: str,
    user_prompt: str,
    *,
    json_mode: bool,
    temperature: float,
) -> Optional[str]:
    try:
        from groq import Groq  # type: ignore
    except ImportError:
        logger.warning("groq not installed. Run: pip install groq")
        return None

    api_key = os.getenv("GROQ_API_KEY", "")
    if not api_key:
        logger.warning("GROQ_API_KEY is not set")
        return None

    client = Groq(api_key=api_key)
    kwargs: dict = {}
    if json_mode:
        kwargs["response_format"] = {"type": "json_object"}

    response = client.chat.completions.create(
        model=os.getenv("GROQ_MODEL", "llama-3.3-70b-versatile"),
        messages=[
            {"role": "system", "content": system_prompt},
            {"role": "user", "content": user_prompt},
        ],
        temperature=temperature,
        max_tokens=2048,
        **kwargs,
    )
    return response.choices[0].message.content


# ── Ollama ────────────────────────────────────────────────────────────────────

def _call_ollama(
    system_prompt: str,
    user_prompt: str,
    *,
    json_mode: bool,
    temperature: float,
) -> Optional[str]:
    import urllib.request

    base_url = os.getenv("OLLAMA_BASE_URL", "http://localhost:11434")
    model = os.getenv("OLLAMA_MODEL", "llama3.2:3b")

    payload: dict = {
        "model": model,
        "prompt": f"{system_prompt}\n\n{user_prompt}",
        "stream": False,
        "options": {"temperature": temperature},
    }
    if json_mode:
        payload["format"] = "json"

    data = json.dumps(payload).encode()
    req = urllib.request.Request(
        f"{base_url}/api/generate",
        data=data,
        headers={"Content-Type": "application/json"},
    )
    with urllib.request.urlopen(req, timeout=90) as resp:
        result = json.loads(resp.read().decode())
    return result.get("response")
