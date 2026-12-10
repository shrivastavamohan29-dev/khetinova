"""
AgriNova — FastAPI Application Entry Point
==========================================
"""

# Windows + Psycopg async compatibility
import asyncio
import sys

if sys.platform == "win32":
    asyncio.set_event_loop_policy(
        asyncio.WindowsSelectorEventLoopPolicy()
    )

import logging
from contextlib import asynccontextmanager
from typing import Any, AsyncGenerator

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.api.v1.router import api_v1_router
from app.core.config import settings
from app.core.exceptions import register_exception_handlers
from app.core.logging import setup_logging


# ======================================================================
# Logging
# ======================================================================

setup_logging(
    log_level="debug" if settings.DEBUG else "info"
)

logger = logging.getLogger(__name__)


# ======================================================================
# Lifespan
# ======================================================================

@asynccontextmanager
async def lifespan(
    app: FastAPI,
) -> AsyncGenerator[None, None]:

    logger.info(
        "Starting %s v%s [%s]",
        settings.APP_NAME,
        settings.APP_VERSION,
        settings.APP_ENV,
    )

    yield

    logger.info(
        "%s shutting down gracefully.",
        settings.APP_NAME,
    )


# ======================================================================
# FastAPI Application
# ======================================================================

app = FastAPI(
    title=settings.APP_NAME,
    version=settings.APP_VERSION,
    description=(
        "## AgriNova Backend API\n\n"
        "**One platform for every farming need.**\n\n"
        "This API powers the AgriNova mobile application, providing:\n"
        "- 🌾 Farm & crop management\n"
        "- 🤖 AI-powered crop disease detection\n"
        "- 🌦 Real-time weather intelligence\n"
        "- 📈 Live mandi / market price integration\n"
        "- 🛒 Farmer marketplace\n"
        "- 🐄 Livestock management\n"
        "- 💬 Gemini AI assistant with RAG\n"
        "- 🏛 Government schemes & education\n\n"
        "**Current phase:** Phase 1 — Foundation"
    ),
    openapi_url="/openapi.json",
    docs_url="/docs",
    redoc_url="/redoc",
    lifespan=lifespan,
)


# ======================================================================
# CORS
# ======================================================================

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.get_allowed_origins(),
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


# ======================================================================
# Exception Handlers
# ======================================================================

register_exception_handlers(app)


# ======================================================================
# API Routers
# ======================================================================

app.include_router(api_v1_router)


# ======================================================================
# Root Route
# ======================================================================

@app.get(
    "/",
    tags=["Root"],
    summary="Root",
    description="Welcome endpoint — confirms the API is reachable.",
)
async def root() -> dict[str, Any]:

    return {
        "success": True,
        "message": f"Welcome to {settings.APP_NAME} API",
        "data": {
            "app": settings.APP_NAME,
            "version": settings.APP_VERSION,
            "environment": settings.APP_ENV,
            "docs": "/docs",
            "redoc": "/redoc",
            "health": "/api/v1/system/health",
        },
    }