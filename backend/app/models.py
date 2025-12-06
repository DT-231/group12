"""
Database Models for Integration Schema
"""
from sqlalchemy import Column, String, Integer, Numeric, Date, DateTime, Boolean, ForeignKey, JSON, Text, UUID
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
from app.database import Base
import uuid


class Employee(Base):
    """Integration Employee Model"""
    __tablename__ = "employee"
    __table_args__ = {"schema": "integration"}
    
    employee_id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    employee_code = Column(String(50), unique=True, nullable=False, index=True)
    full_name = Column(String(300))
    personal_info = Column(JSON)  # JSONB field containing personal details
    dob = Column(Date)  # Date of birth
    gender = Column(String(20))
    contact = Column(JSON)  # JSONB field containing contact information
    email = Column(String(255))
    hire_date = Column(Date)
    termination_date = Column(Date)
    employment_type = Column(String(30))
    status_lookup_id = Column(UUID(as_uuid=True), ForeignKey("integration.lookup.lookup_id"))
    education = Column(JSON)  # JSONB field containing education history
    is_shareholder = Column(Boolean, default=False)
    shareholder_id = Column(String(100))
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    updated_at = Column(DateTime(timezone=True), onupdate=func.now())
    
    # Relationships
    compensations = relationship("Compensation", back_populates="employee")
    payruns = relationship("Payrun", back_populates="employee")
    status_lookup = relationship("Lookup", foreign_keys=[status_lookup_id])


class Lookup(Base):
    """Integration Lookup Table"""
    __tablename__ = "lookup"
    __table_args__ = {"schema": "integration"}
    
    lookup_id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    type = Column(String(50), nullable=False, index=True)
    code = Column(String(100), nullable=False, index=True)
    name = Column(String(255))
    value = Column(Numeric(15, 2))
    extra_data = Column("metadata", JSON)  # 'metadata' is reserved, so we map it with a different Python name
    is_active = Column(Boolean, default=True)
    created_at = Column(DateTime(timezone=True), server_default=func.now())


class PayrollPeriod(Base):
    """Integration Payroll Period"""
    __tablename__ = "payroll_period"
    __table_args__ = {"schema": "integration"}
    
    period_id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    code = Column(String(50), unique=True, nullable=False)
    start_date = Column(Date, nullable=False)
    end_date = Column(Date, nullable=False)
    payment_date = Column(Date)
    status_lookup_id = Column(UUID(as_uuid=True), ForeignKey("integration.lookup.lookup_id"))
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    
    # Relationships
    payruns = relationship("Payrun", back_populates="period")


class Compensation(Base):
    """Integration Compensation"""
    __tablename__ = "compensation"
    __table_args__ = {"schema": "integration"}
    
    compensation_id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    employee_id = Column(UUID(as_uuid=True), ForeignKey("integration.employee.employee_id"))
    comp_type = Column(String(50))
    type_lookup_id = Column(UUID(as_uuid=True), ForeignKey("integration.lookup.lookup_id"))
    amount = Column(Numeric(15, 2))
    currency = Column(String(10))
    is_recurring = Column(Boolean)
    is_taxable = Column(Boolean)
    effective_from = Column(Date)
    effective_to = Column(Date)
    reason = Column(Text)
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    
    # Relationships
    employee = relationship("Employee", back_populates="compensations")


class Payrun(Base):
    """Integration Payrun"""
    __tablename__ = "payrun"
    __table_args__ = {"schema": "integration"}
    
    payrun_id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    period_id = Column(UUID(as_uuid=True), ForeignKey("integration.payroll_period.period_id"))
    employee_id = Column(UUID(as_uuid=True), ForeignKey("integration.employee.employee_id"))
    account_id = Column(UUID(as_uuid=True))
    gross_amount = Column(Numeric(15, 2))
    total_deductions = Column(Numeric(15, 2))
    net_amount = Column(Numeric(15, 2))
    payment_status = Column(String(50))
    payment_ref = Column(String(255))
    paid_at = Column(DateTime(timezone=True))
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    
    # Relationships
    period = relationship("PayrollPeriod", back_populates="payruns")
    employee = relationship("Employee", back_populates="payruns")
    lines = relationship("PayrunLine", back_populates="payrun")


class PayrunLine(Base):
    """Integration Payrun Line"""
    __tablename__ = "payrun_line"
    __table_args__ = {"schema": "integration"}
    
    line_id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    payrun_id = Column(UUID(as_uuid=True), ForeignKey("integration.payrun.payrun_id"))
    line_type_lookup_id = Column(UUID(as_uuid=True), ForeignKey("integration.lookup.lookup_id"))
    source_table = Column(String(100))
    source_id = Column(UUID(as_uuid=True))
    description = Column(Text)
    quantity = Column(Numeric(10, 2))
    rate = Column(Numeric(15, 2))
    amount = Column(Numeric(15, 2))
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    
    # Relationships
    payrun = relationship("Payrun", back_populates="lines")


class Organization(Base):
    """Integration Organization"""
    __tablename__ = "organization"
    __table_args__ = {"schema": "integration"}
    
    org_id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    org_code = Column(String(50), unique=True)
    org_name = Column(String(255))
    parent_id = Column(UUID(as_uuid=True), ForeignKey("integration.organization.org_id"))
    org_type = Column(String(50))
    is_active = Column(Boolean, default=True)
    created_at = Column(DateTime(timezone=True), server_default=func.now())


class UserAccount(Base):
    """Integration User Account for Authentication"""
    __tablename__ = "user_account"
    __table_args__ = {"schema": "integration"}
    
    user_id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    employee_id = Column(UUID(as_uuid=True), ForeignKey("integration.employee.employee_id"))
    username = Column(String(100), unique=True, nullable=False)
    email = Column(String(255))
    password_hash = Column(String(255))  # Database column is password_hash, not hashed_password
    roles = Column(JSON)  # Database column is roles (JSONB), not role
    is_active = Column(Boolean, default=True)
    last_login = Column(DateTime(timezone=True))
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    
    @property
    def hashed_password(self):
        """Alias for password_hash to maintain compatibility with auth code"""
        return self.password_hash
    
    @property
    def role(self):
        """Extract primary role from roles JSON"""
        if isinstance(self.roles, list) and len(self.roles) > 0:
            return self.roles[0]
        elif isinstance(self.roles, dict):
            return self.roles.get('primary', 'EMPLOYEE')
        return 'EMPLOYEE'


class AlertRule(Base):
    """Integration Alert Rules"""
    __tablename__ = "alert_rule"
    __table_args__ = {"schema": "integration"}
    
    rule_id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    rule_name = Column(String(255), nullable=False)
    rule_type = Column(String(50))  # BIRTHDAY, ANNIVERSARY, THRESHOLD
    params = Column(JSON)
    recipients = Column(JSON)
    is_active = Column(Boolean, default=True)
    created_at = Column(DateTime(timezone=True), server_default=func.now())


class AlertEvent(Base):
    """Integration Alert Events"""
    __tablename__ = "alert_event"
    __table_args__ = {"schema": "integration"}
    
    event_id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    rule_id = Column(UUID(as_uuid=True), ForeignKey("integration.alert_rule.rule_id"))
    event_data = Column(JSON)
    fired_at = Column(DateTime(timezone=True), server_default=func.now())
    status = Column(String(50))
