SECRET_KEY = "super-secret-key"  # load from .env in production
ALGORITHM = "HS256"
ACCESS_TOKEN_EXPIRE_MINUTES = 30

# Pre-approved app catalog
APP_CATALOG = {
    "wordpress": {"image": "wordpress:latest", "ports": {"80/tcp": 8081}},
    "nextcloud": {"image": "nextcloud:latest", "ports": {"80/tcp": 8082}},
}
