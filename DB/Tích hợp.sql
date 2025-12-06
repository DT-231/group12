CREATE TABLE "lookup" (
  "lookup_id" uuid PRIMARY KEY,
  "type" varchar(50) NOT NULL,
  "code" varchar(50) NOT NULL,
  "name" varchar(200) NOT NULL,
  "value" numeric(14,6),
  "metadata" jsonb,
  "is_active" boolean DEFAULT true,
  "created_at" timestamptz DEFAULT (now())
);

CREATE TABLE "bank" (
  "bank_id" uuid PRIMARY KEY,
  "bank_code" varchar(50) UNIQUE NOT NULL,
  "bank_name" varchar(255) NOT NULL,
  "swift_code" varchar(20),
  "country_code" char(2) DEFAULT 'VN',
  "is_active" boolean DEFAULT true,
  "created_at" timestamptz DEFAULT (now())
);

CREATE TABLE "organization" (
  "org_id" uuid PRIMARY KEY,
  "org_type" varchar(20) NOT NULL,
  "code" varchar(50) UNIQUE NOT NULL,
  "name" varchar(255) NOT NULL,
  "parent_id" uuid,
  "manager_employee_id" uuid,
  "contact" jsonb,
  "is_active" boolean DEFAULT true,
  "created_at" timestamptz DEFAULT (now()),
  "updated_at" timestamptz DEFAULT (now())
);

CREATE TABLE "position" (
  "position_id" uuid PRIMARY KEY,
  "code" varchar(50) UNIQUE,
  "name" varchar(200) NOT NULL,
  "level_lookup_id" uuid,
  "job_family" varchar(100),
  "is_active" boolean DEFAULT true,
  "created_at" timestamptz DEFAULT (now())
);

CREATE TABLE "employee" (
  "employee_id" uuid PRIMARY KEY,
  "employee_code" varchar(50) UNIQUE NOT NULL,
  "full_name" varchar(300) NOT NULL,
  "personal_info" jsonb NOT NULL,
  "dob" date,
  "gender" varchar(20),
  "contact" jsonb,
  "email" varchar(255),
  "hire_date" date NOT NULL,
  "termination_date" date,
  "employment_type" varchar(30),
  "status_lookup_id" uuid NOT NULL,
  "education" jsonb,
  "is_shareholder" boolean DEFAULT false,
  "shareholder_id" varchar(100),
  "created_at" timestamptz DEFAULT (now()),
  "updated_at" timestamptz DEFAULT (now())
);

CREATE TABLE "employee_assignment" (
  "assignment_id" uuid PRIMARY KEY,
  "employee_id" uuid NOT NULL,
  "position_id" uuid,
  "department_id" uuid NOT NULL,
  "start_date" date NOT NULL,
  "end_date" date,
  "is_primary" boolean DEFAULT true,
  "created_at" timestamptz DEFAULT (now())
);

CREATE TABLE "compensation" (
  "compensation_id" uuid PRIMARY KEY,
  "employee_id" uuid NOT NULL,
  "comp_type" varchar(20) NOT NULL,
  "type_lookup_id" uuid NOT NULL,
  "amount" numeric(14,2) NOT NULL,
  "currency" char(3) DEFAULT 'VND',
  "is_recurring" boolean DEFAULT false,
  "is_taxable" boolean DEFAULT true,
  "effective_from" date NOT NULL,
  "effective_to" date,
  "reason" text,
  "approved_by" varchar(100),
  "metadata" jsonb,
  "created_at" timestamptz DEFAULT (now())
);

CREATE TABLE "time_entry" (
  "entry_id" uuid PRIMARY KEY,
  "employee_id" uuid NOT NULL,
  "entry_type" varchar(20) NOT NULL,
  "type_lookup_id" uuid NOT NULL,
  "date_from" date NOT NULL,
  "date_to" date NOT NULL,
  "quantity" numeric(6,2) NOT NULL,
  "rate_multiplier" numeric(6,3),
  "status" varchar(20) DEFAULT 'APPROVED',
  "approved_by" varchar(100),
  "approved_at" timestamptz,
  "metadata" jsonb,
  "created_at" timestamptz DEFAULT (now())
);

