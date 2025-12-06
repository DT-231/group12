"""
Demo User Credentials - Pre-generated
No dependencies needed
"""

print("=" * 70)
print("🔐 DEMO USER CREDENTIALS FOR CEO DASHBOARD")
print("=" * 70)
print("\n📧 Username: ceo")
print("🔑 Password: ceo123")
print("📬 Email: ceo@company.com")
print("👤 Full Name: CEO Admin")
print("👔 Role: CEO")

print("\n" + "=" * 70)
print("📝 SQL TO CREATE USER IN DATABASE:")
print("=" * 70)

# Pre-generated bcrypt hash for password "ceo123"
hashed_password = "$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LhWxndAg7F6XNCIK2"

sql = f"""
-- Step 1: Create integration schema if not exists
CREATE SCHEMA IF NOT EXISTS integration;

-- Step 2: Create user_account table if not exists
CREATE TABLE IF NOT EXISTS integration.user_account (
    user_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    username VARCHAR(100) UNIQUE NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    hashed_password VARCHAR(255) NOT NULL,
    full_name VARCHAR(255),
    role VARCHAR(50) NOT NULL DEFAULT 'USER',
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Step 3: Insert demo CEO user (or update if exists)
INSERT INTO integration.user_account (username, email, hashed_password, full_name, role, is_active)
VALUES ('ceo', 'ceo@company.com', '{hashed_password}', 'CEO Admin', 'CEO', TRUE)
ON CONFLICT (username) DO UPDATE 
SET 
    email = EXCLUDED.email,
    hashed_password = EXCLUDED.hashed_password,
    full_name = EXCLUDED.full_name,
    role = EXCLUDED.role,
    is_active = TRUE,
    updated_at = CURRENT_TIMESTAMP;

-- Step 4: Verify the user was created
SELECT user_id, username, email, full_name, role, is_active, created_at 
FROM integration.user_account 
WHERE username = 'ceo';
"""

print(sql)

# Save to SQL file
with open('/Users/hoangnguyen/workspace/Tichhop-project/backend/create_ceo_user.sql', 'w') as f:
    f.write(sql)

print("\n" + "=" * 70)
print("✅ SQL FILE CREATED: backend/create_ceo_user.sql")
print("=" * 70)

print("\n" + "=" * 70)
print("📋 QUICK START GUIDE:")
print("=" * 70)
print("\n1️⃣  Configure Database Connection:")
print("   Edit backend/.env file:")
print("   ```")
print("   DB_HOST=localhost")
print("   DB_PORT=5432")
print("   DB_NAME=your_database_name")
print("   DB_USER=your_database_user")
print("   DB_PASSWORD=your_database_password")
print("   ```")
print("\n2️⃣  Create User in Database:")
print("   Option A: Run the SQL file")
print("   ```bash")
print("   psql -h localhost -U your_user -d your_database -f backend/create_ceo_user.sql")
print("   ```")
print("\n   Option B: Copy-paste SQL above into pgAdmin or any PostgreSQL client")
print("\n3️⃣  Restart Backend Server:")
print("   ```bash")
print("   cd backend")
print("   python main.py")
print("   ```")
print("\n4️⃣  Login to Frontend:")
print("   Open http://localhost:5173/auth/login")
print("   Username: ceo")
print("   Password: ceo123")

print("\n" + "=" * 70)
print("🎯 IMPORTANT NOTES:")
print("=" * 70)
print("• Backend error shows database connection issue")
print("• Fix .env with correct database credentials first")
print("• Make sure PostgreSQL is running")
print("• Database must exist before connecting")
print("=" * 70)
