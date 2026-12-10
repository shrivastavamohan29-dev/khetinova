"""
AgriNova — Database Configuration
Async SQLAlchemy 2.x setup with PostgreSQL (psycopg3 driver).
Provides:
  - async engine
  - async session factory
  - Base declarative model
  - FastAPI dependency: get_db()
"""

import asyncio
import sys
from collections.abc import AsyncGenerator

# ------------------------------------------------------------------
# Windows — force SelectorEventLoop for Psycopg async
# ------------------------------------------------------------------
if sys.platform == "win32":
    asyncio.set_event_loop_policy(
        asyncio.WindowsSelectorEventLoopPolicy()
    )

    try:
        asyncio.set_event_loop(
            asyncio.SelectorEventLoop()
        )
    except RuntimeError:
        pass

from sqlalchemy.ext.asyncio import (
    AsyncSession,
    async_sessionmaker,
    create_async_engine,
)
from sqlalchemy.orm import DeclarativeBase

from app.core.config import settings


# ------------------------------------------------------------------
# Engine
# ------------------------------------------------------------------
engine = create_async_engine(
    settings.DATABASE_URL,
    echo=settings.DEBUG,
    pool_pre_ping=True,
    pool_size=10,
    max_overflow=20,
    pool_recycle=3600,
)


# ------------------------------------------------------------------
# Session factory
# ------------------------------------------------------------------
AsyncSessionLocal = async_sessionmaker(
    bind=engine,
    class_=AsyncSession,
    expire_on_commit=False,
    autocommit=False,
    autoflush=False,
)


# ------------------------------------------------------------------
# Declarative base
# ------------------------------------------------------------------
class Base(DeclarativeBase):
    """Base class for all SQLAlchemy ORM models."""

    pass


# ------------------------------------------------------------------
# FastAPI dependency
# ------------------------------------------------------------------
async def get_db() -> AsyncGenerator[AsyncSession, None]:
    """
    Yield an async database session per request.
    Automatically closes the session when the request finishes.
    """

    async with AsyncSessionLocal() as session:
        try:
            yield session
            await session.commit()
        except Exception:
            await session.rollback()
            raise
        finally:
            await session.close()