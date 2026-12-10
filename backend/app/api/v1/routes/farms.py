"""
AgriNova — Farm & Field Routes (Phase 3 & Geospatial Phase 1)
"""

from typing import Annotated, Any, Optional
from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.database import get_db
from app.core.deps import get_current_active_user
from app.core.exceptions import NotFoundException
from app.crud.farm import crud_farm, crud_field
from app.crud.user import crud_farmer_profile
from app.schemas.farm import (
    FarmCreate,
    FarmResponse,
    FarmUpdate,
    FieldCreate,
    FieldResponse,
)
from app.utils.response import created, ok

router = APIRouter(prefix="/farms", tags=["Farms"])


async def _get_farmer(db: AsyncSession, user) -> Any:
    profile = await crud_farmer_profile.get_by_user_id(db, user.id)
    if not profile:
        raise NotFoundException("Farmer profile not found")
    return profile


# ── Nearby Farms (Geospatial) ──────────────────────────────────
# Must be declared BEFORE /{farm_id} so "nearby" is not matched as a UUID.
@router.get("/nearby")
async def find_nearby_farms(
    latitude: float = Query(..., ge=-90.0, le=90.0, description="Center latitude (-90 to 90)"),
    longitude: float = Query(..., ge=-180.0, le=180.0, description="Center longitude (-180 to 180)"),
    radius_km: float = Query(50.0, gt=0, le=1000.0, description="Search radius in kilometers (max 1000km)"),
    skip: int = Query(0, ge=0),
    limit: int = Query(50, ge=1, le=200),
    current_user=Depends(get_current_active_user),
    db: Annotated[AsyncSession, Depends(get_db)] = None,
) -> Any:
    """
    Search for farms within a specified radius (km) sorted by distance ascending.
    Uses bounding-box index pre-filtering and SQL Haversine calculation.
    """
    farmer = await crud_farmer_profile.get_by_user_id(db, current_user.id)
    # If the user is a farmer, default to filtering their own or all regional if officer/expert
    farmer_id = farmer.id if farmer else None

    nearby_results = await crud_farm.get_nearby(
        db,
        latitude=latitude,
        longitude=longitude,
        radius_km=radius_km,
        farmer_id=farmer_id,
        skip=skip,
        limit=limit,
    )

    output = []
    for farm, dist in nearby_results:
        dump = FarmResponse.model_validate(farm).model_dump()
        dump["distance_km"] = dist
        output.append(dump)

    return ok("Nearby farms retrieved", output)


# ── Farms ──────────────────────────────────────────────────────
@router.get("")
async def list_farms(
    current_user=Depends(get_current_active_user),
    db: Annotated[AsyncSession, Depends(get_db)] = None,
    latitude: Optional[float] = Query(None, ge=-90.0, le=90.0),
    longitude: Optional[float] = Query(None, ge=-180.0, le=180.0),
    radius_km: float = Query(50.0, gt=0, le=1000.0),
    skip: int = Query(0, ge=0),
    limit: int = Query(50, ge=1, le=200),
) -> Any:
    farmer = await _get_farmer(db, current_user)

    if (latitude is None) != (longitude is None):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Both latitude and longitude must be provided together for location filtering.",
        )

    if latitude is not None and longitude is not None:
        nearby_results = await crud_farm.get_nearby(
            db,
            latitude=latitude,
            longitude=longitude,
            radius_km=radius_km,
            farmer_id=farmer.id,
            skip=skip,
            limit=limit,
        )
        output = []
        for farm, dist in nearby_results:
            dump = FarmResponse.model_validate(farm).model_dump()
            dump["distance_km"] = dist
            output.append(dump)
        return ok("Farms retrieved by proximity", output)

    farms = await crud_farm.get_by_farmer_id(db, farmer.id, skip=skip, limit=limit)
    return ok("Farms retrieved", [FarmResponse.model_validate(f).model_dump() for f in farms])


