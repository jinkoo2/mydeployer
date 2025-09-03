#!/bin/bash
set -e

PROJECT_NAME="mydeployer"

echo "Creating project: $PROJECT_NAME"
mkdir -p $PROJECT_NAME/app/{api,core,schemas,services,utils}
touch $PROJECT_NAME/requirements.txt $PROJECT_NAME/README.md

# -----------------------------
# main.py
# -----------------------------
cat > $PROJECT_NAME/app/main.py << 'EOF'
from fastapi import FastAPI
from app.api import auth, deploy

app = FastAPI(title="App Deployer")

# Include routers
app.include_router(auth.router, prefix="/auth", tags=["auth"])
app.include_router(deploy.router, prefix="/deploy", tags=["deploy"])
EOF

# -----------------------------
# config.py
# -----------------------------
cat > $PROJECT_NAME/app/core/config.py << 'EOF'
SECRET_KEY = "super-secret-key"  # load from .env in production
ALGORITHM = "HS256"
ACCESS_TOKEN_EXPIRE_MINUTES = 30

# Pre-approved app catalog
APP_CATALOG = {
    "wordpress": {"image": "wordpress:latest", "ports": {"80/tcp": 8081}},
    "nextcloud": {"image": "nextcloud:latest", "ports": {"80/tcp": 8082}},
}
EOF

# -----------------------------
# security.py
# -----------------------------
cat > $PROJECT_NAME/app/utils/security.py << 'EOF'
from datetime import datetime, timedelta
from typing import Optional
from jose import jwt, JWTError
from passlib.context import CryptContext
from fastapi import Depends, HTTPException
from fastapi.security import OAuth2PasswordBearer
from app.core import config

pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")
oauth2_scheme = OAuth2PasswordBearer(tokenUrl="/auth/token")

# Fake user DB (replace with real DB)
fake_users_db = {
    "user1": {
        "username": "user1",
        "hashed_password": pwd_context.hash("password"),
    }
}

def verify_password(plain_password, hashed_password):
    return pwd_context.verify(plain_password, hashed_password)

def authenticate_user(username: str, password: str):
    user = fake_users_db.get(username)
    if not user or not verify_password(password, user["hashed_password"]):
        return False
    return user

def create_access_token(data: dict, expires_delta: Optional[timedelta] = None):
    to_encode = data.copy()
    expire = datetime.utcnow() + (expires_delta or timedelta(minutes=15))
    to_encode.update({"exp": expire})
    return jwt.encode(to_encode, config.SECRET_KEY, algorithm=config.ALGORITHM)

async def get_current_user(token: str = Depends(oauth2_scheme)):
    try:
        payload = jwt.decode(token, config.SECRET_KEY, algorithms=[config.ALGORITHM])
        username: str = payload.get("sub")
        if username is None:
            raise HTTPException(status_code=401, detail="Invalid token")
    except JWTError:
        raise HTTPException(status_code=401, detail="Invalid token")
    return fake_users_db.get(username)
EOF

# -----------------------------
# auth schema
# -----------------------------
cat > $PROJECT_NAME/app/schemas/auth.py << 'EOF'
from pydantic import BaseModel

class Token(BaseModel):
    access_token: str
    token_type: str
EOF

# -----------------------------
# auth router
# -----------------------------
cat > $PROJECT_NAME/app/api/auth.py << 'EOF'
from fastapi import APIRouter, Depends, HTTPException
from fastapi.security import OAuth2PasswordRequestForm
from datetime import timedelta
from app.utils.security import authenticate_user, create_access_token
from app.schemas.auth import Token
from app.core import config

router = APIRouter()

@router.post("/token", response_model=Token)
async def login(form_data: OAuth2PasswordRequestForm = Depends()):
    user = authenticate_user(form_data.username, form_data.password)
    if not user:
        raise HTTPException(status_code=401, detail="Incorrect username/password")
    access_token_expires = timedelta(minutes=config.ACCESS_TOKEN_EXPIRE_MINUTES)
    token = create_access_token({"sub": user["username"]}, access_token_expires)
    return {"access_token": token, "token_type": "bearer"}
EOF

# -----------------------------
# deploy router
# -----------------------------
cat > $PROJECT_NAME/app/api/deploy.py << 'EOF'
from fastapi import APIRouter, Depends, HTTPException
from app.utils.security import get_current_user
from app.services.docker_service import deploy_app
from app.core.config import APP_CATALOG

router = APIRouter()

@router.get("/catalog")
async def get_catalog(current_user: dict = Depends(get_current_user)):
    return {"available_apps": list(APP_CATALOG.keys())}

@router.post("/{app_name}")
async def deploy(app_name: str, current_user: dict = Depends(get_current_user)):
    if app_name not in APP_CATALOG:
        raise HTTPException(status_code=400, detail="App not allowed")
    return deploy_app(app_name, current_user)
EOF

# -----------------------------
# docker service
# -----------------------------
cat > $PROJECT_NAME/app/services/docker_service.py << 'EOF'
import docker
from fastapi import HTTPException
from app.core.config import APP_CATALOG

docker_client = docker.from_env()

def deploy_app(app_name: str, user: dict):
    config = APP_CATALOG[app_name]
    try:
        container = docker_client.containers.run(
            config["image"],
            detach=True,
            ports=config["ports"],
            name=f"{user['username']}-{app_name}",
        )
        return {"status": "success", "container_id": container.id}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
EOF

# -----------------------------
# requirements.txt
# -----------------------------
cat > $PROJECT_NAME/requirements.txt << 'EOF'
fastapi
uvicorn
docker
passlib[bcrypt]
python-jose[cryptography]
EOF

echo "✅ Project scaffold created in $PROJECT_NAME/"
