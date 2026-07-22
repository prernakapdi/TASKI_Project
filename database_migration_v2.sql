-- ================================================================================
-- TASKI DATABASE SCHEMA UPGRADE - Migration Script
-- ================================================================================
-- Purpose: Upgrade existing taski_db schema to support advanced features
-- Based on: Class Diagram, Use Case Diagram, and Wireframe Requirements
-- Date: 2026-01-26
-- Author: Database Architecture Team
-- ================================================================================

USE taski_db;

-- Disable foreign key checks for smooth migration
SET FOREIGN_KEY_CHECKS = 0;

-- ================================================================================
-- 1. USERS TABLE MODIFICATIONS
-- ================================================================================
-- Gap Analysis: Current table only has 'name', 'email', 'password'
-- Requirements:
--   - Wireframe requires First Name, Last Name, and Contact Number
--   - Use Case Diagram defines User and Admin actors (needs role field)
--   - Admin Panel functionality requires permission system
-- ================================================================================

-- 1.1: Add phone number field (Wireframe requirement: Contact Number)
ALTER TABLE users 
ADD COLUMN phone VARCHAR(20) NULL COMMENT 'Contact number from registration form';

-- 1.2: Add admin role field (Use Case Diagram: User vs Admin actor distinction)
ALTER TABLE users 
ADD COLUMN is_admin BOOLEAN DEFAULT FALSE COMMENT 'Admin role for accessing admin panel';

-- 1.3: Add is_staff field (Django admin compatibility)
ALTER TABLE users 
ADD COLUMN is_staff BOOLEAN DEFAULT FALSE COMMENT 'Staff status for Django admin access';

-- 1.4: Add is_active field (Account status management)
ALTER TABLE users 
ADD COLUMN is_active BOOLEAN DEFAULT TRUE COMMENT 'Account active status';

-- 1.5: Split name field into first_name and last_name
-- Note: We keep 'name' column for backward compatibility but add new fields
ALTER TABLE users 
ADD COLUMN first_name VARCHAR(50) NULL COMMENT 'User first name from registration';

ALTER TABLE users 
ADD COLUMN last_name VARCHAR(50) NULL COMMENT 'User last name from registration';

-- 1.6: Migrate existing data - Split 'name' into first_name/last_name
-- Single word names go to first_name, multi-word names are split
UPDATE users 
SET 
    first_name = SUBSTRING_INDEX(name, ' ', 1),
    last_name = IF(
        LOCATE(' ', name) > 0,
        SUBSTRING_INDEX(name, ' ', -1),
        ''
    );

-- 1.7: Set default admin user for testing
UPDATE users 
SET is_admin = TRUE, is_staff = TRUE 
WHERE email = 'prisha@gmail.com';


-- ================================================================================
-- 2. CATEGORY_MASTER TABLE MODIFICATIONS
-- ================================================================================
-- Gap Analysis: Current table only has 'category_name'
-- Requirements:
--   - Class Diagram specifies Color Code for UI badges/visual markers
--   - Class Diagram includes Description field
--   - "Key Suggestions" mentions visual cues requiring color coding
-- ================================================================================

-- 2.1: Add color_code field (Class Diagram: Color Code for UI)
ALTER TABLE category_master 
ADD COLUMN color_code VARCHAR(7) DEFAULT '#6B7280' COMMENT 'Hex color code for UI badges and markers';

-- 2.2: Add description field (Class Diagram: Description)
ALTER TABLE category_master 
ADD COLUMN description TEXT NULL COMMENT 'Category description for user reference';

-- 2.3: Update existing categories with appropriate colors
UPDATE category_master SET color_code = '#3B82F6', description = 'Academic and educational tasks' WHERE category_name = 'College';
UPDATE category_master SET color_code = '#10B981', description = 'Personal tasks and errands' WHERE category_name = 'Personal';
UPDATE category_master SET color_code = '#F59E0B', description = 'Work-related tasks and projects' WHERE category_name = 'Work';
UPDATE category_master SET color_code = '#EF4444', description = 'Health and wellness activities' WHERE category_name = 'Health';


-- ================================================================================
-- 3. REMINDERS TABLE MODIFICATIONS
-- ================================================================================
-- Gap Analysis: Current table only stores single 'reminder_time'
-- Requirements:
--   - Class Diagram specifies 'repeat' field (Enum: Daily, Weekly, Monthly)
--   - Class Diagram includes 'reminder_type' (Enum: Time, Location)
--   - Smart reminders require recurring functionality
-- ================================================================================

