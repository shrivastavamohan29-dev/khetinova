"""
AgriNova — Crop, CropCycle, FarmTask, FarmExpense Models

Tables:
  crops         — master crop reference catalogue (e.g. Wheat, Rice)
  crop_cycles   — one growing season of a crop on a specific field
  farm_tasks    — actionable task linked to a farmer / crop cycle
  farm_expenses — financial expense record for a farmer

Relationships:
  Crop          → CropCycle      (one-to-many)
  Field         → CropCycle      (one-to-many, defined on Field)
  CropCycle     → FarmTask       (one-to-many, cascade delete-orphan)
  CropCycle     → FarmExpense    (one-to-many, optional)
  FarmerProfile → FarmTask       (one-to-many)
  FarmerProfile → FarmExpense    (one-to-many)
"""

import uuid
from datetime import date
from enum import Enum as PyEnum
from typing import TYPE_CHECKING, List, Optional

from sqlalchemy import Date, ForeignKey, Numeric, String, Text
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.core.database import Base
from app.models.base import TimestampMixin

if TYPE_CHECKING:
    from app.models.farm import Field
    from app.models.user import FarmerProfile


# ======================================================================
# Enums
# ======================================================================


class CropCategory(str, PyEnum):
    CEREAL = "cereal"
    PULSE = "pulse"
    OILSEED = "oilseed"
    VEGETABLE = "vegetable"
    FRUIT = "fruit"
    SPICE = "spice"
    CASH_CROP = "cash_crop"
    FODDER = "fodder"
    OTHER = "other"


class CropStage(str, PyEnum):
    LAND_PREPARATION = "land_preparation"
    SOWING = "sowing"
    GERMINATION = "germination"
    VEGETATIVE = "vegetative"
    FLOWERING = "flowering"
    FRUITING = "fruiting"
    MATURITY = "maturity"
    HARVESTING = "harvesting"
    POST_HARVEST = "post_harvest"


class CycleStatus(str, PyEnum):
    PLANNED = "planned"
    ACTIVE = "active"
    COMPLETED = "completed"
    FAILED = "failed"
    ABANDONED = "abandoned"


class HealthStatus(str, PyEnum):
    HEALTHY = "healthy"
    STRESSED = "stressed"
    DISEASED = "diseased"
    PEST_AFFECTED = "pest_affected"
    UNKNOWN = "unknown"


class TaskType(str, PyEnum):
    IRRIGATION = "irrigation"
    FERTILIZATION = "fertilization"
    PESTICIDE = "pesticide"
    WEEDING = "weeding"
    HARVESTING = "harvesting"
    SOWING = "sowing"
    SOIL_PREPARATION = "soil_preparation"
    PRUNING = "pruning"
    OTHER = "other"


class TaskStatus(str, PyEnum):
    PENDING = "pending"
    IN_PROGRESS = "in_progress"
    COMPLETED = "completed"
    SKIPPED = "skipped"
    OVERDUE = "overdue"


class ExpenseCategory(str, PyEnum):
    SEED = "seed"
    FERTILIZER = "fertilizer"
    PESTICIDE = "pesticide"
    LABOR = "labor"
    IRRIGATION = "irrigation"
    MACHINERY = "machinery"
    TRANSPORT = "transport"
    STORAGE = "storage"
    OTHER = "other"


# ======================================================================
# Crop  (master reference catalogue)
# ======================================================================


class Crop(TimestampMixin, Base):
    """
    Master crop reference record.
    This is NOT farmer-specific data — it is a catalogue of crops
    that all farmers can reference.  Only verified crop information
    should be inserted (no fake data).
    """

    __tablename__ = "crops"

    # ------------------------------------------------------------------
    # Primary key
    # ------------------------------------------------------------------
    id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4,
        nullable=False,
    )

    # ------------------------------------------------------------------
    # Core fields
    # ------------------------------------------------------------------
    name: Mapped[str] = mapped_column(String(150), nullable=False, unique=True, index=True)
    category: Mapped[Optional[str]] = mapped_column(String(30), nullable=True, index=True)
    scientific_name: Mapped[Optional[str]] = mapped_column(String(200), nullable=True)
    description: Mapped[Optional[str]] = mapped_column(Text, nullable=True)

    # ------------------------------------------------------------------
    # Relationships
    # ------------------------------------------------------------------
    crop_cycles: Mapped[List["CropCycle"]] = relationship(
        "CropCycle",
        back_populates="crop",
        lazy="select",
    )

    def __repr__(self) -> str:  # pragma: no cover
        return f"<Crop id={self.id} name={self.name!r} category={self.category}>"


# ======================================================================
# CropCycle
# ======================================================================