CREATE TABLE "tax_insurance_rate" (
  "rate_id" uuid PRIMARY KEY,
  "rate_category" varchar(20) NOT NULL,
  "type_lookup_id" uuid,
  "bracket_min" numeric(14,2),
  "bracket_max" numeric(14,2),
  "employee_rate_percent" numeric(5,2) NOT NULL,
  "employer_rate_percent" numeric(5,2),
  "deduction_amount" numeric(14,2) DEFAULT 0,
  "max_base" numeric(14,2),
  "effective_from" date NOT NULL,
  "effective_to" date,
  "created_at" timestamptz DEFAULT (now())
);

CREATE TABLE "holiday" (
  "holiday_id" uuid PRIMARY KEY,
  "name" varchar(255) NOT NULL,
  "date" date NOT NULL,
  "is_recurring" boolean DEFAULT false,
  "org_id" uuid,
  "created_at" timestamptz DEFAULT (now())
);

CREATE TABLE "benefit_plan" (
  "plan_id" uuid PRIMARY KEY,
  "code" varchar(100) UNIQUE,
  "name" varchar(255) NOT NULL,
  "description" text,
  "is_active" boolean DEFAULT true,
  "created_at" timestamptz DEFAULT (now())
);

CREATE TABLE "benefit_enrollment" (
  "enrollment_id" uuid PRIMARY KEY,
  "employee_id" uuid NOT NULL,
  "plan_id" uuid NOT NULL,
  "start_date" date NOT NULL,
  "end_date" date,
  "employer_contribution" numeric(12,2) DEFAULT 0,
  "employee_contribution" numeric(12,2) DEFAULT 0,
  "is_active" boolean DEFAULT true,
  "created_at" timestamptz DEFAULT (now())
);

CREATE TABLE "bank_account" (
  "account_id" uuid PRIMARY KEY,
  "employee_id" uuid NOT NULL,
  "bank_id" uuid NOT NULL,
  "account_number" varchar(100) NOT NULL,
  "account_holder" varchar(255),
  "branch" varchar(255),
  "is_primary" boolean DEFAULT true,
  "is_active" boolean DEFAULT true,
  "created_at" timestamptz DEFAULT (now())
);

CREATE TABLE "payroll_period" (
  "period_id" uuid PRIMARY KEY,
  "code" varchar(50) UNIQUE NOT NULL,
  "start_date" date NOT NULL,
  "end_date" date NOT NULL,
  "payment_date" date,
  "status_lookup_id" uuid NOT NULL,
  "metadata" jsonb,
  "created_at" timestamptz DEFAULT (now())
);

CREATE TABLE "payrun" (
  "payrun_id" uuid PRIMARY KEY,
  "period_id" uuid NOT NULL,
  "employee_id" uuid NOT NULL,
  "account_id" uuid,
  "gross_amount" numeric(14,2) DEFAULT 0,
  "total_deductions" numeric(14,2) DEFAULT 0,
  "payment_status" varchar(20) DEFAULT 'PENDING',
  "payment_ref" varchar(255),
  "paid_at" timestamptz,
  "created_at" timestamptz DEFAULT (now())
);

CREATE TABLE "payrun_line" (
  "line_id" uuid PRIMARY KEY,
  "payrun_id" uuid NOT NULL,
  "line_type_lookup_id" uuid NOT NULL,
  "source_table" varchar(50),
  "source_id" uuid,
  "description" text,
  "quantity" numeric(10,2) DEFAULT 1,
  "rate" numeric(14,2) DEFAULT 0,
  "amount" numeric(14,2) NOT NULL,
  "created_at" timestamptz DEFAULT (now())
);

CREATE TABLE "user_account" (
  "user_id" uuid PRIMARY KEY,
  "username" varchar(100) UNIQUE NOT NULL,
  "email" varchar(255) UNIQUE,
  "password_hash" varchar(255),
  "employee_id" uuid,
  "roles" jsonb,
  "is_active" boolean DEFAULT true,
  "last_login" timestamptz,
  "created_at" timestamptz DEFAULT (now())
);

CREATE TABLE "audit_log" (
  "audit_id" uuid PRIMARY KEY,
  "entity_type" varchar(50) NOT NULL,
  "entity_id" uuid,
  "action" varchar(20) NOT NULL,
  "user_id" uuid,
  "changes" jsonb,
  "timestamp" timestamptz DEFAULT (now())
);

