"""
AgriNova — Shared Model Mixins
Provides reusable mixins for all ORM models:
  - TimestampMixin  — created_at / updated_at (timezone-aware)

UUID primary keys are declared directly on each model using
a shared column definition helper so Alembic can see them clearly.
"""

from datetime import datetime, timezone

from sqlalchemy import DateTime
from sqlalchemy.orm import Mapped, mapped_column


def _utcnow() -> datetime:
    """Return the current UTC datetime (timezone-aware)."""
    return datetime.now(timezone.utc)


class TimestampMixin:
    """
    Adds created_at and updated_at columns to any model.

    Both columns are timezone-aware (TIMESTAMPTZ in PostgreSQL).
    updated_at is automatically refreshed on every UPDATE via
    SQLAlchemy's onupdate hook.
    """

    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        default=_utcnow,
        nullable=False,
        index=False,
    )
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        default=_utcnow,
        onupdate=_utcnow,
        nullable=False,
    )
