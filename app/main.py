from fastapi import FastAPI
from app.api import auth, deploy

app = FastAPI(title="App Deployer")

# Include routers
app.include_router(auth.router, prefix="/auth", tags=["auth"])
app.include_router(deploy.router, prefix="/deploy", tags=["deploy"])
