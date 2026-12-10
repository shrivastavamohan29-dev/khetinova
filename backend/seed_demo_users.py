import asyncio
import selectors
from sqlalchemy import select
from app.core.database import AsyncSessionLocal
from app.models.user import (
    User, UserRole,
    FarmerProfile, RetailerProfile, StudentProfile, TeacherProfile, OfficerProfile
)
from app.core.security import hash_password

DEMO_USERS = [
    {
        "email": "farmer@agrinova.com",
        "phone": "9876543210",
        "name": "Ramesh Kumar (Farmer)",
        "role": UserRole.FARMER.value,
        "password": "Password@123",
        "profile_cls": FarmerProfile,
    },
    {
        "email": "retailer@agrinova.com",
        "phone": "9876543211",
        "name": "Kisan Krishi Kendra (Retailer)",
        "role": UserRole.RETAILER.value,
        "password": "Password@123",
        "profile_cls": RetailerProfile,
        "profile_data": {"business_name": "Kisan Krishi Kendra", "city": "Ludhiana", "state": "Punjab"}
    },
    {
        "email": "student@agrinova.com",
        "phone": "9876543212",
        "name": "Aman Sharma (Student)",
        "role": UserRole.STUDENT.value,
        "password": "Password@123",
        "profile_cls": StudentProfile,
        "profile_data": {"college_name": "Punjab Agricultural University", "course": "B.Sc Agriculture"}
    },
    {
        "email": "teacher@agrinova.com",
        "phone": "9876543213",
        "name": "Dr. Sunita Verma (Expert/Teacher)",
        "role": UserRole.TEACHER.value,
        "password": "Password@123",
        "profile_cls": TeacherProfile,
        "profile_data": {"institution_name": "Punjab Agricultural University", "subject": "Agronomy"}
    },
    {
        "email": "officer@agrinova.com",
        "phone": "9876543214",
        "name": "Rajesh Singh (Agri Officer)",
        "role": UserRole.OFFICER.value,
        "password": "Password@123",
        "profile_cls": OfficerProfile,
        "profile_data": {"department": "Dept of Agriculture & Farmers Welfare", "designation": "Block Agriculture Officer", "district": "Ludhiana"}
    },
    {
        "email": "shrivastavamohan29@gmail.com",
        "phone": "9876543219",
        "name": "Manmohan Yadav",
        "role": UserRole.FARMER.value,
        "password": "Password@123",
        "profile_cls": FarmerProfile,
    }
]

async def seed():
    async with AsyncSessionLocal() as session:
        for item in DEMO_USERS:
            res = await session.execute(
                select(User).where((User.email == item["email"]) | (User.phone == item.get("phone")))
            )
            user = res.scalars().first()
            hashed = hash_password(item["password"])
            if user:
                user.hashed_password = hashed
                user.is_active = True
                user.name = item["name"]
                user.email = item["email"]
                user.phone = item.get("phone")
                user.role = item["role"]
                print(f"Updated password for {item['email']} ({item['role']})")
            else:
                user = User(
                    email=item["email"],
                    phone=item.get("phone"),
                    name=item["name"],
                    role=item["role"],
                    hashed_password=hashed,
                    is_active=True,
                    is_verified=True,
                )
                session.add(user)
                await session.flush()
                profile_cls = item.get("profile_cls")
                if profile_cls:
                    prof_data = item.get("profile_data", {})
                    prof = profile_cls(user_id=user.id, **prof_data)
                    session.add(prof)
                print(f"Created demo user {item['email']} ({item['role']})")
        await session.commit()
        print("Demo users seeded successfully!")

if __name__ == "__main__":
    loop = asyncio.SelectorEventLoop(selectors.SelectSelector())
    asyncio.set_event_loop(loop)
    loop.run_until_complete(seed())