-- 3.1: Add repeat_frequency field (Class Diagram: Repeat enum)
ALTER TABLE reminders 
ADD COLUMN repeat_frequency ENUM('Once', 'Daily', 'Weekly', 'Monthly') DEFAULT 'Once' 
COMMENT 'Recurrence pattern for smart reminders';

-- 3.2: Add reminder_type field (Class Diagram: Type enum)
ALTER TABLE reminders 
ADD COLUMN reminder_type ENUM('Time', 'Location') DEFAULT 'Time' 
COMMENT 'Type of reminder trigger';

-- 3.3: Add next_trigger_time for recurring reminders
ALTER TABLE reminders 
ADD COLUMN next_trigger_time DATETIME NULL 
COMMENT 'Next scheduled trigger time for recurring reminders';

-- 3.4: Update existing reminders to type 'Time' and frequency 'Once'
UPDATE reminders 
SET reminder_type = 'Time', repeat_frequency = 'Once', next_trigger_time = reminder_time;


-- ================================================================================
-- 4. TASKS TABLE MODIFICATIONS
-- ================================================================================
-- Gap Analysis: Current table has 'created_at' but lacks update tracking
-- Requirements:
--   - Class Diagram includes 'updated_at' field
--   - Abstract mentions offline/online sync requiring timestamp tracking
--   - Standard CRUD operations need modification timestamps
-- ================================================================================

-- 4.1: Add updated_at field (Class Diagram: updated_at timestamp)
ALTER TABLE tasks 
ADD COLUMN updated_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP 
COMMENT 'Last modification timestamp for sync operations';

-- 4.2: Initialize updated_at with created_at for existing records
UPDATE tasks 
SET updated_at = created_at;

-- 4.3: Add completed_at field for tracking task completion time
ALTER TABLE tasks 
ADD COLUMN completed_at TIMESTAMP NULL 
COMMENT 'Timestamp when task was marked as completed';

-- 4.4: Add is_recurring field for recurring tasks
ALTER TABLE tasks 
ADD COLUMN is_recurring BOOLEAN DEFAULT FALSE 
COMMENT 'Indicates if task is part of recurring series';


-- ================================================================================
-- 5. NOTIFICATIONS TABLE MODIFICATIONS
-- ================================================================================
-- Gap Analysis: Current table links only to users and tasks
-- Requirements:
--   - Class Diagram suggests linking to specific reminder_id
--   - Tracking which reminder triggered which notification
--   - Better audit trail for notification system
-- ================================================================================

-- 5.1: Add reminder_id foreign key (Class Diagram: Link to reminders)
ALTER TABLE notifications 
ADD COLUMN reminder_id INT NULL 
COMMENT 'Links notification to specific reminder that triggered it';

-- 5.2: Add foreign key constraint
ALTER TABLE notifications 
ADD CONSTRAINT fk_notifications_reminder 
FOREIGN KEY (reminder_id) REFERENCES reminders(reminder_id) 
ON DELETE SET NULL;

-- 5.3: Add notification_type field
ALTER TABLE notifications 
ADD COLUMN notification_type ENUM('Reminder', 'System', 'Alert') DEFAULT 'Reminder' 
COMMENT 'Type of notification';

-- 5.4: Add priority field for notifications
ALTER TABLE notifications 
ADD COLUMN priority ENUM('Low', 'Normal', 'High') DEFAULT 'Normal' 
COMMENT 'Notification priority level';


-- ================================================================================
-- 6. STATUS_MASTER TABLE ENHANCEMENTS
-- ================================================================================
-- Enhancement: Add color coding for consistent UI
-- ================================================================================

-- 6.1: Add color_code for status badges
ALTER TABLE status_master 
ADD COLUMN color_code VARCHAR(7) DEFAULT '#6B7280' 
COMMENT 'Hex color for status badges in UI';

-- 6.2: Add display_order for UI sorting
ALTER TABLE status_master 
ADD COLUMN display_order INT DEFAULT 0 
COMMENT 'Order for displaying statuses in dropdowns';

-- 6.3: Update existing statuses with colors and order
UPDATE status_master SET color_code = '#F59E0B', display_order = 1 WHERE status_name = 'Pending';
UPDATE status_master SET color_code = '#10B981', display_order = 2 WHERE status_name = 'Completed';
UPDATE status_master SET color_code = '#EF4444', display_order = 3 WHERE status_name = 'Overdue';


-- ================================================================================
-- 7. LOCATION_REMINDER TABLE ENHANCEMENTS
-- ================================================================================
-- Enhancement: Add trigger tracking and notification features
-- ================================================================================

-- 7.1: Add created_at timestamp
ALTER TABLE location_reminder 
ADD COLUMN created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP 
COMMENT 'Timestamp when location reminder was created';