CREATE TABLE "sync_log" (
  "sync_id" uuid PRIMARY KEY,
  "source" varchar(20) NOT NULL,
  "target_table" varchar(50) NOT NULL,
  "record_count" int,
  "status" varchar(20) DEFAULT 'SUCCESS',
  "error_msg" text,
  "synced_at" timestamptz DEFAULT (now())
);

CREATE INDEX "idx_lookup_type" ON "lookup" ("type");

CREATE UNIQUE INDEX "uniq_lookup_type_code" ON "lookup" ("type", "code");

CREATE INDEX "idx_bank_code" ON "bank" ("bank_code");

CREATE INDEX "idx_org_type" ON "organization" ("org_type");

CREATE INDEX "idx_org_parent" ON "organization" ("parent_id");

CREATE INDEX "idx_org_manager" ON "organization" ("manager_employee_id");

CREATE INDEX "idx_position_level" ON "position" ("level_lookup_id");

CREATE INDEX "idx_employee_code" ON "employee" ("employee_code");

CREATE INDEX "idx_employee_status" ON "employee" ("status_lookup_id");

CREATE INDEX "idx_employee_fullname" ON "employee" ("full_name");

CREATE INDEX "idx_employee_dob" ON "employee" ("dob");

CREATE INDEX "idx_employee_hire_date" ON "employee" ("hire_date");

CREATE INDEX "idx_assignment_emp" ON "employee_assignment" ("employee_id");

CREATE INDEX "idx_current_assignment" ON "employee_assignment" ("employee_id", "end_date");

CREATE INDEX "idx_assignment_dept" ON "employee_assignment" ("department_id");

CREATE INDEX "idx_comp_emp" ON "compensation" ("employee_id");

CREATE INDEX "idx_comp_type" ON "compensation" ("type_lookup_id");

CREATE INDEX "idx_comp_effective" ON "compensation" ("employee_id", "effective_from", "effective_to");

CREATE INDEX "idx_time_emp" ON "time_entry" ("employee_id");

CREATE INDEX "idx_time_dates" ON "time_entry" ("date_from", "date_to");

CREATE INDEX "idx_time_type" ON "time_entry" ("entry_type", "type_lookup_id");

CREATE INDEX "idx_rate_category" ON "tax_insurance_rate" ("rate_category");

CREATE INDEX "idx_rate_effective" ON "tax_insurance_rate" ("effective_from", "effective_to");

CREATE INDEX "idx_holiday_date" ON "holiday" ("date");

CREATE INDEX "idx_holiday_org" ON "holiday" ("org_id");

CREATE INDEX "idx_benefit_emp" ON "benefit_enrollment" ("employee_id");

CREATE INDEX "idx_benefit_plan" ON "benefit_enrollment" ("plan_id");

CREATE INDEX "idx_bank_account_emp" ON "bank_account" ("employee_id");

CREATE INDEX "idx_bank_account_bank" ON "bank_account" ("bank_id");

CREATE UNIQUE INDEX "uniq_emp_account" ON "bank_account" ("employee_id", "account_number");

CREATE INDEX "idx_period_dates" ON "payroll_period" ("start_date", "end_date");

CREATE INDEX "idx_period_status" ON "payroll_period" ("status_lookup_id");

CREATE INDEX "idx_payrun_period" ON "payrun" ("period_id");

CREATE INDEX "idx_payrun_emp" ON "payrun" ("employee_id");

CREATE INDEX "idx_payrun_paid_at" ON "payrun" ("paid_at");

CREATE UNIQUE INDEX "uniq_payrun" ON "payrun" ("period_id", "employee_id");

CREATE INDEX "idx_payrunline_payrun" ON "payrun_line" ("payrun_id");

CREATE INDEX "idx_payrunline_type" ON "payrun_line" ("line_type_lookup_id");

CREATE INDEX "idx_payrunline_source" ON "payrun_line" ("source_table", "source_id");

CREATE INDEX "idx_user_employee" ON "user_account" ("employee_id");

CREATE INDEX "idx_audit_entity" ON "audit_log" ("entity_type", "entity_id");

CREATE INDEX "idx_audit_timestamp" ON "audit_log" ("timestamp");

CREATE INDEX "idx_sync_source" ON "sync_log" ("source");

CREATE INDEX "idx_sync_timestamp" ON "sync_log" ("synced_at");

COMMENT ON TABLE "lookup" IS 'Master lookup table for all reference data.
Examples:
- (STATUS, ACTIVE, ''Active'')
- (OVERTIME, WEEKDAY, ''Weekday OT'', 1.5)
- (POSITION_LEVEL, SENIOR, ''Senior'', 3)
';

