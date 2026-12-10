"""
AgriNova — API v1 Master Router
All routes registered here. Phase 1/2 routes preserved.
"""

from fastapi import APIRouter

from app.api.v1 import system
from app.api.v1.routes import (
    agriculture,
    assistant,
    auth,
    crop_ai,
    crops,
    education,
    farms,
    intelligence,
    livestock,
    market,
    marketplace,
    notifications,
    officer,
    profile,
    retailer,
    sell_crop,
    weather,
)

api_v1_router = APIRouter(prefix="/api/v1")

# Phase 1 — Foundation
api_v1_router.include_router(system.router)

# Phase 3 — Auth + Farmer
api_v1_router.include_router(auth.router)
api_v1_router.include_router(profile.router)
api_v1_router.include_router(farms.router)

# Phase 4 — Agriculture Data
api_v1_router.include_router(agriculture.router)
api_v1_router.include_router(crops.router)

# Phase 5 — Crop AI
api_v1_router.include_router(crop_ai.router)

# Phase 6 — Farm Intelligence
api_v1_router.include_router(intelligence.router)

# Phase 7 — Weather
api_v1_router.include_router(weather.router)

# Phase 8 — Market
api_v1_router.include_router(market.router)

# Phase 9 — Marketplace
api_v1_router.include_router(marketplace.router)

# Phase 10 — Crop Selling
api_v1_router.include_router(sell_crop.router)

# Phase 11 — Livestock
api_v1_router.include_router(livestock.router)

# Phase 12 — Education + Schemes
api_v1_router.include_router(education.router)
api_v1_router.include_router(education.schemes_router)

# Phase 13 — AI Assistant
api_v1_router.include_router(assistant.router)

# Phase 14 — Notifications
api_v1_router.include_router(notifications.router)

# Phase 15 — Retailer Dashboard
api_v1_router.include_router(retailer.router)

# Phase 16 — Officer Dashboard
api_v1_router.include_router(officer.router)
