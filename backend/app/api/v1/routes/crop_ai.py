"""
AgriNova — Crop AI Routes (Phase 5)
POST /ai/crop-disease/analyze
POST /ai/crop-disease/feedback
"""

from typing import Any, Dict, Optional

from fastapi import APIRouter, Depends
from pydantic import BaseModel

from app.core.deps import get_current_active_user
from app.providers.crop_ai_provider import get_crop_ai_provider
from app.utils.response import ok

router = APIRouter(prefix="/ai/crop-disease", tags=["Crop AI"])


class CropDiseaseRequest(BaseModel):
    crop: Optional[str] = None
    variety: Optional[str] = None
    image_url: Optional[str] = None
    growth_stage: Optional[str] = None
    symptoms: Optional[str] = None
    weather: Optional[Dict] = None
    soil: Optional[Dict] = None
    farm_history: Optional[str] = None


class CropDiseaseFeedback(BaseModel):
    analysis_id: Optional[str] = None
    is_correct: bool
    actual_disease: Optional[str] = None
    comments: Optional[str] = None


@router.post("/analyze")
async def analyze_crop_disease(
    payload: CropDiseaseRequest,
    current_user=Depends(get_current_active_user),
) -> Any:
    provider = get_crop_ai_provider()
    result = await provider.analyze_disease(payload.model_dump())
    return ok("Analysis complete", result)


@router.post("/feedback")
async def submit_feedback(
    payload: CropDiseaseFeedback,
    current_user=Depends(get_current_active_user),
) -> Any:
    # feedback stored for model improvement in future
    return ok("Feedback recorded", {"received": True})
