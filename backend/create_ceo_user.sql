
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
VALUES ('ceo', 'ceo@company.com', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LhWxndAg7F6XNCIK2', 'CEO Admin', 'CEO', TRUE)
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
