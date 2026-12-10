import asyncio
import selectors

from sqlalchemy import text
from app.core.database import AsyncSessionLocal


async def test_db():
    print("Loop:", type(asyncio.get_running_loop()).__name__)

    async with AsyncSessionLocal() as session:
        result = await session.execute(text("SELECT 1"))
        print("Database:", result.scalar())


if __name__ == "__main__":
    loop = asyncio.SelectorEventLoop(selectors.SelectSelector())
    asyncio.set_event_loop(loop)
    loop.run_until_complete(test_db())
    