class CropCycle(TimestampMixin, Base):
    """
    One growing season of a specific crop on a specific field.
    Tracks the full lifecycle from sowing to harvest.
    """

    __tablename__ = "crop_cycles"

    # ------------------------------------------------------------------
    # Primary key
    # ------------------------------------------------------------------
    id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4,
        nullable=False,
    )

    # ------------------------------------------------------------------
    # Foreign keys
    # ------------------------------------------------------------------
    field_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        ForeignKey("fields.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    crop_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        ForeignKey("crops.id", ondelete="RESTRICT"),
        nullable=False,
        index=True,
    )

    # ------------------------------------------------------------------
    # Core fields
    # ------------------------------------------------------------------
    variety: Mapped[Optional[str]] = mapped_column(
        String(150), nullable=True, doc="Crop variety / cultivar name"
    )
    sowing_date: Mapped[Optional[date]] = mapped_column(Date, nullable=True)
    expected_harvest_date: Mapped[Optional[date]] = mapped_column(Date, nullable=True)
    actual_harvest_date: Mapped[Optional[date]] = mapped_column(Date, nullable=True)
    current_stage: Mapped[Optional[str]] = mapped_column(
        String(30),
        nullable=True,
        default=CropStage.SOWING.value,
    )
    status: Mapped[str] = mapped_column(
        String(20),
        nullable=False,
        default=CycleStatus.PLANNED.value,
        index=True,
    )
    health_status: Mapped[str] = mapped_column(
        String(20),
        nullable=False,
        default=HealthStatus.UNKNOWN.value,
    )

    # ------------------------------------------------------------------
    # Relationships
    # ------------------------------------------------------------------
    field: Mapped["Field"] = relationship(
        "Field",
        back_populates="crop_cycles",
    )
    crop: Mapped["Crop"] = relationship(
        "Crop",
        back_populates="crop_cycles",
    )
    tasks: Mapped[List["FarmTask"]] = relationship(
        "FarmTask",
        back_populates="crop_cycle",
        cascade="all, delete-orphan",
        lazy="select",
    )
    expenses: Mapped[List["FarmExpense"]] = relationship(
        "FarmExpense",
        back_populates="crop_cycle",
        lazy="select",
    )

    def __repr__(self) -> str:  # pragma: no cover
        return (
            f"<CropCycle id={self.id} field_id={self.field_id} "
            f"crop_id={self.crop_id} status={self.status}>"
        )


# ======================================================================
# FarmTask
# ======================================================================


class FarmTask(TimestampMixin, Base):
    """
    An actionable farm task for a farmer, optionally linked to a
    specific crop cycle.  Used by the Farm Intelligence Engine to
    surface timely recommendations.
    """

    __tablename__ = "farm_tasks"

    # ------------------------------------------------------------------
    # Primary key
    # ------------------------------------------------------------------
    id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4,
        nullable=False,
    )

    # ------------------------------------------------------------------
    # Foreign keys
    # ------------------------------------------------------------------
    farmer_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        ForeignKey("farmer_profiles.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    crop_cycle_id: Mapped[Optional[uuid.UUID]] = mapped_column(
        UUID(as_uuid=True),
        ForeignKey("crop_cycles.id", ondelete="SET NULL"),
        nullable=True,
        index=True,
    )

    # ------------------------------------------------------------------
    # Core fields
    # ------------------------------------------------------------------
    title: Mapped[str] = mapped_column(String(255), nullable=False)
    description: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    task_type: Mapped[Optional[str]] = mapped_column(String(30), nullable=True, index=True)
    due_date: Mapped[Optional[date]] = mapped_column(Date, nullable=True)
    status: Mapped[str] = mapped_column(
        String(20),
        nullable=False,
        default=TaskStatus.PENDING.value,
        index=True,
    )

    # ------------------------------------------------------------------
    # Relationships
    # ------------------------------------------------------------------
    farmer: Mapped["FarmerProfile"] = relationship(
        "FarmerProfile",
        back_populates="tasks",
    )
    crop_cycle: Mapped[Optional["CropCycle"]] = relationship(
        "CropCycle",
        back_populates="tasks",
    )

    def __repr__(self) -> str:  # pragma: no cover
        return f"<FarmTask id={self.id} title={self.title!r} status={self.status}>"


# ======================================================================
# FarmExpense
# ======================================================================


class FarmExpense(TimestampMixin, Base):
    """
    A financial expense record for a farmer.
    Optionally linked to a specific farm and crop cycle.
    Used by the Farm Intelligence Engine for cost analysis.
    """

    __tablename__ = "farm_expenses"

    # ------------------------------------------------------------------
    # Primary key
    # ------------------------------------------------------------------
    id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4,
        nullable=False,
    )

    # ------------------------------------------------------------------
    # Foreign keys
    # ------------------------------------------------------------------
    farmer_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        ForeignKey("farmer_profiles.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    farm_id: Mapped[Optional[uuid.UUID]] = mapped_column(
        UUID(as_uuid=True),
        ForeignKey("farms.id", ondelete="SET NULL"),
        nullable=True,
        index=True,
    )
    crop_cycle_id: Mapped[Optional[uuid.UUID]] = mapped_column(
        UUID(as_uuid=True),
        ForeignKey("crop_cycles.id", ondelete="SET NULL"),
        nullable=True,
        index=True,
    )

    # ------------------------------------------------------------------
    # Core fields
    # ------------------------------------------------------------------
    category: Mapped[str] = mapped_column(String(30), nullable=False, index=True)
    amount: Mapped[float] = mapped_column(Numeric(12, 2), nullable=False, doc="Amount in INR")
    description: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    expense_date: Mapped[date] = mapped_column(Date, nullable=False)

    # ------------------------------------------------------------------
    # Relationships
    # ------------------------------------------------------------------
    farmer: Mapped["FarmerProfile"] = relationship(
        "FarmerProfile",
        back_populates="expenses",
    )
    crop_cycle: Mapped[Optional["CropCycle"]] = relationship(
        "CropCycle",
        back_populates="expenses",
    )

    def __repr__(self) -> str:  # pragma: no cover
        return (
            f"<FarmExpense id={self.id} category={self.category} "
            f"amount={self.amount} farmer_id={self.farmer_id}>"
        )
