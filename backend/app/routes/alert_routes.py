"""
Alert Routes - Alert management endpoints
"""
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from typing import Optional, List
from uuid import UUID

from app.database import get_db
from app.schemas import AlertRuleCreate, AlertRuleUpdate, AlertRuleResponse
from app.services import AlertService
from app.auth import get_current_ceo
from app.models import UserAccount

router = APIRouter(prefix="/alerts")


@router.get("", response_model=List[AlertRuleResponse])
async def get_alerts(
    is_active: Optional[bool] = None,
    db: Session = Depends(get_db),
    current_user: UserAccount = Depends(get_current_ceo)
):
    """
    Get all alert rules
    """
    rules = AlertService.get_alert_rules(db, is_active)
    return rules


@router.post("", response_model=AlertRuleResponse, status_code=status.HTTP_201_CREATED)
async def create_alert(
    alert_data: AlertRuleCreate,
    db: Session = Depends(get_db),
    current_user: UserAccount = Depends(get_current_ceo)
):
    """
    Create a new alert rule
    
    Example alert types:
    - BIRTHDAY: Alert for employee birthdays
    - ANNIVERSARY: Alert for work anniversaries
    - THRESHOLD: Alert when metrics exceed thresholds
    """
    rule = AlertService.create_alert_rule(db, alert_data.dict())
    return rule


@router.put("/{rule_id}", response_model=AlertRuleResponse)
async def update_alert(
    rule_id: UUID,
    alert_data: AlertRuleUpdate,
    db: Session = Depends(get_db),
    current_user: UserAccount = Depends(get_current_ceo)
):
    """
    Update an existing alert rule
    """
    rule = AlertService.update_alert_rule(db, rule_id, alert_data.dict(exclude_unset=True))
    
    if not rule:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Alert rule with ID {rule_id} not found"
        )
    
    return rule


@router.delete("/{rule_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_alert(
    rule_id: UUID,
    db: Session = Depends(get_db),
    current_user: UserAccount = Depends(get_current_ceo)
):
    """
    Delete an alert rule
    """
    success = AlertService.delete_alert_rule(db, rule_id)
    
    if not success:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Alert rule with ID {rule_id} not found"
        )
    
    return None


@router.post("/{rule_id}/test")
async def test_alert(
    rule_id: UUID,
    db: Session = Depends(get_db),
    current_user: UserAccount = Depends(get_current_ceo)
):
    """
    Test an alert rule (send test notification)
    TODO: Implement notification sending
    """
    rules = AlertService.get_alert_rules(db)
    rule = next((r for r in rules if r.rule_id == rule_id), None)
    
    if not rule:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Alert rule with ID {rule_id} not found"
        )
    
    return {
        "message": "Alert test would be sent",
        "rule_id": str(rule_id),
        "rule_name": rule.rule_name,
        "recipients": rule.recipients
    }
