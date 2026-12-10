"""
AgriNova — Livestock Models (Phase 11)
"""

import uuid
from datetime import date
from typing import List, Optional

from sqlalchemy import Date, ForeignKey, Numeric, String, Text
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.core.database import Base
from app.models.base import TimestampMixin


class Livestock(TimestampMixin, Base):
    __tablename__ = "livestock"
    id: Mapped[uuid.UUID] = mapped_column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    owner_id: Mapped[uuid.UUID] = mapped_column(UUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    animal_type: Mapped[str] = mapped_column(String(50), nullable=False, index=True)
    breed: Mapped[Optional[str]] = mapped_column(String(100), nullable=True)
    tag_number: Mapped[Optional[str]] = mapped_column(String(50), nullable=True)
    gender: Mapped[Optional[str]] = mapped_column(String(10), nullable=True)
    date_of_birth: Mapped[Optional[date]] = mapped_column(Date, nullable=True)
    weight_kg: Mapped[Optional[float]] = mapped_column(Numeric(8, 2), nullable=True)
    color: Mapped[Optional[str]] = mapped_column(String(50), nullable=True)
    status: Mapped[str] = mapped_column(String(20), nullable=False, default="active", index=True)
    notes: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    image_url: Mapped[Optional[str]] = mapped_column(String(500), nullable=True)
    health_records: Mapped[List["LivestockHealthRecord"]] = relationship("LivestockHealthRecord", back_populates="livestock", cascade="all, delete-orphan", lazy="select")
    vaccinations: Mapped[List["Vaccination"]] = relationship("Vaccination", back_populates="livestock", cascade="all, delete-orphan", lazy="select")


class LivestockHealthRecord(TimestampMixin, Base):
    __tablename__ = "livestock_health_records"
    id: Mapped[uuid.UUID] = mapped_column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    livestock_id: Mapped[uuid.UUID] = mapped_column(UUID(as_uuid=True), ForeignKey("livestock.id", ondelete="CASCADE"), nullable=False, index=True)
    record_date: Mapped[date] = mapped_column(Date, nullable=False)
    condition: Mapped[str] = mapped_column(String(50), nullable=False, default="healthy")
    symptoms: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    diagnosis: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    treatment: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    vet_name: Mapped[Optional[str]] = mapped_column(String(150), nullable=True)
    cost: Mapped[Optional[float]] = mapped_column(Numeric(10, 2), nullable=True)
    notes: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    livestock: Mapped["Livestock"] = relationship("Livestock", back_populates="health_records")


class Vaccination(TimestampMixin, Base):
    __tablename__ = "vaccinations"
    id: Mapped[uuid.UUID] = mapped_column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    livestock_id: Mapped[uuid.UUID] = mapped_column(UUID(as_uuid=True), ForeignKey("livestock.id", ondelete="CASCADE"), nullable=False, index=True)
    vaccine_name: Mapped[str] = mapped_column(String(150), nullable=False)
    vaccination_date: Mapped[date] = mapped_column(Date, nullable=False)
    next_due_date: Mapped[Optional[date]] = mapped_column(Date, nullable=True)
    administered_by: Mapped[Optional[str]] = mapped_column(String(150), nullable=True)
    notes: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    livestock: Mapped["Livestock"] = relationship("Livestock", back_populates="vaccinations")
