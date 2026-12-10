"""
AgriNova — Crop & CropCycle Routes (Phase 3/4)
"""

from typing import Annotated, Any
from uuid import UUID

from fastapi import APIRouter, Depends, Query
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.database import get_db
from app.core.deps import get_current_active_user, require_role
from app.core.exceptions import NotFoundException
from app.crud.crop import crud_crop, crud_crop_cycle
from app.schemas.crop import CropCreate, CropCycleCreate, CropCycleResponse, CropCycleUpdate, CropResponse, CropUpdate
from app.utils.response import created, ok

router = APIRouter(prefix="/crops", tags=["Crops"])


@router.get("")
async def list_crops(
    db: Annotated[AsyncSession, Depends(get_db)],
    category: str = Query(None),
    search: str = Query(None),
    skip: int = 0, limit: int = 100,
) -> Any:
    from sqlalchemy import select
    from app.models.crop import Crop
    q = select(Crop)
    if category:
        q = q.where(Crop.category == category)
    if search:
        q = q.where(Crop.name.ilike(f"%{search}%"))
    result = await db.execute(q.offset(skip).limit(limit))
    crops = result.scalars().all()
    return ok("Crops retrieved", [CropResponse.model_validate(c).model_dump() for c in crops])


@router.post("", status_code=201, dependencies=[Depends(require_role("admin", "officer"))])
async def create_crop(payload: CropCreate, db: Annotated[AsyncSession, Depends(get_db)]) -> Any:
    existing = await crud_crop.get_by_name(db, payload.name)
    if existing:
        from app.core.exceptions import ConflictException
        raise ConflictException(f"Crop '{payload.name}' already exists")
    crop = await crud_crop.create(db, obj_in=payload)
    await db.commit()
    await db.refresh(crop)
    return created("Crop created", CropResponse.model_validate(crop).model_dump())


@router.get("/{crop_id}")
async def get_crop(crop_id: UUID, db: Annotated[AsyncSession, Depends(get_db)]) -> Any:
    crop = await crud_crop.get(db, crop_id)
    if not crop:
        raise NotFoundException("Crop not found")
    return ok("Crop retrieved", CropResponse.model_validate(crop).model_dump())


@router.put("/{crop_id}", dependencies=[Depends(require_role("admin", "officer"))])
async def update_crop(crop_id: UUID, payload: CropUpdate, db: Annotated[AsyncSession, Depends(get_db)]) -> Any:
    crop = await crud_crop.get(db, crop_id)
    if not crop:
        raise NotFoundException("Crop not found")
    crop = await crud_crop.update(db, db_obj=crop, obj_in=payload)
    await db.commit()
    return ok("Crop updated", CropResponse.model_validate(crop).model_dump())


# ── Crop Cycles ────────────────────────────────────────────────
@router.post("/cycles", status_code=201)
async def create_crop_cycle(
    payload: CropCycleCreate,
    current_user=Depends(get_current_active_user),
    db: Annotated[AsyncSession, Depends(get_db)] = None,
) -> Any:
    cycle = await crud_crop_cycle.create_for_field(db, obj_in=payload)
    await db.commit()
    await db.refresh(cycle)
    return created("Crop cycle created", CropCycleResponse.model_validate(cycle).model_dump())


@router.get("/cycles/{cycle_id}")
async def get_crop_cycle(cycle_id: UUID, db: Annotated[AsyncSession, Depends(get_db)]) -> Any:
    cycle = await crud_crop_cycle.get(db, cycle_id)
    if not cycle:
        raise NotFoundException("Crop cycle not found")
    return ok("Crop cycle retrieved", CropCycleResponse.model_validate(cycle).model_dump())


@router.put("/cycles/{cycle_id}")
async def update_crop_cycle(
    cycle_id: UUID, payload: CropCycleUpdate,
    current_user=Depends(get_current_active_user),
    db: Annotated[AsyncSession, Depends(get_db)] = None,
) -> Any:
    cycle = await crud_crop_cycle.get(db, cycle_id)
    if not cycle:
        raise NotFoundException("Crop cycle not found")
    cycle = await crud_crop_cycle.update(db, db_obj=cycle, obj_in=payload)
    await db.commit()
    return ok("Crop cycle updated", CropCycleResponse.model_validate(cycle).model_dump())
