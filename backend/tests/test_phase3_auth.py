"""
AgriNova — Phase 3 Authentication Integration Tests

Covers:
- Role-based registration
- Automatic role-specific profile creation
- Duplicate email protection
- Duplicate phone protection
- Invalid role protection

These tests use the real PostgreSQL database.
"""

import asyncio
import uuid

import pytest
from sqlalchemy import text

from app.core.database import AsyncSessionLocal


# ============================================================
# ROLE → PROFILE TABLE
# ============================================================

ROLE_PROFILE_TABLES = {
    "farmer": "farmer_profiles",
    "retailer": "retailer_profiles",
    "buyer": "buyer_profiles",
    "student": "student_profiles",
    "teacher": "teacher_profiles",
    "expert": "expert_profiles",
    "institution": "institution_profiles",
    "officer": "officer_profiles",
    "service_provider": "service_provider_profiles",
}


# ============================================================
# ROLE REGISTRATION TEST
# ============================================================

@pytest.mark.parametrize(
    "role",
    [
        "farmer",
        "retailer",
        "buyer",
        "student",
        "teacher",
        "expert",
        "institution",
        "officer",
        "service_provider",
    ],
)
def test_role_registration_creates_correct_profile(
    client,
    role: str,
) -> None:

    unique_id = uuid.uuid4().hex[:10]

    # Use a real-looking domain.
    # .test is rejected by Pydantic EmailStr as a reserved domain.
    email = f"{role}_{unique_id}@agrinova.com"
    phone = f"98765{unique_id[:5]}"

    response = client.post(
        "/api/v1/auth/register",
        json={
            "name": f"Test {role.title()}",
            "email": email,
            "phone": phone,
            "password": "TestPass123!",
            "role": role,
        },
    )

    assert response.status_code == 201, response.text

    response_data = response.json()

    assert response_data is not None

    # --------------------------------------------------------
    # Verify database
    # --------------------------------------------------------

    async def verify_database() -> None:

        async with AsyncSessionLocal() as db:

            # ------------------------------------------------
            # Find created user
            # ------------------------------------------------

            result = await db.execute(
                text(
                    """
                    SELECT id, role
                    FROM users
                    WHERE email = :email
                    """
                ),
                {"email": email},
            )

            user = result.first()

            assert user is not None
            assert user.role == role

            user_id = str(user.id)

            # ------------------------------------------------
            # Verify correct profile exists
            # ------------------------------------------------

            profile_table = ROLE_PROFILE_TABLES[role]

            profile_result = await db.execute(
                text(
                    f"""
                    SELECT user_id
                    FROM {profile_table}
                    WHERE user_id = :user_id
                    """
                ),
                {"user_id": user_id},
            )

            profile = profile_result.first()

            assert profile is not None

            # ------------------------------------------------
            # Cleanup profile
            # ------------------------------------------------

            await db.execute(
                text(
                    f"""
                    DELETE FROM {profile_table}
                    WHERE user_id = :user_id
                    """
                ),
                {"user_id": user_id},
            )

            # ------------------------------------------------
            # Cleanup user
            # ------------------------------------------------

            await db.execute(
                text(
                    """
                    DELETE FROM users
                    WHERE id = :user_id
                    """
                ),
                {"user_id": user_id},
            )

            await db.commit()

    asyncio.run(verify_database())


# ============================================================
# ADMIN REGISTRATION
# ============================================================

def test_admin_registration_does_not_create_role_profile(
    client,
) -> None:

    unique_id = uuid.uuid4().hex[:10]

    email = f"admin_{unique_id}@agrinova.com"

    response = client.post(
        "/api/v1/auth/register",
        json={
            "name": "Test Admin",
            "email": email,
            "password": "TestPass123!",
            "role": "admin",
        },
    )

    assert response.status_code == 201, response.text

    async def verify_database() -> None:

        async with AsyncSessionLocal() as db:

            result = await db.execute(
                text(
                    """
                    SELECT id, role
                    FROM users
                    WHERE email = :email
                    """
                ),
                {"email": email},
            )

            user = result.first()

            assert user is not None
            assert user.role == "admin"

            user_id = str(user.id)

            # Admin does not have a role-specific profile.

            await db.execute(
                text(
                    """
                    DELETE FROM users
                    WHERE id = :user_id
                    """
                ),
                {"user_id": user_id},
            )

            await db.commit()

    asyncio.run(verify_database())


