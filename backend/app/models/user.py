"""
AgriNova — User & Role-Specific Profile Models

Tables:
  users
  farmer_profiles
  retailer_profiles
  buyer_profiles
  student_profiles
  teacher_profiles
  expert_profiles
  institution_profiles
  officer_profiles
  service_provider_profiles
"""

import uuid
from enum import Enum as PyEnum
from typing import TYPE_CHECKING, List, Optional

from sqlalchemy import (
    JSON,
    Boolean,
    ForeignKey,
    Integer,
    String,
    UniqueConstraint,
)
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.core.database import Base
from app.models.base import TimestampMixin

if TYPE_CHECKING:
    from app.models.farm import Farm
    from app.models.crop import FarmExpense, FarmTask


# ======================================================================
# Enums
# ======================================================================


class UserRole(str, PyEnum):
    FARMER = "farmer"
    RETAILER = "retailer"
    BUYER = "buyer"
    STUDENT = "student"
    TEACHER = "teacher"
    EXPERT = "expert"
    INSTITUTION = "institution"
    OFFICER = "officer"
    SERVICE_PROVIDER = "service_provider"
    ADMIN = "admin"


# ======================================================================
# User
# ======================================================================


class User(TimestampMixin, Base):
    """
    Core identity record.

    Every AgriNova account has exactly one User row.
    """

    __tablename__ = "users"

    id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4,
        nullable=False,
    )

    name: Mapped[str] = mapped_column(
        String(255),
        nullable=False,
    )

    email: Mapped[str] = mapped_column(
        String(320),
        nullable=False,
        index=True,
        unique=True,
    )

    phone: Mapped[Optional[str]] = mapped_column(
        String(20),
        nullable=True,
        index=True,
        unique=True,
    )

    hashed_password: Mapped[str] = mapped_column(
        String(255),
        nullable=False,
    )

    role: Mapped[str] = mapped_column(
        String(20),
        nullable=False,
        default=UserRole.FARMER.value,
        index=True,
    )

    is_active: Mapped[bool] = mapped_column(
        Boolean,
        nullable=False,
        default=True,
    )

    is_verified: Mapped[bool] = mapped_column(
        Boolean,
        nullable=False,
        default=False,
    )

    # --------------------------------------------------------------
    # Farmer
    # --------------------------------------------------------------

    farmer_profile: Mapped[Optional["FarmerProfile"]] = relationship(
        "FarmerProfile",
        back_populates="user",
        cascade="all, delete-orphan",
        uselist=False,
        lazy="selectin",
    )

    # --------------------------------------------------------------
    # Other role profiles
    # --------------------------------------------------------------

    retailer_profile: Mapped[Optional["RetailerProfile"]] = relationship(
        "RetailerProfile",
        back_populates="user",
        cascade="all, delete-orphan",
        uselist=False,
        lazy="selectin",
    )

    buyer_profile: Mapped[Optional["BuyerProfile"]] = relationship(
        "BuyerProfile",
        back_populates="user",
        cascade="all, delete-orphan",
        uselist=False,
        lazy="selectin",
    )

    student_profile: Mapped[Optional["StudentProfile"]] = relationship(
        "StudentProfile",
        back_populates="user",
        cascade="all, delete-orphan",
        uselist=False,
        lazy="selectin",
    )

    teacher_profile: Mapped[Optional["TeacherProfile"]] = relationship(
        "TeacherProfile",
        back_populates="user",
        cascade="all, delete-orphan",
        uselist=False,
        lazy="selectin",
    )

    expert_profile: Mapped[Optional["ExpertProfile"]] = relationship(
        "ExpertProfile",
        back_populates="user",
        cascade="all, delete-orphan",
        uselist=False,
        lazy="selectin",
    )

    institution_profile: Mapped[Optional["InstitutionProfile"]] = relationship(
        "InstitutionProfile",
        back_populates="user",
        cascade="all, delete-orphan",
        uselist=False,
        lazy="selectin",
    )

    officer_profile: Mapped[Optional["OfficerProfile"]] = relationship(
        "OfficerProfile",
        back_populates="user",
        cascade="all, delete-orphan",
        uselist=False,
        lazy="selectin",
    )

    service_provider_profile: Mapped[
        Optional["ServiceProviderProfile"]
    ] = relationship(
        "ServiceProviderProfile",
        back_populates="user",
        cascade="all, delete-orphan",
        uselist=False,
        lazy="selectin",
    )

    __table_args__ = (
        UniqueConstraint(
            "email",
            name="uq_users_email",
        ),
    )

    def __repr__(self) -> str:
        return (
            f"<User id={self.id} "
            f"email={self.email} "
            f"role={self.role}>"
        )


