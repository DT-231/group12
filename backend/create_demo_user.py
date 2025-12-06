"""
Script to create a demo CEO user for testing
"""
from passlib.context import CryptContext
import uuid

pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")

# Generate password hash
password = "ceo123"
hashed = pwd_context.hash(password)

print("=" * 60)
print("CEO User Account Setup")
print("=" * 60)
print(f"\nUsername: ceo")
print(f"Password: {password}")
print(f"\nHashed Password: {hashed}")
print("\n" + "=" * 60)
print("SQL to insert user:")
print("=" * 60)
print(f"""
INSERT INTO integration.user_account (
    user_id, username, email, hashed_password, role, is_active
) VALUES (
    '{uuid.uuid4()}',
    'ceo',
    'ceo@company.com',
    '{hashed}',
    'CEO',
    true
)
ON CONFLICT (username) DO UPDATE SET
    hashed_password = EXCLUDED.hashed_password,
    email = EXCLUDED.email;
""")
print("=" * 60)
