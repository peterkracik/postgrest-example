# JWT Token Generator

Simple utility to generate JWT tokens for testing PostgREST authentication.

## Installation

```bash
npm install
```

## Usage

### Generate Admin Token

```bash
node generate-token.js admin
```

### Generate Customer Token

```bash
node generate-token.js customer
```

### Generate Customer Token with Specific Vendor ID

```bash
node generate-token.js customer 223e4567-e89b-12d3-a456-426614174111
```

## Available Roles

- **admin** - Full access to all resources
- **customer** - Limited access with Row-Level Security (vendor_id required)
- **anon** - Public access (read-only, same as no token)

## Token Configuration

The JWT secret must match `PGRST_JWT_SECRET` in `docker-compose.yml`.

Default secret: `your-256-bit-secret-key-min-32-chars-replace-in-production`

⚠️ **Change this in production!**

## Token Claims

### Admin Token
```json
{
  "role": "admin",
  "iat": 1234567890,
  "exp": 1234654290
}
```

### Customer Token
```json
{
  "role": "customer",
  "vendor_id": "123e4567-e89b-12d3-a456-426614174000",
  "iat": 1234567890,
  "exp": 1234654290
}
```

## Examples

### Export to Environment

```bash
export ADMIN_TOKEN=$(node generate-token.js admin | grep "Bearer" | awk '{print $NF}')
export CUSTOMER_TOKEN=$(node generate-token.js customer | grep "Bearer" | awk '{print $NF}')
```

### Use with curl

```bash
TOKEN=$(node generate-token.js admin | tail -n +8 | head -n 1)
curl -H "Authorization: Bearer $TOKEN" http://localhost:3000/orders
```

### Debug Token

Use https://jwt.io/ to decode and verify tokens.