# ======================================================================
# FarmerProfile
# ======================================================================


class FarmerProfile(TimestampMixin, Base):
    """
    Agriculture-specific profile for farmers.
    """

    __tablename__ = "farmer_profiles"

    id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4,
        nullable=False,
    )

    user_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False,
        unique=True,
        index=True,
    )

    language: Mapped[Optional[str]] = mapped_column(
        String(10),
        nullable=True,
        default="en",
    )

    state: Mapped[Optional[str]] = mapped_column(
        String(100),
        nullable=True,
    )

    district: Mapped[Optional[str]] = mapped_column(
        String(100),
        nullable=True,
    )

    village: Mapped[Optional[str]] = mapped_column(
        String(150),
        nullable=True,
    )

    farming_experience: Mapped[Optional[int]] = mapped_column(
        Integer,
        nullable=True,
        doc="Years of farming experience",
    )

    preferred_crops: Mapped[Optional[list]] = mapped_column(
        JSON,
        nullable=True,
        default=list,
    )

    user: Mapped["User"] = relationship(
        "User",
        back_populates="farmer_profile",
    )

    farms: Mapped[List["Farm"]] = relationship(
        "Farm",
        back_populates="farmer",
        cascade="all, delete-orphan",
        lazy="select",
    )

    tasks: Mapped[List["FarmTask"]] = relationship(
        "FarmTask",
        back_populates="farmer",
        cascade="all, delete-orphan",
        lazy="select",
    )

    expenses: Mapped[List["FarmExpense"]] = relationship(
        "FarmExpense",
        back_populates="farmer",
        cascade="all, delete-orphan",
        lazy="select",
    )

    def __repr__(self) -> str:
        return (
            f"<FarmerProfile id={self.id} "
            f"user_id={self.user_id}>"
        )


# ======================================================================
# RetailerProfile
# ======================================================================


class RetailerProfile(TimestampMixin, Base):
    """Profile for agriculture product retailers."""

    __tablename__ = "retailer_profiles"

    id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4,
    )

    user_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False,
        unique=True,
        index=True,
    )

    business_name: Mapped[Optional[str]] = mapped_column(
        String(255),
        nullable=True,
    )

    business_type: Mapped[Optional[str]] = mapped_column(
        String(100),
        nullable=True,
    )

    address: Mapped[Optional[str]] = mapped_column(
        String(500),
        nullable=True,
    )

    city: Mapped[Optional[str]] = mapped_column(
        String(100),
        nullable=True,
    )

    state: Mapped[Optional[str]] = mapped_column(
        String(100),
        nullable=True,
    )

    user: Mapped["User"] = relationship(
        "User",
        back_populates="retailer_profile",
    )


# ======================================================================
# BuyerProfile
# ======================================================================


class BuyerProfile(TimestampMixin, Base):
    """Profile for crop/product buyers."""

    __tablename__ = "buyer_profiles"

    id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4,
    )

    user_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False,
        unique=True,
        index=True,
    )

    organization_name: Mapped[Optional[str]] = mapped_column(
        String(255),
        nullable=True,
    )

    buyer_type: Mapped[Optional[str]] = mapped_column(
        String(100),
        nullable=True,
    )

    location: Mapped[Optional[str]] = mapped_column(
        String(255),
        nullable=True,
    )

    user: Mapped["User"] = relationship(
        "User",
        back_populates="buyer_profile",
    )


# ======================================================================
# StudentProfile
# ======================================================================


