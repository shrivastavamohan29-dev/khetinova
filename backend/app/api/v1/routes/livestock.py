"""
AgriNova — Livestock Routes (Phase 11)
"""

from typing import Annotated, Any
from uuid import UUID

from fastapi import APIRouter, Depends, Query
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.database import get_db
from app.core.deps import get_current_active_user
from app.core.exceptions import NotFoundException
from app.models.livestock import Livestock, LivestockHealthRecord
from app.utils.response import created, ok

router = APIRouter(prefix="/livestock", tags=["Livestock"])


def _l_dict(animal: Livestock) -> dict:
    return {"id": str(animal.id), "animal_type": animal.animal_type, "breed": animal.breed, "tag_number": animal.tag_number, "gender": animal.gender, "status": animal.status, "weight_kg": float(animal.weight_kg) if animal.weight_kg else None}


@router.get("")
async def list_livestock(
    current_user=Depends(get_current_active_user),
    db: Annotated[AsyncSession, Depends(get_db)] = None,
    animal_type: str = Query(None), skip: int = 0, limit: int = 50,
) -> Any:
    q = select(Livestock).where(Livestock.owner_id == current_user.id)
    if animal_type:
        q = q.where(Livestock.animal_type == animal_type)
    r = await db.execute(q.offset(skip).limit(limit))
    return ok("Livestock", [_l_dict(animal) for animal in r.scalars().all()])


@router.post("", status_code=201)
async def create_livestock(
    payload: dict,
    current_user=Depends(get_current_active_user),
    db: Annotated[AsyncSession, Depends(get_db)] = None,
) -> Any:
    allowed = {"animal_type", "breed", "tag_number", "gender", "date_of_birth", "weight_kg", "color", "notes", "image_url"}
    data = {k: v for k, v in payload.items() if k in allowed}
    animal = Livestock(owner_id=current_user.id, **data)
    db.add(animal)
    await db.flush()
    await db.refresh(animal)
    await db.commit()
    return created("Livestock added", _l_dict(animal))


@router.get("/{livestock_id}")
async def get_livestock(
    livestock_id: UUID,
    current_user=Depends(get_current_active_user),
    db: Annotated[AsyncSession, Depends(get_db)] = None,
) -> Any:
    animal = await db.get(Livestock, livestock_id)
    if not animal or animal.owner_id != current_user.id:
        raise NotFoundException("Livestock not found")
    return ok("Livestock", _l_dict(animal))


@router.put("/{livestock_id}")
async def update_livestock(
    livestock_id: UUID, payload: dict,
    current_user=Depends(get_current_active_user),
    db: Annotated[AsyncSession, Depends(get_db)] = None,
) -> Any:
    animal = await db.get(Livestock, livestock_id)
    if not animal or animal.owner_id != current_user.id:
        raise NotFoundException("Livestock not found")
    for k, v in payload.items():
        if hasattr(animal, k) and k not in ("id", "owner_id"):
            setattr(animal, k, v)
    await db.commit()
    return ok("Livestock updated", _l_dict(animal))


@router.delete("/{livestock_id}", status_code=204)
async def delete_livestock(
    livestock_id: UUID,
    current_user=Depends(get_current_active_user),
    db: Annotated[AsyncSession, Depends(get_db)] = None,
) -> None:
    animal = await db.get(Livestock, livestock_id)
    if not animal or animal.owner_id != current_user.id:
        raise NotFoundException("Livestock not found")
    await db.delete(animal)
    await db.commit()


@router.post("/{livestock_id}/health", status_code=201)
async def add_health_record(
    livestock_id: UUID, payload: dict,
    current_user=Depends(get_current_active_user),
    db: Annotated[AsyncSession, Depends(get_db)] = None,
) -> Any:
    animal = await db.get(Livestock, livestock_id)
    if not animal or animal.owner_id != current_user.id:
        raise NotFoundException("Livestock not found")
    allowed = {"record_date", "condition", "symptoms", "diagnosis", "treatment", "vet_name", "cost", "notes"}
    data = {k: v for k, v in payload.items() if k in allowed}
    record = LivestockHealthRecord(livestock_id=livestock_id, **data)
    db.add(record)
    await db.flush()
    await db.refresh(record)
    await db.commit()
    return created("Health record added", {"id": str(record.id), "condition": record.condition})


@router.get("/{livestock_id}/health")
async def get_health_records(
    livestock_id: UUID,
    current_user=Depends(get_current_active_user),
    db: Annotated[AsyncSession, Depends(get_db)] = None,
) -> Any:
    animal = await db.get(Livestock, livestock_id)
    if not animal or animal.owner_id != current_user.id:
        raise NotFoundException("Livestock not found")
    r = await db.execute(select(LivestockHealthRecord).where(LivestockHealthRecord.livestock_id == livestock_id))
    records = r.scalars().all()
    return ok("Health records", [{"id": str(h.id), "record_date": str(h.record_date), "condition": h.condition, "diagnosis": h.diagnosis, "treatment": h.treatment} for h in records])
