"""
Database Service Layer - Business Logic & Queries
"""
from sqlalchemy.orm import Session
from sqlalchemy import text, func, and_, or_
from typing import List, Dict, Any, Optional
from datetime import date, datetime, timedelta
from decimal import Decimal
import uuid

from app.models import Employee, Compensation, Payrun, PayrollPeriod, UserAccount, AlertRule, AlertEvent
from app.schemas import DashboardFilters


class DashboardService:
    """Service for Dashboard-related queries"""
    
    @staticmethod
    def get_summary(db: Session, filters: DashboardFilters) -> Dict[str, Any]:
        """
        Get dashboard summary using stored procedure
        Call: SELECT * FROM integration.api_get_dashboard_summary(:date_from, :date_to, :filters)
        """
        try:
            # Build filters JSON
            filters_json = {
                "dept_ids": filters.dept_ids or [],
                "employment_type": filters.employment_type
            }
            
            # Call stored procedure
            query = text("""
                SELECT * FROM integration.api_get_dashboard_summary(
                    :date_from,
                    :date_to,
                    :filters::json
                )
            """)
            
            result = db.execute(query, {
                "date_from": filters.date_from or date.today() - timedelta(days=365),
                "date_to": filters.date_to or date.today(),
                "filters": str(filters_json).replace("'", '"')
            }).fetchone()
            
            if result:
                return result[0]  # Returns JSON
            
            # Fallback to manual query if stored procedure not available
            return DashboardService._get_summary_fallback(db, filters)
            
        except Exception as e:
            print(f"Error calling stored procedure: {e}")
            # Fallback to manual query
            return DashboardService._get_summary_fallback(db, filters)
    
    @staticmethod
    def _get_summary_fallback(db: Session, filters: DashboardFilters) -> Dict[str, Any]:
        """Fallback manual query for dashboard summary"""
        date_from = filters.date_from or date.today() - timedelta(days=365)
        date_to = filters.date_to or date.today()
        
        # Total Payroll YTD
        total_payroll = db.query(
            func.sum(Payrun.gross_amount)
        ).join(PayrollPeriod).filter(
            and_(
                PayrollPeriod.start_date >= date_from,
                PayrollPeriod.end_date <= date_to
            )
        ).scalar() or Decimal(0)
        
        # Active Headcount
        active_headcount = db.query(func.count(Employee.employee_id)).filter(
            Employee.employment_type == 'ACTIVE'
        ).scalar() or 0
        
        # Average Compensation
        avg_compensation = db.query(
            func.avg(Compensation.amount)
        ).filter(
            and_(
                Compensation.comp_type == 'SALARY',
                Compensation.effective_from <= date_to,
                or_(
                    Compensation.effective_to.is_(None),
                    Compensation.effective_to >= date_from
                )
            )
        ).scalar() or Decimal(0)
        
        # Benefits Cost (placeholder)
        benefits_cost = Decimal(0)
        
        return {
            "totals": {
                "total_payroll_ytd": float(total_payroll),
                "active_headcount": active_headcount,
                "avg_compensation": float(avg_compensation),
                "benefits_cost_ytd": float(benefits_cost)
            },
            "timeseries": [],  # Would need more complex query
            "breakdowns": {}
        }
    
    @staticmethod
    def get_earnings_timeseries(db: Session, date_from: date, date_to: date) -> List[Dict[str, Any]]:
        """Get earnings over time"""
        query = text("""
            SELECT 
                pp.period_code,
                pp.start_date,
                pp.end_date,
                SUM(pr.gross_amount) as total_earnings,
                COUNT(DISTINCT pr.employee_id) as employee_count
            FROM integration.payrun pr
            JOIN integration.payroll_period pp ON pr.period_id = pp.period_id
            WHERE pp.start_date >= :date_from AND pp.end_date <= :date_to
            GROUP BY pp.period_id, pp.period_code, pp.start_date, pp.end_date
            ORDER BY pp.start_date
        """)
        
        results = db.execute(query, {"date_from": date_from, "date_to": date_to}).fetchall()
        
        return [
            {
                "period_code": row[0],
                "start_date": str(row[1]),
                "end_date": str(row[2]),
                "total_earnings": float(row[3]) if row[3] else 0,
                "employee_count": row[4]
            }
            for row in results
        ]


