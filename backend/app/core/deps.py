"""
AgriNova — FastAPI Dependencies
Provides reusable Depends() callables for:
  - get_current_user      — validates JWT, returns User
  - get_current_active_user
  - require_role(roles)   — role-based access control
"""

from typing import Annotated
from uuid import UUID

from fastapi import Depends
from fastapi.security import OAuth2PasswordBearer
from jose import JWTError
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.database import get_db
from app.core.exceptions import ForbiddenException, UnauthorizedException
from app.core.security import decode_token

oauth2_scheme = OAuth2PasswordBearer(tokenUrl="/api/v1/auth/login")


async def get_current_user(
    token: Annotated[str, Depends(oauth2_scheme)],
    db: Annotated[AsyncSession, Depends(get_db)],
):
    from app.crud.user import crud_user

    try:
        payload = decode_token(token)
        user_id: str = payload.get("sub")
        token_type: str = payload.get("type", "")
        if not user_id or token_type != "access":
            raise UnauthorizedException("Invalid token")
    except JWTError:
        raise UnauthorizedException("Invalid or expired token")

    user = await crud_user.get(db, UUID(user_id))
    if user is None:
        raise UnauthorizedException("User not found")
    return user


async def get_current_active_user(
    current_user=Depends(get_current_user),
):
    if not current_user.is_active:
        raise ForbiddenException("Account is inactive")
    return current_user


def require_role(*roles: str):
    """Return a dependency that enforces one of the given roles."""

    async def _check(current_user=Depends(get_current_active_user)):
        if current_user.role not in roles:
            raise ForbiddenException(
                f"Access requires role: {', '.join(roles)}"
            )
        return current_user

    return _check