-- 7.2: Add last_triggered timestamp
ALTER TABLE location_reminder 
ADD COLUMN last_triggered TIMESTAMP NULL 
COMMENT 'Last time this location reminder was triggered';

-- 7.3: Add trigger_count
ALTER TABLE location_reminder 
ADD COLUMN trigger_count INT DEFAULT 0 
COMMENT 'Number of times this location reminder has been triggered';


-- ================================================================================
-- 8. CREATE NEW INDEXES FOR PERFORMANCE
-- ================================================================================
-- Optimization: Add indexes on frequently queried fields
-- ================================================================================

-- 8.1: Index on users.is_admin for admin queries
CREATE INDEX idx_users_is_admin ON users(is_admin);

-- 8.2: Index on tasks.updated_at for sync operations
CREATE INDEX idx_tasks_updated_at ON tasks(updated_at);

-- 8.3: Index on tasks.due_date for calendar queries
CREATE INDEX idx_tasks_due_date ON tasks(due_date);

-- 8.4: Index on notifications.is_read for unread queries
CREATE INDEX idx_notifications_is_read ON notifications(is_read);

-- 8.5: Index on reminders.repeat_frequency for recurring queries
CREATE INDEX idx_reminders_repeat_frequency ON reminders(repeat_frequency);

-- 8.6: Composite index for task status queries
CREATE INDEX idx_tasks_user_status ON tasks(user_id, status_id);


-- ================================================================================
-- 9. DATA VALIDATION AND INTEGRITY CHECKS
-- ================================================================================
-- Verification: Ensure all migrations were successful
-- ================================================================================

-- Re-enable foreign key checks
SET FOREIGN_KEY_CHECKS = 1;

-- Verify users table structure
SELECT 'Users table verification:' AS status;
SELECT COUNT(*) AS total_users, 
       SUM(CASE WHEN is_admin = TRUE THEN 1 ELSE 0 END) AS admin_count,
       SUM(CASE WHEN phone IS NOT NULL THEN 1 ELSE 0 END) AS users_with_phone,
       SUM(CASE WHEN first_name IS NOT NULL THEN 1 ELSE 0 END) AS users_with_first_name
FROM users;

-- Verify category_master table structure
SELECT 'Category master verification:' AS status;
SELECT COUNT(*) AS total_categories,
       SUM(CASE WHEN color_code IS NOT NULL THEN 1 ELSE 0 END) AS categories_with_color
FROM category_master;

-- Verify reminders table structure
SELECT 'Reminders verification:' AS status;
SELECT COUNT(*) AS total_reminders,
       SUM(CASE WHEN repeat_frequency IS NOT NULL THEN 1 ELSE 0 END) AS reminders_with_repeat
FROM reminders;

-- Verify tasks table structure
SELECT 'Tasks verification:' AS status;
SELECT COUNT(*) AS total_tasks,
       SUM(CASE WHEN updated_at IS NOT NULL THEN 1 ELSE 0 END) AS tasks_with_updated_at
FROM tasks;


-- ================================================================================
-- 10. MIGRATION SUMMARY
-- ================================================================================

/*
MIGRATION COMPLETED SUCCESSFULLY
================================

USERS TABLE:
  - Added: phone, is_admin, is_staff, is_active, first_name, last_name
  - Migrated: Existing names split into first_name/last_name
  - Default admin: prisha@gmail.com set as admin

CATEGORY_MASTER TABLE:
  - Added: color_code, description
  - Updated: All 4 categories with colors and descriptions

REMINDERS TABLE:
  - Added: repeat_frequency, reminder_type, next_trigger_time
  - Updated: All existing reminders set to 'Once' and 'Time'

TASKS TABLE:
  - Added: updated_at, completed_at, is_recurring
  - Initialized: updated_at set to created_at for existing tasks

NOTIFICATIONS TABLE:
  - Added: reminder_id (FK), notification_type, priority
  - Created: Foreign key constraint to reminders table

STATUS_MASTER TABLE:
  - Added: color_code, display_order
  - Updated: All 3 statuses with colors and order

LOCATION_REMINDER TABLE:
  - Added: created_at, last_triggered, trigger_count

INDEXES CREATED:
  - 6 new indexes for improved query performance

BACKWARD COMPATIBILITY:
  - All existing data preserved
  - 'name' field retained in users table
  - All foreign key relationships maintained
  - Default values provided for new fields

NEXT STEPS:
  1. Update Django models to reflect new fields
  2. Update serializers to include new fields
  3. Update frontend forms to collect new data
  4. Test admin panel with is_admin field
  5. Implement recurring reminder logic
  6. Add color-coded UI badges for categories and statuses
*/

SELECT 'Database migration completed successfully!' AS status;