COMMENT ON COLUMN "lookup"."lookup_id" IS 'gen_random_uuid()';

COMMENT ON COLUMN "lookup"."type" IS 'STATUS|LEAVE|PAYMENT|COMPENSATION|OVERTIME|INSURANCE|PAYSLIP|POSITION_LEVEL';

COMMENT ON COLUMN "lookup"."value" IS 'For numeric lookups like overtime multipliers';

COMMENT ON TABLE "bank" IS 'NEW: Normalized bank master table
Eliminates redundancy from employee_bank_account
';

COMMENT ON COLUMN "bank"."bank_id" IS 'gen_random_uuid()';

COMMENT ON TABLE "organization" IS 'Unified organization hierarchy:
- LOCATION (country/city level)
- BRANCH (office/facility level)
- DEPARTMENT (team/division level)
';

COMMENT ON COLUMN "organization"."org_id" IS 'gen_random_uuid()';

COMMENT ON COLUMN "organization"."org_type" IS 'LOCATION|BRANCH|DEPARTMENT';

COMMENT ON COLUMN "organization"."parent_id" IS 'Self-referencing hierarchy';

COMMENT ON COLUMN "organization"."manager_employee_id" IS 'Department/branch manager';

COMMENT ON COLUMN "organization"."contact" IS '{"phone": "...", "email": "...", "address": "..."}';

COMMENT ON TABLE "position" IS 'Job positions with standardized levels via lookup table.
Example: (Software Engineer, level=SENIOR, family=IT)
';

COMMENT ON COLUMN "position"."position_id" IS 'gen_random_uuid()';

COMMENT ON COLUMN "position"."level_lookup_id" IS 'FIXED: Reference to lookup instead of varchar';

COMMENT ON COLUMN "position"."job_family" IS 'IT, Finance, Marketing, Sales, etc.';

COMMENT ON TABLE "employee" IS 'Core employee table.
Constraints:
- termination_date IS NULL OR termination_date >= hire_date
';

COMMENT ON COLUMN "employee"."employee_id" IS 'gen_random_uuid()';

COMMENT ON COLUMN "employee"."employee_code" IS 'Business key for syncing';

COMMENT ON COLUMN "employee"."full_name" IS 'Computed from personal_info for fast search';

COMMENT ON COLUMN "employee"."personal_info" IS '{"first": "...", "middle": "...", "last": "...", "id_number": "...", "ethnicity": "..."}';

COMMENT ON COLUMN "employee"."dob" IS 'Extracted for birthday queries';

COMMENT ON COLUMN "employee"."gender" IS 'Extracted for filtering';

COMMENT ON COLUMN "employee"."contact" IS '{"phone": "...", "email": "...", "address": {...}}';

COMMENT ON COLUMN "employee"."email" IS 'Duplicate from contact for indexing';

COMMENT ON COLUMN "employee"."termination_date" IS 'CHECK: >= hire_date';

COMMENT ON COLUMN "employee"."employment_type" IS 'FULL_TIME|PART_TIME|CONTRACT';

COMMENT ON COLUMN "employee"."education" IS 'Array: [{"degree": "...", "institution": "...", "year": ...}, ...]';

COMMENT ON TABLE "employee_assignment" IS 'Historical record of position assignments.
Constraints:
- end_date IS NULL OR end_date >= start_date

Query current assignment:
WHERE end_date IS NULL OR end_date >= CURRENT_DATE
';

COMMENT ON COLUMN "employee_assignment"."assignment_id" IS 'gen_random_uuid()';

COMMENT ON COLUMN "employee_assignment"."end_date" IS 'NULL = current assignment';

COMMENT ON COLUMN "employee_assignment"."is_primary" IS 'Primary position for employees with multiple roles';

COMMENT ON TABLE "compensation" IS 'NORMALIZED: Removed type_code field.
Get code via: JOIN lookup ON compensation.type_lookup_id = lookup.lookup_id

Constraints:
- amount >= 0
- effective_to IS NULL OR effective_to >= effective_from
';

COMMENT ON COLUMN "compensation"."compensation_id" IS 'gen_random_uuid()';

COMMENT ON COLUMN "compensation"."comp_type" IS 'SALARY|ALLOWANCE|BONUS|DEDUCTION';