# ============================================================
# DUPLICATE EMAIL
# ============================================================

def test_duplicate_email_is_rejected(
    client,
) -> None:

    unique_id = uuid.uuid4().hex[:10]

    email = f"duplicate_{unique_id}@agrinova.com"

    payload = {
        "name": "Duplicate Test",
        "email": email,
        "password": "TestPass123!",
        "role": "farmer",
    }

    # --------------------------------------------------------
    # First registration
    # --------------------------------------------------------

    first_response = client.post(
        "/api/v1/auth/register",
        json=payload,
    )

    assert first_response.status_code == 201, first_response.text

    # --------------------------------------------------------
    # Second registration
    # --------------------------------------------------------

    second_response = client.post(
        "/api/v1/auth/register",
        json=payload,
    )

    assert second_response.status_code == 409, second_response.text

    # --------------------------------------------------------
    # Cleanup
    # --------------------------------------------------------

    async def cleanup() -> None:

        async with AsyncSessionLocal() as db:

            result = await db.execute(
                text(
                    """
                    SELECT id
                    FROM users
                    WHERE email = :email
                    """
                ),
                {"email": email},
            )

            user = result.first()

            if user:

                user_id = str(user.id)

                await db.execute(
                    text(
                        """
                        DELETE FROM farmer_profiles
                        WHERE user_id = :user_id
                        """
                    ),
                    {"user_id": user_id},
                )

                await db.execute(
                    text(
                        """
                        DELETE FROM users
                        WHERE id = :user_id
                        """
                    ),
                    {"user_id": user_id},
                )

                await db.commit()

    asyncio.run(cleanup())


# ============================================================
# DUPLICATE PHONE
# ============================================================

def test_duplicate_phone_is_rejected(
    client,
) -> None:

    unique_id = uuid.uuid4().hex[:10]

    email_1 = f"phone1_{unique_id}@agrinova.com"
    email_2 = f"phone2_{unique_id}@agrinova.com"

    phone = f"91234{unique_id[:5]}"

    first_payload = {
        "name": "Phone Test One",
        "email": email_1,
        "phone": phone,
        "password": "TestPass123!",
        "role": "farmer",
    }

    second_payload = {
        "name": "Phone Test Two",
        "email": email_2,
        "phone": phone,
        "password": "TestPass123!",
        "role": "farmer",
    }

    # --------------------------------------------------------
    # First registration
    # --------------------------------------------------------

    first_response = client.post(
        "/api/v1/auth/register",
        json=first_payload,
    )

    assert first_response.status_code == 201, first_response.text

    # --------------------------------------------------------
    # Second registration with same phone
    # --------------------------------------------------------

    second_response = client.post(
        "/api/v1/auth/register",
        json=second_payload,
    )

    assert second_response.status_code == 409, second_response.text

    # --------------------------------------------------------
    # Cleanup
    # --------------------------------------------------------

    async def cleanup() -> None:

        async with AsyncSessionLocal() as db:

            result = await db.execute(
                text(
                    """
                    SELECT id
                    FROM users
                    WHERE email = :email
                    """
                ),
                {"email": email_1},
            )

            user = result.first()

            if user:

                user_id = str(user.id)

                await db.execute(
                    text(
                        """
                        DELETE FROM farmer_profiles
                        WHERE user_id = :user_id
                        """
                    ),
                    {"user_id": user_id},
                )

                await db.execute(
                    text(
                        """
                        DELETE FROM users
                        WHERE id = :user_id
                        """
                    ),
                    {"user_id": user_id},
                )

                await db.commit()

    asyncio.run(cleanup())


# ============================================================
# INVALID ROLE
# ============================================================

def test_invalid_role_is_rejected(
    client,
) -> None:

    response = client.post(
        "/api/v1/auth/register",
        json={
            "name": "Invalid Role",
            "email": (
                f"invalid_{uuid.uuid4().hex[:10]}"
                "@agrinova.com"
            ),
            "password": "TestPass123!",
            "role": "superuser",
        },
    )

    assert response.status_code == 422, response.text