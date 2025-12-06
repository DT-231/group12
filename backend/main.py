"""
Main FastAPI Application Entry Point
"""
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from contextlib import asynccontextmanager

from config import settings
from app.database import engine, Base
from app.routes import auth_routes, dashboard_routes, employee_routes, alert_routes, sync_routes


@asynccontextmanager
async def lifespan(app: FastAPI):
    """Application lifespan events"""
    # Startup
    print("🚀 Starting CEO Dashboard API...")
    print(f"📊 Database: {settings.DB_HOST}:{settings.DB_PORT}/{settings.DB_NAME}")
    yield
    # Shutdown
    print("👋 Shutting down CEO Dashboard API...")


# Create FastAPI app
app = FastAPI(
    title=settings.PROJECT_NAME,
    version=settings.VERSION,
    openapi_url=f"{settings.API_V1_PREFIX}/openapi.json",
    docs_url=f"{settings.API_V1_PREFIX}/docs",
    redoc_url=f"{settings.API_V1_PREFIX}/redoc",
    lifespan=lifespan
)

# CORS Middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.BACKEND_CORS_ORIGINS,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Include routers
app.include_router(auth_routes.router, prefix=settings.API_V1_PREFIX, tags=["Authentication"])
app.include_router(dashboard_routes.router, prefix=settings.API_V1_PREFIX, tags=["Dashboard"])
app.include_router(employee_routes.router, prefix=settings.API_V1_PREFIX, tags=["Employees"])
app.include_router(alert_routes.router, prefix=settings.API_V1_PREFIX, tags=["Alerts"])
app.include_router(sync_routes.router, prefix=settings.API_V1_PREFIX, tags=["Sync & Admin"])


@app.get("/")
async def root():
    """Root endpoint"""
    return {
        "message": "CEO Dashboard API",
        "version": settings.VERSION,
        "docs": f"{settings.API_V1_PREFIX}/docs"
    }


@app.get("/health")
async def health_check():
    """Health check endpoint"""
    return {"status": "healthy"}


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(
        "main:app",
        host="0.0.0.0",
        port=8000,
        reload=True if settings.ENVIRONMENT == "development" else False
    )
