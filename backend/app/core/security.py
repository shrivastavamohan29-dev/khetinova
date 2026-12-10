"""
AgriNova — Security Utilities
Provides:
  - Password hashing / verification (bcrypt via passlib)
  - JWT access token creation & decoding
  - Refresh token creation
Ready for Phase 2 (Authentication) — only utilities live here,
no routes or models.
"""

from datetime import datetime, timedelta, timezone
from typing import Any

from jose import jwt
import bcrypt

from app.core.config import settings

# ------------------------------------------------------------------
# Password hashing (Direct bcrypt to avoid passlib bug on bcrypt >= 4.1.0)
# ------------------------------------------------------------------
def hash_password(plain_password: str) -> str:
    """Return bcrypt hash of the given plain-text password."""
    pwd_bytes = plain_password.encode("utf-8")[:72]
    salt = bcrypt.gensalt()
    return bcrypt.hashpw(pwd_bytes, salt).decode("utf-8")


def verify_password(plain_password: str, hashed_password: str) -> bool:
    """Return True if plain_password matches the stored hash."""
    try:
        pwd_bytes = plain_password.encode("utf-8")[:72]
        hash_bytes = hashed_password.encode("utf-8")
        return bcrypt.checkpw(pwd_bytes, hash_bytes)
    except Exception:
        return False


# ------------------------------------------------------------------
# JWT helpers
# ------------------------------------------------------------------
_ALGORITHM = settings.JWT_ALGORITHM
_SECRET = settings.JWT_SECRET_KEY


def create_access_token(
    subject: str | int,
    extra_claims: dict[str, Any] | None = None,
) -> str:
    """
    Create a signed JWT access token.

    Args:
        subject: Typically the user's ID or unique identifier.
        extra_claims: Optional additional claims to embed.

    Returns:
        Encoded JWT string.
    """
    expire = datetime.now(timezone.utc) + timedelta(minutes=settings.ACCESS_TOKEN_EXPIRE_MINUTES)
    payload: dict[str, Any] = {
        "sub": str(subject),
        "exp": expire,
        "iat": datetime.now(timezone.utc),
        "type": "access",
    }
    if extra_claims:
        payload.update(extra_claims)
    return jwt.encode(payload, _SECRET, algorithm=_ALGORITHM)


def create_refresh_token(subject: str | int) -> str:
    """
    Create a signed JWT refresh token with longer expiry.

    Args:
        subject: Typically the user's ID or unique identifier.

    Returns:
        Encoded JWT string.
    """
    expire = datetime.now(timezone.utc) + timedelta(days=settings.REFRESH_TOKEN_EXPIRE_DAYS)
    payload: dict[str, Any] = {
        "sub": str(subject),
        "exp": expire,
        "iat": datetime.now(timezone.utc),
        "type": "refresh",
    }
    return jwt.encode(payload, _SECRET, algorithm=_ALGORITHM)


def decode_token(token: str) -> dict[str, Any]:
    """
    Decode and validate a JWT token.

    Returns:
        Decoded payload dict.

    Raises:
        JWTError: If token is invalid or expired.
    """
    return jwt.decode(token, _SECRET, algorithms=[_ALGORITHM])
