# MyDeployer

MyDeployer is a FastAPI-based app deployment service, inspired by CapRover.  
It allows registered users to deploy a set of allowed apps.

## Setup

### 1. Create virtual environment and install dependencies

```bash
python3 -m venv _venv1
source _venv1/bin/activate
pip install -r requirements.txt
```

### 2. Run the FastAPI app

```bash
uvicorn app.main:app --reload
```

By default, the API will be available at:  
[http://127.0.0.1:8000](http://127.0.0.1:8000)

## Usage

### 1. Get JWT Token

```bash
curl -X POST "http://127.0.0.1:8000/auth/token" \
     -H "Content-Type: application/x-www-form-urlencoded" \
     -d "username=admin&password=secret"
```

Example response:

```json
{
  "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "token_type": "bearer"
}
```

### 2. List Available Apps

```bash
curl -X GET "http://127.0.0.1:8000/apps/" \
     -H "Authorization: Bearer YOUR_ACCESS_TOKEN"
```

### 3. Deploy an App

```bash
curl -X POST "http://127.0.0.1:8000/apps/deploy" \
     -H "Authorization: Bearer YOUR_ACCESS_TOKEN" \
     -H "Content-Type: application/json" \
     -d '{
           "app_name": "nginx",
           "version": "latest"
         }'
```

Example response:

```json
{
  "status": "success",
  "message": "App nginx (latest) deployed successfully."
}
```

---

## Project Structure

```
mydeployer/
├── app/
│   ├── __init__.py
│   ├── main.py
│   ├── auth.py
│   ├── models.py
│   ├── crud.py
│   ├── database.py
│   ├── schemas.py
│   └── routers/
│       ├── __init__.py
│       └── apps.py
├── requirements.txt
└── README.md
```

