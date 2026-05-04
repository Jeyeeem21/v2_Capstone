# Stock Movement - Voided Orders Display Fix

## Problem
In the Inventory Stock Movement History, voided orders were showing as "Order" instead of "Voided" in the Source column, even though the notes contained "[Voided]".

### Example of Issue:
```
Type    Source    Notes
OUT     Order     Order processing (ORD-20260503-008) [Voided]  ❌ Wrong
IN      Restocked Restocked from void (ORD-20260503-008)        ✓ Correct
```

### Expected Behavior:
```
Type    Source    Notes
OUT     Voided    Order processing (ORD-20260503-008) [Voided]  ✓ Correct
IN      Restocked Restocked from void (ORD-20260503-008)        ✓ Correct
```

## Root Cause
When an order was voided, the backend was:
1. Keeping `source_type = 'order'` in the stock log
2. Only appending "[Voided]" to the notes field

The frontend was displaying the source based on `source_type`, so it showed "Order" instead of "Voided".

## Solution

### Backend Changes (`laravel_backend/app/Services/SaleService.php`)

**Changed the `voidSale()` method to update `source_type`:**

```php
// OLD CODE (line 652-660):
// Tag existing OUT stock log entries for this sale so the history is clear
StockLog::where('source_type', 'order')
    ->where('source_id', $sale->id)
    ->get()
    ->each(function ($log) use ($sale) {
        if (!str_contains((string) $log->notes, '[Voided]')) {
            $log->update(['notes' => trim($log->notes . " [Voided — {$sale->transaction_id}]")]);
        }
    });

// NEW CODE:
// Change source_type from 'order' to 'order_voided' for existing OUT stock logs
StockLog::where('source_type', 'order')
    ->where('source_id', $sale->id)
    ->get()
    ->each(function ($log) use ($sale) {
        $log->update([
            'source_type' => 'order_voided',
            'notes' => trim($log->notes . " [Voided]"),
        ]);
    });
```

**What Changed:**
- Now updates `source_type` from `'order'` to `'order_voided'`
- Simplified notes to just append "[Voided]" without transaction ID (cleaner)

### Frontend Changes (`react_frontend/src/pages/admin/Products/Inventory.jsx`)

**Added 'order_voided' to sourceLabels mapping (2 locations):**

**Location 1: Stock Movement History Table (line ~1703)**
```javascript
const sourceLabels = {
  'processing_distribution': { label: 'Processing', color: 'bg-blue-100 ...' },
  'order': { label: 'Order', color: 'bg-red-100 ...' },
  'order_voided': { label: 'Voided', color: 'bg-gray-100 ...' },  // ← ADDED
  'order_cancelled': { label: 'Cancelled', color: 'bg-amber-100 ...' },
  'order_return': { label: 'Restocked', color: 'bg-green-100 ...' },
  'return_loss': { label: 'Return Loss', color: 'bg-orange-100 ...' },
  'sale_void': { label: 'Voided', color: 'bg-gray-100 ...' },
};
```

**Location 2: Stock Movement Details Modal (line ~2428)**
```javascript
const sourceLabels = {
  'processing_distribution': 'Processing',
  'order': 'Order',
  'order_voided': 'Voided',  // ← ADDED
  'order_cancelled': 'Cancelled',
  'order_return': 'Restocked',
  'return_loss': 'Return Loss',
  'sale_void': 'Voided',
};
```

## Complete Stock Movement Flow

### When Order is Created (Status: Pending)
- **No stock deduction**
- No stock logs created

### When Order Moves to Processing
- **Stock is deducted** (OUT)
- Stock log created:
  - `type: 'out'`
  - `source_type: 'order'`
  - `notes: "Order processing (ORD-XXXXXXX-XXX)"`

### When Order is Voided
- **No automatic stock restoration**
- Existing OUT logs are updated:
  - `source_type: 'order'` → `'order_voided'` ✓ **FIXED**
  - `notes: "Order processing (ORD-XXXXXXX-XXX) [Voided]"`
- Admin must manually restock items

### When Items are Restocked (from Voided Order)
- **Stock is restored** (IN)
- Stock log created for each restocked item:
  - `type: 'in'`
  - `source_type: 'order_return'`
  - `notes: "Restocked from void (ORD-XXXXXXX-XXX) — X/Y sacks"`

### When Items are NOT Restocked (Damaged/Lost)
- **No stock change** (OUT with 0 change)
- Stock log created for tracking:
  - `type: 'out'`
  - `source_type: 'return_loss'`
  - `notes: "Not restocked from void (ORD-XXXXXXX-XXX) — X/Y sacks not returned — [reason]"`

## Stock Log Source Types Reference

| source_type              | Display Label | Type | Description |
|--------------------------|---------------|------|-------------|
| `processing_distribution` | Processing    | IN   | Stock added from processing |
| `order`                  | Order         | OUT  | Stock deducted for active order |
| `order_voided`           | Voided        | OUT  | Stock deducted for voided order ✓ **NEW** |
| `order_cancelled`        | Cancelled     | IN   | Stock restored from cancelled order |
| `order_return`           | Restocked     | IN   | Stock restored from return/void |
| `return_loss`            | Return Loss   | OUT  | Stock not restored (damaged/lost) |
| `sale_void`              | Voided        | -    | Legacy (not used) |

## Testing

### Test Case 1: Void an Order
1. Create an order and move it to "Processing" (stock deducted)
2. Void the order
3. Go to Inventory → Stock Movement History
4. **Expected**: OUT entry shows "Voided" in Source column ✓

### Test Case 2: Restock from Voided Order
1. After voiding, click "Restock Items"
2. Select items to restock
3. Go to Inventory → Stock Movement History
4. **Expected**: 
   - OUT entry shows "Voided" ✓
   - IN entry shows "Restocked" ✓

### Test Case 3: Partial Restock with Loss
1. Void an order with 5 items
2. Restock only 3 items (mark 2 as damaged)
3. Go to Inventory → Stock Movement History
4. **Expected**:
   - OUT entry shows "Voided" (original deduction) ✓
   - IN entry shows "Restocked" (3 items) ✓
   - OUT entry shows "Return Loss" (2 items) ✓

## Files Modified

### Backend
- `laravel_backend/app/Services/SaleService.php` (line 652-660)
  - Updated `voidSale()` method to change source_type

### Frontend
- `react_frontend/src/pages/admin/Products/Inventory.jsx` (lines 1703, 2428)
  - Added 'order_voided' to sourceLabels mappings

## Migration Note

**Existing Data:**
Old voided orders in the database still have `source_type = 'order'` with "[Voided]" in notes. These will continue to show as "Order" until they are voided again or manually updated.

**Optional Migration Script** (if you want to fix existing data):
```sql
UPDATE stock_logs 
SET source_type = 'order_voided' 
WHERE source_type = 'order' 
AND notes LIKE '%[Voided]%';
```

## Summary

✅ **Fixed**: Voided orders now show "Voided" in Source column instead of "Order"
✅ **Consistent**: OUT (Voided) + IN (Restocked) flow is now clear
✅ **Tracking**: Return losses are properly logged as "Return Loss"
✅ **Clean**: Simplified notes without redundant transaction IDs
