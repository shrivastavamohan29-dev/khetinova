"""
AgriNova — Structured Logging
Configures Python's standard logging with JSON output in production
and human-readable output in development.
Call setup_logging() once at application startup (in main.py).
"""

import logging
import sys

from app.core.config import settings

# ------------------------------------------------------------------
# Log level mapping
# ------------------------------------------------------------------
_LOG_LEVELS: dict[str, int] = {
    "debug": logging.DEBUG,
    "info": logging.INFO,
    "warning": logging.WARNING,
    "error": logging.ERROR,
    "critical": logging.CRITICAL,
}


def setup_logging(log_level: str = "info") -> None:
    """
    Configure root logger.

    In development: coloured, human-readable format.
    In production:  JSON lines format via python-json-logger.

    Args:
        log_level: One of debug / info / warning / error / critical.
    """
    level = _LOG_LEVELS.get(log_level.lower(), logging.INFO)

    # Remove all existing handlers first to avoid duplicate output
    root_logger = logging.getLogger()
    root_logger.handlers.clear()

    handler = logging.StreamHandler(sys.stdout)

    if settings.is_production:
        try:
            from pythonjsonlogger import jsonlogger  # type: ignore

            formatter = jsonlogger.JsonFormatter(
                fmt="%(asctime)s %(name)s %(levelname)s %(message)s",
                datefmt="%Y-%m-%dT%H:%M:%S",
            )
        except ImportError:
            # Fallback if python-json-logger not installed yet
            formatter = logging.Formatter(
                fmt="%(asctime)s | %(levelname)-8s | %(name)s | %(message)s",
                datefmt="%Y-%m-%dT%H:%M:%S",
            )
    else:
        formatter = logging.Formatter(
            fmt="%(asctime)s | %(levelname)-8s | %(name)s | %(message)s",
            datefmt="%Y-%m-%d %H:%M:%S",
        )

    handler.setFormatter(formatter)
    root_logger.addHandler(handler)
    root_logger.setLevel(level)

    # Silence noisy third-party loggers
    logging.getLogger("sqlalchemy.engine").setLevel(
        logging.INFO if settings.DEBUG else logging.WARNING
    )
    logging.getLogger("uvicorn.access").setLevel(logging.INFO)
    logging.getLogger("httpx").setLevel(logging.WARNING)

    logging.getLogger(__name__).info(
        "Logging initialised — level=%s env=%s",
        log_level.upper(),
        settings.APP_ENV,
    )


def get_logger(name: str) -> logging.Logger:
    """Convenience wrapper — returns a named logger."""
    return logging.getLogger(name)
