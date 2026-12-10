"""
AgriNova — Uniform API response helpers
"""

from typing import Any


def ok(message: str, data: Any = None) -> dict:
    return {"success": True, "message": message, "data": data if data is not None else {}}


def created(message: str, data: Any = None) -> dict:
    return {"success": True, "message": message, "data": data if data is not None else {}}
