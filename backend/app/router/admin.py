# File: backend/app/routers/auth.py
from fastapi import APIRouter

router = APIRouter()

# Temporary endpoint to test
@router.get("/test")
def test_auth():
    return {"message": "Auth router working"}