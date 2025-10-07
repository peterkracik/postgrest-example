#!/bin/bash

# =================================================
# PostgREST Advanced Filtering Example
# =================================================
# This script demonstrates advanced filtering operators
# Run with: ./examples/02-filtering.sh

API_URL="http://localhost:3000"

echo "========================================"
echo "PostgREST Advanced Filtering Example"
echo "========================================"
echo

# 1. Equality filter
echo "1️⃣  FILTER by brand (eq operator):"
echo "   curl \"$API_URL/products?brand=eq.TechCorp\""
curl -s "$API_URL/products?brand=eq.TechCorp&select=product_name,brand,price" | jq '.'
echo
echo

# 2. Greater than / Less than
echo "2️⃣  FILTER products with price > 100:"
echo "   curl \"$API_URL/products?price=gt.100\""
curl -s "$API_URL/products?price=gt.100&select=product_name,price&order=price.asc" | jq '.'
echo
echo

# 3. Range queries (between)
echo "3️⃣  FILTER products with price between \$50 and \$200:"
echo "   curl \"$API_URL/products?price=gte.50&price=lte.200\""
curl -s "$API_URL/products?price=gte.50&price=lte.200&select=product_name,price&order=price.asc" | jq '.'
echo
echo

# 4. Pattern matching (ILIKE)
echo "4️⃣  SEARCH products with 'laptop' in name (case-insensitive):"
echo "   curl \"$API_URL/products?product_name=ilike.*laptop*\""
curl -s "$API_URL/products?product_name=ilike.*laptop*&select=product_name,price" | jq '.'
echo
echo

# 5. Low stock items
echo "5️⃣  FILTER low stock items (quantity < 100):"
echo "   curl \"$API_URL/products?quantity_in_stock=lt.100\""
curl -s "$API_URL/products?quantity_in_stock=lt.100&select=product_name,quantity_in_stock,price&order=quantity_in_stock.asc" | jq '.'
echo
echo

# 6. Boolean filter
echo "6️⃣  FILTER featured products only:"
echo "   curl \"$API_URL/products?is_featured=eq.true\""
curl -s "$API_URL/products?is_featured=eq.true&select=product_name,price,is_featured" | jq '.'
echo
echo

# 7. NOT equal
echo "7️⃣  FILTER products NOT in Electronics category:"
echo "   curl \"$API_URL/products?category=neq.Electronics\""
curl -s "$API_URL/products?category=neq.Electronics&select=product_name,category" | jq '.'
echo
echo

# 8. IN operator (multiple values)
echo "8️⃣  FILTER products in specific categories:"
echo "   curl \"$API_URL/products?category=in.(Electronics,Accessories)\""
curl -s "$API_URL/products?category=in.(Electronics,Accessories)&select=product_name,category" | jq '.'
echo
echo

# 9. OR conditions
echo "9️⃣  FILTER featured products OR price < \$50:"
echo "   curl \"$API_URL/products?or=(is_featured.eq.true,price.lt.50)\""
curl -s "$API_URL/products?or=(is_featured.eq.true,price.lt.50)&select=product_name,price,is_featured" | jq '.'
echo
echo

# 10. AND conditions (implicit)
echo "🔟  FILTER TechCorp products under \$1000:"
echo "   curl \"$API_URL/products?brand=eq.TechCorp&price=lt.1000\""
curl -s "$API_URL/products?brand=eq.TechCorp&price=lt.1000&select=product_name,brand,price" | jq '.'
echo
echo

# 11. Complex OR with multiple conditions
echo "1️⃣1️⃣  FILTER products: (featured AND electronics) OR (price < \$50):"
echo "   curl \"$API_URL/products?or=(and(is_featured.eq.true,category.eq.Electronics),price.lt.50)\""
curl -s "$API_URL/products?or=(and(is_featured.eq.true,category.eq.Electronics),price.lt.50)&select=product_name,category,price,is_featured" | jq '.'
echo
echo

# 12. IS NULL / IS NOT NULL
echo "1️⃣2️⃣  FILTER products with warehouse location specified:"
echo "   curl \"$API_URL/products?warehouse_location=not.is.null\""
curl -s "$API_URL/products?warehouse_location=not.is.null&select=product_name,warehouse_location&limit=5" | jq '.'
echo
echo

echo "========================================"
echo "✅ Advanced filtering complete!"
echo "========================================"
echo
echo "💡 Tip: Combine multiple filters for complex queries:"
echo "   ?brand=eq.TechCorp&price=lt.1000&quantity_in_stock=gt.50"
