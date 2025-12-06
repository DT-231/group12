CREATE TABLE "payroll_lookup" (
  "lookup_id" BIGSERIAL PRIMARY KEY,
  "lookup_type" varchar(50) NOT NULL,
  "code" varchar(50) NOT NULL,
  "name" varchar(100) NOT NULL,
  "category" varchar(50),
  "numeric_value" numeric(14,6),
  "is_active" boolean DEFAULT true,
  "display_order" int DEFAULT 0,
  "metadata" jsonb,
  "created_at" timestamptz DEFAULT (now()),
  "updated_at" timestamptz DEFAULT (now())
);

CREATE TABLE "payroll_location" (
  "location_id" BIGSERIAL PRIMARY KEY,
  "location_code" varchar(50) UNIQUE NOT NULL,
  "location_name" varchar(255) NOT NULL,
  "address" text,
  "city" varchar(100),
  "country_code" char(2) DEFAULT 'VN',
  "created_at" timestamptz DEFAULT (now())
);

CREATE TABLE "payroll_department" (
  "department_id" BIGSERIAL PRIMARY KEY,
  "department_code" varchar(50) UNIQUE NOT NULL,
  "department_name" varchar(255) NOT NULL,
  "location_id" bigint,
  "phone" varchar(50),
  "email" varchar(255),
  "created_at" timestamptz DEFAULT (now())
);

CREATE TABLE "payroll_employee" (
  "employee_id" bigint PRIMARY KEY,
  "employee_code" varchar(50) UNIQUE NOT NULL,
  "department_id" bigint,
  "status_lookup_id" bigint,
  "hire_date" date,
  "created_at" timestamptz DEFAULT (now()),
  "updated_at" timestamptz DEFAULT (now())
);

CREATE TABLE "basic_salary_history" (
  "basicsalary_id" BIGSERIAL PRIMARY KEY,
  "employee_id" bigint NOT NULL,
  "base_amount" numeric(14,2) NOT NULL,
  "coefficient" numeric(8,4),
  "currency" char(3) DEFAULT 'VND',
  "effective_from" date NOT NULL,
  "effective_to" date,
  "notes" text,
  "created_at" timestamptz DEFAULT (now()),
  "created_by" varchar(100)
);

CREATE TABLE "compensation_entry" (
  "compensation_id" BIGSERIAL PRIMARY KEY,
  "employee_id" bigint NOT NULL,
  "entry_type_lookup_id" bigint NOT NULL,
  "type_code" varchar(50),
  "amount" numeric(14,2) NOT NULL,
  "currency" char(3) DEFAULT 'VND',
  "is_recurring" boolean DEFAULT false,
  "is_taxable" boolean DEFAULT true,
  "effective_from" date NOT NULL,
  "effective_to" date,
  "reason" text,
  "approved_by" varchar(100),
  "created_at" timestamptz DEFAULT (now()),
  "created_by" varchar(100)
);

CREATE TABLE "overtime_rate" (
  "overtime_rate_id" BIGSERIAL PRIMARY KEY,
  "rate_type_lookup_id" bigint NOT NULL,
  "multiplier" numeric(6,3) NOT NULL,
  "effective_from" date NOT NULL,
  "effective_to" date,
  "created_at" timestamptz DEFAULT (now())
);

CREATE TABLE "overtime_record" (
  "overtime_id" BIGSERIAL PRIMARY KEY,
  "employee_id" bigint NOT NULL,
  "date_worked" date NOT NULL,
  "hours" numeric(6,2) NOT NULL,
  "overtime_rate_id" bigint NOT NULL,
  "approved_by" varchar(100),
  "approved_at" timestamptz,
  "created_at" timestamptz DEFAULT (now())
);

CREATE TABLE "tax_bracket" (
  "bracket_id" BIGSERIAL PRIMARY KEY,
  "min_income" numeric(14,2) NOT NULL,
  "max_income" numeric(14,2),
  "tax_rate" numeric(5,2) NOT NULL,
  "deduction_amount" numeric(14,2) DEFAULT 0,
  "effective_from" date NOT NULL,
  "effective_to" date,
  "created_at" timestamptz DEFAULT (now())
);

