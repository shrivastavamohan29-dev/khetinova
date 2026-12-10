"""
AgriNova — Farmer Crop Selling Routes (Phase 10)
POST   /sell-crop/listings
GET    /sell-crop/listings
GET    /sell-crop/listings/{id}
PUT    /sell-crop/listings/{id}
DELETE /sell-crop/listings/{id}
"""

from typing import Annotated, Any
from uuid import UUID

from fastapi import APIRouter, Depends, Query
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.database import get_db
from app.core.deps import get_current_active_user
from app.core.exceptions import NotFoundException
from app.models.marketplace import CropListing
from app.utils.response import created, ok

router = APIRouter(prefix="/sell-crop", tags=["Crop Selling"])


def _listing_dict(listing: CropListing) -> dict:
    return {
        "id": str(listing.id), "seller_id": str(listing.seller_id),
        "crop_id": str(listing.crop_id) if listing.crop_id else None,
        "variety": listing.variety, "quantity": float(listing.quantity),
        "unit": listing.unit, "expected_price": float(listing.expected_price),
        "location": listing.location, "harvest_date": str(listing.harvest_date) if listing.harvest_date else None,
        "quality": listing.quality, "status": listing.status,
    }


@router.post("/listings", status_code=201)
async def create_listing(
    payload: dict,
    current_user=Depends(get_current_active_user),
    db: Annotated[AsyncSession, Depends(get_db)] = None,
) -> Any:
    allowed = {"crop_id", "variety", "quantity", "unit", "expected_price", "location", "harvest_date", "quality", "description"}
    data = {k: v for k, v in payload.items() if k in allowed}
    listing = CropListing(seller_id=current_user.id, **data)
    db.add(listing)
    await db.flush()
    await db.refresh(listing)
    await db.commit()
    return created("Listing created", _listing_dict(listing))


@router.get("/listings")
async def list_listings(
    db: Annotated[AsyncSession, Depends(get_db)],
    status: str = Query(None),
    crop_id: UUID = Query(None),
    skip: int = 0, limit: int = 50,
) -> Any:
    q = select(CropListing)
    if status:
        q = q.where(CropListing.status == status)
    if crop_id:
        q = q.where(CropListing.crop_id == crop_id)
    r = await db.execute(q.offset(skip).limit(limit))
    return ok("Listings", [_listing_dict(item) for item in r.scalars().all()])


@router.get("/listings/{listing_id}")
async def get_listing(listing_id: UUID, db: Annotated[AsyncSession, Depends(get_db)]) -> Any:
    listing = await db.get(CropListing, listing_id)
    if not listing:
        raise NotFoundException("Listing not found")
    return ok("Listing", _listing_dict(listing))


@router.put("/listings/{listing_id}")
async def update_listing(
    listing_id: UUID, payload: dict,
    current_user=Depends(get_current_active_user),
    db: Annotated[AsyncSession, Depends(get_db)] = None,
) -> Any:
    listing = await db.get(CropListing, listing_id)
    if not listing or listing.seller_id != current_user.id:
        raise NotFoundException("Listing not found")
    for k, v in payload.items():
        if hasattr(listing, k) and k not in ("id", "seller_id"):
            setattr(listing, k, v)
    await db.commit()
    return ok("Listing updated", _listing_dict(listing))


@router.delete("/listings/{listing_id}", status_code=204)
async def delete_listing(
    listing_id: UUID,
    current_user=Depends(get_current_active_user),
    db: Annotated[AsyncSession, Depends(get_db)] = None,
) -> None:
    listing = await db.get(CropListing, listing_id)
    if not listing or listing.seller_id != current_user.id:
        raise NotFoundException("Listing not found")
    await db.delete(listing)
    await db.commit()
