CREATE TYPE "emp_status" AS ENUM (
  'ACTIVE',
  'ON_LEAVE',
  'INACTIVE',
  'TERMINATED',
  'PROBATION'
);

CREATE TABLE "location" (
  "location_id" BIGSERIAL PRIMARY KEY,
  "location_name" varchar(200) NOT NULL,
  "address" text,
  "created_at" timestamptz DEFAULT (now()),
  "updated_at" timestamptz DEFAULT (now())
);

CREATE TABLE "branch" (
  "branch_id" BIGSERIAL PRIMARY KEY,
  "branch_name" varchar(200) NOT NULL,
  "location_id" bigint,
  "address" text,
  "phone" varchar(50),
  "created_at" timestamptz DEFAULT (now()),
  "updated_at" timestamptz DEFAULT (now())
);

CREATE TABLE "position" (
  "position_id" BIGSERIAL PRIMARY KEY,
  "position_name" varchar(200) NOT NULL,
  "job_code" varchar(50),
  "level" varchar(50),
  "created_at" timestamptz DEFAULT (now()),
  "updated_at" timestamptz DEFAULT (now())
);

CREATE TABLE "employee" (
  "employee_id" BIGSERIAL PRIMARY KEY,
  "employee_code" varchar(50) UNIQUE,
  "first_name" varchar(100) NOT NULL,
  "middle_name" varchar(100),
  "last_name" varchar(100) NOT NULL,
  "gender" varchar(20),
  "ethnicity" varchar(100),
  "date_of_birth" date,
  "hire_date" date,
  "termination_date" date,
  "employment_type" varchar(30),
  "fte" numeric(3,2) DEFAULT 1,
  "is_shareholder" boolean DEFAULT false,
  "shareholder_id" varchar(100),
  "email" varchar(255),
  "phone" varchar(50),
  "address" text,
  "personal_id_number" varchar(100),
  "status" emp_status DEFAULT 'ACTIVE',
  "created_by" varchar(100),
  "created_at" timestamptz DEFAULT (now()),
  "updated_by" varchar(100),
  "updated_at" timestamptz DEFAULT (now())
);

CREATE TABLE "department" (
  "department_id" BIGSERIAL PRIMARY KEY,
  "department_name" varchar(200) NOT NULL,
  "branch_id" bigint,
  "manager_employee_id" bigint,
  "phone" varchar(50),
  "address" text,
  "email" varchar(255),
  "notes" text,
  "created_at" timestamptz DEFAULT (now()),
  "updated_at" timestamptz DEFAULT (now())
);

CREATE TABLE "employee_position" (
  "employee_position_id" BIGSERIAL PRIMARY KEY,
  "employee_id" bigint NOT NULL,
  "position_id" bigint,
  "department_id" bigint,
  "start_date" date NOT NULL,
  "end_date" date,
  "is_primary" boolean DEFAULT true,
  "created_at" timestamptz DEFAULT (now()),
  "created_by" varchar(100)
);

CREATE TABLE "education" (
  "education_id" BIGSERIAL PRIMARY KEY,
  "employee_id" bigint NOT NULL,
  "degree" varchar(200),
  "institution" varchar(255),
  "major" varchar(255),
  "start_year" integer,
  "end_year" integer,
  "certificate_doc" text,
  "created_at" timestamptz DEFAULT (now())
);

CREATE TABLE "benefit_plan" (
  "plan_id" BIGSERIAL PRIMARY KEY,
  "plan_name" varchar(255) NOT NULL,
  "plan_code" varchar(100),
  "description" text,
  "is_active" boolean DEFAULT true,
  "created_at" timestamptz DEFAULT (now()),
  "updated_at" timestamptz DEFAULT (now())
);

CREATE TABLE "benefit_enrollment" (
  "enrollment_id" BIGSERIAL PRIMARY KEY,
  "employee_id" bigint NOT NULL,
  "plan_id" bigint,
  "start_date" date NOT NULL,
  "end_date" date,
  "employer_contrib" numeric(12,2),
  "employee_contrib" numeric(12,2),
  "is_active" boolean DEFAULT true,
  "changed_by" varchar(100),
  "changed_at" timestamptz DEFAULT (now())
);

CREATE TABLE "leave_type" (
  "leave_type_id" BIGSERIAL PRIMARY KEY,
  "code" varchar(50) UNIQUE,
  "name" varchar(200) NOT NULL,
  "accrual_policy" text,
  "max_allowed" numeric(6,2),
  "created_at" timestamptz DEFAULT (now())
);

CREATE TABLE "leave_transaction" (
  "leave_id" BIGSERIAL PRIMARY KEY,
  "employee_id" bigint NOT NULL,
  "leave_type_id" bigint,
  "start_date" date NOT NULL,
  "end_date" date NOT NULL,
  "days" numeric(6,2) NOT NULL,
  "reason" text,
  "status" varchar(50) DEFAULT 'APPROVED',
  "created_by" varchar(100),
  "created_at" timestamptz DEFAULT (now())
);