CREATE TABLE "insurance_rate" (
  "rate_id" BIGSERIAL PRIMARY KEY,
  "rate_type_lookup_id" bigint NOT NULL,
  "employee_rate" numeric(5,2) NOT NULL,
  "employer_rate" numeric(5,2) NOT NULL,
  "max_base" numeric(14,2),
  "effective_from" date NOT NULL,
  "effective_to" date,
  "created_at" timestamptz DEFAULT (now())
);

CREATE TABLE "dayoff_record" (
  "dayoff_id" BIGSERIAL PRIMARY KEY,
  "employee_id" bigint NOT NULL,
  "leave_type_lookup_id" bigint NOT NULL,
  "start_date" date NOT NULL,
  "end_date" date NOT NULL,
  "days" numeric(6,2) NOT NULL,
  "approved_by" varchar(100),
  "approved_at" timestamptz,
  "notes" text,
  "created_at" timestamptz DEFAULT (now())
);

CREATE TABLE "payroll_period" (
  "payroll_period_id" BIGSERIAL PRIMARY KEY,
  "period_code" varchar(50) UNIQUE NOT NULL,
  "period_start" date NOT NULL,
  "period_end" date NOT NULL,
  "payment_date" date,
  "status_lookup_id" bigint,
  "notes" text,
  "created_at" timestamptz DEFAULT (now()),
  "created_by" varchar(100),
  "approved_by" varchar(100),
  "approved_at" timestamptz
);

CREATE TABLE "employee_bank_account" (
  "bank_account_id" BIGSERIAL PRIMARY KEY,
  "employee_id" bigint NOT NULL,
  "bank_code" varchar(50),
  "bank_name" varchar(255) NOT NULL,
  "account_number" varchar(100) NOT NULL,
  "account_name" varchar(255),
  "branch" varchar(255),
  "is_primary" boolean DEFAULT false,
  "is_active" boolean DEFAULT true,
  "created_at" timestamptz DEFAULT (now())
);

CREATE TABLE "payrun" (
  "payrun_id" BIGSERIAL PRIMARY KEY,
  "payroll_period_id" bigint NOT NULL,
  "employee_id" bigint NOT NULL,
  "currency" char(3) DEFAULT 'VND',
  "payment_method_lookup_id" bigint,
  "payment_status" varchar(50) DEFAULT 'UNPAID',
  "bank_account_id" bigint,
  "bank_payment_ref" varchar(255),
  "paid_at" timestamptz,
  "gross_amount" numeric(14,2) DEFAULT 0,
  "total_deductions" numeric(14,2) DEFAULT 0,
  "net_amount" numeric(14,2) DEFAULT 0,
  "created_at" timestamptz DEFAULT (now()),
  "created_by" varchar(100)
);

CREATE TABLE "payslip_line" (
  "payslip_line_id" BIGSERIAL PRIMARY KEY,
  "payrun_id" bigint NOT NULL,
  "line_type_lookup_id" bigint NOT NULL,
  "reference_table" varchar(100),
  "reference_id" bigint,
  "description" text,
  "quantity" numeric(10,2) DEFAULT 1,
  "rate" numeric(14,2) DEFAULT 0,
  "amount" numeric(14,2) NOT NULL,
  "created_at" timestamptz DEFAULT (now())
);

CREATE UNIQUE INDEX "uniq_lookup_type_code" ON "payroll_lookup" ("lookup_type", "code");

CREATE INDEX "idx_dept_location" ON "payroll_department" ("location_id");

CREATE INDEX "idx_employee_dept" ON "payroll_employee" ("department_id");

CREATE INDEX "idx_employee_status_lookup" ON "payroll_employee" ("status_lookup_id");

CREATE INDEX "idx_salary_emp" ON "basic_salary_history" ("employee_id");

CREATE INDEX "idx_salary_effective" ON "basic_salary_history" ("effective_from", "effective_to");

CREATE INDEX "idx_basic_salary_emp_eff" ON "basic_salary_history" ("employee_id", "effective_from", "effective_to");

