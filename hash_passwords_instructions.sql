-- ================================================================================
-- TASKI DATABASE - Password Hashing Fix
-- ================================================================================
-- Problem: Passwords are stored as plain text '12345'
-- Django's check_password expects hashed passwords
-- Solution: Hash the passwords using Django's make_password function
-- ================================================================================

-- After running this, you need to run a Django management command
-- to hash the passwords. See instructions below.

-- For now, let's create a test user with a properly hashed password
-- This is just for testing - you'll need to hash all passwords via Django

USE taski_db;

-- The password '12345' hashed with Django's default PBKDF2 algorithm is:
-- pbkdf2_sha256$870000$... (example, actual hash varies)

-- INSTRUCTIONS:
-- 1. Open Django shell: python manage.py shell
-- 2. Run the following Python code:

/*
from django.contrib.auth.hashers import make_password
from api.models import User

# Hash passwords for all users
users = User.objects.all()
for user in users:
    if not user.password.startswith('pbkdf2_'):  # Check if already hashed
        user.password = make_password('12345')  # Hash the plain text password
        user.save()
        print(f"Hashed password for {user.email}")

print("All passwords hashed successfully!")
*/

SELECT 'Run the Django shell command above to hash all passwords' AS instruction;
