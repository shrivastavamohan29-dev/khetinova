"""
AgriNova — Agriculture Master Data Routes (Phase 4)
/agriculture/crop-groups, /diseases, /pests, /fertilizers, /seasons, etc.
"""

from typing import Annotated, Any
from uuid import UUID

from fastapi import APIRouter, Depends, Query
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.database import get_db
from app.core.exceptions import NotFoundException
from app.models.agriculture import (
    CropGroup, Disease, FarmingPractice,
    Fertilizer, GrowthStage, Pest, Season,
)
from app.utils.response import ok

router = APIRouter(prefix="/agriculture", tags=["Agriculture Data"])


def _rows(result) -> list:
    return [row.__dict__ for row in result.scalars().all()]


@router.get("/crop-groups")
async def list_crop_groups(db: Annotated[AsyncSession, Depends(get_db)]) -> Any:
    r = await db.execute(select(CropGroup).where(CropGroup.is_active))
    return ok("Crop groups", [{"id": str(x.id), "name": x.name, "description": x.description} for x in r.scalars().all()])


@router.get("/seasons")
async def list_seasons(db: Annotated[AsyncSession, Depends(get_db)]) -> Any:
    r = await db.execute(select(Season))
    return ok("Seasons", [{"id": str(x.id), "name": x.name, "local_name": x.local_name, "start_month": x.start_month, "end_month": x.end_month} for x in r.scalars().all()])


@router.get("/growth-stages")
async def list_growth_stages(db: Annotated[AsyncSession, Depends(get_db)]) -> Any:
    r = await db.execute(select(GrowthStage).order_by(GrowthStage.order_index))
    return ok("Growth stages", [{"id": str(x.id), "name": x.name, "description": x.description} for x in r.scalars().all()])


@router.get("/fertilizers")
async def list_fertilizers(
    db: Annotated[AsyncSession, Depends(get_db)],
    category: str = Query(None), is_organic: bool = Query(None),
) -> Any:
    q = select(Fertilizer).where(Fertilizer.is_active)
    if category:
        q = q.where(Fertilizer.category == category)
    if is_organic is not None:
        q = q.where(Fertilizer.is_organic == is_organic)
    r = await db.execute(q)
    return ok("Fertilizers", [{"id": str(x.id), "name": x.name, "category": x.category, "npk_ratio": x.npk_ratio, "is_organic": x.is_organic} for x in r.scalars().all()])


@router.get("/pests")
async def list_pests(db: Annotated[AsyncSession, Depends(get_db)], search: str = Query(None)) -> Any:
    q = select(Pest).where(Pest.is_active)
    if search:
        q = q.where(Pest.name.ilike(f"%{search}%"))
    r = await db.execute(q)
    return ok("Pests", [{"id": str(x.id), "name": x.name, "category": x.category, "symptoms": x.symptoms} for x in r.scalars().all()])


@router.get("/diseases")
async def list_diseases(db: Annotated[AsyncSession, Depends(get_db)], search: str = Query(None), category: str = Query(None)) -> Any:
    q = select(Disease).where(Disease.is_active)
    if search:
        q = q.where(Disease.name.ilike(f"%{search}%"))
    if category:
        q = q.where(Disease.category == category)
    r = await db.execute(q)
    return ok("Diseases", [{"id": str(x.id), "name": x.name, "category": x.category, "symptoms": x.symptoms, "causes": x.causes} for x in r.scalars().all()])


@router.get("/diseases/{disease_id}")
async def get_disease(disease_id: UUID, db: Annotated[AsyncSession, Depends(get_db)]) -> Any:
    r = await db.execute(select(Disease).where(Disease.id == disease_id))
    disease = r.scalars().first()
    if not disease:
        raise NotFoundException("Disease not found")
    return ok("Disease", {"id": str(disease.id), "name": disease.name, "category": disease.category, "symptoms": disease.symptoms, "causes": disease.causes, "affected_crops": disease.affected_crops})


@router.get("/farming-practices")
async def list_farming_practices(db: Annotated[AsyncSession, Depends(get_db)]) -> Any:
    r = await db.execute(select(FarmingPractice).where(FarmingPractice.is_active))
    return ok("Farming practices", [{"id": str(x.id), "name": x.name, "category": x.category, "description": x.description} for x in r.scalars().all()])
