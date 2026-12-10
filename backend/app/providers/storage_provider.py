"""
AgriNova — File Storage Provider Interface (Phase 15)
Firebase Storage / cloud storage connected via env vars.
"""

from abc import ABC, abstractmethod
import os
import uuid

ALLOWED_IMAGE_EXTENSIONS = {".jpg", ".jpeg", ".png", ".webp"}
MAX_IMAGE_SIZE_MB = 10
MAX_IMAGE_BYTES = MAX_IMAGE_SIZE_MB * 1024 * 1024


class StorageProviderBase(ABC):
    @abstractmethod
    async def upload_image(self, file_bytes: bytes, filename: str, folder: str) -> str: ...

    @abstractmethod
    async def delete_file(self, url: str) -> bool: ...


class LocalStorageProvider(StorageProviderBase):
    """Saves files to uploads/ directory for development."""

    def __init__(self, base_path: str = "uploads"):
        self.base_path = base_path

    async def upload_image(self, file_bytes: bytes, filename: str, folder: str) -> str:
        folder_path = os.path.join(self.base_path, folder)
        os.makedirs(folder_path, exist_ok=True)
        ext = os.path.splitext(filename)[1].lower()
        safe_name = f"{uuid.uuid4()}{ext}"
        file_path = os.path.join(folder_path, safe_name)
        with open(file_path, "wb") as f:
            f.write(file_bytes)
        return f"/{self.base_path}/{folder}/{safe_name}"

    async def delete_file(self, url: str) -> bool:
        path = url.lstrip("/")
        if os.path.exists(path):
            os.remove(path)
            return True
        return False


def validate_image(filename: str, file_size: int) -> None:
    from app.core.exceptions import BadRequestException
    ext = os.path.splitext(filename)[1].lower()
    if ext not in ALLOWED_IMAGE_EXTENSIONS:
        raise BadRequestException(f"File type not allowed. Allowed: {ALLOWED_IMAGE_EXTENSIONS}")
    if file_size > MAX_IMAGE_BYTES:
        raise BadRequestException(f"File too large. Maximum size: {MAX_IMAGE_SIZE_MB}MB")


def get_storage_provider() -> StorageProviderBase:
    # Future: Firebase, S3, GCS
    return LocalStorageProvider()
