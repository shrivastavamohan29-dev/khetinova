"""
AgriNova — Crop AI / Disease Detection Provider Interface (Phase 5)
Real ML model connected later. Mock provider returns safe placeholder.
"""

from abc import ABC, abstractmethod
from typing import Any, Dict


class CropAIProviderBase(ABC):
    @abstractmethod
    async def analyze_disease(self, payload: Dict[str, Any]) -> Dict[str, Any]: ...


class MockCropAIProvider(CropAIProviderBase):
    async def analyze_disease(self, payload: Dict[str, Any]) -> Dict[str, Any]:
        return {
            "provider": "mock",
            "disease": None,
            "confidence": 0.0,
            "severity": "unknown",
            "possible_causes": [],
            "treatment": [],
            "prevention": [],
            "next_action": "Please connect a trained ML model via GEMINI_API_KEY or a local model endpoint.",
            "verification_status": "pending",
            "note": "ML provider not configured. This is a placeholder response.",
        }


def get_crop_ai_provider() -> CropAIProviderBase:
    from app.core.config import settings
    if settings.GEMINI_API_KEY:
        pass  # Future: GeminiCropAIProvider
    return MockCropAIProvider()
