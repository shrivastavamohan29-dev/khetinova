"""
AgriNova — Retailer Dashboard Routes
GET  /retailer/dashboard      — retailer summary stats
GET  /retailer/products       — retailer's own products
POST /retailer/products       — add product
PUT  /retailer/products/{id}  — update product
GET  /retailer/orders         — retailer's orders
PUT  /retailer/orders/{id}    — update order status
GET  /retailer/analytics      — basic analytics
"""

from typing import Annotated, Any
from uuid import UUID

from fastapi import APIRouter, Depends
from pydantic import BaseModel, Field
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.database import get_db
from app.core.deps import get_current_active_user
from app.core.exceptions import ForbiddenException, NotFoundException
from app.models.marketplace import Order, OrderItem, Product
from app.utils.response import created, ok

router = APIRouter(prefix="/retailer", tags=["Retailer"])


def _require_retailer(current_user=Depends(get_current_active_user)):
    if current_user.role not in ("retailer", "admin"):
        raise ForbiddenException("Retailer access required")
    return current_user


# ── Dashboard Summary ────────────────────────────────────────────────────────

@router.get("/dashboard")
async def retailer_dashboard(
    db: Annotated[AsyncSession, Depends(get_db)],
    current_user=Depends(_require_retailer),
) -> Any:
    """Returns retailer dashboard summary."""
    # Product count
    product_result = await db.execute(
        select(Product).where(Product.seller_id == current_user.id)
    )
    products = product_result.scalars().all()

    # Order count (via OrderItems that belong to this seller's products)
    order_result = await db.execute(
        select(OrderItem).where(OrderItem.seller_id == current_user.id)
    )
    order_items = order_result.scalars().all()
    # Get unique orders
    order_ids = {oi.order_id for oi in order_items}

    # New/pending orders
    pending_result = await db.execute(
        select(Order).where(Order.id.in_(order_ids), Order.status == "pending")
    )
    new_orders = pending_result.scalars().all()

    return ok(
        "Retailer dashboard summary",
        {
            "total_products": len(products),
            "total_orders": len(order_ids),
            "new_orders": len(new_orders),
            "shop_name": getattr(current_user.retailer_profile, "shop_name", None) or f"{current_user.name}'s Agri Shop",
        },
    )


# ── Products ─────────────────────────────────────────────────────────────────

@router.get("/products")
async def get_retailer_products(
    db: Annotated[AsyncSession, Depends(get_db)],
    current_user=Depends(_require_retailer),
) -> Any:
    result = await db.execute(
        select(Product).where(Product.seller_id == current_user.id)
    )
    products = result.scalars().all()
    return ok("Retailer products", [
        {
            "id": str(p.id),
            "name": p.name,
            "price": float(p.price),
            "stock_quantity": p.stock_quantity,
            "is_available": p.is_available,
            "category_id": str(p.category_id) if p.category_id else None,
        }
        for p in products
    ])


class ProductCreate(BaseModel):
    name: str = Field(..., min_length=2)
    description: str = ""
    price: float = Field(..., gt=0)
    stock_quantity: int = Field(0, ge=0)
    unit: str = "unit"
    category_id: UUID | None = None


@router.post("/products", status_code=201)
async def create_retailer_product(
    payload: ProductCreate,
    db: Annotated[AsyncSession, Depends(get_db)],
    current_user=Depends(_require_retailer),
) -> Any:
    product = Product(
        name=payload.name,
        description=payload.description,
        price=payload.price,
        stock_quantity=payload.stock_quantity,
        unit=payload.unit,
        category_id=payload.category_id,
        seller_id=current_user.id,
        is_available=True,
    )
    db.add(product)
    await db.commit()
    await db.refresh(product)
    return created("Product created", {"id": str(product.id), "name": product.name})


class ProductUpdate(BaseModel):
    name: str | None = None
    description: str | None = None
    price: float | None = None
    stock_quantity: int | None = None
    is_available: bool | None = None


@router.put("/products/{product_id}")
async def update_retailer_product(
    product_id: UUID,
    payload: ProductUpdate,
    db: Annotated[AsyncSession, Depends(get_db)],
    current_user=Depends(_require_retailer),
) -> Any:
    result = await db.execute(
        select(Product).where(Product.id == product_id, Product.seller_id == current_user.id)
    )
    product = result.scalar_one_or_none()
    if not product:
        raise NotFoundException("Product not found or not owned by this retailer")

    for field, value in payload.model_dump(exclude_none=True).items():
        setattr(product, field, value)

    await db.commit()
    await db.refresh(product)
    return ok("Product updated", {"id": str(product.id)})


# ── Orders ────────────────────────────────────────────────────────────────────

@router.get("/orders")
async def get_retailer_orders(
    db: Annotated[AsyncSession, Depends(get_db)],
    current_user=Depends(_require_retailer),
) -> Any:
    result = await db.execute(
        select(OrderItem).where(OrderItem.seller_id == current_user.id)
    )
    items = result.scalars().all()
    order_ids = list({oi.order_id for oi in items})

    if not order_ids:
        return ok("Retailer orders", [])

    orders_result = await db.execute(
        select(Order).where(Order.id.in_(order_ids))
    )
    orders = orders_result.scalars().all()
    return ok("Retailer orders", [
        {
            "id": str(o.id),
            "buyer_id": str(o.buyer_id),
            "status": o.status,
            "total_amount": float(o.total_amount),
        }
        for o in orders
    ])


class OrderStatusUpdate(BaseModel):
    status: str = Field(..., pattern="^(pending|confirmed|preparing|packed|shipped|delivered|cancelled)$")


@router.put("/orders/{order_id}")
async def update_order_status(
    order_id: UUID,
    payload: OrderStatusUpdate,
    db: Annotated[AsyncSession, Depends(get_db)],
    current_user=Depends(_require_retailer),
) -> Any:
    result = await db.execute(
        select(Order).where(Order.id == order_id)
    )
    order = result.scalar_one_or_none()
    if not order:
        raise NotFoundException("Order not found")

    # Verify this retailer has items in this order
    item_result = await db.execute(
        select(OrderItem).where(OrderItem.order_id == order_id, OrderItem.seller_id == current_user.id)
    )
    if not item_result.scalar_one_or_none():
        raise ForbiddenException("This order does not belong to your shop")

    order.status = payload.status
    await db.commit()
    return ok("Order status updated", {"id": str(order.id), "status": order.status})


# ── Analytics ─────────────────────────────────────────────────────────────────

@router.get("/analytics")
async def retailer_analytics(
    db: Annotated[AsyncSession, Depends(get_db)],
    current_user=Depends(_require_retailer),
) -> Any:
    """Basic analytics summary for the retailer."""
    order_result = await db.execute(
        select(OrderItem).where(OrderItem.seller_id == current_user.id)
    )
    items = order_result.scalars().all()
    order_ids_set = {oi.order_id for oi in items}

    if not order_ids_set:
        return ok("Retailer analytics", {"total_orders": 0, "completed_orders": 0, "total_revenue": 0.0})

    orders_result = await db.execute(
        select(Order).where(Order.id.in_(order_ids_set))
    )
    orders = orders_result.scalars().all()
    delivered = [o for o in orders if o.status == "delivered"]
    total_revenue = sum(float(o.total_amount) for o in delivered)

    return ok(
        "Retailer analytics",
        {
            "total_orders": len(orders),
            "completed_orders": len(delivered),
            "total_revenue": total_revenue,
            "note": "Advanced analytics with date-range filtering coming in next phase.",
        },
    )
