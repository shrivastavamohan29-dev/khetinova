"""
AgriNova — Marketplace Routes (Phase 9)
Products, Cart, Orders
"""

from typing import Annotated, Any
from uuid import UUID

from fastapi import APIRouter, Depends, Query
from pydantic import BaseModel
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.database import get_db
from app.core.deps import get_current_active_user
from app.core.exceptions import NotFoundException
from app.models.marketplace import Cart, CartItem, Order, Product
from app.utils.response import created, ok

router = APIRouter(prefix="/marketplace", tags=["Marketplace"])


# ── Products ────────────────────────────────────────────────────

@router.get("/products")
async def list_products(
    db: Annotated[AsyncSession, Depends(get_db)],
    category_id: UUID = Query(None),
    search: str = Query(None),
    skip: int = 0, limit: int = 50,
) -> Any:
    q = select(Product).where(Product.is_active)
    if search:
        q = q.where(Product.name.ilike(f"%{search}%"))
    if category_id:
        q = q.where(Product.category_id == category_id)
    r = await db.execute(q.offset(skip).limit(limit))
    products = r.scalars().all()
    return ok("Products", [_product_dict(p) for p in products])


@router.post("/products", status_code=201)
async def create_product(
    payload: dict,
    current_user=Depends(get_current_active_user),
    db: Annotated[AsyncSession, Depends(get_db)] = None,
) -> Any:
    product = Product(seller_id=current_user.id, **{k: v for k, v in payload.items() if k in ("name", "description", "price", "unit", "stock_quantity", "category_id", "image_url")})
    db.add(product)
    await db.flush()
    await db.refresh(product)
    await db.commit()
    return created("Product created", _product_dict(product))


@router.get("/products/{product_id}")
async def get_product(product_id: UUID, db: Annotated[AsyncSession, Depends(get_db)]) -> Any:
    product = await db.get(Product, product_id)
    if not product:
        raise NotFoundException("Product not found")
    return ok("Product", _product_dict(product))


@router.put("/products/{product_id}")
async def update_product(
    product_id: UUID, payload: dict,
    current_user=Depends(get_current_active_user),
    db: Annotated[AsyncSession, Depends(get_db)] = None,
) -> Any:
    product = await db.get(Product, product_id)
    if not product or product.seller_id != current_user.id:
        raise NotFoundException("Product not found")
    for k, v in payload.items():
        if hasattr(product, k):
            setattr(product, k, v)
    await db.commit()
    return ok("Product updated", _product_dict(product))


@router.delete("/products/{product_id}", status_code=204)
async def delete_product(
    product_id: UUID,
    current_user=Depends(get_current_active_user),
    db: Annotated[AsyncSession, Depends(get_db)] = None,
) -> None:
    product = await db.get(Product, product_id)
    if not product or product.seller_id != current_user.id:
        raise NotFoundException("Product not found")
    await db.delete(product)
    await db.commit()


def _product_dict(p: Product) -> dict:
    return {"id": str(p.id), "name": p.name, "price": float(p.price), "unit": p.unit, "stock_quantity": p.stock_quantity, "seller_id": str(p.seller_id), "is_active": p.is_active}


# ── Cart ────────────────────────────────────────────────────────

class AddCartItem(BaseModel):
    product_id: UUID
    quantity: int = 1


@router.get("/cart")
async def get_cart(
    current_user=Depends(get_current_active_user),
    db: Annotated[AsyncSession, Depends(get_db)] = None,
) -> Any:
    r = await db.execute(select(Cart).where(Cart.user_id == current_user.id))
    cart = r.scalars().first()
    if not cart:
        return ok("Cart", {"items": [], "total": 0})
    items = [{"id": str(i.id), "product_id": str(i.product_id), "quantity": i.quantity} for i in cart.items]
    return ok("Cart", {"cart_id": str(cart.id), "items": items})


@router.post("/cart/items", status_code=201)
async def add_cart_item(
    payload: AddCartItem,
    current_user=Depends(get_current_active_user),
    db: Annotated[AsyncSession, Depends(get_db)] = None,
) -> Any:
    r = await db.execute(select(Cart).where(Cart.user_id == current_user.id))
    cart = r.scalars().first()
    if not cart:
        cart = Cart(user_id=current_user.id)
        db.add(cart)
        await db.flush()
    product = await db.get(Product, payload.product_id)
    if not product:
        raise NotFoundException("Product not found")
    item = CartItem(cart_id=cart.id, product_id=payload.product_id, quantity=payload.quantity)
    db.add(item)
    await db.commit()
    return created("Item added to cart", {"cart_id": str(cart.id)})


@router.delete("/cart/items/{item_id}", status_code=204)
async def remove_cart_item(
    item_id: UUID,
    current_user=Depends(get_current_active_user),
    db: Annotated[AsyncSession, Depends(get_db)] = None,
) -> None:
    item = await db.get(CartItem, item_id)
    if not item:
        raise NotFoundException("Cart item not found")
    await db.delete(item)
    await db.commit()


# ── Orders ──────────────────────────────────────────────────────

@router.post("/orders", status_code=201)
async def create_order(
    payload: dict,
    current_user=Depends(get_current_active_user),
    db: Annotated[AsyncSession, Depends(get_db)] = None,
) -> Any:
    order = Order(buyer_id=current_user.id, delivery_address=payload.get("delivery_address"), notes=payload.get("notes"))
    db.add(order)
    await db.flush()
    await db.commit()
    return created("Order placed", {"order_id": str(order.id), "status": order.status})


@router.get("/orders")
async def list_orders(
    current_user=Depends(get_current_active_user),
    db: Annotated[AsyncSession, Depends(get_db)] = None,
) -> Any:
    r = await db.execute(select(Order).where(Order.buyer_id == current_user.id))
    orders = r.scalars().all()
    return ok("Orders", [{"id": str(o.id), "status": o.status, "total_amount": float(o.total_amount), "payment_status": o.payment_status} for o in orders])


@router.get("/orders/{order_id}")
async def get_order(
    order_id: UUID,
    current_user=Depends(get_current_active_user),
    db: Annotated[AsyncSession, Depends(get_db)] = None,
) -> Any:
    order = await db.get(Order, order_id)
    if not order or order.buyer_id != current_user.id:
        raise NotFoundException("Order not found")
    return ok("Order", {"id": str(order.id), "status": order.status, "items": [{"id": str(i.id), "product_id": str(i.product_id), "quantity": i.quantity, "unit_price": float(i.unit_price)} for i in order.items]})
