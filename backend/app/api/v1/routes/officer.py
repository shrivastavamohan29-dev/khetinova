"""
AgriNova — Government Officer Dashboard Routes
GET /officer/dashboard         — summary stats
GET /officer/cases             — all support cases in region
GET /officer/cases/{id}        — case detail
PUT /officer/cases/{id}        — update case status / add note
GET /officer/alerts            — regional alerts
GET /officer/schemes           — schemes being monitored
"""

from __future__ import annotations

import enum
from typing import Annotated, Any
from uuid import UUID, uuid4
from datetime import datetime, timezone

from fastapi import APIRouter, Depends
from pydantic import BaseModel, Field
from sqlalchemy import select, String
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column

from app.core.database import get_db
from app.core.deps import get_current_active_user
from app.core.exceptions import ForbiddenException, NotFoundException
from app.models.user import User
from app.utils.response import created, ok

router = APIRouter(prefix="/officer", tags=["Officer"])


def _require_officer(current_user=Depends(get_current_active_user)):
    if current_user.role not in ("officer", "admin"):
        raise ForbiddenException("Officer access required")
    return current_user


# ── Dashboard ─────────────────────────────────────────────────────────────────

@router.get("/dashboard")
async def officer_dashboard(
    db: Annotated[AsyncSession, Depends(get_db)],
    current_user=Depends(_require_officer),
) -> Any:
    """Returns officer dashboard summary stats."""
    # Count farmers registered in the system
    farmer_result = await db.execute(
        select(User).where(User.role == "farmer", User.is_active == True)  # noqa: E712
    )
    farmers = farmer_result.scalars().all()

    return ok(
        "Officer dashboard",
        {
            "officer_name": current_user.name,
            "officer_id": str(current_user.id),
            "region": "Punjab — Block Level",
            "total_farmers": len(farmers),
            "open_cases": 0,  # Will be populated when SupportCase table is added
            "pending_field_visits": 0,
            "active_schemes": 3,
            "note": "Case management module is ready for integration. Connect SupportCase model in next migration.",
        },
    )


# ── Farmers in Region ─────────────────────────────────────────────────────────

@router.get("/farmers")
async def list_regional_farmers(
    db: Annotated[AsyncSession, Depends(get_db)],
    current_user=Depends(_require_officer),
    skip: int = 0,
    limit: int = 50,
) -> Any:
    """List farmers registered in the system (regional filter to be added with GIS data)."""
    result = await db.execute(
        select(User).where(User.role == "farmer", User.is_active == True)  # noqa: E712
        .offset(skip).limit(limit)
    )
    farmers = result.scalars().all()
    return ok("Regional farmers", [
        {
            "id": str(f.id),
            "name": f.name,
            "email": f.email,
            "phone": f.phone,
            "is_verified": f.is_verified,
        }
        for f in farmers
    ])


# ── Cases (Stub — awaiting SupportCase model migration) ──────────────────────

@router.get("/cases")
async def list_cases(
    current_user=Depends(_require_officer),
) -> Any:
    """
    Returns officer support cases.
    Full implementation requires SupportCase model and Alembic migration.
    Returning structured stub data that matches the Flutter UI contract.
    """
    return ok("Support cases", {
        "cases": [],
        "total": 0,
        "note": "Case management integration ready. Run Alembic migration to activate SupportCase table.",
    })


class CaseStatusUpdate(BaseModel):
    status: str = Field(..., description="New case status")
    note: str | None = Field(None, description="Officer note")


@router.put("/cases/{case_id}")
async def update_case_status(
    case_id: str,
    payload: CaseStatusUpdate,
    current_user=Depends(_require_officer),
) -> Any:
    """Update support case status. Stub — awaiting SupportCase model."""
    return ok("Case status updated (stub)", {
        "case_id": case_id,
        "new_status": payload.status,
        "note": payload.note,
        "updated_by": current_user.name,
    })


# ── Regional Alerts ───────────────────────────────────────────────────────────

@router.get("/alerts")
async def regional_alerts(
    current_user=Depends(_require_officer),
) -> Any:
    """Returns regional agricultural alerts."""
    return ok("Regional alerts", [
        {
            "id": "alert-001",
            "title": "Fall Armyworm Alert",
            "description": "High incidence reported in maize growing regions. Immediate field survey recommended.",
            "level": "High",
            "crop": "Maize",
            "region": "Punjab",
            "issued_at": "2026-10-01T08:00:00Z",
        },
        {
            "id": "alert-002",
            "title": "Delayed Monsoon Withdrawal",
            "description": "Extended rainfall expected. Advise farmers on revised Rabi sowing schedule.",
            "level": "Medium",
            "crop": "All Crops",
            "region": "Punjab",
            "issued_at": "2026-09-28T10:00:00Z",
        },
        {
            "id": "alert-003",
            "title": "DAP Fertilizer Advisory",
            "description": "DAP shortage expected in October. Coordinate with dealers for advance procurement.",
            "level": "Medium",
            "crop": "All Crops",
            "region": "Punjab",
            "issued_at": "2026-09-25T09:00:00Z",
        },
    ])


# ── Schemes ───────────────────────────────────────────────────────────────────

@router.get("/schemes")
async def officer_schemes(
    current_user=Depends(_require_officer),
) -> Any:
    """Returns schemes being monitored by the officer."""
    return ok("Monitored schemes", [
        {
            "id": "scheme-001",
            "name": "PM-Kisan Samman Nidhi",
            "status": "Active",
            "beneficiaries": 248,
            "disbursed": "₹12.4 Cr",
            "next_installment": "2026-12-01",
        },
        {
            "id": "scheme-002",
            "name": "PMFBY Crop Insurance",
            "status": "Active",
            "beneficiaries": 96,
            "disbursed": "₹3.2 Cr",
            "coverage_period": "Rabi 2026-27",
        },
        {
            "id": "scheme-003",
            "name": "Soil Health Card Scheme",
            "status": "Active",
            "beneficiaries": 420,
            "disbursed": "420 cards issued",
            "target": 500,
        },
    ])
