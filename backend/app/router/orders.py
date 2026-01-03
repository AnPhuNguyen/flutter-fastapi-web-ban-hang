# File: backend/app/router/orders.py
"""
Orders and Cart API Router
User-protected endpoints
"""
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from typing import List
from app.database import get_db
from app.core.dependencies import get_current_user
from app.schemas.user import User
from app.crud.order import (
    get_cart, add_to_cart, update_cart_item, clear_cart,
    checkout, get_orders_for_user, get_order_details
)
from app.models.cart import CartResponse
from app.models.order import OrderResponse, OrderHistoryResponse

router = APIRouter()

@router.get("/cart", response_model=CartResponse)
def read_cart(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    cart_data = get_cart(db, current_user.account_id)
    return {
        "items": cart_data["items"],
        "total_items": cart_data["total_items"],
        "total_amount": cart_data["total_amount"]
    }

@router.post("/cart/add")
def cart_add(
    product_id: int,
    quantity: int = 1,
    current_user: User = Depends(get_current_user)
):
    try:
        add_to_cart(current_user.account_id, product_id, quantity)
        return {"message": "Added to cart"}
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))

@router.put("/cart/update")
def cart_update(
    product_id: int,
    quantity: int,
    current_user: User = Depends(get_current_user)
):
    try:
        update_cart_item(current_user.account_id, product_id, quantity)
        return {"message": "Cart updated"}
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))

@router.delete("/cart/clear")
def cart_clear(current_user: User = Depends(get_current_user)):
    clear_cart(current_user.account_id)
    return {"message": "Cart cleared"}

@router.post("/checkout", response_model=OrderResponse)
def perform_checkout(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    try:
        order = checkout(db, current_user.account_id)
        order_details = get_order_details(db, order.order_id, current_user.account_id)
        return order_details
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