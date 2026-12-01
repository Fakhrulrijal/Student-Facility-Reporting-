import os
from pathlib import Path

# Root direktori repositori (naik 2 tingkat dari backend/core/config.py)
REPO_ROOT = Path(__file__).resolve().parent.parent.parent
BACKEND_DIR = REPO_ROOT / "backend"
DATABASE_DIR = REPO_ROOT / "database"
DATA_DIR = DATABASE_DIR / "data"
UPLOAD_DIR = DATABASE_DIR / "uploads"

# Pastikan folder database/data dan database/uploads tersedia
DATA_DIR.mkdir(parents=True, exist_ok=True)
UPLOAD_DIR.mkdir(parents=True, exist_ok=True)

DB_FILE_PATH = DATA_DIR / "database.json"

SECRET_KEY = os.getenv("JWT_SECRET_KEY", "campus-facility-reporting-super-secret-key-2026")
ALGORITHM = "HS256"
ACCESS_TOKEN_EXPIRE_MINUTES = 60 * 24 * 7  # 7 hari
