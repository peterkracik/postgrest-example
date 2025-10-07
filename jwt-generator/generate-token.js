#!/usr/bin/env node

/**
 * JWT Token Generator for PostgREST
 *
 * Generates JWT tokens for testing PostgREST authentication
 * Usage: node generate-token.js [role] [vendor_id]
 *
 * Examples:
 *   node generate-token.js admin
 *   node generate-token.js customer 123e4567-e89b-12d3-a456-426614174000
 */

const jwt = require('jsonwebtoken');

// JWT secret must match PGRST_JWT_SECRET in docker-compose.yml
const JWT_SECRET = process.env.JWT_SECRET || 'your-256-bit-secret-key-min-32-chars-replace-in-production';

// Token expiration (default: 24 hours)
const EXPIRATION = '24h';

// Parse command line arguments
const args = process.argv.slice(2);
const role = args[0] || 'customer';
const vendorId = args[1] || '123e4567-e89b-12d3-a456-426614174000';

// Available roles
const ROLES = {
  admin: {
    role: 'admin',
    description: 'Full access to all resources'
  },
  customer: {
    role: 'customer',
    vendor_id: vendorId,
    description: 'Limited access with Row-Level Security'
  },
  anon: {
    role: 'web_anon',
    description: 'Public access (read-only products)'
  }
};

// Validate role
if (!ROLES[role]) {
  console.error(`❌ Invalid role: ${role}`);
  console.error(`\nAvailable roles:`);
  Object.keys(ROLES).forEach(r => {
    console.error(`  • ${r}: ${ROLES[r].description}`);
  });
  process.exit(1);
}

// Generate payload
const payload = {
  ...ROLES[role],
  iat: Math.floor(Date.now() / 1000),
  exp: Math.floor(Date.now() / 1000) + (24 * 60 * 60) // 24 hours
};

// Generate token
const token = jwt.sign(payload, JWT_SECRET, { algorithm: 'HS256' });

// Decode for display
const decoded = jwt.decode(token);

// Display results
console.log('╔════════════════════════════════════════════════════════════════╗');
console.log('║          PostgREST JWT Token Generator                        ║');
console.log('╚════════════════════════════════════════════════════════════════╝');
console.log();
console.log(`📋 Role:        ${decoded.role}`);
if (decoded.vendor_id) {
  console.log(`🏢 Vendor ID:   ${decoded.vendor_id}`);
}
console.log(`⏰ Expires:     ${new Date(decoded.exp * 1000).toLocaleString()}`);
console.log();
console.log('🔑 JWT Token:');
console.log('─'.repeat(70));
console.log(token);
console.log('─'.repeat(70));
console.log();
console.log('💡 Usage:');
console.log();
console.log('  Export to environment:');
console.log(`    export ${role.toUpperCase()}_TOKEN="${token}"`);
console.log();
console.log('  Use with curl:');
console.log(`    curl -H "Authorization: Bearer ${token.substring(0, 50)}..."`);
console.log(`         http://localhost:3000/orders`);
console.log();
console.log('  Use in TypeScript:');
console.log(`    client.headers = { 'Authorization': 'Bearer ${token.substring(0, 50)}...' }`);
console.log();
console.log('🔗 Decoded Payload:');
console.log(JSON.stringify(decoded, null, 2));
console.log();

// Test connection example
console.log('🧪 Test this token:');
console.log(`   ./examples/04-authentication.sh`);
console.log();
