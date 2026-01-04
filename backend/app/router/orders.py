# File: backend/app/router/orders.py
"""
ShopHub Orders Router - Fixed: Removed prefix from router
All endpoints now directly under /api/v1/cart/... and /api/v1/checkout
"""
from typing import List
from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.orm import Session
from app.database import get_db
from app.core.dependencies import get_current_user
from app.schemas.user import User
from app.crud.order import (
    add_to_cart, get_order_details, get_orders_for_user, update_cart_item, clear_cart,
    get_cart, checkout
)
from app.models.order import OrderHistoryResponse, OrderResponse

router = APIRouter(tags=["Orders & Cart"])  # ← No prefix here

@router.get("/cart")
def read_cart(current_user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    return get_cart(db, current_user.account_id)

@router.post("/cart/add")
def cart_add(
    product_id: int = Query(...),
    quantity: int = Query(1, ge=1),
    current_user: User = Depends(get_current_user)
):
    try:
        add_to_cart(current_user.account_id, product_id, quantity)
        return {"message": "Added to cart successfully"}
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))

@router.post("/cart/update")
def cart_update(
    product_id: int = Query(...),
    quantity: int = Query(..., ge=0),
    current_user: User = Depends(get_current_user)
):
    try:
        update_cart_item(current_user.account_id, product_id, quantity)
        return {"message": "Cart updated successfully"}
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))

@router.post("/cart/clear")
def cart_clear(current_user: User = Depends(get_current_user)):
    clear_cart(current_user.account_id)
    return {"message": "Cart cleared successfully"}

@router.post("/checkout")
def perform_checkout(current_user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    try:
        order = checkout(db, current_user.account_id)
        return {"message": "Checkout successful", "order_id": order.order_id}
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))

@router.get("/history", response_model=List[OrderHistoryResponse])
def order_history(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    orders = get_orders_for_user(db, current_user.account_id)
    return orders

@router.get("/history/{order_id}", response_model=OrderResponse)
def order_detail(
    order_id: int,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    try:
        return get_order_details(db, order_id, current_user.account_id)
    except ValueError as e:
        raise HTTPException(status_code=404, detail=str(e))