COMMENT ON COLUMN "compensation"."type_lookup_id" IS 'FIXED: Removed redundant type_code';

COMMENT ON COLUMN "compensation"."amount" IS 'CHECK: >= 0';

COMMENT ON COLUMN "compensation"."is_recurring" IS 'Monthly recurring?';

COMMENT ON COLUMN "compensation"."is_taxable" IS 'Subject to income tax?';

COMMENT ON COLUMN "compensation"."effective_to" IS 'NULL = ongoing';

COMMENT ON TABLE "time_entry" IS 'Unified table for overtime and leave records.
Constraints:
- quantity > 0
- date_to >= date_from
- For OVERTIME: hours <= 24
';

COMMENT ON COLUMN "time_entry"."entry_id" IS 'gen_random_uuid()';

COMMENT ON COLUMN "time_entry"."entry_type" IS 'OVERTIME|LEAVE';

COMMENT ON COLUMN "time_entry"."type_lookup_id" IS 'Overtime rate type or leave type';

COMMENT ON COLUMN "time_entry"."quantity" IS 'Hours for OT, days for leave. CHECK: > 0';

COMMENT ON COLUMN "time_entry"."rate_multiplier" IS 'For overtime: 1.5x, 2.0x, 3.0x';

COMMENT ON COLUMN "time_entry"."status" IS 'PENDING|APPROVED|REJECTED';

COMMENT ON TABLE "tax_insurance_rate" IS 'Combined tax and insurance rates table.

Tax example:
- bracket_min=5000000, bracket_max=10000000, rate=10%

Insurance example:
- type=SOCIAL, employee_rate=8%, employer_rate=17.5%

Constraints:
- bracket_max IS NULL OR bracket_max > bracket_min
- effective_to IS NULL OR effective_to >= effective_from
';

COMMENT ON COLUMN "tax_insurance_rate"."rate_id" IS 'gen_random_uuid()';

COMMENT ON COLUMN "tax_insurance_rate"."rate_category" IS 'TAX|INSURANCE';

COMMENT ON COLUMN "tax_insurance_rate"."type_lookup_id" IS 'For insurance: SOCIAL|HEALTH|UNEMPLOYMENT';

COMMENT ON COLUMN "tax_insurance_rate"."bracket_min" IS 'For tax brackets. CHECK: >= 0';

COMMENT ON COLUMN "tax_insurance_rate"."bracket_max" IS 'NULL = infinity';

COMMENT ON COLUMN "tax_insurance_rate"."employee_rate_percent" IS 'CHECK: >= 0';

COMMENT ON COLUMN "tax_insurance_rate"."employer_rate_percent" IS 'CHECK: >= 0';

COMMENT ON COLUMN "tax_insurance_rate"."deduction_amount" IS 'Fixed deduction per bracket';

COMMENT ON COLUMN "tax_insurance_rate"."max_base" IS 'Max salary base for insurance calculation';

COMMENT ON COLUMN "tax_insurance_rate"."effective_to" IS 'NULL = current';

COMMENT ON TABLE "holiday" IS 'Public holidays and company-specific holidays.
Global holidays: org_id IS NULL
Branch-specific: org_id = branch_org_id
';

COMMENT ON COLUMN "holiday"."holiday_id" IS 'gen_random_uuid()';

COMMENT ON COLUMN "holiday"."is_recurring" IS 'Annual recurrence (e.g., New Year)';

COMMENT ON COLUMN "holiday"."org_id" IS 'NULL = global holiday for all';

COMMENT ON TABLE "benefit_plan" IS 'Health insurance, gym membership, meal vouchers, etc.';

COMMENT ON COLUMN "benefit_plan"."plan_id" IS 'gen_random_uuid()';

COMMENT ON TABLE "benefit_enrollment" IS 'NORMALIZED: Split contributions into separate columns
instead of JSONB for better queryability.

Constraints:
- employer_contribution >= 0
- employee_contribution >= 0
- end_date IS NULL OR end_date >= start_date
';

COMMENT ON COLUMN "benefit_enrollment"."enrollment_id" IS 'gen_random_uuid()';

COMMENT ON COLUMN "benefit_enrollment"."end_date" IS 'NULL = active';

COMMENT ON COLUMN "benefit_enrollment"."employer_contribution" IS 'FIXED: Split from JSONB';

