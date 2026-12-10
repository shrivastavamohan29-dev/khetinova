"""
AgriNova — Authentication Routes (Phase 3)

POST /auth/register
POST /auth/login
POST /auth/refresh
POST /auth/logout
GET  /auth/me
"""

from typing import Annotated, Any
from uuid import UUID

from fastapi import APIRouter, Depends
from fastapi.security import OAuth2PasswordRequestForm
from jose import JWTError
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.database import get_db
from app.core.deps import get_current_active_user
from app.core.exceptions import ConflictException, UnauthorizedException
from app.core.security import (
    create_access_token,
    create_refresh_token,
    decode_token,
)
from app.crud.user import (
    crud_buyer_profile,
    crud_expert_profile,
    crud_farmer_profile,
    crud_institution_profile,
    crud_officer_profile,
    crud_retailer_profile,
    crud_service_provider_profile,
    crud_student_profile,
    crud_teacher_profile,
    crud_user,
)
from app.schemas.user import (
    BuyerProfileCreate,
    ExpertProfileCreate,
    FarmerProfileCreate,
    InstitutionProfileCreate,
    OfficerProfileCreate,
    RetailerProfileCreate,
    ServiceProviderProfileCreate,
    StudentProfileCreate,
    TeacherProfileCreate,
    UserCreate,
    UserResponse,
)
from app.utils.response import created, ok


router = APIRouter(
    prefix="/auth",
    tags=["Authentication"],
)


# ============================================================
# REGISTER
# ============================================================

@router.post("/register", status_code=201)
async def register(
    payload: UserCreate,
    db: Annotated[AsyncSession, Depends(get_db)],
) -> Any:

    # --------------------------------------------------------
    # Check duplicate email
    # --------------------------------------------------------

    if await crud_user.get_by_email(db, payload.email):
        raise ConflictException(
            "Email already registered"
        )

    # --------------------------------------------------------
    # Check duplicate phone
    # --------------------------------------------------------

    if (
        payload.phone
        and await crud_user.get_by_phone(
            db,
            payload.phone,
        )
    ):
        raise ConflictException(
            "Phone number already registered"
        )

    # --------------------------------------------------------
    # Create user
    # --------------------------------------------------------

    user = await crud_user.create_with_password(
        db,
        obj_in=payload,
    )

    # --------------------------------------------------------
    # Create role-specific profile
    # --------------------------------------------------------

    role = user.role

    if role == "farmer":

        await crud_farmer_profile.create_for_user(
            db,
            user_id=user.id,
            obj_in=FarmerProfileCreate(),
        )

    elif role == "retailer":

        await crud_retailer_profile.create_for_user(
            db,
            user_id=user.id,
            obj_in=RetailerProfileCreate(),
        )

    elif role == "buyer":

        await crud_buyer_profile.create_for_user(
            db,
            user_id=user.id,
            obj_in=BuyerProfileCreate(),
        )

    elif role == "student":

        await crud_student_profile.create_for_user(
            db,
            user_id=user.id,
            obj_in=StudentProfileCreate(),
        )

    elif role == "teacher":

        await crud_teacher_profile.create_for_user(
            db,
            user_id=user.id,
            obj_in=TeacherProfileCreate(),
        )

    elif role == "expert":

        await crud_expert_profile.create_for_user(
            db,
            user_id=user.id,
            obj_in=ExpertProfileCreate(),
        )

    elif role == "institution":

        await crud_institution_profile.create_for_user(
            db,
            user_id=user.id,
            obj_in=InstitutionProfileCreate(),
        )

    elif role == "officer":

        await crud_officer_profile.create_for_user(
            db,
            user_id=user.id,
            obj_in=OfficerProfileCreate(),
        )

    elif role == "service_provider":

        await crud_service_provider_profile.create_for_user(
            db,
            user_id=user.id,
            obj_in=ServiceProviderProfileCreate(),
        )

    # admin intentionally has no role-specific profile

    # --------------------------------------------------------
    # Save changes
    # --------------------------------------------------------

    await db.commit()

    # --------------------------------------------------------
    # Refresh user
    # --------------------------------------------------------

    await db.refresh(user)

    return created(
        "Registration successful",
        UserResponse.model_validate(
            user
        ).model_dump(),
    )


# ============================================================
# LOGIN
# ============================================================

@router.post("/login")
async def login(
    form: Annotated[
        OAuth2PasswordRequestForm,
        Depends(),
    ],
    db: Annotated[
        AsyncSession,
        Depends(get_db),
    ],
) -> Any:

    user = await crud_user.authenticate(
        db,
        email=form.username,
        password=form.password,
    )

    if not user:
        raise UnauthorizedException(
            "Invalid email or password"
        )

    if not user.is_active:
        raise UnauthorizedException(
            "Account is inactive"
        )

    # --------------------------------------------------------
    # Access token
    # --------------------------------------------------------

    access_token = create_access_token(
        str(user.id),
        extra_claims={
            "role": user.role,
        },
    )

    # --------------------------------------------------------
    # Refresh token
    # --------------------------------------------------------

    refresh_token = create_refresh_token(
        str(user.id)
    )

    return ok(
        "Login successful",
        {
            "access_token": access_token,
            "refresh_token": refresh_token,
            "token_type": "bearer",
            "user": UserResponse.model_validate(
                user
            ).model_dump(),
        },
    )


# ============================================================
# REFRESH TOKEN
# ============================================================

@router.post("/refresh")
async def refresh_token(
    payload: dict,
    db: Annotated[
        AsyncSession,
        Depends(get_db),
    ],
) -> Any:

    token = payload.get(
        "refresh_token",
        "",
    )

    try:

        data = decode_token(token)

        # Make sure token is a refresh token
        if data.get("type") != "refresh":
            raise UnauthorizedException(
                "Invalid refresh token"
            )

        user_id = data.get("sub")

    except JWTError:

        raise UnauthorizedException(
            "Invalid or expired refresh token"
        )

    if not user_id:
        raise UnauthorizedException(
            "Invalid refresh token"
        )

    user = await crud_user.get(
        db,
        UUID(user_id),
    )

    if not user or not user.is_active:
        raise UnauthorizedException(
            "User not found or inactive"
        )

    # --------------------------------------------------------
    # Generate new access token
    # --------------------------------------------------------

    new_access = create_access_token(
        str(user.id),
        extra_claims={
            "role": user.role,
        },
    )

    return ok(
        "Token refreshed",
        {
            "access_token": new_access,
            "token_type": "bearer",
        },
    )


# ============================================================
# LOGOUT
# ============================================================

@router.post("/logout")
async def logout(
    current_user=Depends(
        get_current_active_user
    ),
) -> Any:

    # JWT is stateless.
    # Client should delete access and refresh tokens.

    return ok(
        "Logged out successfully"
    )


# ============================================================
# CURRENT USER
# ============================================================

@router.get("/me")
async def get_me(
    current_user=Depends(
        get_current_active_user
    ),
) -> Any:

    return ok(
        "Current user",
        UserResponse.model_validate(
            current_user
        ).model_dump(),
    )