# API Reference - CEO Dashboard

Base URL: `http://localhost:8000/api/v1`

## Authentication

All endpoints (except login) require JWT token in header:
```
Authorization: Bearer <token>
```

### POST /auth/login
Login và lấy JWT token

**Request (Form Data):**
```
username=ceo&password=ceo123
```

**Response:**
```json
{
  "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "token_type": "bearer",
  "user_info": {
    "user_id": "uuid",
    "username": "ceo",
    "email": "ceo@company.com",
    "role": "CEO",
    "employee_id": "uuid"
  }
}
```

---

## Dashboard

### GET /dashboard/summary
Lấy tổng quan dashboard với KPIs

**Query Parameters:**
- `date_from` (optional): Start date (YYYY-MM-DD)
- `date_to` (optional): End date (YYYY-MM-DD)
- `dept_ids` (optional): Array of department IDs
- `employment_type` (optional): Filter by employment type

**Example:**
```bash
GET /dashboard/summary?date_from=2024-01-01&date_to=2024-12-31
```

**Response:**
```json
{
  "totals": {
    "total_payroll_ytd": 1500000.00,
    "active_headcount": 150,
    "avg_compensation": 10000.00,
    "benefits_cost_ytd": 250000.00
  },
  "timeseries": [
    {
      "period_code": "2024-01",
      "period_start": "2024-01-01",
      "period_end": "2024-01-31",
      "total_earnings": 125000.00,
      "employee_count": 150
    }
  ],
  "breakdowns": {
    "by_department": [],
    "by_type": []
  }
}
```

### GET /dashboard/earnings
Lấy time series earnings data

**Query Parameters:**
- `date_from` (optional)
- `date_to` (optional)

**Response:**
```json
{
  "date_from": "2024-01-01",
  "date_to": "2024-12-31",
  "data": [
    {
      "period_code": "2024-01",
      "start_date": "2024-01-01",
      "end_date": "2024-01-31",
      "total_earnings": 125000.00,
      "employee_count": 150
    }
  ]
}
```

---

## Employees

### GET /employees
Lấy danh sách employees với pagination

**Query Parameters:**
- `page` (default: 1): Page number
- `page_size` (default: 20): Items per page
- `search` (optional): Search by name, email, code
- `department` (optional): Filter by department
- `status` (optional): Filter by employment status

**Example:**
```bash
GET /employees?page=1&page_size=10&search=john&status=ACTIVE
```

**Response:**
```json
{
  "total": 150,
  "page": 1,
  "page_size": 10,
  "items": [
    {
      "employee_id": "uuid",
      "employee_code": "EMP001",
      "first_name": "John",
      "last_name": "Doe",
      "full_name": "John Doe",
      "date_of_birth": "1990-01-15",
      "gender": "Male",
      "email": "john.doe@company.com",
      "phone": "0901234567",
      "hire_date": "2020-01-01",
      "employment_status": "ACTIVE",
      "current_salary": 10000.00,
      "department": "Engineering",
      "position": "Senior Developer"
    }
  ]
}
```

### GET /employees/{employee_id}
Lấy chi tiết employee

**Response:**
```json
{
  "employee_id": "uuid",
  "employee_code": "EMP001",
  "first_name": "John",
  "last_name": "Doe",
  "full_name": "John Doe",
  "date_of_birth": "1990-01-15",
  "gender": "Male",
  "email": "john.doe@company.com",
  "phone": "0901234567",
  "national_id": "123456789",
  "tax_code": "TAX123",
  "hire_date": "2020-01-01",
  "termination_date": null,
  "employment_status": "ACTIVE",
  "metadata": {},
  "created_at": "2024-01-01T00:00:00Z",
  "updated_at": "2024-06-01T00:00:00Z"
}
```

### GET /employees/{employee_id}/payruns
Lấy payrun history của employee

**Response:**
```json
{
  "employee_id": "uuid",
  "total_payruns": 12,
  "payruns": [
    {
      "payrun_id": "uuid",
      "period_id": "uuid",
      "gross_amount": 10000.00,
      "total_deductions": 2000.00,
      "net_amount": 8000.00,
      "payment_status": "PAID",
      "paid_at": "2024-11-30T00:00:00Z",
      "created_at": "2024-11-25T00:00:00Z"
    }
  ]
}
```

### GET /employees/{employee_id}/compensation
Lấy compensation history

**Response:**
```json
{
  "employee_id": "uuid",
  "total_records": 3,
  "compensation": [
    {
      "compensation_id": "uuid",
      "comp_type": "SALARY",
      "amount": 10000.00,
      "currency": "USD",
      "is_recurring": true,
      "is_taxable": true,
      "effective_from": "2024-01-01",
      "effective_to": null,
      "reason": "Annual increase"
    }
  ]
}
```

