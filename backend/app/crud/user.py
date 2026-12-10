"""
AgriNova — User & Role-Specific Profile CRUD

CRUDUser:
  - get_by_email()
  - get_by_phone()
  - create_with_password()
  - authenticate()
  - set_verified()

Role-specific profile CRUD:
  - FarmerProfile
  - RetailerProfile
  - BuyerProfile
  - StudentProfile
  - TeacherProfile
  - ExpertProfile
  - InstitutionProfile
  - OfficerProfile
  - ServiceProviderProfile
"""

from typing import Optional
from uuid import UUID

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.security import hash_password, verify_password
from app.crud.base import CRUDBase

from app.models.user import (
    BuyerProfile,
    ExpertProfile,
    FarmerProfile,
    InstitutionProfile,
    OfficerProfile,
    RetailerProfile,
    ServiceProviderProfile,
    StudentProfile,
    TeacherProfile,
    User,
)

from app.schemas.user import (
    BuyerProfileCreate,
    BuyerProfileUpdate,
    ExpertProfileCreate,
    ExpertProfileUpdate,
    FarmerProfileCreate,
    FarmerProfileUpdate,
    InstitutionProfileCreate,
    InstitutionProfileUpdate,
    OfficerProfileCreate,
    OfficerProfileUpdate,
    RetailerProfileCreate,
    RetailerProfileUpdate,
    ServiceProviderProfileCreate,
    ServiceProviderProfileUpdate,
    StudentProfileCreate,
    StudentProfileUpdate,
    TeacherProfileCreate,
    TeacherProfileUpdate,
    UserCreate,
    UserUpdate,
)


# ======================================================================
# CRUDUser
# ======================================================================


class CRUDUser(CRUDBase[User, UserCreate, UserUpdate]):
    """CRUD operations for the User model."""

    async def get_by_email(
        self,
        db: AsyncSession,
        email: str,
    ) -> Optional[User]:
        """Return a user by email address."""

        result = await db.execute(
            select(User).where(
                User.email == email.lower().strip()
            )
        )

        return result.scalars().first()

    async def get_by_phone(
        self,
        db: AsyncSession,
        phone: str,
    ) -> Optional[User]:
        """Return a user by phone number."""

        result = await db.execute(
            select(User).where(
                User.phone == phone.strip()
            )
        )

        return result.scalars().first()

    async def create_with_password(
        self,
        db: AsyncSession,
        *,
        obj_in: UserCreate,
    ) -> User:
        """Create a user and securely hash the password."""

        data = obj_in.model_dump(
            exclude={"password"}
        )

        data["email"] = (
            data["email"]
            .lower()
            .strip()
        )

        data["hashed_password"] = hash_password(
            obj_in.password
        )

        db_obj = User(**data)

        db.add(db_obj)

        await db.flush()
        await db.refresh(db_obj)

        return db_obj

    async def authenticate(
        self,
        db: AsyncSession,
        *,
        email: str,
        password: str,
    ) -> Optional[User]:
        """Authenticate user credentials."""

        identifier = email.strip()
        user = await self.get_by_email(
            db,
            identifier,
        )

        if user is None:
            user = await self.get_by_phone(
                db,
                identifier,
            )

        if user is None:
            return None

        if not verify_password(
            password,
            user.hashed_password,
        ):
            return None

        return user

    async def set_verified(
        self,
        db: AsyncSession,
        *,
        user: User,
    ) -> User:
        """Mark user as verified."""

        user.is_verified = True

        db.add(user)

        await db.flush()
        await db.refresh(user)

        return user


# ======================================================================
# FarmerProfile
# ======================================================================


class CRUDFarmerProfile(
    CRUDBase[
        FarmerProfile,
        FarmerProfileCreate,
        FarmerProfileUpdate,
    ]
):
    """CRUD operations for FarmerProfile."""

    async def get_by_user_id(
        self,
        db: AsyncSession,
        user_id: UUID,
    ) -> Optional[FarmerProfile]:

        result = await db.execute(
            select(FarmerProfile).where(
                FarmerProfile.user_id == user_id
            )
        )

        return result.scalars().first()

    async def create_for_user(
        self,
        db: AsyncSession,
        *,
        user_id: UUID,
        obj_in: FarmerProfileCreate,
    ) -> FarmerProfile:

        return await self.create(
            db,
            obj_in=obj_in,
            extra_fields={"user_id": user_id},
        )


