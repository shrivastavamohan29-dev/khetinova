"""
AgriNova — Crop, CropCycle, FarmTask, FarmExpense CRUD

CRUDCrop:
  - get_by_name()

CRUDCropCycle:
  - get_by_field_id()
  - get_active_by_field_id()
  - create_for_field()

CRUDFarmTask:
  - get_by_farmer_id()
  - get_by_crop_cycle_id()
  - create_for_farmer()

CRUDFarmExpense:
  - get_by_farmer_id()
  - get_by_crop_cycle_id()
  - create_for_farmer()
"""

from typing import List, Optional
from uuid import UUID

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.crud.base import CRUDBase
from app.models.crop import Crop, CropCycle, FarmExpense, FarmTask
from app.schemas.crop import (
    CropCreate,
    CropCycleCreate,
    CropCycleUpdate,
    CropUpdate,
    FarmExpenseCreate,
    FarmExpenseUpdate,
    FarmTaskCreate,
    FarmTaskUpdate,
)


# ======================================================================
# CRUDCrop
# ======================================================================


class CRUDCrop(CRUDBase[Crop, CropCreate, CropUpdate]):
    """CRUD for the master Crop catalogue."""

    async def get_by_name(
        self,
        db: AsyncSession,
        name: str,
    ) -> Optional[Crop]:
        """Return a crop by its unique name (case-insensitive)."""
        result = await db.execute(select(Crop).where(Crop.name == name.strip()))
        return result.scalars().first()

    async def get_by_category(
        self,
        db: AsyncSession,
        category: str,
        *,
        skip: int = 0,
        limit: int = 100,
    ) -> List[Crop]:
        """Return all crops in a given category."""
        result = await db.execute(
            select(Crop).where(Crop.category == category).offset(skip).limit(limit)
        )
        return list(result.scalars().all())


# ======================================================================
# CRUDCropCycle
# ======================================================================


class CRUDCropCycle(CRUDBase[CropCycle, CropCycleCreate, CropCycleUpdate]):
    """CRUD for CropCycle — one growing season on a field."""

    async def get_by_field_id(
        self,
        db: AsyncSession,
        field_id: UUID,
        *,
        skip: int = 0,
        limit: int = 100,
    ) -> List[CropCycle]:
        """Return all crop cycles for a given field."""
        result = await db.execute(
            select(CropCycle).where(CropCycle.field_id == field_id).offset(skip).limit(limit)
        )
        return list(result.scalars().all())

    async def get_active_by_field_id(
        self,
        db: AsyncSession,
        field_id: UUID,
    ) -> Optional[CropCycle]:
        """Return the currently active crop cycle for a field, or None."""
        result = await db.execute(
            select(CropCycle).where(
                CropCycle.field_id == field_id,
                CropCycle.status == "active",
            )
        )
        return result.scalars().first()

    async def create_for_field(
        self,
        db: AsyncSession,
        *,
        obj_in: CropCycleCreate,
    ) -> CropCycle:
        """
        Create a crop cycle.
        field_id and crop_id come from the schema itself (not extra_fields)
        because they are required inputs from the caller.
        """
        return await self.create(db, obj_in=obj_in)


# ======================================================================
# CRUDFarmTask
# ======================================================================


class CRUDFarmTask(CRUDBase[FarmTask, FarmTaskCreate, FarmTaskUpdate]):
    """CRUD for FarmTask records."""

    async def get_by_farmer_id(
        self,
        db: AsyncSession,
        farmer_id: UUID,
        *,
        skip: int = 0,
        limit: int = 100,
    ) -> List[FarmTask]:
        """Return all tasks for a farmer, newest first."""
        result = await db.execute(
            select(FarmTask)
            .where(FarmTask.farmer_id == farmer_id)
            .order_by(FarmTask.due_date.asc().nullslast())  # type: ignore[attr-defined]
            .offset(skip)
            .limit(limit)
        )
        return list(result.scalars().all())

    async def get_by_crop_cycle_id(
        self,
        db: AsyncSession,
        crop_cycle_id: UUID,
    ) -> List[FarmTask]:
        """Return all tasks linked to a specific crop cycle."""
        result = await db.execute(select(FarmTask).where(FarmTask.crop_cycle_id == crop_cycle_id))
        return list(result.scalars().all())

    async def create_for_farmer(
        self,
        db: AsyncSession,
        *,
        farmer_id: UUID,
        obj_in: FarmTaskCreate,
    ) -> FarmTask:
        """Create a task linked to a farmer."""
        return await self.create(
            db,
            obj_in=obj_in,
            extra_fields={"farmer_id": farmer_id},
        )


# ======================================================================
# CRUDFarmExpense
# ======================================================================


class CRUDFarmExpense(CRUDBase[FarmExpense, FarmExpenseCreate, FarmExpenseUpdate]):
    """CRUD for FarmExpense records."""

    async def get_by_farmer_id(
        self,
        db: AsyncSession,
        farmer_id: UUID,
        *,
        skip: int = 0,
        limit: int = 100,
    ) -> List[FarmExpense]:
        """Return all expenses for a farmer, most recent first."""
        result = await db.execute(
            select(FarmExpense)
            .where(FarmExpense.farmer_id == farmer_id)
            .order_by(FarmExpense.expense_date.desc())  # type: ignore[attr-defined]
            .offset(skip)
            .limit(limit)
        )
        return list(result.scalars().all())

    async def get_by_crop_cycle_id(
        self,
        db: AsyncSession,
        crop_cycle_id: UUID,
    ) -> List[FarmExpense]:
        """Return all expenses linked to a specific crop cycle."""
        result = await db.execute(
            select(FarmExpense).where(FarmExpense.crop_cycle_id == crop_cycle_id)
        )
        return list(result.scalars().all())

    async def create_for_farmer(
        self,
        db: AsyncSession,
        *,
        farmer_id: UUID,
        obj_in: FarmExpenseCreate,
    ) -> FarmExpense:
        """Create an expense record linked to a farmer."""
        return await self.create(
            db,
            obj_in=obj_in,
            extra_fields={"farmer_id": farmer_id},
        )


# ======================================================================
# Singleton instances
# ======================================================================

crud_crop = CRUDCrop(Crop)
crud_crop_cycle = CRUDCropCycle(CropCycle)
crud_farm_task = CRUDFarmTask(FarmTask)
crud_farm_expense = CRUDFarmExpense(FarmExpense)
