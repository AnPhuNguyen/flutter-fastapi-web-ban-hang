# File: backend/app/crud/purchase.py
"""
Fixed CRUD for Purchases - Compatible with SQL Server EXISTS syntax
SQL Server requires special handling for correlated EXISTS in SELECT/GROUP BY
"""
from sqlalchemy.orm import Session
from sqlalchemy import func, select, case
from app.schemas.user import (
    Purchase as PurchaseDB,
    OrderBill as OrderBillDB,
    OrderItem as OrderItemDB,
    Product as ProductDB,
    User as UserDB
)
from typing import List

def create_purchase(db: Session, order_id: int):
    purchase = PurchaseDB(
        order_id=order_id,
        purchase_time=func.now(),
        is_processed=True
    )
    db.add(purchase)
    db.commit()

def mark_processed(db: Session, order_id: int, processed: bool = True):
    purchase = db.query(PurchaseDB).filter(PurchaseDB.order_id == order_id).first()
    if purchase:
        purchase.is_processed = processed
    else:
        purchase = PurchaseDB(order_id=order_id, is_processed=processed)
        db.add(purchase)
    db.commit()

def get_admin_purchased_orders(db: Session) -> List[dict]:
    """
    Admin view: All purchased orders
    Uses CASE + correlated subquery to avoid SQL Server GROUP BY issues with EXISTS
    """
    # Correlated scalar subquery: returns 1 if purchase exists, else NULL
    processed_subquery = (
        select(1)
        .where(PurchaseDB.order_id == OrderBillDB.order_id)
        .scalar_subquery()
    )

    # Use CASE to convert to boolean (1/0)
    processed_case = case(
        (processed_subquery == 1, True),
        else_=False
    ).label("processed")

    results = (
        db.query(
            OrderBillDB.order_id,
            OrderBillDB.account_id,
            UserDB.account_name.label("user_name"),
            OrderBillDB.created_at,
            func.coalesce(func.sum(OrderItemDB.quantity * ProductDB.price), 0).label("total_amount"),
            processed_case
        )
        .join(UserDB, UserDB.account_id == OrderBillDB.account_id)
        .outerjoin(OrderItemDB, OrderItemDB.order_id == OrderBillDB.order_id)
        .outerjoin(ProductDB, ProductDB.product_id == OrderItemDB.product_id)
        .filter(OrderBillDB.is_purchased == True)
        .group_by(
            OrderBillDB.order_id,
            OrderBillDB.account_id,
            UserDB.account_name,
            OrderBillDB.created_at
        )
        .order_by(OrderBillDB.created_at.desc())
        .all()
    )

    return [
        {
            "order_id": r.order_id,
            "user_name": r.user_name,
            "created_at": r.created_at,
            "total_amount": r.total_amount,
            "processed": r.processed
        }
        for r in results
    ]