class EmployeeService:
    """Service for Employee-related queries"""
    
    @staticmethod
    def get_employees_list(
        db: Session,
        page: int = 1,
        page_size: int = 20,
        search: Optional[str] = None,
        department: Optional[str] = None,
        status: Optional[str] = None
    ) -> Dict[str, Any]:
        """Get paginated employee list with filters"""
        query = db.query(Employee)
        
        # Apply filters
        if search:
            search_filter = f"%{search}%"
            query = query.filter(
                or_(
                    Employee.full_name.ilike(search_filter),
                    Employee.email.ilike(search_filter),
                    Employee.employee_code.ilike(search_filter)
                )
            )
        
        if status:
            query = query.filter(Employee.employment_type == status)
        
        # Get total count
        total = query.count()
        
        # Paginate
        offset = (page - 1) * page_size
        employees = query.offset(offset).limit(page_size).all()
        
        return {
            "total": total,
            "page": page,
            "page_size": page_size,
            "items": employees
        }
    
    @staticmethod
    def get_employee_detail(db: Session, employee_id: uuid.UUID) -> Optional[Employee]:
        """Get employee by ID"""
        return db.query(Employee).filter(Employee.employee_id == employee_id).first()
    
    @staticmethod
    def get_employee_payruns(db: Session, employee_id: uuid.UUID) -> List[Payrun]:
        """Get employee payruns"""
        return db.query(Payrun).filter(
            Payrun.employee_id == employee_id
        ).order_by(Payrun.created_at.desc()).limit(12).all()
    
    @staticmethod
    def get_employee_compensation(db: Session, employee_id: uuid.UUID) -> List[Compensation]:
        """Get employee compensation history"""
        return db.query(Compensation).filter(
            Compensation.employee_id == employee_id
        ).order_by(Compensation.effective_from.desc()).all()


class AlertService:
    """Service for Alert-related operations"""
    
    @staticmethod
    def get_alert_rules(db: Session, is_active: Optional[bool] = None) -> List[AlertRule]:
        """Get all alert rules"""
        query = db.query(AlertRule)
        if is_active is not None:
            query = query.filter(AlertRule.is_active == is_active)
        return query.all()
    
    @staticmethod
    def create_alert_rule(db: Session, rule_data: Dict[str, Any]) -> AlertRule:
        """Create new alert rule"""
        rule = AlertRule(**rule_data)
        db.add(rule)
        db.commit()
        db.refresh(rule)
        return rule
    
    @staticmethod
    def update_alert_rule(db: Session, rule_id: uuid.UUID, rule_data: Dict[str, Any]) -> Optional[AlertRule]:
        """Update alert rule"""
        rule = db.query(AlertRule).filter(AlertRule.rule_id == rule_id).first()
        if rule:
            for key, value in rule_data.items():
                setattr(rule, key, value)
            db.commit()
            db.refresh(rule)
        return rule
    
    @staticmethod
    def delete_alert_rule(db: Session, rule_id: uuid.UUID) -> bool:
        """Delete alert rule"""
        rule = db.query(AlertRule).filter(AlertRule.rule_id == rule_id).first()
        if rule:
            db.delete(rule)
            db.commit()
            return True
        return False


class SyncService:
    """Service for ETL Sync operations"""
    
    @staticmethod
    def run_full_etl(db: Session) -> Dict[str, Any]:
        """Run full ETL process"""
        try:
            query = text("SELECT * FROM integration.run_full_etl()")
            results = db.execute(query).fetchall()
            
            steps = [
                {
                    "step": row[0],
                    "status": row[1],
                    "message": row[2],
                    "duration": str(row[3]) if row[3] else None
                }
                for row in results
            ]
            
            success = all(step["status"] == "SUCCESS" for step in steps if step["status"] != "INFO")
            
            return {
                "steps": steps,
                "success": success,
                "total_steps": len(steps)
            }
        except Exception as e:
            return {
                "steps": [{"step": "ETL", "status": "FAILED", "message": str(e), "duration": None}],
                "success": False,
                "total_steps": 0
            }
    
    @staticmethod
    def get_sync_status(db: Session) -> Dict[str, Any]:
        """Get last sync status"""
        try:
            query = text("""
                SELECT 
                    sync_id, source, target_table, record_count, status, synced_at
                FROM integration.sync_log
                ORDER BY synced_at DESC
                LIMIT 1
            """)
            result = db.execute(query).fetchone()
            
            if result:
                return {
                    "last_sync": result[5],
                    "status": result[4],
                    "records_synced": result[3],
                    "message": f"Last synced: {result[1]} -> {result[2]}"
                }
            
            return {
                "last_sync": None,
                "status": "NEVER_RUN",
                "records_synced": 0,
                "message": "No sync history found"
            }
        except Exception as e:
            return {
                "last_sync": None,
                "status": "ERROR",
                "records_synced": 0,
                "message": str(e)
            }
