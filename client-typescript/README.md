# TypeScript Client Examples

TypeScript examples demonstrating PostgREST usage with the `@supabase/postgrest-js` client.

## Installation

```bash
npm install
```

## Configuration

Copy `.env.example` to `.env` and add your JWT tokens:

```bash
cp .env.example .env
```

Generate tokens:

```bash
cd ../jwt-generator
node generate-token.js admin
node generate-token.js customer
```

## Examples

### Admin Dashboard

Full access to all resources with analytics and management functions.

```bash
npm run admin
```

Features:
- Fetch pending orders with full details
- Order statistics by status and priority
- Fulfillment center capacity overview
- Find high-value unshipped orders
- Update order status

### Customer Portal

Limited access with Row-Level Security filtering.

```bash
npm run customer
```

Features:
- Fetch own orders (automatically filtered by vendor_id)
- Get order details
- Order history summary
- Track active orders
- Create new orders

### Run Individual Examples

```bash
# Admin dashboard
ts-node src/admin-dashboard.ts

# Customer portal
ts-node src/customer-portal.ts
```

## Key Concepts Demonstrated

### 1. Client Setup

```typescript
import { PostgrestClient } from '@supabase/postgrest-js'

const client = new PostgrestClient('http://localhost:3000')
```

### 2. Authentication

```typescript
client.headers = {
  'Authorization': `Bearer ${token}`
}
```

### 3. Basic Queries

```typescript
const { data, error } = await client
  .from('products')
  .select('*')
  .eq('brand', 'TechCorp')
```

### 4. Nested Resources

```typescript
const { data, error } = await client
  .from('orders')
  .select(`
    *,
    items:order_items(*),
    center:fulfillment_centers(*)
  `)
```

### 5. Row-Level Security

When authenticated as a customer, queries are automatically filtered:

```typescript
// This query automatically filters by vendor_id from JWT
const { data } = await client
  .from('orders')
  .select('*')
// PostgreSQL adds: WHERE vendor_id = current_user_vendor_id
```

### 6. Filtering

```typescript
const { data } = await client
  .from('orders')
  .select('*')
  .eq('status', 'pending')
  .gte('total_amount', 500)
  .order('order_date', { ascending: false })
  .limit(10)
```

## Type Safety

All examples include TypeScript types for:
- Products
- Orders
- Order Items
- Fulfillment Centers
- Inventory Movements

See `src/client.ts` for full type definitions.

## Error Handling

```typescript
const { data, error } = await client.from('table').select('*')

if (error) {
  console.error('Error:', error)
  return null
}

// Use data safely
```

## Production Tips

1. **Environment Variables**: Store API URL and tokens securely
2. **Error Handling**: Always check for errors before using data
3. **Type Safety**: Use TypeScript interfaces for all responses
4. **Token Refresh**: Implement JWT token refresh logic
5. **Rate Limiting**: Handle rate limit errors gracefully
6. **Connection Pooling**: Reuse client instances

## Resources

- [Supabase PostgREST Client Docs](https://github.com/supabase/postgrest-js)
- [PostgREST API Documentation](https://docs.postgrest.org/)
- [TypeScript Handbook](https://www.typescriptlang.org/docs/)
