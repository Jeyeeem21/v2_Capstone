# Procurement Seeder Update - Realistic 2026 Prices

## Changes Made

Updated the `ProcurementSeeder` to use realistic market prices and include hauling and twines costs.

### Price Updates

**Old Prices (Unrealistic):**
- Palay: ₱9-10/kg
- No hauling costs
- No twines costs

**New Prices (Realistic 2026 Market Rates):**
- **Palay: ₱21-23/kg** (current market rate)
- **Hauling: ₱8-12/sack** (varies by distance/supplier)
- **Twines: ₱150/procurement** (standard cost)

### Detailed Breakdown

#### Batch 1 - Dinorado (3 procurements)
| Supplier | Sacks | Kg | Price/kg | Hauling/sack | Twines | Description |
|----------|-------|-----|----------|--------------|--------|-------------|
| Em Company | 80 | 4,000 | ₱22 | ₱10 | ₱150 | Paid |
| Gel Company | 800 | 38,400 | ₱21 | ₱8 | ₱150 | Paid |
| Jho Company | 376 | 14,820 | ₱22 | ₱9 | ₱150 | Paid |

**Total:** 1,256 sacks, 57,220 kg, Avg ₱21.67/kg

#### Batch 2 - Sinandomeng (3 procurements)
| Supplier | Sacks | Kg | Price/kg | Hauling/sack | Twines | Description |
|----------|-------|-----|----------|--------------|--------|-------------|
| Rico Trading | 120 | 6,000 | ₱23 | ₱12 | ₱150 | Paid - COD |
| Santos Farm | 500 | 25,000 | ₱22 | ₱10 | ₱150 | Paid |
| Dela Cruz Agri | 250 | 12,500 | ₱21 | ₱9 | ₱150 | Not paid |

**Total:** 870 sacks, 43,500 kg, Avg ₱22/kg

#### Batch 3 - IR64 (3 procurements)
| Supplier | Sacks | Kg | Price/kg | Hauling/sack | Twines | Description |
|----------|-------|-----|----------|--------------|--------|-------------|
| Villanueva Palay | 200 | 10,000 | ₱21 | ₱8 | ₱150 | Paid |
| Em Company | 640 | 32,000 | ₱22 | ₱10 | ₱150 | Paid - GCash |
| Rico Trading | 300 | 15,000 | ₱23 | ₱11 | ₱150 | Not paid |

**Total:** 1,140 sacks, 57,000 kg, Avg ₱22/kg

#### Standalone Procurements (3 procurements, no batch)
| Supplier | Variety | Sacks | Kg | Price/kg | Hauling/sack | Twines | Description |
|----------|---------|-------|-----|----------|--------------|--------|-------------|
| Santos Farm | Dinorado | 900 | 42,000 | ₱22 | ₱9 | ₱150 | Paid |
| Dela Cruz Agri | Sinandomeng | 150 | 7,500 | ₱21 | ₱10 | ₱150 | Paid - COD |
| Villanueva Palay | IR64 | 350 | 17,500 | ₱23 | ₱12 | ₱150 | Not paid |

**Total:** 1,400 sacks, 67,000 kg, Avg ₱22/kg

### Total Cost Calculation

The `Procurement` model automatically calculates `total_cost` in the `boot()` method:

```php
$haulingCount = $procurement->hauling_sacks ?? $procurement->sacks ?? 0;
$haulingCost  = $haulingCount * ($procurement->hauling_price_per_sack ?? 0);
$twinesCost   = (float) ($procurement->twines_price ?? 0);

$procurement->total_cost = 
    ($procurement->quantity_kg * $procurement->price_per_kg) + 
    $haulingCost + 
    $twinesCost;
```

### Example Cost Breakdown

**Em Company - Dinorado (80 sacks, 4,000 kg):**
- Palay cost: 4,000 kg × ₱22/kg = **₱88,000**
- Hauling cost: 80 sacks × ₱10/sack = **₱800**
- Twines cost: **₱150**
- **Total: ₱88,950**

**Gel Company - Dinorado (800 sacks, 38,400 kg):**
- Palay cost: 38,400 kg × ₱21/kg = **₱806,400**
- Hauling cost: 800 sacks × ₱8/sack = **₱6,400**
- Twines cost: **₱150**
- **Total: ₱812,950**

### Fields Used

```php
Procurement::create([
    'supplier_id'            => $supplier->id,
    'variety_id'             => $variety->id,
    'batch_id'               => $batch->id, // or null for standalone
    'sacks'                  => 80,
    'quantity_kg'            => 4000,
    'price_per_kg'           => 22,
    'hauling_price_per_sack' => 10,
    'hauling_sacks'          => 80, // usually same as sacks
    'twines_price'           => 150,
    'description'            => 'Paid',
    'status'                 => 'Pending',
    // total_cost is auto-calculated
]);
```

## Summary

✅ **Updated palay prices to ₱21-23/kg** (realistic 2026 market rate)
✅ **Added hauling costs ₱8-12/sack** (varies by supplier/distance)
✅ **Added twines costs ₱150/procurement** (standard cost)
✅ **Total cost auto-calculated** by model including all costs
✅ **12 procurements seeded** (9 in batches, 3 standalone)
✅ **7 suppliers created** with realistic contact info
✅ **3 varieties covered** (Dinorado, Sinandomeng, IR64)

## Running the Seeder

```bash
cd laravel_backend
php artisan db:seed --class=ProcurementSeeder
```

Or run all seeders:
```bash
php artisan db:seed
```

## Notes

- Hauling costs vary by distance (₱8 for nearby, ₱12 for farther suppliers)
- Twines cost is consistent at ₱150 per procurement
- Prices vary slightly (₱21-23/kg) to reflect market variations
- Some procurements marked as "Paid", others "Not paid" for realistic data
- Payment methods vary: Cash, COD, GCash
