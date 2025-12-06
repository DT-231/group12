"""
Pydantic Schemas for API Request/Response
"""
from pydantic import BaseModel, EmailStr, Field
from typing import Optional, List, Dict, Any
from datetime import date, datetime
from decimal import Decimal
from uuid import UUID


# ==================== Authentication ====================
class Token(BaseModel):
    access_token: str
    token_type: str = "bearer"
    user_info: Dict[str, Any]


class LoginRequest(BaseModel):
    username: str
    password: str


class UserInfo(BaseModel):
    user_id: UUID
    username: str
    email: EmailStr
    role: str
    employee_id: Optional[UUID] = None
    
    class Config:
        from_attributes = True


# ==================== Dashboard ====================
class DashboardSummary(BaseModel):
    """CEO Dashboard Summary Response"""
    totals: Dict[str, Any]
    timeseries: List[Dict[str, Any]]
    breakdowns: Dict[str, List[Dict[str, Any]]]


class DashboardFilters(BaseModel):
    """Dashboard Filter Parameters"""
    date_from: Optional[date] = None
    date_to: Optional[date] = None
    dept_ids: Optional[List[str]] = None
    employment_type: Optional[str] = None


# ==================== Employee ====================
class EmployeeBase(BaseModel):
    employee_code: str
    first_name: Optional[str] = None
    last_name: Optional[str] = None
    full_name: Optional[str] = None
    date_of_birth: Optional[date] = None
    gender: Optional[str] = None
    email: Optional[str] = None
    phone: Optional[str] = None
    hire_date: Optional[date] = None
    employment_status: Optional[str] = None


class EmployeeListItem(EmployeeBase):
    """Employee in list view"""
    employee_id: UUID
    current_salary: Optional[Decimal] = None
    department: Optional[str] = None
    position: Optional[str] = None
    
    class Config:
        from_attributes = True


class EmployeeDetail(EmployeeBase):
    """Employee detailed view"""
    employee_id: UUID
    national_id: Optional[str] = None
    tax_code: Optional[str] = None
    termination_date: Optional[date] = None
    metadata: Optional[Dict[str, Any]] = None
    created_at: datetime
    updated_at: Optional[datetime] = None
    
    class Config:
        from_attributes = True


class EmployeeListResponse(BaseModel):
    """Paginated employee list response"""
    total: int
    page: int
    page_size: int
    items: List[EmployeeListItem]


# ==================== Compensation ====================
class CompensationItem(BaseModel):
    compensation_id: UUID
    comp_type: str
    amount: Decimal
    currency: str
    is_recurring: bool
    is_taxable: bool
    effective_from: date
    effective_to: Optional[date] = None
    
    class Config:
        from_attributes = True


# ==================== Payrun ====================
class PayrunItem(BaseModel):
    payrun_id: UUID
    period_code: str
    period_start: date
    period_end: date
    gross_amount: Decimal
    total_deductions: Decimal
    net_amount: Decimal
    payment_status: str
    paid_at: Optional[datetime] = None
    
    class Config:
        from_attributes = True


class PayrunLineItem(BaseModel):
    line_id: UUID
    description: str
    quantity: Optional[Decimal] = None
    rate: Optional[Decimal] = None
    amount: Decimal
    
    class Config:
        from_attributes = True


# ==================== Alerts ====================
class AlertRuleBase(BaseModel):
    rule_name: str
    rule_type: str  # BIRTHDAY, ANNIVERSARY, THRESHOLD
    params: Dict[str, Any]
    recipients: List[str]
    is_active: bool = True


class AlertRuleCreate(AlertRuleBase):
    pass


class AlertRuleUpdate(AlertRuleBase):
    pass


class AlertRuleResponse(AlertRuleBase):
    rule_id: UUID
    created_at: datetime
    
    class Config:
        from_attributes = True


class AlertEventResponse(BaseModel):
    event_id: UUID
    rule_id: UUID
    event_data: Dict[str, Any]
    fired_at: datetime
    status: str
    
    class Config:
        from_attributes = True


# ==================== Sync ====================
class SyncStatusResponse(BaseModel):
    """ETL Sync Status"""
    last_sync: Optional[datetime] = None
    status: str
    records_synced: int
    message: Optional[str] = None


class SyncRunResponse(BaseModel):
    """ETL Run Result"""
    steps: List[Dict[str, Any]]
    total_duration: str
    success: bool
