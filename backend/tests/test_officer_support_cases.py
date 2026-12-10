import asyncio
import uuid

from sqlalchemy import text

from app.core.database import AsyncSessionLocal


async def _create_support_case(farmer_id: str, title: str = "Irrigation issue") -> str:
    async with AsyncSessionLocal() as db:
        result = await db.execute(
            text(
                """
                INSERT INTO support_cases (id, farmer_id, title, description, category, status, priority, region, location, created_at, updated_at)
                VALUES (:id, :farmer_id, :title, :description, :category, :status, :priority, :region, :location, NOW(), NOW())
                RETURNING id
                """
            ),
            {
                "id": str(uuid.uuid4()),
                "farmer_id": farmer_id,
                "title": title,
                "description": "Need field inspection for waterlogging.",
                "category": "irrigation",
                "status": "new",
                "priority": "high",
                "region": "Punjab",
                "location": "Barnala",
            },
        )
        case_id = str(result.scalar_one())
        await db.commit()
        return case_id


def test_officer_support_cases_are_db_backed(client):
    unique = uuid.uuid4().hex[:8]
    farmer_email = f"farmer_{unique}@agrinova.com"
    officer_email = f"officer_{unique}@agrinova.com"

    farmer_response = client.post(
        "/api/v1/auth/register",
        json={
            "name": "Farmer One",
            "email": farmer_email,
            "phone": "999" + unique,
            "password": "TestPass123!",
            "role": "farmer",
        },
    )
    assert farmer_response.status_code == 201, farmer_response.text
    farmer_id = farmer_response.json()["data"]["id"]

    officer_response = client.post(
        "/api/v1/auth/register",
        json={
            "name": "Officer One",
            "email": officer_email,
            "phone": "888" + unique,
            "password": "TestPass123!",
            "role": "officer",
        },
    )
    assert officer_response.status_code == 201, officer_response.text
    officer_id = officer_response.json()["data"]["id"]

    case_id = asyncio.run(_create_support_case(farmer_id, "Need water inspection"))

    login_response = client.post(
        "/api/v1/auth/login",
        data={"username": officer_email, "password": "TestPass123!"},
    )

    assert login_response.status_code == 200, login_response.text
    token = login_response.json()["data"]["access_token"]

    list_response = client.get(
        "/api/v1/officer/cases",
        headers={"Authorization": f"Bearer {token}"},
    )

    assert list_response.status_code == 200, list_response.text
    body = list_response.json()
    assert body["success"] is True
    assert body["data"]["total"] >= 1

    update_response = client.put(
        f"/api/v1/officer/cases/{case_id}",
        json={"status": "field_visit", "note": "Field visit scheduled"},
        headers={"Authorization": f"Bearer {token}"},
    )

    assert update_response.status_code == 200, update_response.text
    update_body = update_response.json()
    assert update_body["data"]["status"] == "field_visit"

    async def cleanup():
        async with AsyncSessionLocal() as db:
            await db.execute(text("DELETE FROM support_cases WHERE id = :id"), {"id": case_id})
            await db.execute(text("DELETE FROM users WHERE id = :farmer_id"), {"farmer_id": farmer_id})
            await db.execute(text("DELETE FROM users WHERE id = :officer_id"), {"officer_id": officer_id})
            await db.commit()

    asyncio.run(cleanup())
