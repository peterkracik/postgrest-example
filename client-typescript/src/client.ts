import { PostgrestClient } from "@supabase/postgrest-js";

// Initialize PostgREST client
const POSTGREST_URL = process.env.POSTGREST_URL || "http://localhost:3000";

export const postgrestClient = new PostgrestClient(POSTGREST_URL);

/**
 * Set authentication token for requests
 */
export function setAuthToken(token: string) {
  postgrestClient.headers = {
    Authorization: `Bearer ${token}`,
  };
}

/**
 * Clear authentication token
 */
export function clearAuthToken() {
  postgrestClient.headers = {};
}

// Type definitions
export interface Product {
  id: number;
  sku: string;
  product_name: string;
  brand?: string;
  category?: string;
  description?: string;
  price: number;
  quantity_in_stock: number;
  is_featured: boolean;
  warehouse_location?: string;
  created_at: string;
  updated_at: string;
}

export interface Order {
  id: number;
  order_number: string;
  customer_name: string;
  customer_email?: string;
  vendor_id?: string;
  status: "pending" | "processing" | "shipped" | "delivered" | "cancelled";
  priority: "standard" | "express" | "overnight";
  total_amount: number;
  shipping_address?: string;
  order_date: string;
  ship_date?: string;
  delivery_date?: string;
}

export interface OrderItem {
  id: number;
  order_id: number;
  center_id?: number;
  sku: string;
  product_name: string;
  quantity: number;
  unit_price: number;
  picked_at?: string;
  created_at: string;
}

export interface FulfillmentCenter {
  id: number;
  center_code: string;
  center_name: string;
  location?: string;
  max_capacity: number;
  current_orders: number;
  created_at: string;
}

export interface InventoryMovement {
  id: number;
  product_id: number;
  warehouse_id?: number;
  movement_type: "IN" | "OUT" | "ADJUSTMENT";
  quantity: number;
  movement_date: string;
  notes?: string;
}