CREATE INDEX "idx_comp_emp" ON "compensation_entry" ("employee_id");

CREATE INDEX "idx_comp_type" ON "compensation_entry" ("entry_type_lookup_id", "type_code");

CREATE INDEX "idx_comp_effective" ON "compensation_entry" ("effective_from", "effective_to");

CREATE INDEX "idx_comp_emp_eff" ON "compensation_entry" ("employee_id", "effective_from", "effective_to");

CREATE INDEX "idx_ot_rate_effective" ON "overtime_rate" ("effective_from", "effective_to");

CREATE INDEX "idx_ot_emp_date" ON "overtime_record" ("employee_id", "date_worked");

CREATE INDEX "idx_ot_record_emp_date" ON "overtime_record" ("employee_id", "date_worked");

CREATE INDEX "idx_tax_bracket_eff" ON "tax_bracket" ("effective_from", "effective_to");

CREATE INDEX "idx_dayoff_emp_date" ON "dayoff_record" ("employee_id", "start_date");

CREATE INDEX "idx_dayoff_emp" ON "dayoff_record" ("employee_id", "start_date");

CREATE INDEX "idx_period_dates" ON "payroll_period" ("period_start", "period_end");

CREATE INDEX "idx_bank_emp" ON "employee_bank_account" ("employee_id");

CREATE UNIQUE INDEX ON "employee_bank_account" ("employee_id", "account_number");

CREATE INDEX "idx_payrun_period" ON "payrun" ("payroll_period_id");

CREATE INDEX "idx_payrun_emp" ON "payrun" ("employee_id");

CREATE UNIQUE INDEX ON "payrun" ("payroll_period_id", "employee_id");

CREATE INDEX "idx_payslip_payrun" ON "payslip_line" ("payrun_id");

CREATE INDEX "idx_payslip_line_type" ON "payslip_line" ("line_type_lookup_id");

COMMENT ON TABLE "payroll_lookup" IS 'Master lookup table for all reference data';

COMMENT ON TABLE "payroll_location" IS 'Office locations and branches';

COMMENT ON TABLE "payroll_department" IS 'Organizational departments';

COMMENT ON TABLE "payroll_employee" IS 'Employee master data (references HR canonical ID)';

COMMENT ON TABLE "basic_salary_history" IS 'Historical record of base salary changes';

COMMENT ON COLUMN "basic_salary_history"."base_amount" IS 'CHECK: >= 0';

COMMENT ON TABLE "compensation_entry" IS 'Allowances, bonuses, deductions';

COMMENT ON COLUMN "compensation_entry"."type_code" IS '⚠️ REDUNDANT - violates 3NF';

COMMENT ON COLUMN "compensation_entry"."amount" IS 'CHECK: >= 0';

COMMENT ON TABLE "overtime_rate" IS 'Overtime multiplier rates (e.g., 1.5x, 2.0x)';

COMMENT ON COLUMN "overtime_rate"."multiplier" IS 'CHECK: >= 0';

COMMENT ON TABLE "overtime_record" IS 'Daily overtime hours worked';

COMMENT ON COLUMN "overtime_record"."hours" IS 'CHECK: > 0 AND <= 24';

COMMENT ON TABLE "tax_bracket" IS 'Progressive tax brackets';

COMMENT ON COLUMN "tax_bracket"."min_income" IS 'CHECK: >= 0';

COMMENT ON COLUMN "tax_bracket"."tax_rate" IS 'CHECK: >= 0';

COMMENT ON COLUMN "tax_bracket"."deduction_amount" IS 'CHECK: >= 0';

COMMENT ON TABLE "insurance_rate" IS 'Social insurance, health insurance rates';

COMMENT ON COLUMN "insurance_rate"."employee_rate" IS 'CHECK: >= 0';

COMMENT ON COLUMN "insurance_rate"."employer_rate" IS 'CHECK: >= 0';

COMMENT ON TABLE "dayoff_record" IS 'Leave and absence records';

COMMENT ON COLUMN "dayoff_record"."days" IS 'CHECK: > 0';