COMMENT ON COLUMN "benefit_enrollment"."employee_contribution" IS 'FIXED: Split from JSONB';

COMMENT ON TABLE "bank_account" IS 'NORMALIZED: Removed redundant bank_code and bank_name.
Get bank details via: JOIN bank ON bank_account.bank_id = bank.bank_id
';

COMMENT ON COLUMN "bank_account"."account_id" IS 'gen_random_uuid()';

COMMENT ON COLUMN "bank_account"."bank_id" IS 'FIXED: Reference instead of duplicate';

COMMENT ON COLUMN "bank_account"."account_holder" IS 'Account name (may differ from employee name)';

COMMENT ON COLUMN "bank_account"."branch" IS 'Bank branch name';

COMMENT ON COLUMN "bank_account"."is_primary" IS 'Primary account for salary payment';

COMMENT ON TABLE "payroll_period" IS 'Payroll cycles: monthly, bi-weekly, weekly, etc.
Constraints:
- end_date >= start_date
';

COMMENT ON COLUMN "payroll_period"."period_id" IS 'gen_random_uuid()';

COMMENT ON COLUMN "payroll_period"."code" IS 'e.g., 2025-01, 2025-02';

COMMENT ON COLUMN "payroll_period"."payment_date" IS 'Actual payment date';

COMMENT ON COLUMN "payroll_period"."status_lookup_id" IS 'DRAFT|APPROVED|PAID|CLOSED';

COMMENT ON TABLE "payrun" IS 'NORMALIZED: Removed net_amount computed field.

Calculate net_amount:
net_amount = gross_amount - total_deductions

Use view: payrun_with_net for applications.
';

COMMENT ON COLUMN "payrun"."payrun_id" IS 'gen_random_uuid()';

COMMENT ON COLUMN "payrun"."account_id" IS 'Target bank account';

COMMENT ON COLUMN "payrun"."gross_amount" IS 'Total earnings. CHECK: >= 0';

COMMENT ON COLUMN "payrun"."total_deductions" IS 'Total deductions. CHECK: >= 0';

COMMENT ON COLUMN "payrun"."payment_status" IS 'PENDING|PROCESSING|PAID|FAILED';

COMMENT ON COLUMN "payrun"."payment_ref" IS 'Bank transaction reference';

COMMENT ON COLUMN "payrun"."paid_at" IS 'Actual payment timestamp';

COMMENT ON TABLE "payrun_line" IS 'Detailed breakdown of payslip:

Earnings (positive amount):
- Basic salary: 15,000,000
- Transport allowance: 1,000,000
- Overtime: 2,000,000

Deductions (negative amount):
- Personal income tax: -1,500,000
- Social insurance: -1,200,000

Sum(amount) should equal payrun.gross_amount - payrun.total_deductions
';

COMMENT ON COLUMN "payrun_line"."line_id" IS 'gen_random_uuid()';

COMMENT ON COLUMN "payrun_line"."line_type_lookup_id" IS 'BASIC_SALARY|ALLOWANCE|OVERTIME|TAX|INSURANCE';

COMMENT ON COLUMN "payrun_line"."source_table" IS 'compensation|time_entry|tax_insurance_rate';

COMMENT ON COLUMN "payrun_line"."source_id" IS 'FK to source record';

COMMENT ON COLUMN "payrun_line"."description" IS 'Human-readable description';

COMMENT ON COLUMN "payrun_line"."quantity" IS 'Hours, days, units. CHECK: >= 0';

COMMENT ON COLUMN "payrun_line"."rate" IS 'Per-unit rate. CHECK: >= 0';

COMMENT ON COLUMN "payrun_line"."amount" IS 'Total = quantity * rate. Can be negative for deductions';

COMMENT ON TABLE "user_account" IS 'Application user accounts with role-based access control';

COMMENT ON COLUMN "user_account"."user_id" IS 'gen_random_uuid()';

COMMENT ON COLUMN "user_account"."password_hash" IS 'bcrypt or argon2';

COMMENT ON COLUMN "user_account"."employee_id" IS 'Link to employee record';

COMMENT ON COLUMN "user_account"."roles" IS 'Array: ["admin", "payroll_manager", "hr_staff"]';

COMMENT ON TABLE "audit_log" IS 'Complete audit trail for compliance.
Records all changes to critical data.
';

COMMENT ON COLUMN "audit_log"."audit_id" IS 'gen_random_uuid()';

