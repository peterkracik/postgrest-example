#!/bin/bash

# =================================================
# PostgREST Basic Queries Example
# =================================================
# This script demonstrates basic CRUD operations
# Run with: ./examples/01-basic-queries.sh

API_URL="http://localhost:3000"

echo "========================================"
echo "PostgREST Basic Queries Example"
echo "========================================"
echo

# 1. List all products
echo "1️⃣  GET all products:"
echo "   curl \"$API_URL/products\""
curl -s "$API_URL/products" | jq '.[0:2]'  # Show first 2 products
echo
echo

# 2. Get a single product by ID
echo "2️⃣  GET single product (id=1):"
echo "   curl \"$API_URL/products?id=eq.1\""
curl -s "$API_URL/products?id=eq.1" | jq '.'
echo
echo

# 3. Filter by SKU
echo "3️⃣  GET product by SKU:"
echo "   curl \"$API_URL/products?sku=eq.LAPTOP-001\""
curl -s "$API_URL/products?sku=eq.LAPTOP-001" | jq '.'
echo
echo

# 4. Get all orders (will fail for anonymous user)
echo "4️⃣  GET all orders (should fail - auth required):"
echo "   curl \"$API_URL/orders\""
curl -s "$API_URL/orders" | jq '.'
echo
echo

# 5. Get all fulfillment centers
echo "5️⃣  GET fulfillment centers:"
echo "   curl \"$API_URL/fulfillment_centers\""
curl -s "$API_URL/fulfillment_centers" | jq '.'
echo
echo

# 6. Count products
echo "6️⃣  COUNT products:"
echo "   curl \"$API_URL/products?select=count\""
curl -s "$API_URL/products?select=count" | jq '.'
echo
echo

# 7. Select specific columns
echo "7️⃣  SELECT specific columns (id, sku, product_name, price):"
echo "   curl \"$API_URL/products?select=id,sku,product_name,price\""
curl -s "$API_URL/products?select=id,sku,product_name,price&limit=3" | jq '.'
echo
echo

# 8. Order/Sort results
echo "8️⃣  ORDER BY price descending:"
echo "   curl \"$API_URL/products?order=price.desc&limit=5\""
curl -s "$API_URL/products?select=product_name,price&order=price.desc&limit=5" | jq '.'
echo
echo

# 9. Pagination
echo "9️⃣  PAGINATION (offset=2, limit=3):"
echo "   curl \"$API_URL/products?offset=2&limit=3\""
curl -i -s "$API_URL/products?select=id,product_name&offset=2&limit=3" | grep -E "Content-Range|HTTP"
curl -s "$API_URL/products?select=id,product_name&offset=2&limit=3" | jq '.'
echo
echo

echo "========================================"
echo "✅ Basic queries complete!"
echo "========================================"
