"""
AgriNova — AI Farmer Assistant Routes (Phase 13)
POST /ai/assistant/chat
"""

from typing import Any, Dict, List, Optional

from fastapi import APIRouter, Depends
from pydantic import BaseModel

from app.core.deps import get_current_active_user
from app.providers.ai_assistant_provider import get_ai_assistant_provider
from app.utils.response import ok

router = APIRouter(prefix="/ai/assistant", tags=["AI Assistant"])


class ChatMessage(BaseModel):
    role: str  # "user" or "assistant"
    content: str


class ChatRequest(BaseModel):
    message: str
    conversation_id: Optional[str] = None
    conversation_history: Optional[List[ChatMessage]] = None
    farmer_context: Optional[Dict] = None


@router.post("/chat")
async def chat(
    payload: ChatRequest,
    current_user=Depends(get_current_active_user),
) -> Any:
    provider = get_ai_assistant_provider()
    history = [{"role": m.role, "content": m.content} for m in (payload.conversation_history or [])]
    result = await provider.chat(
        message=payload.message,
        conversation_history=history,
        farmer_context=payload.farmer_context,
    )
    return ok("Response", result)