# ======================================================================
# RetailerProfile
# ======================================================================


class CRUDRetailerProfile(
    CRUDBase[
        RetailerProfile,
        RetailerProfileCreate,
        RetailerProfileUpdate,
    ]
):
    """CRUD operations for RetailerProfile."""

    async def get_by_user_id(
        self,
        db: AsyncSession,
        user_id: UUID,
    ) -> Optional[RetailerProfile]:

        result = await db.execute(
            select(RetailerProfile).where(
                RetailerProfile.user_id == user_id
            )
        )

        return result.scalars().first()

    async def create_for_user(
        self,
        db: AsyncSession,
        *,
        user_id: UUID,
        obj_in: RetailerProfileCreate,
    ) -> RetailerProfile:

        return await self.create(
            db,
            obj_in=obj_in,
            extra_fields={"user_id": user_id},
        )


# ======================================================================
# BuyerProfile
# ======================================================================


class CRUDBuyerProfile(
    CRUDBase[
        BuyerProfile,
        BuyerProfileCreate,
        BuyerProfileUpdate,
    ]
):
    """CRUD operations for BuyerProfile."""

    async def get_by_user_id(
        self,
        db: AsyncSession,
        user_id: UUID,
    ) -> Optional[BuyerProfile]:

        result = await db.execute(
            select(BuyerProfile).where(
                BuyerProfile.user_id == user_id
            )
        )

        return result.scalars().first()

    async def create_for_user(
        self,
        db: AsyncSession,
        *,
        user_id: UUID,
        obj_in: BuyerProfileCreate,
    ) -> BuyerProfile:

        return await self.create(
            db,
            obj_in=obj_in,
            extra_fields={"user_id": user_id},
        )


# ======================================================================
# StudentProfile
# ======================================================================


class CRUDStudentProfile(
    CRUDBase[
        StudentProfile,
        StudentProfileCreate,
        StudentProfileUpdate,
    ]
):
    """CRUD operations for StudentProfile."""

    async def get_by_user_id(
        self,
        db: AsyncSession,
        user_id: UUID,
    ) -> Optional[StudentProfile]:

        result = await db.execute(
            select(StudentProfile).where(
                StudentProfile.user_id == user_id
            )
        )

        return result.scalars().first()

    async def create_for_user(
        self,
        db: AsyncSession,
        *,
        user_id: UUID,
        obj_in: StudentProfileCreate,
    ) -> StudentProfile:

        return await self.create(
            db,
            obj_in=obj_in,
            extra_fields={"user_id": user_id},
        )


# ======================================================================
# TeacherProfile
# ======================================================================


class CRUDTeacherProfile(
    CRUDBase[
        TeacherProfile,
        TeacherProfileCreate,
        TeacherProfileUpdate,
    ]
):
    """CRUD operations for TeacherProfile."""

    async def get_by_user_id(
        self,
        db: AsyncSession,
        user_id: UUID,
    ) -> Optional[TeacherProfile]:

        result = await db.execute(
            select(TeacherProfile).where(
                TeacherProfile.user_id == user_id
            )
        )

        return result.scalars().first()

    async def create_for_user(
        self,
        db: AsyncSession,
        *,
        user_id: UUID,
        obj_in: TeacherProfileCreate,
    ) -> TeacherProfile:

        return await self.create(
            db,
            obj_in=obj_in,
            extra_fields={"user_id": user_id},
        )


# ======================================================================
# ExpertProfile
# ======================================================================


