#!/bin/bash

# =================================================
# PostgREST Nested Resources & Joins Example
# =================================================
# This script demonstrates resource embedding and joins
# Run with: ./examples/03-nested-resources.sh

API_URL="http://localhost:3000"

echo "========================================"
echo "PostgREST Nested Resources Example"
echo "========================================"
echo

# 1. Simple join - Products with inventory movements
echo "1️⃣  GET products with inventory movements:"
echo "   curl \"$API_URL/products?select=product_name,price,movements:inventory_movements(*)&id=eq.1\""
curl -s "$API_URL/products?select=product_name,price,movements:inventory_movements(*)&id=eq.1" | jq '.'
echo
echo

# 2. Nested select with specific columns
echo "2️⃣  GET products with selected movement fields:"
echo "   curl \"$API_URL/products?select=product_name,movements:inventory_movements(movement_type,quantity,movement_date)\""
curl -s "$API_URL/products?select=product_name,movements:inventory_movements(movement_type,quantity,movement_date)&limit=2" | jq '.'
echo
echo

# 3. View analytics via views
echo "3️⃣  GET inventory summary (aggregated view):"
echo "   curl \"$API_URL/inventory_summary\""
curl -s "$API_URL/inventory_summary" | jq '.'
echo
echo

# 4. Filter inventory summary
echo "4️⃣  GET inventory summary for Electronics only:"
echo "   curl \"$API_URL/inventory_summary?category=eq.Electronics\""
curl -s "$API_URL/inventory_summary?category=eq.Electronics" | jq '.'
echo
echo

# 5. Order with items (Note: requires admin token for orders)
echo "5️⃣  GET orders with items (requires authentication):"
echo "   This would work with: curl -H \"Authorization: Bearer \$TOKEN\" ..."
echo "   Skipping due to auth requirement"
echo
echo

# 6. Multiple level nesting
echo "6️⃣  GET inventory movements with product and warehouse info:"
echo "   curl \"$API_URL/inventory_movements?select=*,product:products(product_name,sku),warehouse:fulfillment_centers(center_name,location)\""
curl -s "$API_URL/inventory_movements?select=*,product:products(product_name,sku),warehouse:fulfillment_centers(center_name,location)&limit=3" | jq '.'
echo
echo

# 7. Filter on nested resources
echo "7️⃣  GET products that have 'IN' type inventory movements:"
echo "   curl \"$API_URL/products?select=product_name,movements:inventory_movements(movement_type,quantity)&movements.movement_type=eq.IN\""
curl -s "$API_URL/products?select=product_name,movements:inventory_movements(movement_type,quantity)&movements.movement_type=eq.IN&limit=3" | jq '.'
echo
echo

# 8. Counting related resources
echo "8️⃣  GET products with movement count:"
echo "   curl \"$API_URL/products?select=product_name,movements:inventory_movements(count)\""
curl -s "$API_URL/products?select=product_name,movements:inventory_movements(count)&limit=5" | jq '.'
echo
echo

# 9. Aggregations in nested resources
echo "9️⃣  GET products with total quantity moved:"
echo "   curl \"$API_URL/products?select=product_name,price,movements:inventory_movements(quantity.sum())\""
curl -s "$API_URL/products?select=product_name,price,movements:inventory_movements(quantity)&limit=3" | jq '.'
echo
echo

echo "========================================"
echo "✅ Nested resources complete!"
echo "========================================"
echo
echo "💡 Key takeaway: Resource embedding lets you fetch related data in a single request"
echo "   No N+1 query problem!"
