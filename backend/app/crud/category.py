# File: backend/app/crud/category.py
"""
Updated CRUD for Category - Fixed product count query using proper join
"""
from typing import Optional
from sqlalchemy.orm import Session
from sqlalchemy import func, select, literal
from sqlalchemy.sql import union_all
from app.schemas.user import Category as CategoryDB, Product as ProductDB
from app.models.category import CategoryCreate, CategoryUpdate

def get_all_with_count(db: Session):
    """
    Returns all categories with product count + virtual Uncategorized (-1)
    Uses raw SQLAlchemy query to avoid InstrumentedAttribute error
    """
    # Real categories with LEFT JOIN count
    real_query = (
        select(
            CategoryDB.category_id,
            CategoryDB.category_name,
            func.count(ProductDB.product_id).label("product_count")
        )
        .outerjoin(ProductDB, ProductDB.category_id == CategoryDB.category_id)
        .group_by(CategoryDB.category_id, CategoryDB.category_name)
    )

    # Uncategorized count
    uncat_count_subquery = (
        select(func.count(ProductDB.product_id))
        .filter(ProductDB.category_id.is_(None))
        .scalar_subquery()
    )

    uncat_query = select(
        literal(-1).label("category_id"),
        literal("Uncategorized").label("category_name"),
        uncat_count_subquery.label("product_count")
    )

    # Only add Uncategorized if it has products
    final_query = real_query
    uncategorized_count = db.execute(select(uncat_count_subquery)).scalar()
    if uncategorized_count > 0:
        final_query = union_all(real_query, uncat_query)

    results = db.execute(final_query.order_by("category_name")).all()

    return [
        {
            "category_id": row.category_id,
            "category_name": row.category_name,
            "product_count": row.product_count
        }
        for row in results
    ]

def get_all_simple(db: Session):
    """
    Simple list of real categories (id + name only) - used for dropdown
    No product count, no virtual Uncategorized
    """
    categories = db.query(CategoryDB.category_id, CategoryDB.category_name).all()
    return [
        {"category_id": cat.category_id, "category_name": cat.category_name}
        for cat in categories
    ]

def get_by_id(db: Session, category_id: int):
    if category_id == -1:
        return None
    return db.query(CategoryDB).filter(CategoryDB.category_id == category_id).first()

def get_by_name(db: Session, name: str):
    return db.query(CategoryDB).filter(CategoryDB.category_name == name).first()

def get_name_by_id(db: Session, category_id: Optional[int]) -> str:
    if category_id is None or category_id == -1:
        return "Uncategorized"
    cat = db.query(CategoryDB.category_name).filter(CategoryDB.category_id == category_id).first()
    return cat.category_name if cat else "Uncategorized"

def create(db: Session, obj_in: CategoryCreate):
    if get_by_name(db, obj_in.category_name.strip()):
        raise ValueError("Category name already exists")
    db_obj = CategoryDB(category_name=obj_in.category_name.strip())
    db.add(db_obj)
    db.commit()
    db.refresh(db_obj)
    return db_obj

def update(db: Session, category_id: int, obj_in: CategoryUpdate):
    db_obj = get_by_id(db, category_id)
    if not db_obj:
        raise ValueError("Category not found")
    new_name = obj_in.category_name.strip()
    existing = get_by_name(db, new_name)
    if existing and existing.category_id != category_id:
        raise ValueError("Category name already exists")
    db_obj.category_name = new_name
    db.commit()
    db.refresh(db_obj)
    return db_obj

def delete(db: Session, category_id: int):
    db_obj = get_by_id(db, category_id)
    if not db_obj:
        raise ValueError("Category not found")
    db.delete(db_obj)
    db.commit()