/**
 * Customer Portal Examples
 *
 * Demonstrates customer-level operations with Row-Level Security
 * Customers can only see their own orders (filtered by vendor_id in JWT)
 */

import { postgrestClient, setAuthToken, Order, OrderItem } from "./client";

// Get customer token from environment
const CUSTOMER_TOKEN = process.env.CUSTOMER_TOKEN || "";

if (!CUSTOMER_TOKEN) {
  console.error("❌ CUSTOMER_TOKEN not set. Generate one with:");
  console.error(
    "   cd ../jwt-generator && node generate-token.js customer [vendor-id]",
  );
  console.error('   export CUSTOMER_TOKEN="your-token-here"');
  process.exit(1);
}

// Set auth token
setAuthToken(CUSTOMER_TOKEN);

/**
 * Fetch customer's own orders (automatically filtered by RLS)
 */
async function fetchMyOrders() {
  console.log("📦 Fetching your orders...\n");

  const { data, error } = await postgrestClient
    .from("orders")
    .select(
      `
      *,
      items:order_items(*)
    `,
    )
    .order("order_date", { ascending: false });

  if (error) {
    console.error("Error:", error);
    return [];
  }

  console.log(`Found ${data.length} orders:\n`);
  data.forEach((order: any) => {
    console.log(`📋 Order ${order.order_number}:`);
    console.log(`   Status: ${order.status} (${order.priority} priority)`);
    console.log(`   Total: $${order.total_amount}`);
    console.log(`   Date: ${new Date(order.order_date).toLocaleDateString()}`);
    if (order.ship_date) {
      console.log(
        `   Shipped: ${new Date(order.ship_date).toLocaleDateString()}`,
      );
    }
    console.log(`   Items:`);
    order.items?.forEach((item: any) => {
      console.log(
        `     - ${item.product_name} x${item.quantity} @ $${item.unit_price}`,
      );
    });
    console.log();
  });

  return data;
}

/**
 * Get order details by order number
 */
async function getOrderDetails(orderNumber: string) {
  console.log(`🔍 Fetching details for order ${orderNumber}...\n`);

  const { data, error } = await postgrestClient
    .from("orders")
    .select(
      `
      *,
      items:order_items(
        *,
        center:fulfillment_centers(center_name, location)
      )
    `,
    )
    .eq("order_number", orderNumber)
    .single();

  if (error) {
    console.error("Error:", error);
    return null;
  }

  console.log(`Order Details:`);
  console.log(`  Order Number: ${data.order_number}`);
  console.log(`  Customer: ${data.customer_name}`);
  console.log(`  Email: ${data.customer_email || "N/A"}`);
  console.log(`  Status: ${data.status}`);
  console.log(`  Priority: ${data.priority}`);
  console.log(`  Total Amount: $${data.total_amount}`);
  console.log(`  Shipping Address: ${data.shipping_address || "N/A"}`);
  console.log(`  Order Date: ${new Date(data.order_date).toLocaleString()}`);

  if (data.items && data.items.length > 0) {
    console.log(`\n  Order Items:`);
    data.items.forEach((item: any, index: number) => {
      console.log(`    ${index + 1}. ${item.product_name}`);
      console.log(`       SKU: ${item.sku}`);
      console.log(`       Quantity: ${item.quantity}`);
      console.log(`       Unit Price: $${item.unit_price}`);
      console.log(
        `       Subtotal: $${(item.quantity * item.unit_price).toFixed(2)}`,
      );
      if (item.center) {
        console.log(
          `       Fulfillment: ${item.center.center_name} (${item.center.location})`,
        );
      }
      if (item.picked_at) {
        console.log(
          `       Picked: ${new Date(item.picked_at).toLocaleString()}`,
        );
      }
    });
  }
  console.log();

  return data;
}

/**
 * Get customer's order history summary
 */
