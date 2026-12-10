"""
AgriNova — Education & Schemes Routes (Phase 12)
"""

from typing import Annotated, Any
from uuid import UUID

from fastapi import APIRouter, Depends, Query
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.database import get_db
from app.core.exceptions import NotFoundException
from app.models.education import Course, EducationCategory, GovernmentScheme, Lesson
from app.utils.response import ok

router = APIRouter(prefix="/education", tags=["Education"])


@router.get("/categories")
async def list_categories(db: Annotated[AsyncSession, Depends(get_db)]) -> Any:
    r = await db.execute(select(EducationCategory).where(EducationCategory.is_active))
    return ok("Categories", [{"id": str(c.id), "name": c.name, "description": c.description} for c in r.scalars().all()])


@router.get("/courses")
async def list_courses(
    db: Annotated[AsyncSession, Depends(get_db)],
    category_id: UUID = Query(None), language: str = Query(None), skip: int = 0, limit: int = 50,
) -> Any:
    q = select(Course).where(Course.is_active)
    if category_id:
        q = q.where(Course.category_id == category_id)
    if language:
        q = q.where(Course.language == language)
    r = await db.execute(q.offset(skip).limit(limit))
    return ok("Courses", [{"id": str(c.id), "title": c.title, "description": c.description, "difficulty": c.difficulty, "language": c.language} for c in r.scalars().all()])


@router.get("/courses/{course_id}")
async def get_course(course_id: UUID, db: Annotated[AsyncSession, Depends(get_db)]) -> Any:
    course = await db.get(Course, course_id)
    if not course:
        raise NotFoundException("Course not found")
    return ok("Course", {"id": str(course.id), "title": course.title, "description": course.description, "lessons": [{"id": str(lesson.id), "title": lesson.title, "order_index": lesson.order_index} for lesson in course.lessons]})


@router.get("/lessons/{lesson_id}")
async def get_lesson(lesson_id: UUID, db: Annotated[AsyncSession, Depends(get_db)]) -> Any:
    lesson = await db.get(Lesson, lesson_id)
    if not lesson:
        raise NotFoundException("Lesson not found")
    return ok("Lesson", {"id": str(lesson.id), "title": lesson.title, "content": lesson.content, "video_url": lesson.video_url, "duration_minutes": lesson.duration_minutes})


# ── Schemes router ──────────────────────────────────────────────
schemes_router = APIRouter(prefix="/schemes", tags=["Government Schemes"])


@schemes_router.get("")
async def list_schemes(
    db: Annotated[AsyncSession, Depends(get_db)],
    state: str = Query(None), category: str = Query(None),
    is_central: bool = Query(None), skip: int = 0, limit: int = 50,
) -> Any:
    q = select(GovernmentScheme).where(GovernmentScheme.is_active)
    if state:
        q = q.where(GovernmentScheme.state == state)
    if category:
        q = q.where(GovernmentScheme.category == category)
    if is_central is not None:
        q = q.where(GovernmentScheme.is_central == is_central)
    r = await db.execute(q.offset(skip).limit(limit))
    return ok("Schemes", [{"id": str(s.id), "name": s.name, "state": s.state, "category": s.category, "eligibility": s.eligibility, "official_url": s.official_url} for s in r.scalars().all()])


@schemes_router.get("/{scheme_id}")
async def get_scheme(scheme_id: UUID, db: Annotated[AsyncSession, Depends(get_db)]) -> Any:
    scheme = await db.get(GovernmentScheme, scheme_id)
    if not scheme:
        raise NotFoundException("Scheme not found")
    return ok("Scheme", {"id": str(scheme.id), "name": scheme.name, "description": scheme.description, "eligibility": scheme.eligibility, "benefits": scheme.benefits, "application_process": scheme.application_process, "official_url": scheme.official_url})
