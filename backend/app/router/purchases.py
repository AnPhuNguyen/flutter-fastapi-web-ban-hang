# File: backend/app/router/purchases.py
"""
Purchases Router - Admin only
Handles marking orders as processed and viewing all purchased orders
"""
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from typing import List
from app.database import get_db
from app.core.dependencies import get_current_admin
from app.models.purchase import AdminPurchasedOrder
from app.crud.purchase import get_admin_purchased_orders, mark_processed

router = APIRouter()

@router.get("/", response_model=List[AdminPurchasedOrder])
def read_purchased_orders(
    current_admin = Depends(get_current_admin),
    db: Session = Depends(get_db)
):
    """
    Admin: View all purchased orders with user, total, and processed status
    """
    return get_admin_purchased_orders(db)

@router.post("/process/{order_id}")
def process_order(
    order_id: int,
    current_admin = Depends(get_current_admin),
    db: Session = Depends(get_db)
):
    """
    Admin: Mark order as processed (inserts/updates purchases table)
    """
    try:
        mark_processed(db, order_id, processed=True)
        return {"message": f"Order {order_id} marked as processed"}
    except Exception as e:
        raise HTTPException(status_code=400, detail=str(e))