# File: backend/app/routers/auth.py
"""
Authentication router: login endpoint
"""
from fastapi import APIRouter, Depends, HTTPException, status
from fastapi.security import OAuth2PasswordRequestForm
from sqlalchemy.orm import Session
from app.database import get_db
from app.schemas.user import User
from app.core.security import verify_password, create_access_token, get_password_hash
from datetime import timedelta

router = APIRouter()
ACCESS_TOKEN_EXPIRE_MINUTES = 10

@router.post("/login")
def login(form_data: OAuth2PasswordRequestForm = Depends(), db: Session = Depends(get_db)):
    """
    Login endpoint - accepts username (identifier) and password
    Supports login by account_name OR email
    """
    user = db.query(User).filter(
        (User.account_name == form_data.username) | (User.email == form_data.username)
    ).first()

    if not user:
        raise HTTPException(status_code=400, detail="Incorrect username or password")

    # Check both hashed and plain (for your dev setup)
    password_correct = False
    used_plain = False

    if user.password_hash and verify_password(form_data.password, user.password_hash):
        password_correct = True
    elif user.password_plain and form_data.password == user.password_plain:
        password_correct = True
        used_plain = True  # Flag: user logged in with plain-text password

    if not password_correct:
        raise HTTPException(status_code=400, detail="Incorrect username or password")

    access_token = create_access_token(
        data={"sub": str(user.account_id)},
        expires_delta=timedelta(minutes=ACCESS_TOKEN_EXPIRE_MINUTES)
    )

    return {
        "access_token": access_token, 
        "token_type": "bearer", 
        "is_admin": user.is_admin
    }