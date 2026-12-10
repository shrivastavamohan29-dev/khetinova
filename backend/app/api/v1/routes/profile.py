"""
AgriNova — Farmer Profile Routes (Phase 3)
GET /profile
PUT /profile
"""

from typing import Annotated, Any

from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.database import get_db
from app.core.deps import get_current_active_user
from app.core.exceptions import NotFoundException
from app.crud.user import crud_farmer_profile
from app.schemas.user import FarmerProfileResponse, FarmerProfileUpdate
from app.utils.response import ok

router = APIRouter(prefix="/profile", tags=["Profile"])


@router.get("")
async def get_profile(
    current_user=Depends(get_current_active_user),
    db: Annotated[AsyncSession, Depends(get_db)] = None,
) -> Any:
    profile = await crud_farmer_profile.get_by_user_id(db, current_user.id)
    if not profile:
        raise NotFoundException("Farmer profile not found")
    return ok("Profile retrieved", FarmerProfileResponse.model_validate(profile).model_dump())


@router.put("")
async def update_profile(
    payload: FarmerProfileUpdate,
    current_user=Depends(get_current_active_user),
    db: Annotated[AsyncSession, Depends(get_db)] = None,
) -> Any:
    profile = await crud_farmer_profile.get_by_user_id(db, current_user.id)
    if not profile:
        raise NotFoundException("Farmer profile not found")
    profile = await crud_farmer_profile.update(db, db_obj=profile, obj_in=payload)
    await db.commit()
    await db.refresh(profile)
    return ok("Profile updated", FarmerProfileResponse.model_validate(profile).model_dump())
