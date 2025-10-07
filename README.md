# PostgREST E-Commerce Example

Complete working example code for the Medium article: **"PostgREST: Your Database IS the API (And Why That Changes Everything)"**

This repository demonstrates how to use PostgREST to create a REST API from a PostgreSQL database, featuring:

- ✅ Multi-warehouse order fulfillment system
- ✅ Role-based authentication with JWT
- ✅ Row-Level Security (RLS) for multi-tenant isolation
- ✅ Complex queries with nested resources
- ✅ TypeScript client examples
- ✅ Admin dashboard and customer portal patterns

## Quick Start

**Prerequisites:**
- Docker and Docker Compose installed
- (Optional) Node.js 18+ for TypeScript examples

**Get up and running in 2 minutes:**

```bash
# Clone the repository
git clone https://github.com/peterkracik/postgrest-example.git
cd postgrest-example

# Start PostgreSQL and PostgREST
docker-compose up -d

# Wait a few seconds for initialization, then test the API
curl http://localhost:3000/products

# View the OpenAPI documentation
open http://localhost:3000/
```

## What's Inside

### Core Setup

- **`docker-compose.yml`** - Complete Docker setup with PostgreSQL + PostgREST
- **`database/init.sql`** - Schema, roles, RLS policies, and sample data
- **`.env.example`** - Environment variables template

### Query Examples (curl/bash)

Located in `examples/`:

- **`01-basic-queries.sh`** - Simple CRUD operations
- **`02-filtering.sh`** - Advanced filtering (pattern matching, ranges, OR conditions)
- **`03-nested-resources.sh`** - Joins and resource embedding
- **`04-authentication.sh`** - JWT examples for anonymous, customer, and admin roles

Run any example:
```bash
chmod +x examples/*.sh
./examples/01-basic-queries.sh
```

### TypeScript Client Examples

Located in `client-typescript/`:

- **`admin-dashboard.ts`** - Admin fetching all orders with analytics
- **`customer-portal.ts`** - Customer portal with automatic RLS filtering
- **`analytics.ts`** - Complex aggregations and reporting queries

Run TypeScript examples:
```bash
cd client-typescript
npm install
npm run dev
```

### Utilities

- **`jwt-generator/`** - Simple Node.js script to generate test JWTs for different roles

## Architecture

```
┌─────────────────────────────────────┐
│      Client Application             │
│   (Browser, Mobile, Dashboard)      │
└──────────────┬──────────────────────┘
               │ HTTP + JWT
               ▼
┌──────────────────────────────────────┐
│          PostgREST (Port 3000)       │
│   - Validates JWT                    │
│   - Switches PostgreSQL role         │
│   - Translates HTTP → SQL            │
└──────────────┬───────────────────────┘
               │
               ▼
┌──────────────────────────────────────┐
│       PostgreSQL (Port 5432)         │
│   - Orders, Products, Fulfillment    │
│   - Role-based permissions           │
│   - Row-Level Security policies      │
└──────────────────────────────────────┘
```

## Database Schema

**Core Tables:**
- `products` - Product catalog with inventory
- `orders` - Customer orders with status tracking
- `order_items` - Individual items within orders
- `fulfillment_centers` - Warehouse/distribution centers
- `inventory_movements` - Stock movement tracking

**Roles:**
- `web_anon` - Anonymous public access (read-only products)
- `customer` - Authenticated users (own orders via RLS)
- `admin` - Full access to all data

## Key Features Demonstrated

### 1. Complex Filtering

```bash
# Find low-stock products under $100
curl "http://localhost:3000/products?\
quantity_in_stock=lt.10&\
price=lt.100&\
order=quantity_in_stock.asc"
```

### 2. Nested Resources

```bash
# Get orders with items and fulfillment center info
curl "http://localhost:3000/orders?\
select=*,items:order_items(*,center:fulfillment_centers(*))"
```

### 3. Row-Level Security

```typescript
// Customer automatically sees only their orders
const { data } = await client
  .from('orders')
  .select('*')
// RLS policy filters: WHERE vendor_id = current_user_vendor_id
```

### 4. Role-Based Access

