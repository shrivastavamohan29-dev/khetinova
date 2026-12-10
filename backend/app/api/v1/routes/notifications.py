"""
AgriNova — Notifications Routes (Phase 14)
GET   /notifications
PATCH /notifications/{id}/read
"""

from typing import Annotated, Any
from uuid import UUID

from fastapi import APIRouter, Depends, Query
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.database import get_db
from app.core.deps import get_current_active_user
from app.core.exceptions import NotFoundException
from app.models.notification import Notification
from app.utils.response import ok

router = APIRouter(prefix="/notifications", tags=["Notifications"])


@router.get("")
async def list_notifications(
    current_user=Depends(get_current_active_user),
    db: Annotated[AsyncSession, Depends(get_db)] = None,
    unread_only: bool = Query(False),
    skip: int = 0, limit: int = 50,
) -> Any:
    q = select(Notification).where(Notification.user_id == current_user.id)
    if unread_only:
        q = q.where(~Notification.is_read)
    q = q.order_by(Notification.created_at.desc()).offset(skip).limit(limit)
    r = await db.execute(q)
    notifs = r.scalars().all()
    return ok("Notifications", [{"id": str(n.id), "title": n.title, "message": n.message, "type": n.notification_type, "is_read": n.is_read, "created_at": str(n.created_at)} for n in notifs])


@router.patch("/{notification_id}/read")
async def mark_read(
    notification_id: UUID,
    current_user=Depends(get_current_active_user),
    db: Annotated[AsyncSession, Depends(get_db)] = None,
) -> Any:
    notif = await db.get(Notification, notification_id)
    if not notif or notif.user_id != current_user.id:
        raise NotFoundException("Notification not found")
    notif.is_read = True
    await db.commit()
    return ok("Notification marked as read")
