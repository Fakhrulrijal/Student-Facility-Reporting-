from datetime import datetime, timezone
import shutil
import uuid
from pathlib import Path
from fastapi import APIRouter, HTTPException, status, Depends, UploadFile, File
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from api.schemas.auth import (
    UserRegisterRequest,
    UserLoginRequest,
    TokenResponse,
    UserResponse,
    UserProfileUpdateRequest,
)
from database.json_db import db
from backend.core.config import UPLOAD_DIR
from backend.core.security import get_password_hash, verify_password, create_access_token, decode_access_token


def _to_user_response(user: dict) -> UserResponse:
    """Bangun UserResponse lengkap dengan detail akun (telepon, foto_profil, fakultas, prodi)."""
    enriched = db.get_enriched_user(user)
    return UserResponse(
        id_user=enriched["id_user"],
        nama=enriched["nama"],
        email=enriched["email"],
        role=enriched["role"],
        nomor_induk=enriched["nomor_induk"],
        created_at=enriched.get("created_at", datetime.now(timezone.utc).isoformat()),
        telepon="" if enriched.get("telepon") == "-" else enriched.get("telepon", ""),
        foto_profil=enriched.get("foto_profil", ""),
        fakultas=enriched.get("fakultas", ""),
        prodi=enriched.get("prodi", ""),
    )

router = APIRouter(prefix="/api/v1/auth", tags=["Autentikasi & Akun"])
security = HTTPBearer(auto_error=False)

def get_current_user(credentials: HTTPAuthorizationCredentials = Depends(security)) -> dict:
    if not credentials:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Autentikasi diperlukan. Header Authorization Bearer tidak ditemukan."
        )
    payload = decode_access_token(credentials.credentials)
    if not payload:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Token tidak valid atau telah kadaluarsa."
        )
    user_id = payload.get("sub")
    user = db.find_user_by_id(user_id)
    if not user:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="User pemilik token tidak ditemukan di database."
        )
    return user

@router.post("/register", response_model=TokenResponse, status_code=status.HTTP_201_CREATED)
def register_user(payload: UserRegisterRequest):
    # Cek duplikasi email
    if db.find_user_by_email(str(payload.email)):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Email '{payload.email}' sudah terdaftar dalam sistem."
        )

    # Cek duplikasi NIM/NIP
    if db.find_user_by_nomor_induk(payload.nomor_induk):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"NIM / NIP '{payload.nomor_induk}' sudah terdaftar dalam sistem."
        )

    new_id_user = f"USR-{uuid.uuid4().hex[:8].upper()}"
    new_id_detail = f"DET-{uuid.uuid4().hex[:8].upper()}"
    hashed_pwd = get_password_hash(payload.password)
    now_iso = datetime.now(timezone.utc).isoformat()

    user_data = {
        "id_user": new_id_user,
        "nama": payload.nama,
        "email": str(payload.email).lower(),
        "password": hashed_pwd,
        "role": payload.role.value,
        "nomor_induk": payload.nomor_induk,
        "created_at": now_iso
    }

    detail_data = {
        "id_detail": new_id_detail,
        "id_user": new_id_user,
        "fakultas": payload.fakultas or "-",
        "prodi": payload.prodi or "-",
        "telepon": "-",
        "foto_profil": "",
        "status_aktif": True,
        "created_at": now_iso
    }

    db.add_user(user_data, detail_data)

    # Generate JWT Token
    token = create_access_token({
        "sub": new_id_user,
        "role": payload.role.value,
        "nomor_induk": payload.nomor_induk,
        "nama": payload.nama
    })

    return TokenResponse(
        access_token=token,
        token_type="bearer",
        user=_to_user_response(user_data),
    )

@router.post("/login", response_model=TokenResponse)
def login_user(payload: UserLoginRequest):
    identifier = payload.nomor_induk_atau_email.strip()
    user = None

    if "@" in identifier:
        user = db.find_user_by_email(identifier)
    else:
        user = db.find_user_by_nomor_induk(identifier)

    if not user or not verify_password(payload.password, user.get("password", "")):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="NIM / Email atau password salah. Silakan periksa kembali kredensial Anda."
        )

    token = create_access_token({
        "sub": user["id_user"],
        "role": user["role"],
        "nomor_induk": user["nomor_induk"],
        "nama": user["nama"]
    })

    return TokenResponse(
        access_token=token,
        token_type="bearer",
        user=_to_user_response(user),
    )

@router.get("/me", response_model=UserResponse)
def get_my_profile(current_user: dict = Depends(get_current_user)):
    return _to_user_response(current_user)

@router.put("/profile", response_model=UserResponse)
def update_my_profile(
    payload: UserProfileUpdateRequest,
    current_user: dict = Depends(get_current_user),
):
    updated = db.update_user_profile(
        id_user=current_user["id_user"],
        nama=payload.nama,
        telepon=payload.telepon,
        foto_profil=payload.foto_profil,
    )
    if not updated:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Akun pengguna tidak ditemukan."
        )
    return _to_user_response(updated)

@router.post("/profile/avatar", response_model=UserResponse)
async def upload_profile_avatar(
    foto: UploadFile = File(..., description="Foto profil pengguna"),
    current_user: dict = Depends(get_current_user),
):
    file_ext = Path(foto.filename).suffix.lower() if foto.filename else ".jpg"
    if file_ext not in {".jpg", ".jpeg", ".png", ".webp"}:
        file_ext = ".jpg"

    unique_filename = f"avatar_{current_user['id_user']}_{uuid.uuid4().hex[:8]}{file_ext}"
    file_path = UPLOAD_DIR / unique_filename

    with open(file_path, "wb") as buffer:
        shutil.copyfileobj(foto.file, buffer)

    updated = db.update_user_profile(
        id_user=current_user["id_user"],
        foto_profil=f"/uploads/{unique_filename}",
    )
    if not updated:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Akun pengguna tidak ditemukan."
        )
    return _to_user_response(updated)
