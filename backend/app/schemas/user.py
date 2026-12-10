"""
AgriNova — User & Role-Specific Profile Schemas

Create  -> Data used when creating a profile
Update  -> Data used when updating a profile
Response -> Data returned by the API
"""

from typing import Any, List, Optional
from uuid import UUID

from pydantic import EmailStr, Field, field_validator

from app.schemas.base import AgriNovaBase, TimestampSchema


# ======================================================================
# Allowed Roles
# ======================================================================

ALLOWED_ROLES = {
    "farmer",
    "retailer",
    "buyer",
    "student",
    "teacher",
    "expert",
    "institution",
    "officer",
    "service_provider",
    "admin",
}


# ======================================================================
# User
# ======================================================================


class UserCreate(AgriNovaBase):
    name: str = Field(
        ...,
        min_length=2,
        max_length=255,
    )

    email: EmailStr

    phone: Optional[str] = Field(
        None,
        max_length=20,
    )

    password: str = Field(
        ...,
        min_length=8,
        max_length=128,
    )

    role: Optional[str] = Field(
        default="farmer",
    )

    @field_validator("role")
    @classmethod
    def validate_role(cls, value: Optional[str]) -> str:
        role = value or "farmer"

        if role not in ALLOWED_ROLES:
            raise ValueError(
                f"role must be one of {sorted(ALLOWED_ROLES)}"
            )

        return role


class UserUpdate(AgriNovaBase):
    name: Optional[str] = Field(
        None,
        min_length=2,
        max_length=255,
    )

    phone: Optional[str] = Field(
        None,
        max_length=20,
    )

    is_active: Optional[bool] = None

    is_verified: Optional[bool] = None

    role: Optional[str] = None

    @field_validator("role")
    @classmethod
    def validate_role(
        cls,
        value: Optional[str],
    ) -> Optional[str]:

        if value is None:
            return None

        if value not in ALLOWED_ROLES:
            raise ValueError(
                f"role must be one of {sorted(ALLOWED_ROLES)}"
            )

        return value


class UserResponse(TimestampSchema):
    id: UUID
    name: str
    email: str
    phone: Optional[str] = None
    role: str
    is_active: bool
    is_verified: bool

    farmer_profile: Optional["FarmerProfileResponse"] = None
    retailer_profile: Optional["RetailerProfileResponse"] = None
    buyer_profile: Optional["BuyerProfileResponse"] = None
    student_profile: Optional["StudentProfileResponse"] = None
    teacher_profile: Optional["TeacherProfileResponse"] = None
    expert_profile: Optional["ExpertProfileResponse"] = None
    institution_profile: Optional["InstitutionProfileResponse"] = None
    officer_profile: Optional["OfficerProfileResponse"] = None
    service_provider_profile: Optional[
        "ServiceProviderProfileResponse"
    ] = None


# ======================================================================
# Farmer Profile
# ======================================================================


class FarmerProfileCreate(AgriNovaBase):
    language: Optional[str] = Field(
        None,
        max_length=10,
    )

    state: Optional[str] = Field(
        None,
        max_length=100,
    )

    district: Optional[str] = Field(
        None,
        max_length=100,
    )

    village: Optional[str] = Field(
        None,
        max_length=150,
    )

    farming_experience: Optional[int] = Field(
        None,
        ge=0,
        le=100,
    )

    preferred_crops: Optional[List[str]] = None


class FarmerProfileUpdate(AgriNovaBase):
    language: Optional[str] = Field(
        None,
        max_length=10,
    )

    state: Optional[str] = Field(
        None,
        max_length=100,
    )

    district: Optional[str] = Field(
        None,
        max_length=100,
    )

    village: Optional[str] = Field(
        None,
        max_length=150,
    )

    farming_experience: Optional[int] = Field(
        None,
        ge=0,
        le=100,
    )

    preferred_crops: Optional[List[str]] = None


class FarmerProfileResponse(TimestampSchema):
    id: UUID
    user_id: UUID
    language: Optional[str] = None
    state: Optional[str] = None
    district: Optional[str] = None
    village: Optional[str] = None
    farming_experience: Optional[int] = None
    preferred_crops: Optional[List[Any]] = None


# ======================================================================
# Retailer Profile
# ======================================================================


class RetailerProfileCreate(AgriNovaBase):
    business_name: Optional[str] = Field(
        None,
        max_length=255,
    )

    business_type: Optional[str] = Field(
        None,
        max_length=100,
    )

    address: Optional[str] = Field(
        None,
        max_length=500,
    )

    city: Optional[str] = Field(
        None,
        max_length=100,
    )

    state: Optional[str] = Field(
        None,
        max_length=100,
    )


class RetailerProfileUpdate(AgriNovaBase):
    business_name: Optional[str] = Field(
        None,
        max_length=255,
    )

    business_type: Optional[str] = Field(
        None,
        max_length=100,
    )

    address: Optional[str] = Field(
        None,
        max_length=500,
    )

    city: Optional[str] = Field(
        None,
        max_length=100,
    )

    state: Optional[str] = Field(
        None,
        max_length=100,
    )


class RetailerProfileResponse(TimestampSchema):
    id: UUID
    user_id: UUID
    business_name: Optional[str] = None
    business_type: Optional[str] = None
    address: Optional[str] = None
    city: Optional[str] = None
    state: Optional[str] = None


# ======================================================================
# Buyer Profile
# ======================================================================


class BuyerProfileCreate(AgriNovaBase):
    organization_name: Optional[str] = Field(
        None,
        max_length=255,
    )

    buyer_type: Optional[str] = Field(
        None,
        max_length=100,
    )

    location: Optional[str] = Field(
        None,
        max_length=255,
    )


