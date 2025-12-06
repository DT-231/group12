"""
Demo User Credentials Generator
Creates default credentials without database connection
"""
from passlib.context import CryptContext

pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")

# Default credentials
username = "ceo"
password = "ceo123"
email = "ceo@company.com"
full_name = "CEO User"

# Hash the password
hashed_password = pwd_context.hash(password)

print("=" * 70)
print("🔐 DEMO USER CREDENTIALS")
print("=" * 70)
print(f"\n📧 Username: {username}")
print(f"🔑 Password: {password}")
print(f"📬 Email: {email}")
print(f"👤 Full Name: {full_name}")
print(f"\n🔒 Hashed Password: {hashed_password}")

print("\n" + "=" * 70)
print("📝 SQL TO CREATE USER IN DATABASE:")
print("=" * 70)

sql = f"""
-- Create integration schema if not exists
CREATE SCHEMA IF NOT EXISTS integration;

-- Create user_account table if not exists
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

-- Insert demo CEO user
INSERT INTO integration.user_account (username, email, hashed_password, full_name, role, is_active)
VALUES ('{username}', '{email}', '{hashed_password}', '{full_name}', 'CEO', TRUE)
ON CONFLICT (username) DO UPDATE 
SET 
    email = EXCLUDED.email,
    hashed_password = EXCLUDED.hashed_password,
    full_name = EXCLUDED.full_name,
    role = EXCLUDED.role,
    updated_at = CURRENT_TIMESTAMP;

-- Verify the user was created
SELECT user_id, username, email, full_name, role, is_active, created_at 
FROM integration.user_account 
WHERE username = '{username}';
"""

print(sql)

print("\n" + "=" * 70)
print("📋 NEXT STEPS:")
print("=" * 70)
print("1. Copy the SQL above")
print("2. Connect to your PostgreSQL database")
print("3. Execute the SQL to create the user")
print("4. Configure backend/.env with your database credentials:")
print("   DB_HOST=localhost")
print("   DB_PORT=5432")
print("   DB_NAME=your_database_name")
print("   DB_USER=your_database_user")
print("   DB_PASSWORD=your_database_password")
print("5. Restart the backend server")
print("6. Login with the credentials above")
print("=" * 70)
