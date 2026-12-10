"""
AgriNova — Farm & Field Schemas

Three-schema pattern for each entity:
  XxxCreate   — fields accepted on creation
  XxxUpdate   — all optional, used for PATCH
  XxxResponse — safe shape returned by the API
"""

from typing import List, Optional
from uuid import UUID

from pydantic import Field, model_validator

from app.schemas.base import AgriNovaBase, TimestampSchema


# ======================================================================
# Farm schemas
# ======================================================================


class FarmCreate(AgriNovaBase):
    """Fields required / accepted when creating a new farm."""

    name: str = Field(..., min_length=1, max_length=255)
    area: Optional[float] = Field(None, gt=0)
    area_unit: Optional[str] = Field(None, max_length=20)
    ownership_type: Optional[str] = Field(None, max_length=20)
    soil_type: Optional[str] = Field(None, max_length=20)
    irrigation_type: Optional[str] = Field(None, max_length=20)
    latitude: Optional[float] = Field(None, ge=-90.0, le=90.0)
    longitude: Optional[float] = Field(None, ge=-180.0, le=180.0)

    @model_validator(mode="after")
    def validate_coord_pair(self) -> "FarmCreate":
        if (self.latitude is None) != (self.longitude is None):
            raise ValueError("Latitude and longitude must both be provided together.")
        return self


class FarmUpdate(AgriNovaBase):
    """All fields optional — used for PATCH /farms/{id}."""

    name: Optional[str] = Field(None, min_length=1, max_length=255)
    area: Optional[float] = Field(None, gt=0)
    area_unit: Optional[str] = Field(None, max_length=20)
    ownership_type: Optional[str] = Field(None, max_length=20)
    soil_type: Optional[str] = Field(None, max_length=20)
    irrigation_type: Optional[str] = Field(None, max_length=20)
    latitude: Optional[float] = Field(None, ge=-90.0, le=90.0)
    longitude: Optional[float] = Field(None, ge=-180.0, le=180.0)

    @model_validator(mode="after")
    def validate_coord_pair(self) -> "FarmUpdate":
        if (self.latitude is not None and self.longitude is None) or (
            self.latitude is None and self.longitude is not None
        ):
            raise ValueError("Latitude and longitude must both be provided together.")
        return self


class FarmResponse(TimestampSchema):
    """Farm shape returned by the API."""

    id: UUID
    farmer_id: UUID
    name: str
    area: Optional[float] = None
    area_unit: Optional[str] = None
    ownership_type: Optional[str] = None
    soil_type: Optional[str] = None
    irrigation_type: Optional[str] = None
    latitude: Optional[float] = None
    longitude: Optional[float] = None
    distance_km: Optional[float] = None
    fields: List["FieldResponse"] = []


# ======================================================================
# Field schemas
# ======================================================================


class FieldCreate(AgriNovaBase):
    """Fields accepted when creating a field within a farm."""

    name: str = Field(..., min_length=1, max_length=255)
    area: Optional[float] = Field(None, gt=0)
    area_unit: Optional[str] = Field(None, max_length=20)
    soil_type: Optional[str] = Field(None, max_length=20)
    irrigation_type: Optional[str] = Field(None, max_length=20)
    latitude: Optional[float] = Field(None, ge=-90.0, le=90.0)
    longitude: Optional[float] = Field(None, ge=-180.0, le=180.0)

    @model_validator(mode="after")
    def validate_coord_pair(self) -> "FieldCreate":
        if (self.latitude is None) != (self.longitude is None):
            raise ValueError("Latitude and longitude must both be provided together.")
        return self


class FieldUpdate(AgriNovaBase):
    """All fields optional — used for PATCH /fields/{id}."""

    name: Optional[str] = Field(None, min_length=1, max_length=255)
    area: Optional[float] = Field(None, gt=0)
    area_unit: Optional[str] = Field(None, max_length=20)
    soil_type: Optional[str] = Field(None, max_length=20)
    irrigation_type: Optional[str] = Field(None, max_length=20)
    latitude: Optional[float] = Field(None, ge=-90.0, le=90.0)
    longitude: Optional[float] = Field(None, ge=-180.0, le=180.0)

    @model_validator(mode="after")
    def validate_coord_pair(self) -> "FieldUpdate":
        if (self.latitude is not None and self.longitude is None) or (
            self.latitude is None and self.longitude is not None
        ):
            raise ValueError("Latitude and longitude must both be provided together.")
        return self


class FieldResponse(TimestampSchema):
    """Field shape returned by the API."""

    id: UUID
    farm_id: UUID
    name: str
    area: Optional[float] = None
    area_unit: Optional[str] = None
    soil_type: Optional[str] = None
    irrigation_type: Optional[str] = None
    latitude: Optional[float] = None
    longitude: Optional[float] = None
    distance_km: Optional[float] = None


# Forward reference resolution
FarmResponse.model_rebuild()
