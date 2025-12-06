"""
Dashboard Routes - CEO Dashboard endpoints
"""
from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session
from datetime import date, datetime, timedelta
from typing import Optional, List

from app.database import get_db
from app.schemas import DashboardSummary, DashboardFilters
from app.services import DashboardService
# Authentication disabled - all endpoints are public

router = APIRouter(prefix="/dashboard")


@router.get("/summary", response_model=DashboardSummary)
async def get_dashboard_summary(
    date_from: Optional[date] = Query(None, description="Start date for analysis"),
    date_to: Optional[date] = Query(None, description="End date for analysis"),
    dept_ids: Optional[List[str]] = Query(None, description="Department IDs to filter"),
    employment_type: Optional[str] = Query(None, description="Employment type filter"),
    db: Session = Depends(get_db)
    # No authentication required
):
    """
    Get CEO Dashboard Summary
    
    Returns:
    - Total Payroll YTD
    - Active Headcount
    - Average Compensation
    - Benefits Cost YTD
    - Time series data (earnings over time)
    - Breakdowns (by department, by type, etc.)
    """
    # Default to last 12 months if no dates provided
    if not date_from:
        date_from = date.today() - timedelta(days=365)
    if not date_to:
        date_to = date.today()
    
    filters = DashboardFilters(
        date_from=date_from,
        date_to=date_to,
        dept_ids=dept_ids,
        employment_type=employment_type
    )
    
    summary = DashboardService.get_summary(db, filters)
    
    return summary


@router.get("/earnings")
async def get_earnings_timeseries(
    date_from: Optional[date] = Query(None),
    date_to: Optional[date] = Query(None),
    db: Session = Depends(get_db)
):
    """
    Get earnings time series data
    """
    if not date_from:
        date_from = date.today() - timedelta(days=365)
    if not date_to:
        date_to = date.today()
    
    timeseries = DashboardService.get_earnings_timeseries(db, date_from, date_to)
    
    return {
        "date_from": str(date_from),
        "date_to": str(date_to),
        "data": timeseries
    }


@router.get("/vacations")
async def get_vacations_overview(
    db: Session = Depends(get_db)
):
    """
    Get vacation/time-off overview
    TODO: Implement when vacation tracking is available
    """
    return {
        "message": "Vacation tracking coming soon",
        "total_days_taken": 0,
        "pending_requests": 0
    }


@router.get("/benefits")
async def get_benefits_overview(
    db: Session = Depends(get_db)
):
    """
    Get benefits usage overview
    TODO: Implement when benefits data is available
    """
    return {
        "message": "Benefits tracking coming soon",
        "total_enrolled": 0,
        "total_cost": 0
    }