class BuyerProfileUpdate(AgriNovaBase):
    organization_name: Optional[str] = Field(
        None,
        max_length=255,
    )

    buyer_type: Optional[str] = Field(
        None,
        max_length=100,
    )

    location: Optional[str] = Field(
        None,
        max_length=255,
    )


class BuyerProfileResponse(TimestampSchema):
    id: UUID
    user_id: UUID
    organization_name: Optional[str] = None
    buyer_type: Optional[str] = None
    location: Optional[str] = None


# ======================================================================
# Student Profile
# ======================================================================


class StudentProfileCreate(AgriNovaBase):
    college_name: Optional[str] = Field(
        None,
        max_length=255,
    )

    course: Optional[str] = Field(
        None,
        max_length=150,
    )

    year: Optional[int] = Field(
        None,
        ge=1,
        le=10,
    )


class StudentProfileUpdate(AgriNovaBase):
    college_name: Optional[str] = Field(
        None,
        max_length=255,
    )

    course: Optional[str] = Field(
        None,
        max_length=150,
    )

    year: Optional[int] = Field(
        None,
        ge=1,
        le=10,
    )


class StudentProfileResponse(TimestampSchema):
    id: UUID
    user_id: UUID
    college_name: Optional[str] = None
    course: Optional[str] = None
    year: Optional[int] = None


# ======================================================================
# Teacher Profile
# ======================================================================


class TeacherProfileCreate(AgriNovaBase):
    institution_name: Optional[str] = Field(
        None,
        max_length=255,
    )

    subject: Optional[str] = Field(
        None,
        max_length=150,
    )

    designation: Optional[str] = Field(
        None,
        max_length=150,
    )


class TeacherProfileUpdate(AgriNovaBase):
    institution_name: Optional[str] = Field(
        None,
        max_length=255,
    )

    subject: Optional[str] = Field(
        None,
        max_length=150,
    )

    designation: Optional[str] = Field(
        None,
        max_length=150,
    )


class TeacherProfileResponse(TimestampSchema):
    id: UUID
    user_id: UUID
    institution_name: Optional[str] = None
    subject: Optional[str] = None
    designation: Optional[str] = None


# ======================================================================
# Expert Profile
# ======================================================================


class ExpertProfileCreate(AgriNovaBase):
    specialization: Optional[str] = Field(
        None,
        max_length=255,
    )

    qualification: Optional[str] = Field(
        None,
        max_length=255,
    )

    experience_years: Optional[int] = Field(
        None,
        ge=0,
        le=100,
    )


class ExpertProfileUpdate(AgriNovaBase):
    specialization: Optional[str] = Field(
        None,
        max_length=255,
    )

    qualification: Optional[str] = Field(
        None,
        max_length=255,
    )

    experience_years: Optional[int] = Field(
        None,
        ge=0,
        le=100,
    )


class ExpertProfileResponse(TimestampSchema):
    id: UUID
    user_id: UUID
    specialization: Optional[str] = None
    qualification: Optional[str] = None
    experience_years: Optional[int] = None


# ======================================================================
# Institution Profile
# ======================================================================


class InstitutionProfileCreate(AgriNovaBase):
    institution_name: Optional[str] = Field(
        None,
        max_length=255,
    )

    institution_type: Optional[str] = Field(
        None,
        max_length=150,
    )

    address: Optional[str] = Field(
        None,
        max_length=500,
    )


class InstitutionProfileUpdate(AgriNovaBase):
    institution_name: Optional[str] = Field(
        None,
        max_length=255,
    )

    institution_type: Optional[str] = Field(
        None,
        max_length=150,
    )

    address: Optional[str] = Field(
        None,
        max_length=500,
    )


class InstitutionProfileResponse(TimestampSchema):
    id: UUID
    user_id: UUID
    institution_name: Optional[str] = None
    institution_type: Optional[str] = None
    address: Optional[str] = None


# ======================================================================
# Officer Profile
# ======================================================================


class OfficerProfileCreate(AgriNovaBase):
    department: Optional[str] = Field(
        None,
        max_length=255,
    )

    designation: Optional[str] = Field(
        None,
        max_length=150,
    )

    district: Optional[str] = Field(
        None,
        max_length=100,
    )


class OfficerProfileUpdate(AgriNovaBase):
    department: Optional[str] = Field(
        None,
        max_length=255,
    )

    designation: Optional[str] = Field(
        None,
        max_length=150,
    )

    district: Optional[str] = Field(
        None,
        max_length=100,
    )


class OfficerProfileResponse(TimestampSchema):
    id: UUID
    user_id: UUID
    department: Optional[str] = None
    designation: Optional[str] = None
    district: Optional[str] = None


# ======================================================================
# Service Provider Profile
# ======================================================================


class ServiceProviderProfileCreate(AgriNovaBase):
    business_name: Optional[str] = Field(
        None,
        max_length=255,
    )

    service_type: Optional[str] = Field(
        None,
        max_length=150,
    )

    location: Optional[str] = Field(
        None,
        max_length=255,
    )


class ServiceProviderProfileUpdate(AgriNovaBase):
    business_name: Optional[str] = Field(
        None,
        max_length=255,
    )

    service_type: Optional[str] = Field(
        None,
        max_length=150,
    )

    location: Optional[str] = Field(
        None,
        max_length=255,
    )


class ServiceProviderProfileResponse(TimestampSchema):
    id: UUID
    user_id: UUID
    business_name: Optional[str] = None
    service_type: Optional[str] = None
    location: Optional[str] = None


# ======================================================================
# Resolve forward references
# ======================================================================

UserResponse.model_rebuild()