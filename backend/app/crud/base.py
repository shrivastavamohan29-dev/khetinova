"""
AgriNova — Generic Async CRUD Base
Provides a reusable typed base class that concrete CRUD classes inherit.

Type parameters:
  ModelType   — the SQLAlchemy ORM model
  CreateType  — the Pydantic Create schema
  UpdateType  — the Pydantic Update schema

All methods are async and accept an AsyncSession.
"""

from typing import Any, Generic, List, Optional, Type, TypeVar
from uuid import UUID

from pydantic import BaseModel
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.database import Base

ModelType = TypeVar("ModelType", bound=Base)
CreateType = TypeVar("CreateType", bound=BaseModel)
UpdateType = TypeVar("UpdateType", bound=BaseModel)


class CRUDBase(Generic[ModelType, CreateType, UpdateType]):
    """
    Generic async CRUD base.

    Usage:
        class CRUDFarm(CRUDBase[Farm, FarmCreate, FarmUpdate]):
            pass
        crud_farm = CRUDFarm(Farm)
    """

    def __init__(self, model: Type[ModelType]) -> None:
        self.model = model

    # ------------------------------------------------------------------
    # READ
    # ------------------------------------------------------------------

    async def get(
        self,
        db: AsyncSession,
        record_id: UUID,
    ) -> Optional[ModelType]:
        """Return a single record by primary key, or None."""
        result = await db.execute(
            select(self.model).where(self.model.id == record_id)  # type: ignore[attr-defined]
        )
        return result.scalars().first()

    async def get_multi(
        self,
        db: AsyncSession,
        *,
        skip: int = 0,
        limit: int = 100,
    ) -> List[ModelType]:
        """Return a paginated list of records."""
        result = await db.execute(select(self.model).offset(skip).limit(limit))
        return list(result.scalars().all())

    # ------------------------------------------------------------------
    # CREATE
    # ------------------------------------------------------------------

    async def create(
        self,
        db: AsyncSession,
        *,
        obj_in: CreateType,
        extra_fields: dict[str, Any] | None = None,
    ) -> ModelType:
        """
        Create and persist a new record.

        Args:
            obj_in:       Pydantic Create schema instance.
            extra_fields: Additional fields not present in the schema
                          (e.g. hashed_password, farmer_id derived from JWT).
        """
        data = obj_in.model_dump(exclude_unset=False)
        if extra_fields:
            data.update(extra_fields)
        db_obj = self.model(**data)
        db.add(db_obj)
        await db.flush()  # assigns PK without committing the transaction
        await db.refresh(db_obj)
        return db_obj

    # ------------------------------------------------------------------
    # UPDATE
    # ------------------------------------------------------------------

    async def update(
        self,
        db: AsyncSession,
        *,
        db_obj: ModelType,
        obj_in: UpdateType | dict[str, Any],
    ) -> ModelType:
        """
        Apply a partial update to an existing record.
        Only fields explicitly set in the schema are written.
        """
        if isinstance(obj_in, dict):
            update_data = obj_in
        else:
            update_data = obj_in.model_dump(exclude_unset=True)

        for field, value in update_data.items():
            setattr(db_obj, field, value)

        db.add(db_obj)
        await db.flush()
        await db.refresh(db_obj)
        return db_obj

    # ------------------------------------------------------------------
    # DELETE
    # ------------------------------------------------------------------

    async def delete(
        self,
        db: AsyncSession,
        *,
        record_id: UUID,
    ) -> Optional[ModelType]:
        """
        Delete a record by primary key.
        Returns the deleted object, or None if not found.
        """
        db_obj = await self.get(db, record_id)
        if db_obj is None:
            return None
        await db.delete(db_obj)
        await db.flush()
        return db_obj
