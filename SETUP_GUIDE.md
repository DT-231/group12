# CEO Dashboard - Hướng Dẫn Cài Đặt và Triển Khai

Hệ thống CEO Dashboard tích hợp dữ liệu từ HR và Payroll để cung cấp insights về nhân sự, lương bổng và các KPIs quan trọng.

## Kiến Trúc Hệ Thống

```
┌─────────────┐      ┌──────────────┐      ┌─────────────┐
│   Frontend  │ ───> │   Backend    │ ───> │  PostgreSQL │
│ React + Vite│      │   FastAPI    │      │ HR + Payroll│
└─────────────┘      └──────────────┘      └─────────────┘
                            │
                            ▼
                     ┌──────────────┐
                     │ Integration  │
                     │   Schema     │
                     └──────────────┘
```

## Yêu Cầu Hệ Thống

- Python 3.9+
- Node.js 18+
- PostgreSQL 14+
- npm hoặc pnpm

---

## PHẦN 1: CÀI ĐẶT DATABASE

### Bước 1: Tạo Database và Schema

```sql
-- Kết nối vào PostgreSQL
psql -U postgres

-- Tạo database (nếu chưa có)
CREATE DATABASE your_database;

-- Kết nối vào database
\c your_database

-- Tạo integration schema
CREATE SCHEMA IF NOT EXISTS integration;
```

### Bước 2: Chạy Migration Scripts

Thực thi các file SQL theo thứ tự:

```bash
# 1. Tạo schema integration (nếu chưa có)
psql -U postgres -d your_database -f DB/Tích\ hợp.sql

# 2. Chạy script ETL mapping
psql -U postgres -d your_database -f DB/script_integration.sql

# 3. Tạo dashboard functions
psql -U postgres -d your_database -f DB/ceo_dashboard_functions.sql
```

### Bước 3: Tạo User Demo (Tạm thời cho testing)

```sql
-- Tạo user CEO để test login
INSERT INTO integration.user_account (
    user_id, username, email, hashed_password, role, is_active
) VALUES (
    gen_random_uuid(),
    'ceo',
    'ceo@company.com',
    -- Password: "ceo123" (hash bằng bcrypt)
    '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewY5eDWcJ5YqKW5W',
    'CEO',
    true
);
```

**Lưu ý:** Password mặc định là `ceo123`. Thay đổi sau khi login lần đầu.

### Bước 4: Chạy ETL Initial Load

```sql
-- Chạy full ETL để sync data từ HR/Payroll vào Integration schema
SELECT * FROM integration.run_full_etl();

-- Kiểm tra kết quả
SELECT * FROM integration.sync_log ORDER BY synced_at DESC;
```

---

## PHẦN 2: CÀI ĐẶT BACKEND (FastAPI)

### Bước 1: Setup Python Environment

```bash
cd backend

# Tạo virtual environment
python3 -m venv venv

# Activate virtual environment
# macOS/Linux:
source venv/bin/activate
# Windows:
# venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt
```

### Bước 2: Cấu Hình Environment

```bash
# Copy file .env.example
cp .env.example .env

# Chỉnh sửa .env với thông tin database của bạn
nano .env
```

**File .env:**
```env
# Database
DB_HOST=localhost
DB_PORT=5432
DB_NAME=your_database
DB_USER=postgres
DB_PASSWORD=your_password

# JWT Secret (Generate mới cho production)
SECRET_KEY=your-super-secret-key-change-in-production

# CORS Origins
BACKEND_CORS_ORIGINS=["http://localhost:5173","http://localhost:3000"]
```

### Bước 3: Test Connection

```bash
python -c "from config import settings; print(f'Database URL: {settings.DATABASE_URL}')"
```

### Bước 4: Chạy Backend Server

```bash
# Development mode
python app.py

# Hoặc với uvicorn trực tiếp
uvicorn app:app --reload --host 0.0.0.0 --port 8000
```

Backend sẽ chạy tại: **http://localhost:8000**

API Documentation: **http://localhost:8000/api/v1/docs**

---

## PHẦN 3: CÀI ĐẶT FRONTEND (React + Vite)

### Bước 1: Install Dependencies

```bash
cd project

# Install packages
npm install
# Hoặc
pnpm install
```

### Bước 2: Cấu Hình Environment

```bash
# Copy .env.example
cp .env.example .env

# Chỉnh sửa với backend URL
nano .env
```

**File .env:**
```env
VITE_API_URL=http://localhost:8000/api/v1
```

### Bước 3: Install Additional Dependencies

```bash
# Install recharts for dashboard charts
npm install recharts
# hoặc
pnpm add recharts

# Install axios (nếu chưa có)
npm install axios
# hoặc
pnpm add axios
```

### Bước 4: Chạy Frontend

```bash
# Development mode
npm run dev
# hoặc
pnpm dev
```

Frontend sẽ chạy tại: **http://localhost:5173**

---

## PHẦN 4: TESTING HỆ THỐNG

### 1. Test Backend APIs