@router.post("", status_code=201)
async def create_farm(
    payload: FarmCreate,
    current_user=Depends(get_current_active_user),
    db: Annotated[AsyncSession, Depends(get_db)] = None,
) -> Any:
    farmer = await _get_farmer(db, current_user)
    farm = await crud_farm.create_for_farmer(db, farmer_id=farmer.id, obj_in=payload)
    await db.commit()
    await db.refresh(farm)
    return created("Farm created", FarmResponse.model_validate(farm).model_dump())


@router.get("/{farm_id}")
async def get_farm(
    farm_id: UUID,
    current_user=Depends(get_current_active_user),
    db: Annotated[AsyncSession, Depends(get_db)] = None,
) -> Any:
    farmer = await _get_farmer(db, current_user)
    farm = await crud_farm.get(db, farm_id)
    if not farm or farm.farmer_id != farmer.id:
        raise NotFoundException("Farm not found")
    return ok("Farm retrieved", FarmResponse.model_validate(farm).model_dump())


@router.put("/{farm_id}")
async def update_farm(
    farm_id: UUID,
    payload: FarmUpdate,
    current_user=Depends(get_current_active_user),
    db: Annotated[AsyncSession, Depends(get_db)] = None,
) -> Any:
    farmer = await _get_farmer(db, current_user)
    farm = await crud_farm.get(db, farm_id)
    if not farm or farm.farmer_id != farmer.id:
        raise NotFoundException("Farm not found")
    farm = await crud_farm.update(db, db_obj=farm, obj_in=payload)
    await db.commit()
    await db.refresh(farm)
    return ok("Farm updated", FarmResponse.model_validate(farm).model_dump())


@router.delete("/{farm_id}", status_code=204)
async def delete_farm(
    farm_id: UUID,
    current_user=Depends(get_current_active_user),
    db: Annotated[AsyncSession, Depends(get_db)] = None,
) -> None:
    farmer = await _get_farmer(db, current_user)
    farm = await crud_farm.get(db, farm_id)
    if not farm or farm.farmer_id != farmer.id:
        raise NotFoundException("Farm not found")
    await crud_farm.delete(db, record_id=farm_id)
    await db.commit()


# ── Fields ─────────────────────────────────────────────────────
@router.get("/{farm_id}/fields")
async def list_fields(
    farm_id: UUID,
    current_user=Depends(get_current_active_user),
    db: Annotated[AsyncSession, Depends(get_db)] = None,
    latitude: Optional[float] = Query(None, ge=-90.0, le=90.0),
    longitude: Optional[float] = Query(None, ge=-180.0, le=180.0),
    radius_km: float = Query(50.0, gt=0, le=1000.0),
    skip: int = Query(0, ge=0),
    limit: int = Query(50, ge=1, le=200),
) -> Any:
    farmer = await _get_farmer(db, current_user)
    farm = await crud_farm.get(db, farm_id)
    if not farm or farm.farmer_id != farmer.id:
        raise NotFoundException("Farm not found")

    if latitude is not None and longitude is not None:
        nearby_results = await crud_field.get_nearby(
            db,
            latitude=latitude,
            longitude=longitude,
            radius_km=radius_km,
            farm_id=farm_id,
            skip=skip,
            limit=limit,
        )
        output = []
        for fld, dist in nearby_results:
            dump = FieldResponse.model_validate(fld).model_dump()
            dump["distance_km"] = dist
            output.append(dump)
        return ok("Fields retrieved by proximity", output)

    fields = await crud_field.get_by_farm_id(db, farm_id, skip=skip, limit=limit)
    return ok("Fields retrieved", [FieldResponse.model_validate(f).model_dump() for f in fields])


@router.post("/{farm_id}/fields", status_code=201)
async def create_field(
    farm_id: UUID,
    payload: FieldCreate,
    current_user=Depends(get_current_active_user),
    db: Annotated[AsyncSession, Depends(get_db)] = None,
) -> Any:
    farmer = await _get_farmer(db, current_user)
    farm = await crud_farm.get(db, farm_id)
    if not farm or farm.farmer_id != farmer.id:
        raise NotFoundException("Farm not found")
    field = await crud_field.create_for_farm(db, farm_id=farm_id, obj_in=payload)
    await db.commit()
    await db.refresh(field)
    return created("Field created", FieldResponse.model_validate(field).model_dump())
