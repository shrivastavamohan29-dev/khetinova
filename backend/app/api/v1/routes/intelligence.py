"""
AgriNova — Farm Intelligence Engine Routes (Phase 6)
GET  /intelligence/dashboard
POST /intelligence/recommendation
POST /intelligence/profit-estimate
"""

from typing import Any, Dict, Optional
from uuid import UUID

from fastapi import APIRouter, Depends
from pydantic import BaseModel
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.database import get_db
from app.core.deps import get_current_active_user
from app.crud.farm import crud_farm
from app.crud.user import crud_farmer_profile
from app.utils.response import ok

router = APIRouter(prefix="/intelligence", tags=["Farm Intelligence"])


@router.get("/dashboard")
async def get_dashboard(
    current_user=Depends(get_current_active_user),
    db: AsyncSession = Depends(get_db),
) -> Any:
    from app.crud.crop import crud_farm_task
    profile = await crud_farmer_profile.get_by_user_id(db, current_user.id)
    farms = await crud_farm.get_by_farmer_id(db, profile.id) if profile else []
    tasks = await crud_farm_task.get_by_farmer_id(db, profile.id, limit=5) if profile else []
    return ok("Dashboard", {
        "farmer_name": current_user.name,
        "total_farms": len(farms),
        "upcoming_tasks": len(tasks),
        "active_crop_cycles": 0,
        "intelligence_status": "Farm Intelligence Engine will be powered by ML/LLM in a future phase.",
    })


class RecommendationRequest(BaseModel):
    farm_id: Optional[UUID] = None
    crop_id: Optional[UUID] = None
    query: Optional[str] = None


@router.post("/recommendation")
async def get_recommendation(
    payload: RecommendationRequest,
    current_user=Depends(get_current_active_user),
) -> Any:
    return ok("Recommendation", {
        "recommendations": [],
        "note": "Farm Intelligence Engine recommendations will be powered by ML/LLM in Phase 5+.",
    })


class ProfitEstimateRequest(BaseModel):
    crop_id: Optional[UUID] = None
    area: Optional[float] = None
    area_unit: Optional[str] = "acre"
    season: Optional[str] = None
    expenses: Optional[Dict] = None


@router.post("/profit-estimate")
async def profit_estimate(
    payload: ProfitEstimateRequest,
    current_user=Depends(get_current_active_user),
) -> Any:
    return ok("Profit estimate", {
        "estimated_profit": None,
        "note": "Profit estimation requires market price integration (Phase 8) and crop yield data.",
    })
