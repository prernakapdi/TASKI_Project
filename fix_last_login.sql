-- ================================================================================
-- TASKI DATABASE - URGENT FIX: Add Missing last_login Column
-- ================================================================================
-- Issue: Django's AbstractBaseUser requires a last_login field
-- Error: (1054, "Unknown column 'users.last_login' in 'field list'")
-- ================================================================================

USE taski_db;

-- Add last_login column required by Django AbstractBaseUser
ALTER TABLE users 
ADD COLUMN last_login DATETIME NULL 
COMMENT 'Last login timestamp required by Django AbstractBaseUser';

-- Verify the column was added
DESCRIBE users;

SELECT 'Successfully added last_login column to users table!' AS status;
