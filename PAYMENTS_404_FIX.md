# Payments Management 404 Error - Fix Guide

## Problem
Getting 404 errors when accessing Payments Management page as super admin:
- `GET /api/payments` - 404
- `GET /api/payment-plans` - 404
- `GET /api/installments/pending-pdo` - 404
- `GET /api/installments/awaiting-payment` - 404

## Root Cause
The Laravel routes are properly registered, but there was a previous error in `CustomerPaymentController` that caused route caching issues. Even though the error was fixed, the cached routes may still be causing 404s.

## Verified
✅ All routes are properly registered in `routes/api.php`
✅ All controllers exist and have no syntax errors
✅ Middleware is properly applied (`auth:sanctum` and `role:super_admin,admin`)
✅ Route cache has been cleared

## Solution Steps

### Step 1: Clear All Laravel Caches
```bash
cd laravel_backend
php artisan optimize:clear
```

### Step 2: Restart Laravel Development Server
**IMPORTANT:** You must restart the Laravel server for changes to take effect.

1. Stop the current Laravel server (Ctrl+C in the terminal where it's running)
2. Start it again:
```bash
php artisan serve
```

### Step 3: Clear Browser Cache
1. Open DevTools (F12)
2. Right-click the refresh button
3. Select "Empty Cache and Hard Reload" (or press Ctrl+Shift+R)

### Step 4: Verify Authentication
1. Logout from the application
2. Login again as super admin
3. This will refresh your Sanctum authentication token

### Step 5: Test the Routes
After completing steps 1-4, navigate to the Payments Management page and check if the 404 errors are resolved.

## If Still Getting 404 Errors

### Check 1: Verify You're Logged In
Open browser console and check the Network tab:
1. Look for the failed request to `/api/payments`
2. Check the "Headers" tab
3. Verify that `Authorization: Bearer <token>` header is present
4. If missing, logout and login again

### Check 2: Verify Your Role
Make a request to `/api/user` to check your current role:
```javascript
// In browser console
fetch('http://127.0.0.1:8000/api/user', {
  headers: {
    'Authorization': 'Bearer ' + localStorage.getItem('token')
  }
}).then(r => r.json()).then(console.log)
```

Expected response should show `role: "super_admin"`

### Check 3: Check Laravel Logs
If still getting 404s, check the Laravel logs for actual error:
```bash
cd laravel_backend
tail -n 50 storage/logs/laravel.log
```

Look for any errors related to:
- Controller instantiation errors
- Middleware errors
- Route binding errors

## Routes Verification

All these routes are confirmed to be registered:

### Payments Routes
- `GET /api/payments` → `PaymentController@index`
- `GET /api/payments/{payment}` → `PaymentController@show`
- `POST /api/payments/{payment}/verify` → `PaymentController@verify`
- `POST /api/payments/{payment}/hold` → `PaymentController@hold`
- `POST /api/payments/{payment}/cancel` → `PaymentController@cancel`
- `POST /api/payments/{payment}/approve-pdo` → `PaymentController@approvePDO`
- `POST /api/payments/{payment}/reject-pdo` → `PaymentController@rejectPDO`

### Payment Plans Routes
- `GET /api/payment-plans` → `StaggeredPaymentController@index`
- `GET /api/payment-plans/{sale}` → `StaggeredPaymentController@show`
- `POST /api/payment-plans/{sale}` → `StaggeredPaymentController@store`
- `POST /api/payment-plans/{sale}/approve` → `StaggeredPaymentController@approve`

### Installments Routes
- `GET /api/installments/pending-pdo` → `StaggeredPaymentController@getPendingPDOs`
- `GET /api/installments/awaiting-payment` → `StaggeredPaymentController@getAwaitingPayment`
- `POST /api/installments/{installment}/pay` → `StaggeredPaymentController@recordInstallmentPayment`
- `POST /api/installments/{installment}/approve-pdo` → `StaggeredPaymentController@approvePDO`
- `POST /api/installments/{installment}/reject-pdo` → `StaggeredPaymentController@rejectPDO`
- `POST /api/installments/{installment}/mark-paid` → `StaggeredPaymentController@markPDOAsPaid`

## Expected Behavior After Fix

Once fixed, the Payments Management page should:
1. Load without 404 errors
2. Display all payment transactions
3. Show payment plans/installments
4. Display PDO management tabs
5. Allow verification, approval, and rejection of payments

## Notes

- The 404 errors are NOT due to missing routes
- The routes are protected by `auth:sanctum` and `role:super_admin,admin` middleware
- You must be logged in as super_admin or admin to access these routes
- Restarting the Laravel server is CRITICAL after clearing caches
