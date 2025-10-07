/**
 * Admin Dashboard Examples
 *
 * Demonstrates admin-level operations with full access to all resources
 */

import {
  postgrestClient,
  setAuthToken,
  Order,
  OrderItem,
  FulfillmentCenter,
} from "./client";

// Get admin token from environment or use provided token
const ADMIN_TOKEN = process.env.ADMIN_TOKEN || "";

if (!ADMIN_TOKEN) {
  console.error("❌ ADMIN_TOKEN not set. Generate one with:");
  console.error("   cd ../jwt-generator && node generate-token.js admin");
  console.error('   export ADMIN_TOKEN="your-token-here"');
  process.exit(1);
}

// Set auth token
setAuthToken(ADMIN_TOKEN);

/**
 * Fetch all pending orders with items and fulfillment center info
 */
async function fetchPendingOrdersWithDetails() {
  console.log("📦 Fetching pending orders with full details...\n");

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
    .eq("status", "pending")
    .order("order_date", { ascending: false })
    .limit(10);

  if (error) {
    console.error("Error:", error);
    return [];
  }

  console.log(`Found ${data.length} pending orders:\n`);
  data.forEach((order: any) => {
    console.log(`Order ${order.order_number}:`);
    console.log(`  Customer: ${order.customer_name}`);
    console.log(`  Priority: ${order.priority}`);
    console.log(`  Total: $${order.total_amount}`);
    console.log(`  Items: ${order.items?.length || 0}`);
    order.items?.forEach((item: any) => {
      console.log(
        `    - ${item.product_name} x${item.quantity} @ $${item.unit_price}`,
      );
      if (item.center) {
        console.log(
          `      📍 ${item.center.center_name} (${item.center.location})`,
        );
      }
    });
    console.log();
  });

  return data;
}

/**
 * Get order statistics grouped by status
 */
async function getOrderStatistics() {
  console.log("📊 Fetching order statistics...\n");

  const { data, error } = await postgrestClient
    .from("orders")
    .select("status, priority, total_amount");

  if (error) {
    console.error("Error:", error);
    return null;
  }

  // Calculate statistics
  const stats = {
    totalOrders: data.length,
    totalRevenue: data.reduce(
      (sum, order) => sum + Number(order.total_amount),
      0,
    ),
    byStatus: data.reduce((acc: any, order) => {
      acc[order.status] = (acc[order.status] || 0) + 1;
      return acc;
    }, {}),
    byPriority: data.reduce((acc: any, order) => {
      acc[order.priority] = (acc[order.priority] || 0) + 1;
      return acc;
    }, {}),
  };

  console.log("Statistics:");
  console.log(`  Total Orders: ${stats.totalOrders}`);
  console.log(`  Total Revenue: $${stats.totalRevenue.toFixed(2)}`);
  console.log(
    `  Average Order Value: $${(stats.totalRevenue / stats.totalOrders).toFixed(2)}`,
  );
  console.log("\n  By Status:");
  Object.entries(stats.byStatus).forEach(([status, count]) => {
    console.log(`    ${status}: ${count}`);
  });
  console.log("\n  By Priority:");
  Object.entries(stats.byPriority).forEach(([priority, count]) => {
    console.log(`    ${priority}: ${count}`);
  });
  console.log();

  return stats;
}

/**
 * Update order status
 */
async function updateOrderStatus(
  orderNumber: string,
  newStatus: Order["status"],
) {
  console.log(`📝 Updating order ${orderNumber} to status: ${newStatus}...\n`);

  const { data, error } = await postgrestClient
    .from("orders")
    .update({ status: newStatus })
    .eq("order_number", orderNumber)
    .select();

  if (error) {
    console.error("Error:", error);
    return null;
  }

  if (data && data.length > 0) {
    console.log(`✅ Order ${orderNumber} updated to ${newStatus}`);
    console.log(data[0]);
  }

  return data;
}

/**
 * Get fulfillment center capacity overview
 */
async function getFulfillmentCenterCapacity() {
  console.log("🏢 Fetching fulfillment center capacity...\n");

  const { data, error } = await postgrestClient
    .from("fulfillment_centers")
    .select("*")
    .order("current_orders", { ascending: false });

  if (error) {
    console.error("Error:", error);
    return [];
  }

  console.log("Fulfillment Centers:\n");
  data.forEach((center: FulfillmentCenter) => {
    const utilizationPct = (
      (center.current_orders / center.max_capacity) *
      100
    ).toFixed(1);
    console.log(`${center.center_name} (${center.location}):`);
    console.log(
      `  Current Orders: ${center.current_orders} / ${center.max_capacity} (${utilizationPct}%)`,
    );
    console.log(
      `  Available Capacity: ${center.max_capacity - center.current_orders}`,
    );
    console.log();
  });

  return data;
}

/**
 * Complex query: Find high-value orders that haven't shipped yet
 */
async function findHighValueUnshippedOrders(minAmount: number = 500) {
  console.log(`💰 Finding unshipped orders over $${minAmount}...\n`);

  const { data, error } = await postgrestClient
    .from("orders")
    .select(
      "order_number, customer_name, total_amount, status, priority, order_date",
    )
    .not("status", "in", "(shipped,delivered,cancelled)")
    .gte("total_amount", minAmount)
    .order("total_amount", { ascending: false });

  if (error) {
    console.error("Error:", error);
    return [];
  }

  console.log(`Found ${data.length} high-value unshipped orders:\n`);
  data.forEach((order: any) => {
    console.log(`${order.order_number}: $${order.total_amount}`);
    console.log(`  Customer: ${order.customer_name}`);
    console.log(`  Status: ${order.status} (${order.priority} priority)`);
    console.log(
      `  Ordered: ${new Date(order.order_date).toLocaleDateString()}`,
    );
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
    "║              Admin Dashboard - PostgREST Examples             ║",
  );
  console.log(
    "╚════════════════════════════════════════════════════════════════╝",
  );
  console.log();

  try {
    // Run all examples
    await fetchPendingOrdersWithDetails();
    console.log("─".repeat(70));
    console.log();

    await getOrderStatistics();
    console.log("─".repeat(70));
    console.log();

    await getFulfillmentCenterCapacity();
    console.log("─".repeat(70));
    console.log();

    await findHighValueUnshippedOrders(500);
    console.log("─".repeat(70));
    console.log();

    // Optional: Update an order status (commented out to avoid modifying data)
    // await updateOrderStatus('ORD-2024-003', 'processing')

    console.log("✅ All admin dashboard queries completed successfully!");
  } catch (err) {
    console.error("Fatal error:", err);
  }
}

// Run if executed directly
if (require.main === module) {
  main();
}

export {
  fetchPendingOrdersWithDetails,
  getOrderStatistics,
  updateOrderStatus,
  getFulfillmentCenterCapacity,
  findHighValueUnshippedOrders,
};
