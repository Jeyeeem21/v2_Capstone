-- ============================================================================
-- Fix Existing Voided Stock Logs
-- ============================================================================
-- This script updates existing stock logs for voided orders to use the new
-- 'order_voided' source_type instead of 'order' with "[Voided]" in notes.
--
-- Run this AFTER deploying the code changes to fix historical data.
-- ============================================================================

-- Preview what will be updated (run this first to verify)
SELECT 
    id,
    product_id,
    type,
    source_type AS old_source_type,
    'order_voided' AS new_source_type,
    notes,
    created_at
FROM stock_logs
WHERE source_type = 'order'
AND notes LIKE '%[Voided]%'
ORDER BY created_at DESC;

-- If the preview looks correct, run the update:
UPDATE stock_logs 
SET source_type = 'order_voided'
WHERE source_type = 'order' 
AND notes LIKE '%[Voided]%';

-- Verify the update
SELECT 
    source_type,
    COUNT(*) as count
FROM stock_logs
WHERE notes LIKE '%[Voided]%'
GROUP BY source_type;

-- Expected result:
-- source_type    | count
-- ---------------+-------
-- order_voided   | X     (all voided orders should be here now)

-- ============================================================================
-- Rollback (if needed)
-- ============================================================================
-- If you need to rollback this change:
-- UPDATE stock_logs 
-- SET source_type = 'order'
-- WHERE source_type = 'order_voided';
-- ============================================================================
