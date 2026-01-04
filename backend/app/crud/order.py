# File: backend/app/crud/order.py
"""
CRUD and business logic for Orders and Cart
Handles:
- Cart simulation (not persisted, based on user)
- Checkout: create order_bill + order_items + reduce stock
- Get user orders and details
"""
from sqlalchemy.orm import Session
from sqlalchemy import func
from typing import List, Dict
from app.schemas.user import (
    OrderBill as OrderBillDB,
    OrderItem as OrderItemDB,
    Product as ProductDB
)
from app.crud.product import update_stock, get_by_id as get_product_by_id
from fastapi import HTTPException

from app.crud.category import get_name_by_id

# In-memory cart simulation per user (for demo). In production, use Redis or DB table.
# Key: account_id, Value: dict[product_id: quantity]
_fake_cart: Dict[int, Dict[int, int]] = {}

def get_cart(db: Session, account_id: int) -> dict:
    """Get current cart for user with product details"""
    cart = _fake_cart.get(account_id, {})
    items = []
    total_amount = 0
    total_items = 0

    for product_id, quantity in cart.items():
        product = get_product_by_id(db, product_id)
        if not product:
            cart.pop(product_id, None)
            continue

        # Convert Product DB object to dict (Pydantic-safe)
        product_dict = {
            "product_id": product.product_id,
            "product_name": product.product_name,
            "product_description": product.product_description,
            "price": product.price,
            "stock_quantity": product.stock_quantity,
            "image_url": product.image_url,
            "category_id": product.category_id,
            "category_name": get_name_by_id(db, product.category_id),
        }

        subtotal = product.price * quantity
        items.append({
            "product": product_dict,
            "quantity": quantity,
            "subtotal": subtotal
        })
        total_amount += subtotal
        total_items += quantity

    return {
        "items": items,
        "total_items": total_items,
        "total_amount": total_amount
    }

def add_to_cart(account_id: int, product_id: int, quantity: int = 1):
    """Add or update item in cart"""
    if quantity <= 0:
        raise ValueError("Quantity must be positive")
    cart = _fake_cart.setdefault(account_id, {})
    cart[product_id] = cart.get(product_id, 0) + quantity

def update_cart_item(account_id: int, product_id: int, quantity: int):
    """Set exact quantity (0 to remove)"""
    if quantity < 0:
        raise ValueError("Quantity cannot be negative")
    cart = _fake_cart.get(account_id, {})
    if quantity == 0:
        cart.pop(product_id, None)
    else:
        cart[product_id] = quantity
    if not cart:
        _fake_cart.pop(account_id, None)

def clear_cart(account_id: int):
    _fake_cart.pop(account_id, None)

def checkout(db: Session, account_id: int) -> OrderBillDB:
    cart_data = get_cart(db, account_id)
    if not cart_data["items"]:
        raise ValueError("Cart is empty")

    order = OrderBillDB(
        account_id=account_id,
        is_purchased=True,
        created_at=func.now()
    )
    db.add(order)
    db.flush()

    total_amount = 0
    for item in cart_data["items"]:
        product = item["product"]  # ← Now a dict
        qty = item["quantity"]

        # Re-fetch real Product DB object for stock check
        db_product = get_product_by_id(db, product["product_id"])
        if not db_product or db_product.stock_quantity < qty:
            raise ValueError(f"Insufficient stock for {product['product_name']}")

        order_item = OrderItemDB(
            order_id=order.order_id,
            product_id=product["product_id"],
            quantity=qty
        )
        db.add(order_item)

        # Reduce stock using real DB object
        update_stock(db, product["product_id"], qty, is_plus=False)

        total_amount += item["subtotal"]

    db.commit()
    clear_cart(account_id)
    return order

def get_orders_for_user(db: Session, account_id: int) -> List[Dict]:
    """Get list of user's orders (summary)"""
    orders = (
        db.query(OrderBillDB)
        .filter(OrderBillDB.account_id == account_id)
        .order_by(OrderBillDB.created_at.desc())
        .all()
    )

    result = []
    for order in orders:
        item_count = db.query(func.count(OrderItemDB.order_detail_id)).filter(OrderItemDB.order_id == order.order_id).scalar()
        total = (
            db.query(func.sum(OrderItemDB.quantity * ProductDB.price))
            .join(ProductDB, ProductDB.product_id == OrderItemDB.product_id)
            .filter(OrderItemDB.order_id == order.order_id)
            .scalar() or 0
        )
        result.append({
            "order_id": order.order_id,
            "created_at": order.created_at,
            "is_purchased": order.is_purchased,
            "total_amount": total,
            "item_count": item_count
        })
    return result

def get_order_details(db: Session, order_id: int, account_id: int) -> Dict:
    """Get full order details (for history page)"""
    order = db.query(OrderBillDB).filter(
        OrderBillDB.order_id == order_id,
        OrderBillDB.account_id == account_id
    ).first()
    if not order:
        raise ValueError("Order not found")

    items = (
        db.query(OrderItemDB, ProductDB)
        .join(ProductDB, ProductDB.product_id == OrderItemDB.product_id)
        .filter(OrderItemDB.order_id == order_id)
        .all()
    )

    order_items = []
    total = 0
    for oi, prod in items:
        subtotal = oi.quantity * prod.price
        order_items.append({
            "product_id": prod.product_id,
            "product_name": prod.product_name,
            "quantity": oi.quantity,
            "price": prod.price,
            "subtotal": subtotal
        })
        total += subtotal

    return {
        "order_id": order.order_id,
        "created_at": order.created_at,
        "is_purchased": order.is_purchased,
        "total_amount": total,
        "items": order_items
    }