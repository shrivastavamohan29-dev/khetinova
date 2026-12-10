"""
AgriNova — Farm & Field Models

Tables:
  farms   — a physical farm owned / operated by a farmer
  fields  — individual plot / field within a farm

Relationships:
  FarmerProfile → Farm   (one-to-many)
  Farm          → Field  (one-to-many, cascade delete-orphan)
  Field         → CropCycle (one-to-many, defined on CropCycle side)
"""

import uuid
from enum import Enum as PyEnum
from typing import TYPE_CHECKING, List, Optional

from sqlalchemy import Float, ForeignKey, Index, Numeric, String
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.core.database import Base
from app.models.base import TimestampMixin

if TYPE_CHECKING:
    from app.models.user import FarmerProfile
    from app.models.crop import CropCycle


# ======================================================================
# Enums
# ======================================================================


class AreaUnit(str, PyEnum):
    ACRE = "acre"
    HECTARE = "hectare"
    BIGHA = "bigha"
    SQUARE_METER = "square_meter"


class OwnershipType(str, PyEnum):
    OWNED = "owned"
    LEASED = "leased"
    SHARED = "shared"


class SoilType(str, PyEnum):
    ALLUVIAL = "alluvial"
    BLACK = "black"
    RED = "red"
    LATERITE = "laterite"
    SANDY = "sandy"
    LOAMY = "loamy"
    CLAYEY = "clayey"
    OTHER = "other"


class IrrigationType(str, PyEnum):
    RAINFED = "rainfed"
    CANAL = "canal"
    TUBE_WELL = "tube_well"
    DRIP = "drip"
    SPRINKLER = "sprinkler"
    OTHER = "other"


# ======================================================================
# Farm
# ======================================================================


class Farm(TimestampMixin, Base):
    """
    A physical farm belonging to a farmer.
    A farmer can own/operate multiple farms.
    """

    __tablename__ = "farms"
    __table_args__ = (
        Index("ix_farms_latitude_longitude", "latitude", "longitude"),
    )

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
    # Foreign key → farmer_profiles
    # ------------------------------------------------------------------
    farmer_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        ForeignKey("farmer_profiles.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )

    # ------------------------------------------------------------------
    # Core fields
    # ------------------------------------------------------------------
    name: Mapped[str] = mapped_column(String(255), nullable=False)
    area: Mapped[Optional[float]] = mapped_column(
        Numeric(10, 4), nullable=True, doc="Total area of the farm"
    )
    area_unit: Mapped[Optional[str]] = mapped_column(
        String(20), nullable=True, default=AreaUnit.ACRE.value
    )
    ownership_type: Mapped[Optional[str]] = mapped_column(
        String(20), nullable=True, default=OwnershipType.OWNED.value
    )
    soil_type: Mapped[Optional[str]] = mapped_column(String(20), nullable=True)
    irrigation_type: Mapped[Optional[str]] = mapped_column(String(20), nullable=True)

    # ------------------------------------------------------------------
    # Geolocation (WGS-84 decimal degrees)
    # ------------------------------------------------------------------
    latitude: Mapped[Optional[float]] = mapped_column(Float, nullable=True)
    longitude: Mapped[Optional[float]] = mapped_column(Float, nullable=True)

    # ------------------------------------------------------------------
    # Relationships
    # ------------------------------------------------------------------
    farmer: Mapped["FarmerProfile"] = relationship(
        "FarmerProfile",
        back_populates="farms",
    )
    fields: Mapped[List["Field"]] = relationship(
        "Field",
        back_populates="farm",
        cascade="all, delete-orphan",
        lazy="selectin",
    )

    def __repr__(self) -> str:  # pragma: no cover
        return f"<Farm id={self.id} name={self.name!r} farmer_id={self.farmer_id}>"


# ======================================================================
# Field
# ======================================================================


class Field(TimestampMixin, Base):
    """
    An individual plot / field within a farm.
    Crop cycles are tracked at the field level.
    """

    __tablename__ = "fields"
    __table_args__ = (
        Index("ix_fields_latitude_longitude", "latitude", "longitude"),
    )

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
    # Foreign key → farms
    # ------------------------------------------------------------------
    farm_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        ForeignKey("farms.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )

    # ------------------------------------------------------------------
    # Core fields
    # ------------------------------------------------------------------
    name: Mapped[str] = mapped_column(String(255), nullable=False)
    area: Mapped[Optional[float]] = mapped_column(Numeric(10, 4), nullable=True)
    area_unit: Mapped[Optional[str]] = mapped_column(
        String(20), nullable=True, default=AreaUnit.ACRE.value
    )
    soil_type: Mapped[Optional[str]] = mapped_column(String(20), nullable=True)
    irrigation_type: Mapped[Optional[str]] = mapped_column(String(20), nullable=True)

    # ------------------------------------------------------------------
    # Geolocation (WGS-84 decimal degrees)
    # ------------------------------------------------------------------
    latitude: Mapped[Optional[float]] = mapped_column(Float, nullable=True)
    longitude: Mapped[Optional[float]] = mapped_column(Float, nullable=True)

    # ------------------------------------------------------------------
    # Relationships
    # ------------------------------------------------------------------
    farm: Mapped["Farm"] = relationship(
        "Farm",
        back_populates="fields",
    )
    crop_cycles: Mapped[List["CropCycle"]] = relationship(
        "CropCycle",
        back_populates="field",
        cascade="all, delete-orphan",
        lazy="select",
    )

    def __repr__(self) -> str:  # pragma: no cover
        return f"<Field id={self.id} name={self.name!r} farm_id={self.farm_id}>"