CREATE TABLE "holiday" (
  "holiday_id" BIGSERIAL PRIMARY KEY,
  "holiday_name" varchar(255),
  "holiday_date" date NOT NULL,
  "is_recurring_yearly" boolean DEFAULT false,
  "created_at" timestamptz DEFAULT (now())
);

CREATE TABLE "audit_log" (
  "audit_id" BIGSERIAL PRIMARY KEY,
  "object_type" varchar(100) NOT NULL,
  "object_id" bigint,
  "action" varchar(50) NOT NULL,
  "changed_by" varchar(100),
  "changed_at" timestamptz DEFAULT (now()),
  "details" jsonb
);

CREATE TABLE "role" (
  "role_id" BIGSERIAL PRIMARY KEY,
  "role_name" varchar(100) UNIQUE NOT NULL,
  "description" text
);

CREATE TABLE "user_account" (
  "user_id" BIGSERIAL PRIMARY KEY,
  "username" varchar(100) UNIQUE NOT NULL,
  "email" varchar(255) UNIQUE,
  "password_hash" varchar(255),
  "employee_id" bigint,
  "is_active" boolean DEFAULT true,
  "created_at" timestamptz DEFAULT (now())
);

CREATE TABLE "user_role" (
  "user_role_id" BIGSERIAL PRIMARY KEY,
  "user_id" bigint NOT NULL,
  "role_id" bigint NOT NULL
);

CREATE INDEX ON "branch" ("location_id");

CREATE INDEX ON "employee" ("hire_date");

CREATE INDEX ON "employee" ("status");

CREATE INDEX ON "department" ("branch_id");

CREATE INDEX ON "employee_position" ("employee_id");

CREATE INDEX "current_position" ON "employee_position" ("employee_id", "end_date");

CREATE INDEX ON "employee_position" ("department_id");

CREATE INDEX ON "employee_position" ("start_date", "end_date");

CREATE INDEX ON "education" ("employee_id");

CREATE INDEX ON "benefit_enrollment" ("employee_id");

CREATE INDEX ON "benefit_enrollment" ("plan_id");

CREATE INDEX "active_enrollments" ON "benefit_enrollment" ("employee_id", "is_active");

CREATE INDEX ON "leave_transaction" ("employee_id");

CREATE INDEX ON "leave_transaction" ("start_date", "end_date");

CREATE INDEX ON "leave_transaction" ("status");

CREATE INDEX ON "holiday" ("holiday_date");

CREATE INDEX ON "audit_log" ("object_type", "object_id");

CREATE INDEX ON "audit_log" ("changed_at");

CREATE INDEX ON "user_account" ("employee_id");

CREATE UNIQUE INDEX ON "user_role" ("user_id", "role_id");

COMMENT ON COLUMN "employee"."status" IS 'ACTIVE, ON_LEAVE, INACTIVE, TERMINATED, PROBATION';

COMMENT ON TABLE "employee_position" IS 'Check: end_date >= start_date';

COMMENT ON TABLE "benefit_enrollment" IS 'Check: end_date >= start_date';

COMMENT ON TABLE "leave_transaction" IS 'Check: end_date >= start_date AND days > 0';

ALTER TABLE "branch" ADD FOREIGN KEY ("location_id") REFERENCES "location" ("location_id");

ALTER TABLE "department" ADD FOREIGN KEY ("branch_id") REFERENCES "branch" ("branch_id");

ALTER TABLE "department" ADD FOREIGN KEY ("manager_employee_id") REFERENCES "employee" ("employee_id");

ALTER TABLE "employee_position" ADD FOREIGN KEY ("employee_id") REFERENCES "employee" ("employee_id");

ALTER TABLE "employee_position" ADD FOREIGN KEY ("position_id") REFERENCES "position" ("position_id");

ALTER TABLE "employee_position" ADD FOREIGN KEY ("department_id") REFERENCES "department" ("department_id");

ALTER TABLE "education" ADD FOREIGN KEY ("employee_id") REFERENCES "employee" ("employee_id");

ALTER TABLE "benefit_enrollment" ADD FOREIGN KEY ("employee_id") REFERENCES "employee" ("employee_id");

ALTER TABLE "benefit_enrollment" ADD FOREIGN KEY ("plan_id") REFERENCES "benefit_plan" ("plan_id");

ALTER TABLE "leave_transaction" ADD FOREIGN KEY ("employee_id") REFERENCES "employee" ("employee_id");

ALTER TABLE "leave_transaction" ADD FOREIGN KEY ("leave_type_id") REFERENCES "leave_type" ("leave_type_id");

ALTER TABLE "user_account" ADD FOREIGN KEY ("employee_id") REFERENCES "employee" ("employee_id");

ALTER TABLE "user_role" ADD FOREIGN KEY ("user_id") REFERENCES "user_account" ("user_id");

ALTER TABLE "user_role" ADD FOREIGN KEY ("role_id") REFERENCES "role" ("role_id");
