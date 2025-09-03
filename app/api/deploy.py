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
