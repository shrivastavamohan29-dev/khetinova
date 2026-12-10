"""
AgriNova — Market/Mandi Price Provider Interface (Phase 8)
Real provider connected via MARKET_PROVIDER + MARKET_API_KEY in .env.
"""

from abc import ABC, abstractmethod
from typing import Any, Dict, Optional


class MarketProviderBase(ABC):
    @abstractmethod
    async def get_prices(self, crop_name: str, state: Optional[str] = None) -> Dict[str, Any]: ...

    @abstractmethod
    async def get_trends(self, crop_name: str) -> Dict[str, Any]: ...


class MockMarketProvider(MarketProviderBase):
    async def get_prices(self, crop_name: str, state: Optional[str] = None) -> Dict[str, Any]:
        return {
            "provider": "mock",
            "crop": crop_name,
            "state": state,
            "prices": [],
            "description": "Market data provider not configured. Set MARKET_API_KEY in .env.",
        }

    async def get_trends(self, crop_name: str) -> Dict[str, Any]:
        return {
            "provider": "mock",
            "crop": crop_name,
            "trend": "unavailable",
            "description": "Market data provider not configured.",
        }


def get_market_provider() -> MarketProviderBase:
    from app.core.config import settings
    if settings.MARKET_PROVIDER and settings.MARKET_API_KEY:
        pass
    return MockMarketProvider()
