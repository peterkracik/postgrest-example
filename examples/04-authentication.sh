#!/bin/bash

# =================================================
# PostgREST Authentication Example
# =================================================
# This script demonstrates JWT-based authentication
# Run with: ./examples/04-authentication.sh
#
# Prerequisites:
#   1. Run ../jwt-generator/generate-token.js to get tokens
#   2. Set environment variables:
#      export ADMIN_TOKEN="your-admin-jwt"
#      export CUSTOMER_TOKEN="your-customer-jwt"

API_URL="http://localhost:3000"

echo "========================================"
echo "PostgREST Authentication Example"
echo "========================================"
echo

# Check if tokens are set
if [ -z "$ADMIN_TOKEN" ] && [ -z "$CUSTOMER_TOKEN" ]; then
    echo "⚠️  Warning: No JWT tokens found in environment variables"
    echo
    echo "To generate tokens, run:"
    echo "   cd jwt-generator"
    echo "   npm install"
    echo "   node generate-token.js admin"
    echo "   node generate-token.js customer"
    echo
    echo "Then export them:"
    echo "   export ADMIN_TOKEN=\"eyJhbGc...\""
    echo "   export CUSTOMER_TOKEN=\"eyJhbGc...\""
    echo
    echo "Continuing with anonymous examples..."
    echo
fi

# 1. Anonymous access - Public products
echo "1️⃣  ANONYMOUS: View products (allowed):"
echo "   curl \"$API_URL/products?limit=2\""
curl -s "$API_URL/products?select=product_name,price&limit=2" | jq '.'
echo
echo

# 2. Anonymous access - Orders (should fail or return empty)
echo "2️⃣  ANONYMOUS: Try to view orders (should fail):"
echo "   curl \"$API_URL/orders\""
ANON_RESULT=$(curl -s "$API_URL/orders")
if [ -z "$ANON_RESULT" ] || [ "$ANON_RESULT" == "[]" ]; then
    echo "   ✅ Correctly blocked (empty result)"
else
    echo "$ANON_RESULT" | jq '.'
fi
echo
echo

# 3. Admin authentication
if [ ! -z "$ADMIN_TOKEN" ]; then
    echo "3️⃣  ADMIN: View all orders:"
    echo "   curl -H \"Authorization: Bearer \$ADMIN_TOKEN\" \"$API_URL/orders\""
    curl -s -H "Authorization: Bearer $ADMIN_TOKEN" "$API_URL/orders?select=order_number,customer_name,status,total_amount" | jq '.'
    echo
    echo

    echo "4️⃣  ADMIN: View order statistics:"
    echo "   curl -H \"Authorization: Bearer \$ADMIN_TOKEN\" \"$API_URL/order_statistics\""
    curl -s -H "Authorization: Bearer $ADMIN_TOKEN" "$API_URL/order_statistics" | jq '.'
    echo
    echo

    echo "5️⃣  ADMIN: Update order status:"
    echo "   curl -X PATCH -H \"Authorization: Bearer \$ADMIN_TOKEN\" ..."
    curl -s -X PATCH \
        -H "Authorization: Bearer $ADMIN_TOKEN" \
        -H "Content-Type: application/json" \
        -d '{"status": "processing"}' \
        "$API_URL/orders?id=eq.3" | jq '.'
    echo "   ✅ Order updated"
    echo
    echo
else
    echo "3️⃣-5️⃣  ADMIN examples skipped (no ADMIN_TOKEN set)"
    echo
fi

# 4. Customer authentication with RLS
if [ ! -z "$CUSTOMER_TOKEN" ]; then
    echo "6️⃣  CUSTOMER: View own orders (filtered by RLS):"
    echo "   curl -H \"Authorization: Bearer \$CUSTOMER_TOKEN\" \"$API_URL/orders\""
    CUSTOMER_ORDERS=$(curl -s -H "Authorization: Bearer $CUSTOMER_TOKEN" "$API_URL/orders?select=order_number,customer_name,status,total_amount")
    echo "$CUSTOMER_ORDERS" | jq '.'
    echo
    echo "   🔒 Row-Level Security automatically filters to vendor_id from JWT"
    echo
    echo

    echo "7️⃣  CUSTOMER: Try to access order statistics (should fail):"
    echo "   curl -H \"Authorization: Bearer \$CUSTOMER_TOKEN\" \"$API_URL/order_statistics\""
    STATS_RESULT=$(curl -s -H "Authorization: Bearer $CUSTOMER_TOKEN" "$API_URL/order_statistics")
    if [ -z "$STATS_RESULT" ] || [ "$STATS_RESULT" == "[]" ]; then
        echo "   ✅ Correctly blocked (no permission)"
    else
        echo "$STATS_RESULT" | jq '.'
    fi
    echo
    echo
else
    echo "6️⃣-7️⃣  CUSTOMER examples skipped (no CUSTOMER_TOKEN set)"
    echo
fi

# 5. Insert with authentication
if [ ! -z "$CUSTOMER_TOKEN" ]; then
    echo "8️⃣  CUSTOMER: Create a new order:"
    echo "   curl -X POST -H \"Authorization: Bearer \$CUSTOMER_TOKEN\" ..."

    NEW_ORDER='{
        "order_number": "ORD-2024-TEST",
        "customer_name": "Test Customer",
        "customer_email": "test@example.com",
        "vendor_id": "123e4567-e89b-12d3-a456-426614174000",
        "status": "pending",
        "priority": "standard",
        "shipping_address": "123 Test St, Test City, TC 12345"
    }'

    curl -s -X POST \
        -H "Authorization: Bearer $CUSTOMER_TOKEN" \
        -H "Content-Type: application/json" \
        -H "Prefer: return=representation" \
        -d "$NEW_ORDER" \
        "$API_URL/orders" | jq '.'
    echo "   ✅ Order created"
    echo
    echo
fi

echo "========================================"
echo "✅ Authentication examples complete!"
echo "========================================"
echo
echo "🔐 Key Security Concepts:"
echo "   • JWT tokens contain role information"
echo "   • PostgREST switches PostgreSQL roles based on JWT"
echo "   • Row-Level Security (RLS) filters data automatically"
echo "   • No application-level authorization code needed"
echo
echo "📝 To generate tokens:"
echo "   cd jwt-generator && node generate-token.js [role]"