---

## Alerts

### GET /alerts
Lấy tất cả alert rules

**Query Parameters:**
- `is_active` (optional): Filter by active status

**Response:**
```json
[
  {
    "rule_id": "uuid",
    "rule_name": "Birthday Alerts",
    "rule_type": "BIRTHDAY",
    "params": {
      "advance_days": 7
    },
    "recipients": ["hr@company.com", "manager@company.com"],
    "is_active": true,
    "created_at": "2024-01-01T00:00:00Z"
  }
]
```

### POST /alerts
Tạo alert rule mới

**Request Body:**
```json
{
  "rule_name": "Anniversary Alerts",
  "rule_type": "ANNIVERSARY",
  "params": {
    "advance_days": 30
  },
  "recipients": ["hr@company.com"],
  "is_active": true
}
```

**Response:** Alert rule object

### PUT /alerts/{rule_id}
Update alert rule

**Request Body:** Same as POST

### DELETE /alerts/{rule_id}
Xóa alert rule

**Response:** 204 No Content

### POST /alerts/{rule_id}/test
Test gửi alert

**Response:**
```json
{
  "message": "Alert test would be sent",
  "rule_id": "uuid",
  "rule_name": "Birthday Alerts",
  "recipients": ["hr@company.com"]
}
```

---

## Sync & Admin

### GET /sync/status
Lấy status của lần sync cuối

**Response:**
```json
{
  "last_sync": "2024-12-04T02:00:00Z",
  "status": "SUCCESS",
  "records_synced": 1500,
  "message": "Last synced: PAYROLL_DB -> payrun"
}
```

### POST /sync/run
Chạy full ETL sync (blocking)

**Response:**
```json
{
  "steps": [
    {
      "step": "Sync Payroll Lookups",
      "status": "SUCCESS",
      "message": "Synced successfully",
      "duration": "00:00:01.234"
    },
    {
      "step": "Employees",
      "status": "SUCCESS",
      "message": "Mapped successfully",
      "duration": "00:00:02.456"
    }
  ],
  "total_duration": "See individual step durations",
  "success": true
}
```

### POST /sync/run-background
Chạy ETL sync ở background (non-blocking)

**Response:**
```json
{
  "message": "ETL sync started in background",
  "status": "RUNNING"
}
```

---

## Error Responses

### 400 Bad Request
```json
{
  "detail": "Validation error message"
}
```

### 401 Unauthorized
```json
{
  "detail": "Could not validate credentials"
}
```

### 403 Forbidden
```json
{
  "detail": "Insufficient permissions. Required roles: ['CEO', 'ADMIN']"
}
```

### 404 Not Found
```json
{
  "detail": "Employee with ID xxx not found"
}
```

### 500 Internal Server Error
```json
{
  "detail": "Internal server error message"
}
```

---

## Testing with cURL

### Login
```bash
curl -X POST "http://localhost:8000/api/v1/auth/login" \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "username=ceo&password=ceo123"
```

### Get Dashboard Summary
```bash
TOKEN="your_token_here"

curl -X GET "http://localhost:8000/api/v1/dashboard/summary?date_from=2024-01-01&date_to=2024-12-31" \
  -H "Authorization: Bearer $TOKEN"
```

### Get Employees
```bash
curl -X GET "http://localhost:8000/api/v1/employees?page=1&page_size=10" \
  -H "Authorization: Bearer $TOKEN"
```

### Run ETL Sync
```bash
curl -X POST "http://localhost:8000/api/v1/sync/run" \
  -H "Authorization: Bearer $TOKEN"
```

---

## Testing with Swagger UI

1. Open: http://localhost:8000/api/v1/docs
2. Click **"Authorize"** button at top right
3. Login to get token:
   - Use `/auth/login` endpoint
   - Enter username: `ceo`, password: `ceo123`
   - Copy `access_token` from response
4. Paste token in Authorize dialog (with "Bearer " prefix)
5. Click **"Authorize"**
6. Now you can test all endpoints directly in Swagger UI

---

## Rate Limiting (Future)

Currently no rate limiting. In production, consider adding:
- Max 100 requests per minute per user
- Max 1000 requests per hour per user
- ETL sync limited to 1 concurrent run

---

## Pagination Best Practices

- Default page_size: 20
- Max page_size: 100
- Use `page` and `page_size` parameters
- Response includes `total` for client-side pagination UI

---

## Date Format

All dates use ISO 8601 format:
- Date: `YYYY-MM-DD` (e.g., "2024-12-04")
- DateTime: `YYYY-MM-DDTHH:MM:SSZ` (e.g., "2024-12-04T15:30:00Z")

---

**Last Updated:** 2025-12-04
