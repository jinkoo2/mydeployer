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
