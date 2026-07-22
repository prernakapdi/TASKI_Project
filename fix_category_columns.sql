-- ================================================================================
-- URGENT FIX: Add missing color_code and description columns to category_master
-- ================================================================================
-- Required for Categories API to work properly
-- ================================================================================

USE taski_db;

-- Check if columns already exist, then add if missing
ALTER TABLE category_master 
ADD COLUMN IF NOT EXISTS color_code VARCHAR(7) DEFAULT '#6B7280' COMMENT 'Hex color code for category badges';

ALTER TABLE category_master 
ADD COLUMN IF NOT EXISTS description TEXT NULL COMMENT 'Category description';

-- Update existing categories with default colors if NULL
UPDATE category_master SET color_code = '#3B82F6' WHERE category_name = 'College' AND color_code IS NULL;
UPDATE category_master SET color_code = '#10B981' WHERE category_name = 'Personal' AND color_code IS NULL;
UPDATE category_master SET color_code = '#F59E0B' WHERE category_name = 'Work' AND color_code IS NULL;
UPDATE category_master SET color_code = '#EF4444' WHERE category_name = 'Health' AND color_code IS NULL;

SELECT 'Category columns added successfully!' AS status;
SELECT * FROM category_master;
