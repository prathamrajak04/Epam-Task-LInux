
from fastapi import FastAPI

app = FastAPI(
    title="Lumora Authentication API",
    description="Authentication service for Lumora game",
    version="1.0.0"
)


@app.get("/")
def home():
    return {
        "message": "Welcome to Lumora Authentication API",
        "status": "running"
    }


@app.get("/health")
def health_check():
    return {
        "status": "healthy"
    }
