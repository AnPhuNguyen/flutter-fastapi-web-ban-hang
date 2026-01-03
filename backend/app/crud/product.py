# File: backend/app/crud/product.py
"""
CRUD operations for Product
Mirrors your original ProductDAO and ProductBO logic
"""
from typing import Optional
from sqlalchemy.orm import Session
from sqlalchemy import func, or_
from app.schemas.user import Product as ProductDB, Category as CategoryDB
from app.models.product import ProductCreate, ProductUpdate
from app.crud.category import get_name_by_id

def get_all(db: Session):
    """Get all products with joined category name"""
    products = db.query(ProductDB).all()
    return _add_category_name(db, products)

def search_by_name(db: Session, name: str):
    """Search products by name (partial match)"""
    products = db.query(ProductDB).filter(ProductDB.product_name.ilike(f"%{name}%")).all()
    return _add_category_name(db, products)

def get_by_category(db: Session, category_id: Optional[int]):
    """Get products by category_id (None or -1 = Uncategorized)"""
    query = db.query(ProductDB)
    if category_id is None or category_id == -1:
        query = query.filter(ProductDB.category_id.is_(None))
    else:
        query = query.filter(ProductDB.category_id == category_id)
    products = query.all()
    return _add_category_name(db, products)

def get_by_id(db: Session, product_id: int):
    product = db.query(ProductDB).filter(ProductDB.product_id == product_id).first()
    if product:
        product.category_name = get_name_by_id(db, product.category_id)
    return product

def _add_category_name(db: Session, products):
    """Helper to add category_name to list of products"""
    result = []
    for p in products:
        p_dict = {
            "product_id": p.product_id,
            "category_id": p.category_id,
            "product_name": p.product_name,
            "product_description": p.product_description,
            "price": p.price,
            "stock_quantity": p.stock_quantity,
            "image_url": p.image_url,
            "category_name": get_name_by_id(db, p.category_id)
        }
        result.append(p_dict)
    return result

def create(db: Session, obj_in: ProductCreate):
    _validate_product(obj_in)
    db_obj = ProductDB(**obj_in.dict())
    db.add(db_obj)
    db.commit()
    db.refresh(db_obj)
    return get_by_id(db, db_obj.product_id)

def update(db: Session, product_id: int, obj_in: ProductUpdate):
    db_obj = db.query(ProductDB).filter(ProductDB.product_id == product_id).first()
    if not db_obj:
        raise ValueError("Product not found")
    _validate_product(obj_in)
    for key, value in obj_in.dict(exclude_unset=True).items():
        setattr(db_obj, key, value)
    db.commit()
    db.refresh(db_obj)
    return get_by_id(db, db_obj.product_id)

def delete(db: Session, product_id: int):
    db_obj = db.query(ProductDB).filter(ProductDB.product_id == product_id).first()
    if not db_obj:
        raise ValueError("Product not found")
    db.delete(db_obj)
    db.commit()

def update_stock(db: Session, product_id: int, amount: int, is_plus: bool = True):
    if amount <= 0:
        raise ValueError("Quantity must be positive")
    product = db.query(ProductDB).filter(ProductDB.product_id == product_id).first()
    if not product:
        raise ValueError("Product not found")
    if is_plus:
        product.stock_quantity += amount
    else:
        if product.stock_quantity < amount:
            raise ValueError("Insufficient stock")
        product.stock_quantity -= amount
    db.commit()
    db.refresh(product)
    return product

def _validate_product(p):
    if not p.product_name or not p.product_name.strip():
        raise ValueError("Product name is required")
    if p.price <= 0:
        raise ValueError("Price must be positive")
    if p.stock_quantity < 0:
        raise ValueError("Stock cannot be negative")