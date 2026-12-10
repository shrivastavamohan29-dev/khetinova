"""
AgriNova — Weather Provider Interface (Phase 7)
Real provider (OpenWeatherMap etc.) wired by setting WEATHER_PROVIDER in .env.
Mock provider used when not configured.
"""

from abc import ABC, abstractmethod
from typing import Any, Dict


class WeatherProviderBase(ABC):
    @abstractmethod
    async def get_current(self, lat: float, lon: float) -> Dict[str, Any]: ...

    @abstractmethod
    async def get_forecast(self, lat: float, lon: float, days: int = 7) -> Dict[str, Any]: ...


class MockWeatherProvider(WeatherProviderBase):
    """Demo provider — returns structure-correct placeholder data."""

    async def get_current(self, lat: float, lon: float) -> Dict[str, Any]:
        return {
            "provider": "mock",
            "lat": lat,
            "lon": lon,
            "temperature_c": None,
            "humidity_pct": None,
            "wind_speed_kmh": None,
            "condition": "unavailable",
            "description": "Weather provider not configured. Set WEATHER_API_KEY and WEATHER_PROVIDER in .env.",
        }

    async def get_forecast(self, lat: float, lon: float, days: int = 7) -> Dict[str, Any]:
        return {
            "provider": "mock",
            "lat": lat,
            "lon": lon,
            "days": days,
            "forecast": [],
            "description": "Weather provider not configured.",
        }


def get_weather_provider() -> WeatherProviderBase:
    from app.core.config import settings
    if settings.WEATHER_PROVIDER and settings.WEATHER_API_KEY:
        # Future: map provider name to real implementation
        pass
    return MockWeatherProvider()
