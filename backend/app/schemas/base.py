"""
AgriNova — Shared Schema Helpers
Provides the base Pydantic config and reusable field types
used across all request/response schemas.
"""

from datetime import datetime

from pydantic import BaseModel, ConfigDict


class AgriNovaBase(BaseModel):
    """
    Root base for every AgriNova schema.
    - orm_mode enabled so schemas can be constructed from ORM model instances.
    - populate_by_name allows field aliases to work alongside real names.
    """

    model_config = ConfigDict(
        from_attributes=True,  # replaces orm_mode=True in Pydantic v2
        populate_by_name=True,
        str_strip_whitespace=True,
    )


class TimestampSchema(AgriNovaBase):
    """
    Mixin schema that adds read-only timestamp fields.
    Inherit from this in every Response schema that maps to a
    model that uses TimestampMixin.
    """

    created_at: datetime
    updated_at: datetime
