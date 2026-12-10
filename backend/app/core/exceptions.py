"""
AgriNova — Custom Exceptions & Global Exception Handlers
Provides:
  - AgriNovaException base class
  - Domain-specific exceptions (NotFound, Forbidden, etc.)
  - register_exception_handlers() — call once in main.py

All API error responses follow the consistent shape:
    {
        "success": false,
        "message": "...",
        "error_code": "...",
        "details": {}   # optional, omitted in production
    }
Internal stack traces are NEVER exposed to API consumers.
"""

from __future__ import annotations

import logging
from typing import Any

from fastapi import FastAPI, Request, status
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse
from starlette.exceptions import HTTPException as StarletteHTTPException

logger = logging.getLogger(__name__)


# ======================================================================
# Base exception
# ======================================================================


class AgriNovaException(Exception):
    """Base class for all AgriNova domain exceptions."""

    def __init__(
        self,
        message: str,
        error_code: str = "AGRINOVA_ERROR",
        status_code: int = status.HTTP_500_INTERNAL_SERVER_ERROR,
        details: dict[str, Any] | None = None,
    ) -> None:
        self.message = message
        self.error_code = error_code
        self.status_code = status_code
        self.details = details or {}
        super().__init__(message)


# ======================================================================
# Domain exceptions
# ======================================================================


class NotFoundException(AgriNovaException):
    def __init__(self, message: str = "Resource not found", details: dict | None = None):
        super().__init__(
            message=message,
            error_code="NOT_FOUND",
            status_code=status.HTTP_404_NOT_FOUND,
            details=details,
        )


class UnauthorizedException(AgriNovaException):
    def __init__(self, message: str = "Authentication required", details: dict | None = None):
        super().__init__(
            message=message,
            error_code="UNAUTHORIZED",
            status_code=status.HTTP_401_UNAUTHORIZED,
            details=details,
        )


class ForbiddenException(AgriNovaException):
    def __init__(self, message: str = "Access denied", details: dict | None = None):
        super().__init__(
            message=message,
            error_code="FORBIDDEN",
            status_code=status.HTTP_403_FORBIDDEN,
            details=details,
        )


class ConflictException(AgriNovaException):
    def __init__(self, message: str = "Resource already exists", details: dict | None = None):
        super().__init__(
            message=message,
            error_code="CONFLICT",
            status_code=status.HTTP_409_CONFLICT,
            details=details,
        )


class BadRequestException(AgriNovaException):
    def __init__(self, message: str = "Bad request", details: dict | None = None):
        super().__init__(
            message=message,
            error_code="BAD_REQUEST",
            status_code=status.HTTP_400_BAD_REQUEST,
            details=details,
        )


class ServiceUnavailableException(AgriNovaException):
    def __init__(
        self, message: str = "Service temporarily unavailable", details: dict | None = None
    ):
        super().__init__(
            message=message,
            error_code="SERVICE_UNAVAILABLE",
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            details=details,
        )


# ======================================================================
# Response builder
# ======================================================================


def _error_response(
    status_code: int,
    message: str,
    error_code: str,
    details: dict[str, Any] | None = None,
) -> JSONResponse:
    body: dict[str, Any] = {
        "success": False,
        "message": message,
        "error_code": error_code,
    }
    if details:
        body["details"] = details
    return JSONResponse(status_code=status_code, content=body)


# ======================================================================
# Handlers
# ======================================================================


async def _agrinova_exception_handler(request: Request, exc: AgriNovaException) -> JSONResponse:
    logger.warning(
        "AgriNovaException | %s | %s | path=%s",
        exc.error_code,
        exc.message,
        request.url.path,
    )
    return _error_response(
        status_code=exc.status_code,
        message=exc.message,
        error_code=exc.error_code,
        details=exc.details or None,
    )


async def _http_exception_handler(request: Request, exc: StarletteHTTPException) -> JSONResponse:
    logger.warning(
        "HTTPException | status=%s | path=%s | detail=%s",
        exc.status_code,
        request.url.path,
        exc.detail,
    )
    return _error_response(
        status_code=exc.status_code,
        message=str(exc.detail),
        error_code="HTTP_ERROR",
    )


async def _validation_exception_handler(
    request: Request, exc: RequestValidationError
) -> JSONResponse:
    logger.warning(
        "ValidationError | path=%s | errors=%s",
        request.url.path,
        exc.errors(),
    )
    # Summarise validation errors without exposing internals
    field_errors = [
        {"field": ".".join(str(loc) for loc in e["loc"]), "message": e["msg"]}
        for e in exc.errors()
    ]
    return _error_response(
        status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
        message="Request validation failed",
        error_code="VALIDATION_ERROR",
        details={"fields": field_errors},
    )


async def _unhandled_exception_handler(request: Request, exc: Exception) -> JSONResponse:
    logger.exception(
        "Unhandled exception | path=%s | %s",
        request.url.path,
        str(exc),
    )
    # Never expose internal details to the client
    return _error_response(
        status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
        message="An unexpected error occurred. Please try again later.",
        error_code="INTERNAL_SERVER_ERROR",
    )


# ======================================================================
# Registration
# ======================================================================


def register_exception_handlers(app: FastAPI) -> None:
    """
    Attach all exception handlers to the FastAPI app.
    Call this once during application startup in main.py.
    """
    app.add_exception_handler(AgriNovaException, _agrinova_exception_handler)  # type: ignore[arg-type]
    app.add_exception_handler(StarletteHTTPException, _http_exception_handler)  # type: ignore[arg-type]
    app.add_exception_handler(RequestValidationError, _validation_exception_handler)  # type: ignore[arg-type]
    app.add_exception_handler(Exception, _unhandled_exception_handler)  # type: ignore[arg-type]