class CRUDExpertProfile(
    CRUDBase[
        ExpertProfile,
        ExpertProfileCreate,
        ExpertProfileUpdate,
    ]
):
    """CRUD operations for ExpertProfile."""

    async def get_by_user_id(
        self,
        db: AsyncSession,
        user_id: UUID,
    ) -> Optional[ExpertProfile]:

        result = await db.execute(
            select(ExpertProfile).where(
                ExpertProfile.user_id == user_id
            )
        )

        return result.scalars().first()

    async def create_for_user(
        self,
        db: AsyncSession,
        *,
        user_id: UUID,
        obj_in: ExpertProfileCreate,
    ) -> ExpertProfile:

        return await self.create(
            db,
            obj_in=obj_in,
            extra_fields={"user_id": user_id},
        )


# ======================================================================
# InstitutionProfile
# ======================================================================


class CRUDInstitutionProfile(
    CRUDBase[
        InstitutionProfile,
        InstitutionProfileCreate,
        InstitutionProfileUpdate,
    ]
):
    """CRUD operations for InstitutionProfile."""

    async def get_by_user_id(
        self,
        db: AsyncSession,
        user_id: UUID,
    ) -> Optional[InstitutionProfile]:

        result = await db.execute(
            select(InstitutionProfile).where(
                InstitutionProfile.user_id == user_id
            )
        )

        return result.scalars().first()

    async def create_for_user(
        self,
        db: AsyncSession,
        *,
        user_id: UUID,
        obj_in: InstitutionProfileCreate,
    ) -> InstitutionProfile:

        return await self.create(
            db,
            obj_in=obj_in,
            extra_fields={"user_id": user_id},
        )


# ======================================================================
# OfficerProfile
# ======================================================================


class CRUDOfficerProfile(
    CRUDBase[
        OfficerProfile,
        OfficerProfileCreate,
        OfficerProfileUpdate,
    ]
):
    """CRUD operations for OfficerProfile."""

    async def get_by_user_id(
        self,
        db: AsyncSession,
        user_id: UUID,
    ) -> Optional[OfficerProfile]:

        result = await db.execute(
            select(OfficerProfile).where(
                OfficerProfile.user_id == user_id
            )
        )

        return result.scalars().first()

    async def create_for_user(
        self,
        db: AsyncSession,
        *,
        user_id: UUID,
        obj_in: OfficerProfileCreate,
    ) -> OfficerProfile:

        return await self.create(
            db,
            obj_in=obj_in,
            extra_fields={"user_id": user_id},
        )


# ======================================================================
# ServiceProviderProfile
# ======================================================================


class CRUDServiceProviderProfile(
    CRUDBase[
        ServiceProviderProfile,
        ServiceProviderProfileCreate,
        ServiceProviderProfileUpdate,
    ]
):
    """CRUD operations for ServiceProviderProfile."""

    async def get_by_user_id(
        self,
        db: AsyncSession,
        user_id: UUID,
    ) -> Optional[ServiceProviderProfile]:

        result = await db.execute(
            select(ServiceProviderProfile).where(
                ServiceProviderProfile.user_id == user_id
            )
        )

        return result.scalars().first()

    async def create_for_user(
        self,
        db: AsyncSession,
        *,
        user_id: UUID,
        obj_in: ServiceProviderProfileCreate,
    ) -> ServiceProviderProfile:

        return await self.create(
            db,
            obj_in=obj_in,
            extra_fields={"user_id": user_id},
        )


# ======================================================================
# Singleton instances
# ======================================================================

crud_user = CRUDUser(User)

crud_farmer_profile = CRUDFarmerProfile(
    FarmerProfile
)

crud_retailer_profile = CRUDRetailerProfile(
    RetailerProfile
)

crud_buyer_profile = CRUDBuyerProfile(
    BuyerProfile
)

crud_student_profile = CRUDStudentProfile(
    StudentProfile
)

crud_teacher_profile = CRUDTeacherProfile(
    TeacherProfile
)

crud_expert_profile = CRUDExpertProfile(
    ExpertProfile
)

crud_institution_profile = CRUDInstitutionProfile(
    InstitutionProfile
)

crud_officer_profile = CRUDOfficerProfile(
    OfficerProfile
)

crud_service_provider_profile = CRUDServiceProviderProfile(
    ServiceProviderProfile
)