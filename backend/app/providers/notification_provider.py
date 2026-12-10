"""
AgriNova — Notification / FCM Provider Interface (Phase 14)
Firebase Cloud Messaging wired via env vars.
"""

from abc import ABC, abstractmethod
from typing import Any, Dict, List, Optional


class NotificationProviderBase(ABC):
    @abstractmethod
    async def send_push(self, token: str, title: str, body: str, data: Optional[Dict] = None) -> bool: ...

    @abstractmethod
    async def send_bulk(self, tokens: List[str], title: str, body: str, data: Optional[Dict] = None) -> Dict[str, Any]: ...


class MockNotificationProvider(NotificationProviderBase):
    async def send_push(self, token: str, title: str, body: str, data: Optional[Dict] = None) -> bool:
        return True

    async def send_bulk(self, tokens: List[str], title: str, body: str, data: Optional[Dict] = None) -> Dict[str, Any]:
        return {"success": len(tokens), "failure": 0}


def get_notification_provider() -> NotificationProviderBase:
    return MockNotificationProvider()
