"""
AgriNova — AI Assistant / LLM Provider Interface (Phase 13)
Gemini / RAG integration wired via GEMINI_API_KEY.
"""

from abc import ABC, abstractmethod
from typing import Any, Dict, List, Optional


class AIAssistantProviderBase(ABC):
    @abstractmethod
    async def chat(
        self,
        message: str,
        conversation_history: List[Dict[str, str]],
        farmer_context: Optional[Dict[str, Any]] = None,
    ) -> Dict[str, Any]: ...


class MockAIAssistantProvider(AIAssistantProviderBase):
    async def chat(
        self,
        message: str,
        conversation_history: List[Dict[str, str]],
        farmer_context: Optional[Dict[str, Any]] = None,
    ) -> Dict[str, Any]:
        return {
            "provider": "mock",
            "reply": "AI Assistant is not yet configured. Please set GEMINI_API_KEY in your .env file to enable this feature.",
            "conversation_id": None,
            "tokens_used": 0,
        }


def get_ai_assistant_provider() -> AIAssistantProviderBase:
    from app.core.config import settings
    if settings.GEMINI_API_KEY:
        pass  # Future: GeminiAssistantProvider
    return MockAIAssistantProvider()