async function getOrderSummary() {
  console.log("📊 Order Summary...\n");

  const { data, error } = await postgrestClient
    .from("orders")
    .select("status, total_amount, priority");

  if (error) {
    console.error("Error:", error);
    return null;
  }

  const summary = {
    totalOrders: data.length,
    totalSpent: data.reduce(
      (sum, order) => sum + Number(order.total_amount),
      0,
    ),
    byStatus: data.reduce((acc: any, order) => {
      acc[order.status] = (acc[order.status] || 0) + 1;
      return acc;
    }, {}),
    averageOrderValue: 0,
  };

  summary.averageOrderValue =
    summary.totalOrders > 0 ? summary.totalSpent / summary.totalOrders : 0;

  console.log(`  Total Orders: ${summary.totalOrders}`);
  console.log(`  Total Spent: $${summary.totalSpent.toFixed(2)}`);
  console.log(
    `  Average Order Value: $${summary.averageOrderValue.toFixed(2)}`,
  );
  console.log("\n  Orders by Status:");
  Object.entries(summary.byStatus).forEach(([status, count]) => {
    console.log(`    ${status}: ${count}`);
  });
  console.log();

  return summary;
}

/**
 * Create a new order (customer can only create orders with their vendor_id)
 */
async function createOrder(orderData: Partial<Order>) {
  console.log("🛒 Creating new order...\n");

  const { data, error } = await postgrestClient
    .from("orders")
    .insert(orderData)
    .select();

  if (error) {
    console.error("Error creating order:", error);
    return null;
  }

  console.log("✅ Order created successfully:");
  console.log(data[0]);
  console.log();

  return data[0];
}

/**
 * Track active orders (pending, processing, or shipped)
 */
async function trackActiveOrders() {
  console.log("🚚 Tracking active orders...\n");

  const { data, error } = await postgrestClient
    .from("orders")
    .select("order_number, status, priority, order_date, ship_date")
    .in("status", ["pending", "processing", "shipped"])
    .order("order_date", { ascending: false });

  if (error) {
    console.error("Error:", error);
    return [];
  }

  if (data.length === 0) {
    console.log("  No active orders");
    console.log();
    return [];
  }

  console.log(`  ${data.length} active order(s):\n`);
  data.forEach((order: any) => {
    const statusEmoji =
      {
        pending: "⏳",
        processing: "📦",
        shipped: "🚚",
      }[order.status] || "📋";

    console.log(`  ${statusEmoji} ${order.order_number}`);
    console.log(`     Status: ${order.status}`);
    console.log(`     Priority: ${order.priority}`);
    console.log(
      `     Ordered: ${new Date(order.order_date).toLocaleDateString()}`,
    );
    if (order.ship_date) {
      console.log(
        `     Shipped: ${new Date(order.ship_date).toLocaleDateString()}`,
      );
    }
    console.log();
  });

  return data;
}

// Main execution
async function main() {
  console.log(
    "╔════════════════════════════════════════════════════════════════╗",
  );
  console.log(
    "║            Customer Portal - PostgREST Examples               ║",
  );
  console.log(
    "╚════════════════════════════════════════════════════════════════╝",
  );
  console.log();
  console.log(
    "🔒 Note: Row-Level Security automatically filters orders to your vendor_id",
  );
  console.log();

  try {
    // Fetch all orders (RLS filters automatically)
    await fetchMyOrders();
    console.log("─".repeat(70));
    console.log();

    // Get order summary
    await getOrderSummary();
    console.log("─".repeat(70));
    console.log();

    // Track active orders
    await trackActiveOrders();
    console.log("─".repeat(70));
    console.log();

    // Get specific order details (if you have order number)
    // await getOrderDetails('ORD-2024-001')

    console.log("✅ All customer portal queries completed successfully!");
  } catch (err) {
    console.error("Fatal error:", err);
  }
}

// Run if executed directly
if (require.main === module) {
  main();
}

export {
  fetchMyOrders,
  getOrderDetails,
  getOrderSummary,
  createOrder,
  trackActiveOrders,
};
