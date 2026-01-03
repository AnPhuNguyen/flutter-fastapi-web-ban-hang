# File: backend/app/router/products.py
"""
Products API Router
Public read endpoints + Admin-only write endpoints
"""
from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.orm import Session
from typing import Optional, List
from app.database import get_db
from app.core.dependencies import get_current_admin
from app.models.product import ProductCreate, ProductUpdate, ProductResponse
from app.crud.product import (
    get_all, search_by_name, get_by_category, get_by_id,
    create, update, delete, update_stock
)

router = APIRouter()

# Public endpoints
@router.get("/", response_model=List[ProductResponse])
def read_products(
    search: Optional[str] = None,
    category: Optional[int] = None,
    db: Session = Depends(get_db)
):
    """
    Get products:
    - ?search=keyword → search by name
    - ?category=id → filter by category (null or -1 = Uncategorized)
    - No params → all products
    """
    if search:
        return search_by_name(db, search)
    elif category is not None:
        return get_by_category(db, category if category != -1 else None)
    else:
        return get_all(db)

@router.get("/{product_id}", response_model=ProductResponse)
def read_product(product_id: int, db: Session = Depends(get_db)):
    product = get_by_id(db, product_id)
    if not product:
        raise HTTPException(status_code=404, detail="Product not found")
    return product

# Admin-only endpoints
@router.post("/", response_model=ProductResponse, status_code=201)
def create_product(
    obj_in: ProductCreate,
    db: Session = Depends(get_db),
    admin = Depends(get_current_admin)
):
    try:
        return create(db, obj_in)
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))

@router.put("/{product_id}", response_model=ProductResponse)
def update_product(
    product_id: int,
    obj_in: ProductUpdate,
    db: Session = Depends(get_db),
    admin = Depends(get_current_admin)
):
    try:
        return update(db, product_id, obj_in)
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))

@router.delete("/{product_id}")
def delete_product(
    product_id: int,
    db: Session = Depends(get_db),
    admin = Depends(get_current_admin)
):
    try:
        delete(db, product_id)
        return {"message": "Product deleted successfully"}
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))

@router.put("/{product_id}/stock")
def stock_update(
    product_id: int,
    quantity: int = Query(..., gt=0),
    action: str = Query(..., regex="^(import|export)$"),
    db: Session = Depends(get_db),
    admin = Depends(get_current_admin)
):
    """
    Update stock:
    - action=import → add quantity
    - action=export → subtract quantity
    """
    try:
        is_plus = (action == "import")
        product = update_stock(db, product_id, quantity, is_plus)
        return {"message": f"Stock {'imported' if is_plus else 'exported'} successfully", "new_stock": product.stock_quantity}
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))