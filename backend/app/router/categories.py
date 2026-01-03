# File: backend/app/router/categories.py
"""
Updated Categories Router - Uses fixed CRUD functions
"""
from typing import Optional
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from app.database import get_db
from app.core.dependencies import get_current_admin
from app.models.category import CategoryCreate, CategoryUpdate, CategoryResponse
from app.crud.category import (
    get_all_with_count,
    get_all_simple,
    create,
    update,
    delete,
    get_name_by_id
)

router = APIRouter()

@router.get("/", response_model=list[CategoryResponse])
def read_categories(db: Session = Depends(get_db)):
    """
    Public: All categories with product count (includes virtual Uncategorized -1 if has products)
    """
    return get_all_with_count(db)

@router.get("/dropdown", response_model=list[CategoryResponse])
def read_categories_dropdown(db: Session = Depends(get_db)):
    """
    Public: Real categories only (id + name) - ideal for dropdown/select
    """
    categories = get_all_simple(db)
    return categories

@router.get("/name/{category_id}")
def get_category_name(category_id: Optional[int] = None, db: Session = Depends(get_db)):
    """
    Utility: Get category name by ID (returns 'Uncategorized' if None/not found)
    """
    name = get_name_by_id(db, category_id)
    return {"category_name": name}

@router.post("/", response_model=CategoryResponse, status_code=201)
def create_category(
    obj_in: CategoryCreate,
    db: Session = Depends(get_db),
    current_admin = Depends(get_current_admin)
):
    try:
        return create(db, obj_in)
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))

@router.put("/{category_id}", response_model=CategoryResponse)
def update_category(
    category_id: int,
    obj_in: CategoryUpdate,
    db: Session = Depends(get_db),
    current_admin = Depends(get_current_admin)
):
    try:
        return update(db, category_id, obj_in)
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))

@router.delete("/{category_id}")
def delete_category(
    category_id: int,
    db: Session = Depends(get_db),
    current_admin = Depends(get_current_admin)
):
    try:
        delete(db, category_id)
        return {"message": "Category deleted successfully"}
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))