class StudentProfile(TimestampMixin, Base):
    """Agriculture student profile."""

    __tablename__ = "student_profiles"

    id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4,
    )

    user_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False,
        unique=True,
        index=True,
    )

    college_name: Mapped[Optional[str]] = mapped_column(
        String(255),
        nullable=True,
    )

    course: Mapped[Optional[str]] = mapped_column(
        String(150),
        nullable=True,
    )

    year: Mapped[Optional[int]] = mapped_column(
        Integer,
        nullable=True,
    )

    user: Mapped["User"] = relationship(
        "User",
        back_populates="student_profile",
    )


# ======================================================================
# TeacherProfile
# ======================================================================


class TeacherProfile(TimestampMixin, Base):
    """Teacher or professor profile."""

    __tablename__ = "teacher_profiles"

    id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4,
    )

    user_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False,
        unique=True,
        index=True,
    )

    institution_name: Mapped[Optional[str]] = mapped_column(
        String(255),
        nullable=True,
    )

    subject: Mapped[Optional[str]] = mapped_column(
        String(150),
        nullable=True,
    )

    designation: Mapped[Optional[str]] = mapped_column(
        String(150),
        nullable=True,
    )

    user: Mapped["User"] = relationship(
        "User",
        back_populates="teacher_profile",
    )


# ======================================================================
# ExpertProfile
# ======================================================================


class ExpertProfile(TimestampMixin, Base):
    """Agriculture expert / consultant profile."""

    __tablename__ = "expert_profiles"

    id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4,
    )

    user_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False,
        unique=True,
        index=True,
    )

    specialization: Mapped[Optional[str]] = mapped_column(
        String(255),
        nullable=True,
    )

    qualification: Mapped[Optional[str]] = mapped_column(
        String(255),
        nullable=True,
    )

    experience_years: Mapped[Optional[int]] = mapped_column(
        Integer,
        nullable=True,
    )

    user: Mapped["User"] = relationship(
        "User",
        back_populates="expert_profile",
    )


# ======================================================================
# InstitutionProfile
# ======================================================================


class InstitutionProfile(TimestampMixin, Base):
    """Agriculture institution / organization profile."""

    __tablename__ = "institution_profiles"

    id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4,
    )

    user_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False,
        unique=True,
        index=True,
    )

    institution_name: Mapped[Optional[str]] = mapped_column(
        String(255),
        nullable=True,
    )

    institution_type: Mapped[Optional[str]] = mapped_column(
        String(150),
        nullable=True,
    )

    address: Mapped[Optional[str]] = mapped_column(
        String(500),
        nullable=True,
    )

    user: Mapped["User"] = relationship(
        "User",
        back_populates="institution_profile",
    )


# ======================================================================
# OfficerProfile
# ======================================================================


class OfficerProfile(TimestampMixin, Base):
    """Agriculture officer profile."""

    __tablename__ = "officer_profiles"

    id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4,
    )

    user_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False,
        unique=True,
        index=True,
    )

    department: Mapped[Optional[str]] = mapped_column(
        String(255),
        nullable=True,
    )

    designation: Mapped[Optional[str]] = mapped_column(
        String(150),
        nullable=True,
    )

    district: Mapped[Optional[str]] = mapped_column(
        String(100),
        nullable=True,
    )

    user: Mapped["User"] = relationship(
        "User",
        back_populates="officer_profile",
    )


# ======================================================================
# ServiceProviderProfile
# ======================================================================


class ServiceProviderProfile(TimestampMixin, Base):
    """Agriculture service provider profile."""

    __tablename__ = "service_provider_profiles"

    id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4,
    )

    user_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False,
        unique=True,
        index=True,
    )

    business_name: Mapped[Optional[str]] = mapped_column(
        String(255),
        nullable=True,
    )

    service_type: Mapped[Optional[str]] = mapped_column(
        String(150),
        nullable=True,
    )

    location: Mapped[Optional[str]] = mapped_column(
        String(255),
        nullable=True,
    )

    user: Mapped["User"] = relationship(
        "User",
        back_populates="service_provider_profile",
    )