"""
AgriNova — Farm & Field CRUD

CRUDFarm extends the generic base with:
  - get_by_farmer_id()  — list all farms for a farmer
  - get_nearby()        — bounding box + Haversine distance search sorted by distance

CRUDField extends the generic base with:
  - get_by_farm_id()    — list all fields within a farm
  - get_nearby()        — bounding box + Haversine distance search for fields
"""

from typing import List, Optional, Tuple
from uuid import UUID

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.geo import bounding_box, haversine_sql_expression, validate_coordinates
from app.crud.base import CRUDBase
from app.models.farm import Farm, Field
from app.schemas.farm import (
    FarmCreate,
    FarmUpdate,
    FieldCreate,
    FieldUpdate,
)


# ======================================================================
# CRUDFarm
# ======================================================================


class CRUDFarm(CRUDBase[Farm, FarmCreate, FarmUpdate]):
    """CRUD operations for the Farm model."""

    async def get_by_farmer_id(
        self,
        db: AsyncSession,
        farmer_id: UUID,
        *,
        skip: int = 0,
        limit: int = 100,
    ) -> List[Farm]:
        """Return all farms belonging to a farmer profile."""
        result = await db.execute(
            select(Farm).where(Farm.farmer_id == farmer_id).offset(skip).limit(limit)
        )
        return list(result.scalars().all())

    async def create_for_farmer(
        self,
        db: AsyncSession,
        *,
        farmer_id: UUID,
        obj_in: FarmCreate,
    ) -> Farm:
        """Create a farm linked to a specific farmer profile."""
        return await self.create(
            db,
            obj_in=obj_in,
            extra_fields={"farmer_id": farmer_id},
        )

    async def get_nearby(
        self,
        db: AsyncSession,
        *,
        latitude: float,
        longitude: float,
        radius_km: float = 50.0,
        farmer_id: Optional[UUID] = None,
        skip: int = 0,
        limit: int = 50,
    ) -> List[Tuple[Farm, float]]:
        """
        Return farms within radius_km sorted by distance ascending.

        Uses:
          1. Bounding-box pre-filtering to utilize composite B-tree index
             (ix_farms_latitude_longitude).
          2. Exact Haversine great-circle calculation executed in SQL.
          3. Radius distance constraint and ascending sort.
        """
        validate_coordinates(latitude, longitude)
        min_lat, max_lat, min_lon, max_lon = bounding_box(latitude, longitude, radius_km)

        dist_expr = haversine_sql_expression(Farm.latitude, Farm.longitude, latitude, longitude)

        query = (
            select(Farm, dist_expr)
            .where(
                Farm.latitude.is_not(None),
                Farm.longitude.is_not(None),
                Farm.latitude.between(min_lat, max_lat),
                Farm.longitude.between(min_lon, max_lon),
            )
        )

        if farmer_id is not None:
            query = query.where(Farm.farmer_id == farmer_id)

        query = (
            query.where(dist_expr <= radius_km)
            .order_by(dist_expr.asc())
            .offset(skip)
            .limit(limit)
        )

        result = await db.execute(query)
        rows = result.all()
        return [(row[0], round(float(row[1]), 4)) for row in rows]


# ======================================================================
# CRUDField
# ======================================================================


class CRUDField(CRUDBase[Field, FieldCreate, FieldUpdate]):
    """CRUD operations for the Field model."""

    async def get_by_farm_id(
        self,
        db: AsyncSession,
        farm_id: UUID,
        *,
        skip: int = 0,
        limit: int = 100,
    ) -> List[Field]:
        """Return all fields within a farm."""
        result = await db.execute(
            select(Field).where(Field.farm_id == farm_id).offset(skip).limit(limit)
        )
        return list(result.scalars().all())

    async def create_for_farm(
        self,
        db: AsyncSession,
        *,
        farm_id: UUID,
        obj_in: FieldCreate,
    ) -> Field:
        """Create a field linked to a specific farm."""
        return await self.create(
            db,
            obj_in=obj_in,
            extra_fields={"farm_id": farm_id},
        )

    async def get_nearby(
        self,
        db: AsyncSession,
        *,
        latitude: float,
        longitude: float,
        radius_km: float = 50.0,
        farm_id: Optional[UUID] = None,
        skip: int = 0,
        limit: int = 50,
    ) -> List[Tuple[Field, float]]:
        """
        Return fields within radius_km sorted by distance ascending.
        """
        validate_coordinates(latitude, longitude)
        min_lat, max_lat, min_lon, max_lon = bounding_box(latitude, longitude, radius_km)

        dist_expr = haversine_sql_expression(Field.latitude, Field.longitude, latitude, longitude)

        query = (
            select(Field, dist_expr)
            .where(
                Field.latitude.is_not(None),
                Field.longitude.is_not(None),
                Field.latitude.between(min_lat, max_lat),
                Field.longitude.between(min_lon, max_lon),
            )
        )

        if farm_id is not None:
            query = query.where(Field.farm_id == farm_id)

        query = (
            query.where(dist_expr <= radius_km)
            .order_by(dist_expr.asc())
            .offset(skip)
            .limit(limit)
        )

        result = await db.execute(query)
        rows = result.all()
        return [(row[0], round(float(row[1]), 4)) for row in rows]


# ======================================================================
# Singleton instances
# ======================================================================

crud_farm = CRUDFarm(Farm)
crud_field = CRUDField(Field)
