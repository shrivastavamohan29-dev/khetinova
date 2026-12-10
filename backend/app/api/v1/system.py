"""
AgriNova — System Endpoints
Provides:
    GET /api/v1/system/health   — liveness + DB connectivity check
    GET /api/v1/system/info     — application metadata

These routes are intentionally lightweight and have no auth requirement
so that load-balancers, k8s probes, and CI pipelines can call them freely.
"""

import logging
import time
from typing import Any

from fastapi import APIRouter
from sqlalchemy import text

from app.core.config import settings
from app.core.database import AsyncSessionLocal
from app.core.exceptions import ServiceUnavailableException

logger = logging.getLogger(__name__)

router = APIRouter(prefix="/system", tags=["System"])

# Record startup time so we can report uptime
_START_TIME: float = time.time()


# ======================================================================
# Response helpers
# ======================================================================


def _ok(message: str, data: dict[str, Any] | None = None) -> dict[str, Any]:
    return {"success": True, "message": message, "data": data or {}}


# ======================================================================
# GET /api/v1/system/health
# ======================================================================


@router.get(
    "/health",
    summary="Health check",
    description=(
        "Returns the current health status of the API and its "
        "connection to the PostgreSQL database. "
        "Use this endpoint for load-balancer / k8s liveness probes."
    ),
    response_description="Health status with database connectivity result",
)
async def health_check() -> dict[str, Any]:
    """
    Liveness + readiness probe.

    Checks:
    - API process is alive
    - PostgreSQL connection is reachable via a lightweight query
    """
    db_status = "unreachable"
    db_error: str | None = None

    try:
        async with AsyncSessionLocal() as session:
            await session.execute(text("SELECT 1"))
        db_status = "connected"
    except Exception as exc:
        db_error = str(exc)
        logger.error("Health check — database unreachable: %s", exc)

    uptime_seconds = round(time.time() - _START_TIME, 2)

    healthy = db_status == "connected"

    response_data: dict[str, Any] = {
        "status": "healthy" if healthy else "degraded",
        "app": settings.APP_NAME,
        "version": settings.APP_VERSION,
        "environment": settings.APP_ENV,
        "uptime_seconds": uptime_seconds,
        "database": {
            "status": db_status,
        },
    }

    if db_error and settings.DEBUG:
        # Only reveal DB error detail in non-production environments
        response_data["database"]["error"] = db_error

    if not healthy:
        raise ServiceUnavailableException(
            message="Database is unreachable. Service is degraded.",
            details=response_data,
        )

    return _ok("AgriNova backend is healthy", response_data)


# ======================================================================
# GET /api/v1/system/info
# ======================================================================


@router.get(
    "/info",
    summary="System info",
    description="Returns application name, version, and environment metadata.",
    response_description="Application metadata",
)
async def system_info() -> dict[str, Any]:
    """Return non-sensitive application metadata."""
    return _ok(
        "AgriNova system info",
        {
            "app": settings.APP_NAME,
            "version": settings.APP_VERSION,
            "environment": settings.APP_ENV,
            "description": "One platform for every farming need.",
            "api_version": "v1",
            "docs_url": "/docs",
            "redoc_url": "/redoc",
            "phases": {
                "current": "Phase 1 — Foundation",
                "completed": [
                    "Phase 1: Foundation (FastAPI, PostgreSQL, Auth scaffold)",
                ],
                "upcoming": [
                    "Phase 2: Authentication & JWT",
                    "Phase 3: Farm, Field & Crop Management",
                    "Phase 4: AI Crop Doctor",
                    "Phase 5: Farm Intelligence Engine",
                    "Phase 6: Weather & Market Intelligence",
                    "Phase 7: Marketplace",
                    "Phase 8: Livestock",
                    "Phase 9: Gemini AI Assistant (RAG)",
                    "Phase 10: Education & Government Schemes",
                    "Phase 11: Notifications & Admin",
                    "Phase 12: Security, Docker & Deployment",
                ],
            },
        },
    )