COMMENT ON COLUMN "audit_log"."entity_type" IS 'employee|payrun|compensation|etc.';

COMMENT ON COLUMN "audit_log"."entity_id" IS 'ID of the affected record';

COMMENT ON COLUMN "audit_log"."action" IS 'CREATE|UPDATE|DELETE|APPROVE';

COMMENT ON COLUMN "audit_log"."changes" IS '{"field": {"old": ..., "new": ...}}';

COMMENT ON TABLE "sync_log" IS 'ETL/sync tracking between HR and Payroll databases.
Helps troubleshoot integration issues.
';

COMMENT ON COLUMN "sync_log"."sync_id" IS 'gen_random_uuid()';

COMMENT ON COLUMN "sync_log"."source" IS 'HR_DB|PAYROLL_DB';

COMMENT ON COLUMN "sync_log"."record_count" IS 'Number of records synced';

COMMENT ON COLUMN "sync_log"."status" IS 'SUCCESS|FAILED|PARTIAL';

ALTER TABLE "organization" ADD FOREIGN KEY ("parent_id") REFERENCES "organization" ("org_id");

ALTER TABLE "organization" ADD FOREIGN KEY ("manager_employee_id") REFERENCES "employee" ("employee_id");

ALTER TABLE "position" ADD FOREIGN KEY ("level_lookup_id") REFERENCES "lookup" ("lookup_id");

ALTER TABLE "employee" ADD FOREIGN KEY ("status_lookup_id") REFERENCES "lookup" ("lookup_id");

ALTER TABLE "employee_assignment" ADD FOREIGN KEY ("employee_id") REFERENCES "employee" ("employee_id");

ALTER TABLE "employee_assignment" ADD FOREIGN KEY ("position_id") REFERENCES "position" ("position_id");

ALTER TABLE "employee_assignment" ADD FOREIGN KEY ("department_id") REFERENCES "organization" ("org_id");

ALTER TABLE "compensation" ADD FOREIGN KEY ("employee_id") REFERENCES "employee" ("employee_id");

ALTER TABLE "compensation" ADD FOREIGN KEY ("type_lookup_id") REFERENCES "lookup" ("lookup_id");

ALTER TABLE "time_entry" ADD FOREIGN KEY ("employee_id") REFERENCES "employee" ("employee_id");

ALTER TABLE "time_entry" ADD FOREIGN KEY ("type_lookup_id") REFERENCES "lookup" ("lookup_id");

ALTER TABLE "tax_insurance_rate" ADD FOREIGN KEY ("type_lookup_id") REFERENCES "lookup" ("lookup_id");

ALTER TABLE "holiday" ADD FOREIGN KEY ("org_id") REFERENCES "organization" ("org_id");

ALTER TABLE "benefit_enrollment" ADD FOREIGN KEY ("employee_id") REFERENCES "employee" ("employee_id");

ALTER TABLE "benefit_enrollment" ADD FOREIGN KEY ("plan_id") REFERENCES "benefit_plan" ("plan_id");

ALTER TABLE "bank_account" ADD FOREIGN KEY ("employee_id") REFERENCES "employee" ("employee_id");

ALTER TABLE "bank_account" ADD FOREIGN KEY ("bank_id") REFERENCES "bank" ("bank_id");

ALTER TABLE "payroll_period" ADD FOREIGN KEY ("status_lookup_id") REFERENCES "lookup" ("lookup_id");

ALTER TABLE "payrun" ADD FOREIGN KEY ("period_id") REFERENCES "payroll_period" ("period_id");

ALTER TABLE "payrun" ADD FOREIGN KEY ("employee_id") REFERENCES "employee" ("employee_id");

ALTER TABLE "payrun" ADD FOREIGN KEY ("account_id") REFERENCES "bank_account" ("account_id");

ALTER TABLE "payrun_line" ADD FOREIGN KEY ("payrun_id") REFERENCES "payrun" ("payrun_id");

ALTER TABLE "payrun_line" ADD FOREIGN KEY ("line_type_lookup_id") REFERENCES "lookup" ("lookup_id");

ALTER TABLE "user_account" ADD FOREIGN KEY ("employee_id") REFERENCES "employee" ("employee_id");

ALTER TABLE "audit_log" ADD FOREIGN KEY ("user_id") REFERENCES "user_account" ("user_id");