Truy cập Swagger UI: **http://localhost:8000/api/v1/docs**

#### Test Authentication:
```bash
curl -X POST "http://localhost:8000/api/v1/auth/login" \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "username=ceo&password=ceo123"
```

Response sẽ trả về `access_token`.

#### Test Dashboard Summary:
```bash
# Lấy token từ response trên
TOKEN="your_access_token_here"

curl -X GET "http://localhost:8000/api/v1/dashboard/summary" \
  -H "Authorization: Bearer $TOKEN"
```

#### Test Employee List:
```bash
curl -X GET "http://localhost:8000/api/v1/employees?page=1&page_size=10" \
  -H "Authorization: Bearer $TOKEN"
```

### 2. Test Frontend

1. Mở trình duyệt: **http://localhost:5173**
2. Login với:
   - Username: `ceo`
   - Password: `ceo123`
3. Kiểm tra các trang:
   - Dashboard: `/dashboard`
   - Employees: `/employees`
   - Salaries: `/salaries`
   - Benefits: `/benefits`

---

## PHẦN 5: TROUBLESHOOTING

### Lỗi Database Connection

```bash
# Kiểm tra PostgreSQL đang chạy
sudo systemctl status postgresql
# hoặc macOS:
brew services list

# Kiểm tra port
netstat -an | grep 5432

# Test connection
psql -U postgres -h localhost -d your_database
```

### Lỗi Backend không start

```bash
# Kiểm tra dependencies
pip list

# Reinstall
pip install -r requirements.txt --force-reinstall

# Check Python version
python --version  # Phải >= 3.9
```

### Lỗi Frontend build

```bash
# Clear cache
rm -rf node_modules package-lock.json
npm install

# hoặc
pnpm store prune
pnpm install
```

### Lỗi CORS

Đảm bảo trong `backend/config.py`:
```python
BACKEND_CORS_ORIGINS: List[str] = [
    "http://localhost:5173",
    "http://localhost:3000",
]
```

### Lỗi Authentication

```bash
# Kiểm tra user trong database
psql -U postgres -d your_database -c "SELECT * FROM integration.user_account;"

# Reset password (nếu cần)
UPDATE integration.user_account 
SET hashed_password = '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewY5eDWcJ5YqKW5W'
WHERE username = 'ceo';
```

---

## PHẦN 6: DEPLOYMENT (PRODUCTION)

### Backend Deployment

```bash
# Install production server
pip install gunicorn

# Run with gunicorn
gunicorn app:app -w 4 -k uvicorn.workers.UvicornWorker --bind 0.0.0.0:8000
```

### Frontend Deployment

```bash
# Build for production
npm run build

# Output sẽ ở thư mục dist/
# Deploy dist/ lên hosting (Vercel, Netlify, etc.)
```

### Environment Variables (Production)

**Backend:**
- Thay đổi `SECRET_KEY` bằng key mới random
- Set `ENVIRONMENT=production`
- Update `DB_HOST`, `DB_PASSWORD` với production values
- Sử dụng SSL cho database connection

**Frontend:**
- Update `VITE_API_URL` với production backend URL
- Enable HTTPS

---

## PHẦN 7: MAINTENANCE

### Daily ETL Sync

Tạo cron job để chạy ETL hàng ngày:

```bash
# Edit crontab
crontab -e

# Thêm dòng sau (chạy lúc 2:00 AM mỗi ngày)
0 2 * * * psql -U postgres -d your_database -c "SELECT integration.run_full_etl();"
```

Hoặc sử dụng API endpoint:

```bash
# Trigger ETL via API
curl -X POST "http://localhost:8000/api/v1/sync/run-background" \
  -H "Authorization: Bearer $TOKEN"
```

### Database Backup

```bash
# Backup toàn bộ database
pg_dump -U postgres your_database > backup_$(date +%Y%m%d).sql

# Backup chỉ integration schema
pg_dump -U postgres -n integration your_database > integration_backup.sql
```

### Monitoring

- Check logs: `tail -f backend/logs/app.log`
- Monitor database: `SELECT * FROM integration.sync_log ORDER BY synced_at DESC LIMIT 10;`
- API health check: `curl http://localhost:8000/health`

---

## LIÊN HỆ & HỖ TRỢ

Nếu gặp vấn đề, vui lòng:
1. Kiểm tra logs trong `backend/logs/`
2. Xem API documentation tại `/api/v1/docs`
3. Kiểm tra database connection
4. Review checklist trong `todo/ceo_checklist.md`

---

## CHECKLIST TRIỂN KHAI

- [ ] Database setup & migration
- [ ] Create demo user account
- [ ] Run initial ETL
- [ ] Backend configuration & start
- [ ] Frontend configuration & start
- [ ] Test login functionality
- [ ] Test dashboard APIs
- [ ] Test employee listing
- [ ] Verify data accuracy
- [ ] Setup daily ETL cron job
- [ ] Configure production environment
- [ ] Deploy to production
- [ ] Setup monitoring & alerts

**Chúc triển khai thành công! 🚀**
