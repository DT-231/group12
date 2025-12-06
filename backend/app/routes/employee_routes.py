"""
Employee Routes - Employee listing and detail endpoints
"""
from fastapi import APIRouter, Depends, Query, HTTPException, status
from sqlalchemy.orm import Session
from typing import Optional
from uuid import UUID

from app.database import get_db
from app.schemas import EmployeeListResponse, EmployeeDetail, CompensationItem, PayrunItem
from app.services import EmployeeService
from app.auth import get_current_user
from app.models import UserAccount

router = APIRouter(prefix="/employees")


@router.get("", response_model=EmployeeListResponse)
async def get_employees(
    page: int = Query(1, ge=1, description="Page number"),
    page_size: int = Query(20, ge=1, le=100, description="Items per page"),
    search: Optional[str] = Query(None, description="Search by name, email, or employee code"),
    department: Optional[str] = Query(None, description="Filter by department"),
    status: Optional[str] = Query(None, description="Filter by employment status"),
    db: Session = Depends(get_db),
):
    """
    Get paginated list of employees with filters
    """
    result = EmployeeService.get_employees_list(
        db=db,
        page=page,
        page_size=page_size,
        search=search,
        department=department,
        status=status
    )
    
    return result


@router.get("/{employee_id}", response_model=EmployeeDetail)
async def get_employee_detail(
    employee_id: UUID,
    db: Session = Depends(get_db),
):
    """
    Get detailed information for a specific employee
    """
    employee = EmployeeService.get_employee_detail(db, employee_id)
    
    if not employee:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Employee with ID {employee_id} not found"
        )
    
    return employee


@router.get("/{employee_id}/payruns")
async def get_employee_payruns(
    employee_id: UUID,
    db: Session = Depends(get_db),
):
    """
    Get payrun history for an employee
    """
    employee = EmployeeService.get_employee_detail(db, employee_id)
    if not employee:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Employee with ID {employee_id} not found"
        )
    
    payruns = EmployeeService.get_employee_payruns(db, employee_id)
    
    return {
        "employee_id": str(employee_id),
        "total_payruns": len(payruns),
        "payruns": [
            {
                "payrun_id": str(pr.payrun_id),
                "period_id": str(pr.period_id),
                "gross_amount": float(pr.gross_amount) if pr.gross_amount else 0,
                "total_deductions": float(pr.total_deductions) if pr.total_deductions else 0,
                "net_amount": float(pr.net_amount) if pr.net_amount else 0,
                "payment_status": pr.payment_status,
                "paid_at": pr.paid_at.isoformat() if pr.paid_at else None,
                "created_at": pr.created_at.isoformat() if pr.created_at else None
            }
            for pr in payruns
        ]
    }


@router.get("/{employee_id}/compensation")
async def get_employee_compensation(
    employee_id: UUID,
    db: Session = Depends(get_db),
):
    """
    Get compensation history for an employee
    """
    employee = EmployeeService.get_employee_detail(db, employee_id)
    if not employee:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Employee with ID {employee_id} not found"
        )
    
    compensation = EmployeeService.get_employee_compensation(db, employee_id)
    
    return {
        "employee_id": str(employee_id),
        "total_records": len(compensation),
        "compensation": [
            {
                "compensation_id": str(comp.compensation_id),
                "comp_type": comp.comp_type,
                "amount": float(comp.amount) if comp.amount else 0,
                "currency": comp.currency,
                "is_recurring": comp.is_recurring,
                "is_taxable": comp.is_taxable,
                "effective_from": comp.effective_from.isoformat() if comp.effective_from else None,
                "effective_to": comp.effective_to.isoformat() if comp.effective_to else None,
                "reason": comp.reason
            }
            for comp in compensation
        ]
    }
