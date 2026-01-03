# File: backend/app/schemas/user.py
"""
SQLAlchemy models (database tables) for ShopHub
Mirrors your existing SQL Server tables exactly
"""
from sqlalchemy import Column, BigInteger, String, Integer, Boolean, DateTime, func, Text, ForeignKey
from sqlalchemy.orm import relationship
from app.database import Base

class User(Base):
    __tablename__ = "users"

    account_id = Column(BigInteger, primary_key=True, index=True)
    account_name = Column(String(100), unique=True, index=True)
    full_name = Column(String(100))
    email = Column(String(100), unique=True, index=True)
    password_hash = Column(String(255), nullable=False)
    password_plain = Column(String(255))  # For dev/test only - remove in production
    phone_number = Column(Integer)
    user_address = Column(String(100))
    is_admin = Column(Boolean, nullable=False, default=False)

    # Relationships
    orders = relationship("OrderBill", back_populates="user")

class Category(Base):
    __tablename__ = "categories"

    category_id = Column(BigInteger, primary_key=True, index=True)
    category_name = Column(String(100), nullable=False)

    # Relationships
    products = relationship("Product", back_populates="category")

class Product(Base):
    __tablename__ = "products"

    product_id = Column(BigInteger, primary_key=True, index=True)
    category_id = Column(BigInteger, ForeignKey("categories.category_id"))
    product_name = Column(String(200), nullable=False)
    product_description = Column(Text)
    price = Column(Integer, nullable=False)
    stock_quantity = Column(Integer, nullable=False, default=0)
    image_url = Column(String)

    category = relationship("Category", back_populates="products")
    order_items = relationship("OrderItem", back_populates="product")

class OrderBill(Base):
    __tablename__ = "order_bills"

    order_id = Column(BigInteger, primary_key=True, index=True)
    account_id = Column(BigInteger, ForeignKey("users.account_id"))
    is_purchased = Column(Boolean, nullable=False, default=False)
    created_at = Column(DateTime(timezone=True), server_default=func.getdate())

    user = relationship("User", back_populates="orders")
    items = relationship("OrderItem", back_populates="order")
    purchase = relationship("Purchase", uselist=False, back_populates="order")

class OrderItem(Base):
    __tablename__ = "order_items"

    order_detail_id = Column(BigInteger, primary_key=True, index=True)
    order_id = Column(BigInteger, ForeignKey("order_bills.order_id"))
    product_id = Column(BigInteger, ForeignKey("products.product_id"))
    quantity = Column(Integer, nullable=False)

    order = relationship("OrderBill", back_populates="items")
    product = relationship("Product", back_populates="order_items")

class Purchase(Base):
    __tablename__ = "purchases"

    purchase_id = Column(BigInteger, primary_key=True, index=True)
    order_id = Column(BigInteger, ForeignKey("order_bills.order_id"), unique=True)
    purchase_time = Column(DateTime(timezone=True), server_default=func.getdate())
    is_processed = Column(Boolean, nullable=False, default=True)

    order = relationship("OrderBill", back_populates="purchase")