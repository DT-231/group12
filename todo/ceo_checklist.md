# TODO_CEO_Dashboard.md

> Checklist hoàn chỉnh để triển khai Dashboard cho role **CEO** (UI + API + DB ETL + Alerts).
> Link Figma: https://www.figma.com/design/Ks9hN7Q2A620Q19TIJ7qFf/T%C3%ADch-h%E1%BB%A3p?node-id=0-1&p=f&t=XQ0Cn5gLri1bnoC3-0

---

## Mục tiêu
Tạo dashboard cho CEO hiển thị: KPI tổng (payroll spend, headcount, avg compensation), biểu đồ thời gian (earnings / payroll cost), vacations, benefits usage, alerts (anniversary, birthdays, threshold), drill-down đến employee detail, export reports.

---

## CẤU TRÚC TRƯỚC KHI BẮT ĐẦU
- Frontend: React + TypeScript + Tailwind (the Figma style).
- Backend: FastAPI (Python) hoặc Express; DB: PostgreSQL.
- ETL / DB: schema `integration.*` để lưu data đã chuẩn hoá từ hệ payroll.
- CI/CD: pipeline chạy tests, migrations, ETL smoke test.

---

## Phân công / Ưu tiên
- **MUST-HAVE (Sprint 1)**:
  - DashboardOverview (summary cards + 3 charts)
  - API: summary, employees list, employee detail
  - ETL cơ bản: `map_employees`, `map_banks`, `map_compensation`, `map_payroll_data`
  - Sync endpoint + run_full_etl script
  - Basic alerts: birthdays this month, hiring anniversaries
- **SHOULD-HAVE (Sprint 2)**:
  - Alerts UI + scheduler + email/Slack worker
  - Advanced filters, export CSV/PDF
  - Performance tuning (indexes)
- **NICE-TO-HAVE**:
  - Real-time notifications, snapshots, role audit logs

---

## 1) FRONTEND — Pages & Components
### Pages
- `DashboardOverview` (mới): summary cards: Total Payroll YTD, Active Headcount, Avg Compensation, Benefits Cost YTD
- `DrilldownList` (table view)
- `EmployeeDetail` (profile + payruns + benefits + accruals)
- `AlertsManagement` (list + create/edit)
- `Settings` (export default, timezone)

### Components (files suggested)
- `components/SummaryCard.tsx`
- `components/ChartLine.tsx` (recharts)
- `components/FilterBar.tsx`
- `components/DataTable.server.tsx` (server-side)
- `components/AlertFormModal.tsx`
- `pages/dashboard/index.tsx`
- `pages/employees/[id].tsx`

### UX rules
- Global filters stored in URL query params.
- Summary cards clickable -> Drilldown.
- Table supports server-side sort & pagination.
- All API errors show friendly messages and retry.

---

## 2) API — Endpoints (OpenAPI)
### Auth
- `POST /auth/login` -> JWT (role checking: CEO)

### Dashboard
- `GET /api/v1/dashboard/summary`
  - Query: `date_from`, `date_to`, optional filters (dept_ids, employment_type)
  - Returns: JSON with `totals`, `timeseries`, `breakdowns`
- `GET /api/v1/dashboard/earnings` (timeseries)
- `GET /api/v1/dashboard/vacations`
- `GET /api/v1/dashboard/benefits`

### Employees
- `GET /api/v1/employees` (filters + page + page_size)
- `GET /api/v1/employees/{employee_id}`
- `GET /api/v1/employees/{employee_id}/payruns`

### Alerts
- `GET /api/v1/alerts`
- `POST /api/v1/alerts`
- `PUT /api/v1/alerts/{id}`
- `POST /api/v1/alerts/test/{id}`

### Sync & Admin
- `POST /api/v1/sync/run` (admin)
- `GET /api/v1/sync/status`

---

## 3) DB / ETL — Functions to implement (ordering)
**Priority**: make these idempotent, use `ON CONFLICT` where appropriate, write to `integration.sync_log`.

- `integration.sync_payroll_lookups()` — sync payroll lookup tables -> done (verify).
- `integration.map_employees()` — IMPLEMENT (see SQL file below).
- `integration.map_banks()` — IMPLEMENT.
- `integration.map_compensation()` — finalize (you have skeleton).
- `integration.map_payroll_data()` — finalize (you have skeleton).
- `integration.map_payrun_lines()` — implement mapping for payslip lines.
- `integration.api_get_dashboard_summary(date_from, date_to, filters json)` — implement (see sample SQL below).
- Alerts: `integration.alerts_get_*` & `integration.alerts_run_all()`.

### Indexes to add
- `integration.lookup(type, code)` UNIQUE
- `integration.employee(employee_code)` UNIQUE
- `integration.payrun(period_id, employee_id)` UNIQUE
- `public.payrun(payroll_period_id, employee_id)` INDEX
- `public.payslip_line(payrun_id, reference_table, reference_id)` INDEX

---

## 4) Alerts Engine
- Store rules in `integration.alert_rules` (type, params JSON, recipients json, is_active).
- `integration.alert_events` stores fired events.
- Scheduler (pg_cron or an external worker) runs `integration.alerts_run_all()` daily.

---

## 5) Tests & QA
- Unit tests for each ETL function (seed -> run -> assert).
- E2E for frontend flows: filter -> drilldown -> employee detail.
- Load test for `GET /api/v1/dashboard/summary`.

---

## 6) Deliverables
- `TODO_CEO_Dashboard.md` (this file)
- SQL scripts:
  - ETL functions
  - schema migrations
- Backend: FastAPI service with endpoints
- Frontend: React components mapped to Figma screens
- Tests & runbook

---

## 7) Next steps (pick & assign)
- Implement `integration.map_employees()` (SQL) — **(provided in repo/sql/integration_map_employees.sql)**
- Implement `integration.api_get_dashboard_summary()` (SQL) — **(provided)**
- Implement `GET /api/v1/dashboard/summary` (FastAPI) — **(sample provided)**
- Frontend scaffold (components) — assign to front-end dev.

---
