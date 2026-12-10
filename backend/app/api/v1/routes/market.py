"""
AgriNova — Market Intelligence Routes (Phase 8)
GET /market/prices
GET /market/trends
GET /market/crops/{crop_id}
GET /market/recommendation
"""

from typing import Any
from uuid import UUID

from fastapi import APIRouter, Depends, Query
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.database import get_db
from app.core.deps import get_current_active_user
from app.core.exceptions import NotFoundException
from app.crud.crop import crud_crop
from app.providers.market_provider import get_market_provider
from app.utils.response import ok

router = APIRouter(prefix="/market", tags=["Market Intelligence"])


@router.get("/prices")
async def get_market_prices(
    crop_name: str = Query(...),
    state: str = Query(None),
    current_user=Depends(get_current_active_user),
) -> Any:
    provider = get_market_provider()
    data = await provider.get_prices(crop_name, state)
    return ok("Market prices", data)


@router.get("/trends")
async def get_market_trends(
    crop_name: str = Query(...),
    current_user=Depends(get_current_active_user),
) -> Any:
    provider = get_market_provider()
    data = await provider.get_trends(crop_name)
    return ok("Market trends", data)


@router.get("/crops/{crop_id}")
async def get_crop_market_info(
    crop_id: UUID,
    db: AsyncSession = Depends(get_db),
    current_user=Depends(get_current_active_user),
) -> Any:
    crop = await crud_crop.get(db, crop_id)
    if not crop:
        raise NotFoundException("Crop not found")
    provider = get_market_provider()
    prices = await provider.get_prices(crop.name)
    trends = await provider.get_trends(crop.name)
    return ok("Crop market info", {"crop": crop.name, "prices": prices, "trends": trends})


@router.get("/recommendation")
async def get_market_recommendation(
    crop_name: str = Query(None),
    current_user=Depends(get_current_active_user),
) -> Any:
    return ok("Market recommendation", {
        "recommendations": [],
        "note": "Market recommendations will be generated once real market data is connected.",
    })