COMMENT ON TABLE "payroll_period" IS 'Payroll cycles (monthly, bi-weekly, etc.)';

COMMENT ON TABLE "employee_bank_account" IS 'Employee banking information';

COMMENT ON COLUMN "employee_bank_account"."bank_name" IS '⚠️ REDUNDANT - violates 3NF';

COMMENT ON TABLE "payrun" IS 'Individual payroll run per employee per period';

COMMENT ON COLUMN "payrun"."gross_amount" IS 'CHECK: >= 0';

COMMENT ON COLUMN "payrun"."total_deductions" IS 'CHECK: >= 0';

COMMENT ON COLUMN "payrun"."net_amount" IS '⚠️ COMPUTED - violates 3NF';

COMMENT ON TABLE "payslip_line" IS 'Detailed payslip line items (earnings, deductions)';

COMMENT ON COLUMN "payslip_line"."quantity" IS 'CHECK: >= 0';

COMMENT ON COLUMN "payslip_line"."rate" IS 'CHECK: >= 0';

COMMENT ON COLUMN "payslip_line"."amount" IS 'CHECK: >= 0';

ALTER TABLE "payroll_department" ADD FOREIGN KEY ("location_id") REFERENCES "payroll_location" ("location_id");

ALTER TABLE "payroll_employee" ADD FOREIGN KEY ("department_id") REFERENCES "payroll_department" ("department_id");

ALTER TABLE "payroll_employee" ADD FOREIGN KEY ("status_lookup_id") REFERENCES "payroll_lookup" ("lookup_id");

ALTER TABLE "basic_salary_history" ADD FOREIGN KEY ("employee_id") REFERENCES "payroll_employee" ("employee_id");

ALTER TABLE "compensation_entry" ADD FOREIGN KEY ("employee_id") REFERENCES "payroll_employee" ("employee_id");

ALTER TABLE "compensation_entry" ADD FOREIGN KEY ("entry_type_lookup_id") REFERENCES "payroll_lookup" ("lookup_id");

ALTER TABLE "overtime_rate" ADD FOREIGN KEY ("rate_type_lookup_id") REFERENCES "payroll_lookup" ("lookup_id");

ALTER TABLE "overtime_record" ADD FOREIGN KEY ("employee_id") REFERENCES "payroll_employee" ("employee_id");

ALTER TABLE "overtime_record" ADD FOREIGN KEY ("overtime_rate_id") REFERENCES "overtime_rate" ("overtime_rate_id");

ALTER TABLE "insurance_rate" ADD FOREIGN KEY ("rate_type_lookup_id") REFERENCES "payroll_lookup" ("lookup_id");

ALTER TABLE "dayoff_record" ADD FOREIGN KEY ("employee_id") REFERENCES "payroll_employee" ("employee_id");

ALTER TABLE "dayoff_record" ADD FOREIGN KEY ("leave_type_lookup_id") REFERENCES "payroll_lookup" ("lookup_id");

ALTER TABLE "payroll_period" ADD FOREIGN KEY ("status_lookup_id") REFERENCES "payroll_lookup" ("lookup_id");

ALTER TABLE "employee_bank_account" ADD FOREIGN KEY ("employee_id") REFERENCES "payroll_employee" ("employee_id");

ALTER TABLE "payrun" ADD FOREIGN KEY ("payroll_period_id") REFERENCES "payroll_period" ("payroll_period_id");

ALTER TABLE "payrun" ADD FOREIGN KEY ("employee_id") REFERENCES "payroll_employee" ("employee_id");

ALTER TABLE "payrun" ADD FOREIGN KEY ("payment_method_lookup_id") REFERENCES "payroll_lookup" ("lookup_id");

ALTER TABLE "payrun" ADD FOREIGN KEY ("bank_account_id") REFERENCES "employee_bank_account" ("bank_account_id");

ALTER TABLE "payslip_line" ADD FOREIGN KEY ("payrun_id") REFERENCES "payrun" ("payrun_id");

ALTER TABLE "payslip_line" ADD FOREIGN KEY ("line_type_lookup_id") REFERENCES "payroll_lookup" ("lookup_id");