```bash
# Admin can see all orders
curl "http://localhost:3000/orders" \
  -H "Authorization: Bearer <admin-jwt>"

# Customer sees only their orders (via RLS)
curl "http://localhost:3000/orders" \
  -H "Authorization: Bearer <customer-jwt>"
```

## Testing with Different Roles

### Generate JWTs

```bash
cd jwt-generator
npm install
node generate-token.js admin      # Generate admin token
node generate-token.js customer   # Generate customer token
```

### Test Anonymous Access

```bash
# Works - public can view products
curl http://localhost:3000/products

# Fails - cannot view orders without auth
curl http://localhost:3000/orders
```

### Test Admin Access

```bash
export ADMIN_TOKEN="<token-from-jwt-generator>"

# View all orders
curl "http://localhost:3000/orders" \
  -H "Authorization: Bearer $ADMIN_TOKEN"

# Update any order
curl -X PATCH "http://localhost:3000/orders?id=eq.1" \
  -H "Authorization: Bearer $ADMIN_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"status": "shipped"}'
```

### Test Customer Access

```bash
export CUSTOMER_TOKEN="<token-with-vendor-id>"

# View only own orders (RLS enforced)
curl "http://localhost:3000/orders" \
  -H "Authorization: Bearer $CUSTOMER_TOKEN"
```

## Project Structure

```
postgrest-example/
├── README.md                          # This file
├── docker-compose.yml                 # Docker setup
├── .env.example                       # Environment template
├── .gitignore                         # Git ignore rules
│
├── database/
│   └── init.sql                      # Complete schema + data
│
├── examples/
│   ├── 01-basic-queries.sh           # CRUD operations
│   ├── 02-filtering.sh               # Advanced filtering
│   ├── 03-nested-resources.sh        # Joins and embedding
│   └── 04-authentication.sh          # JWT examples
│
├── client-typescript/
│   ├── package.json
│   ├── tsconfig.json
│   ├── src/
│   │   ├── client.ts                 # PostgREST client setup
│   │   ├── admin-dashboard.ts        # Admin examples
│   │   ├── customer-portal.ts        # Customer examples
│   │   └── analytics.ts              # Analytics queries
│   └── README.md
│
└── jwt-generator/
    ├── package.json
    ├── generate-token.js              # JWT generator utility
    └── README.md
```

## Common Operations

### View all tables

```bash
curl http://localhost:3000/
```

### Check PostgREST health

```bash
curl http://localhost:3000/health
```

### View PostgreSQL logs

```bash
docker-compose logs postgres
```

### Reset database

```bash
docker-compose down -v
docker-compose up -d
```

### Access PostgreSQL directly

```bash
docker-compose exec postgres psql -U postgres -d fulfillment
```

## Learning Path

If you're new to PostgREST, follow this path:

1. **Start here**: Run `docker-compose up` and explore the OpenAPI docs
2. **Basic queries**: Run `./examples/01-basic-queries.sh`
3. **Filtering**: Run `./examples/02-filtering.sh`
4. **Nested data**: Run `./examples/03-nested-resources.sh`
5. **Authentication**: Generate JWTs and run `./examples/04-authentication.sh`
6. **TypeScript**: Explore the `client-typescript/` examples
7. **Experiment**: Modify `database/init.sql` and see the API change automatically

## Troubleshooting

**Port already in use:**
```bash
# Change ports in docker-compose.yml or stop conflicting services
lsof -i :3000
lsof -i :5432
```

**Database connection errors:**
```bash
# Check if containers are running
docker-compose ps

# Restart everything
docker-compose restart
```

**JWT errors:**
```bash
# Ensure your JWT secret matches in docker-compose.yml
# Regenerate tokens with the correct secret
```

## Resources

- **PostgREST Documentation**: https://docs.postgrest.org/
- **PostgreSQL Row-Level Security**: https://www.postgresql.org/docs/current/ddl-rowsecurity.html
- **JWT.io**: https://jwt.io/ (for debugging JWTs)
- **Supabase PostgREST Client**: https://github.com/supabase/postgrest-js

## Article

Read the full article on Medium: [Coming Soon]

## License

MIT License - feel free to use this code for learning and building your own projects.

## Contributing

Found an issue or want to add an example? PRs welcome!
