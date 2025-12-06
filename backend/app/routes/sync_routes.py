"""
Sync Routes - ETL and data synchronization endpoints
"""
from fastapi import APIRouter, Depends, HTTPException, status, BackgroundTasks
from sqlalchemy.orm import Session

from app.database import get_db
from app.schemas import SyncStatusResponse, SyncRunResponse
from app.services import SyncService
from app.auth import get_current_ceo
from app.models import UserAccount

router = APIRouter(prefix="/sync")


@router.get("/status", response_model=SyncStatusResponse)
async def get_sync_status(
    db: Session = Depends(get_db),
    current_user: UserAccount = Depends(get_current_ceo)
):
    """
    Get the status of the last ETL sync
    """
    status_info = SyncService.get_sync_status(db)
    return status_info


@router.post("/run", response_model=SyncRunResponse)
async def run_sync(
    background_tasks: BackgroundTasks,
    db: Session = Depends(get_db),
    current_user: UserAccount = Depends(get_current_ceo)
):
    """
    Trigger a full ETL sync
    
    This will:
    1. Sync payroll lookups
    2. Map employees
    3. Map organizations
    4. Map positions
    5. Map compensation
    6. Map payroll data
    7. And all other ETL steps
    
    Note: This can take several minutes depending on data volume
    """
    try:
        result = SyncService.run_full_etl(db)
        
        return {
            "steps": result["steps"],
            "total_duration": "See individual step durations",
            "success": result["success"]
        }
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"ETL sync failed: {str(e)}"
        )


def run_etl_background(db: Session):
    """Background task for running ETL"""
    SyncService.run_full_etl(db)


@router.post("/run-background")
async def run_sync_background(
    background_tasks: BackgroundTasks,
    db: Session = Depends(get_db),
    current_user: UserAccount = Depends(get_current_ceo)
):
    """
    Trigger ETL sync in background
    Returns immediately while ETL runs asynchronously
    """
    background_tasks.add_task(run_etl_background, db)
    
    return {
        "message": "ETL sync started in background",
        "status": "RUNNING"
    }
