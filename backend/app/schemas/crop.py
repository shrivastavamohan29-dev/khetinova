"""
AgriNova — Crop, CropCycle, FarmTask, FarmExpense Schemas

Three-schema pattern for each entity:
  XxxCreate   — fields accepted on creation
  XxxUpdate   — all optional, used for PATCH
  XxxResponse — safe shape returned by the API
"""

from datetime import date
from typing import Optional
from uuid import UUID

from pydantic import Field

from app.schemas.base import AgriNovaBase, TimestampSchema


# ======================================================================
# Crop schemas  (master catalogue)
# ======================================================================


class CropCreate(AgriNovaBase):
    name: str = Field(..., min_length=1, max_length=150)
    category: Optional[str] = Field(None, max_length=30)
    scientific_name: Optional[str] = Field(None, max_length=200)
    description: Optional[str] = None


class CropUpdate(AgriNovaBase):
    name: Optional[str] = Field(None, min_length=1, max_length=150)
    category: Optional[str] = Field(None, max_length=30)
    scientific_name: Optional[str] = Field(None, max_length=200)
    description: Optional[str] = None


class CropResponse(TimestampSchema):
    id: UUID
    name: str
    category: Optional[str] = None
    scientific_name: Optional[str] = None
    description: Optional[str] = None


# ======================================================================
# CropCycle schemas
# ======================================================================


class CropCycleCreate(AgriNovaBase):
    field_id: UUID
    crop_id: UUID
    variety: Optional[str] = Field(None, max_length=150)
    sowing_date: Optional[date] = None
    expected_harvest_date: Optional[date] = None
    current_stage: Optional[str] = Field(None, max_length=30)
    status: Optional[str] = Field(default="planned", max_length=20)
    health_status: Optional[str] = Field(default="unknown", max_length=20)


class CropCycleUpdate(AgriNovaBase):
    variety: Optional[str] = Field(None, max_length=150)
    sowing_date: Optional[date] = None
    expected_harvest_date: Optional[date] = None
    actual_harvest_date: Optional[date] = None
    current_stage: Optional[str] = Field(None, max_length=30)
    status: Optional[str] = Field(None, max_length=20)
    health_status: Optional[str] = Field(None, max_length=20)


class CropCycleResponse(TimestampSchema):
    id: UUID
    field_id: UUID
    crop_id: UUID
    variety: Optional[str] = None
    sowing_date: Optional[date] = None
    expected_harvest_date: Optional[date] = None
    actual_harvest_date: Optional[date] = None
    current_stage: Optional[str] = None
    status: str
    health_status: str


# ======================================================================
# FarmTask schemas
# ======================================================================


class FarmTaskCreate(AgriNovaBase):
    crop_cycle_id: Optional[UUID] = None
    title: str = Field(..., min_length=1, max_length=255)
    description: Optional[str] = None
    task_type: Optional[str] = Field(None, max_length=30)
    due_date: Optional[date] = None
    status: Optional[str] = Field(default="pending", max_length=20)


class FarmTaskUpdate(AgriNovaBase):
    title: Optional[str] = Field(None, min_length=1, max_length=255)
    description: Optional[str] = None
    task_type: Optional[str] = Field(None, max_length=30)
    due_date: Optional[date] = None
    status: Optional[str] = Field(None, max_length=20)


class FarmTaskResponse(TimestampSchema):
    id: UUID
    farmer_id: UUID
    crop_cycle_id: Optional[UUID] = None
    title: str
    description: Optional[str] = None
    task_type: Optional[str] = None
    due_date: Optional[date] = None
    status: str


# ======================================================================
# FarmExpense schemas
# ======================================================================


class FarmExpenseCreate(AgriNovaBase):
    farm_id: Optional[UUID] = None
    crop_cycle_id: Optional[UUID] = None
    category: str = Field(..., max_length=30)
    amount: float = Field(..., gt=0)
    description: Optional[str] = None
    expense_date: date


class FarmExpenseUpdate(AgriNovaBase):
    farm_id: Optional[UUID] = None
    crop_cycle_id: Optional[UUID] = None
    category: Optional[str] = Field(None, max_length=30)
    amount: Optional[float] = Field(None, gt=0)
    description: Optional[str] = None
    expense_date: Optional[date] = None


class FarmExpenseResponse(TimestampSchema):
    id: UUID
    farmer_id: UUID
    farm_id: Optional[UUID] = None
    crop_cycle_id: Optional[UUID] = None
    category: str
    amount: float
    description: Optional[str] = None
    expense_date: date
