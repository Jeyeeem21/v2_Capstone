#!/bin/bash

# Test script to verify Payments Management routes
# Run this after starting Laravel server and logging in

echo "==================================="
echo "Testing Payments Management Routes"
echo "==================================="
echo ""

# Get token from user
read -p "Enter your auth token (from localStorage): " TOKEN

if [ -z "$TOKEN" ]; then
    echo "Error: Token is required"
    exit 1
fi

BASE_URL="http://127.0.0.1:8000/api"

echo ""
echo "Testing routes..."
echo ""

# Test 1: GET /api/payments
echo "1. Testing GET /api/payments"
curl -s -o /dev/null -w "Status: %{http_code}\n" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Accept: application/json" \
  "$BASE_URL/payments?page=1&per_page=10"

# Test 2: GET /api/payment-plans
echo "2. Testing GET /api/payment-plans"
curl -s -o /dev/null -w "Status: %{http_code}\n" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Accept: application/json" \
  "$BASE_URL/payment-plans?page=1&per_page=10"

# Test 3: GET /api/installments/pending-pdo
echo "3. Testing GET /api/installments/pending-pdo"
curl -s -o /dev/null -w "Status: %{http_code}\n" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Accept: application/json" \
  "$BASE_URL/installments/pending-pdo"

# Test 4: GET /api/installments/awaiting-payment
echo "4. Testing GET /api/installments/awaiting-payment"
curl -s -o /dev/null -w "Status: %{http_code}\n" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Accept: application/json" \
  "$BASE_URL/installments/awaiting-payment"

# Test 5: GET /api/user (verify authentication)
echo "5. Testing GET /api/user (verify auth)"
curl -s -o /dev/null -w "Status: %{http_code}\n" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Accept: application/json" \
  "$BASE_URL/user"

echo ""
echo "==================================="
echo "Expected: All routes should return 200"
echo "If you get 401: Token is invalid or expired"
echo "If you get 403: User doesn't have required role"
echo "If you get 404: Routes are not registered (restart server)"
echo "==================================="
