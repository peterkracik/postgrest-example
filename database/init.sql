-- =====================================================
-- PostgREST E-Commerce Example Database Schema
-- =====================================================
-- This file initializes the complete database schema including:
-- - Tables (products, orders, fulfillment centers, etc.)
-- - Roles (web_anon, customer, admin, authenticator)
-- - Row-Level Security policies
-- - Sample data for testing

-- =====================================================
-- ROLES AND PERMISSIONS
-- =====================================================

-- Anonymous role (for public access, e.g., viewing products)
CREATE ROLE web_anon NOLOGIN;
GRANT USAGE ON SCHEMA public TO web_anon;

-- Customer role (authenticated users with limited access)
CREATE ROLE customer NOLOGIN;
GRANT USAGE ON SCHEMA public TO customer;

-- Admin role (full access)
CREATE ROLE admin NOLOGIN;
GRANT USAGE ON SCHEMA public TO admin;

-- Authenticator role (PostgREST uses this to switch roles based on JWT)
CREATE ROLE authenticator NOINHERIT LOGIN PASSWORD 'authenticatorpass';
GRANT web_anon TO authenticator;
GRANT customer TO authenticator;
GRANT admin TO authenticator;

-- =====================================================
-- TABLES
-- =====================================================

-- Products table
CREATE TABLE products (
  id SERIAL PRIMARY KEY,
  sku TEXT UNIQUE NOT NULL,
  product_name TEXT NOT NULL,
  brand TEXT,
  category TEXT,
  description TEXT,
  price NUMERIC(10,2) NOT NULL CHECK (price >= 0),
  quantity_in_stock INT DEFAULT 0 CHECK (quantity_in_stock >= 0),
  is_featured BOOLEAN DEFAULT false,
  warehouse_location TEXT,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

-- Warehouses/Fulfillment Centers
CREATE TABLE fulfillment_centers (
  id SERIAL PRIMARY KEY,
  center_code TEXT UNIQUE NOT NULL,
  center_name TEXT NOT NULL,
  location TEXT,
  max_capacity INT CHECK (max_capacity > 0),
  current_orders INT DEFAULT 0 CHECK (current_orders >= 0),
  created_at TIMESTAMP DEFAULT NOW()
);

-- Orders table
CREATE TABLE orders (
  id SERIAL PRIMARY KEY,
  order_number TEXT UNIQUE NOT NULL,
  customer_name TEXT NOT NULL,
  customer_email TEXT,
  vendor_id UUID,  -- For multi-tenant RLS
  status TEXT CHECK (status IN ('pending', 'processing', 'shipped', 'delivered', 'cancelled')) DEFAULT 'pending',
  priority TEXT CHECK (priority IN ('standard', 'express', 'overnight')) DEFAULT 'standard',
  total_amount NUMERIC(10,2) DEFAULT 0,
  shipping_address TEXT,
  order_date TIMESTAMP DEFAULT NOW(),
  ship_date TIMESTAMP,
  delivery_date TIMESTAMP
);

-- Order Items (products within orders)
CREATE TABLE order_items (
  id SERIAL PRIMARY KEY,
  order_id INT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  center_id INT REFERENCES fulfillment_centers(id),
  sku TEXT NOT NULL,
  product_name TEXT NOT NULL,
  quantity INT NOT NULL CHECK (quantity > 0),
  unit_price NUMERIC(10,2) NOT NULL CHECK (unit_price >= 0),
  picked_at TIMESTAMP,
  created_at TIMESTAMP DEFAULT NOW()
);

-- Inventory Movements (for tracking stock changes)
CREATE TABLE inventory_movements (
  id SERIAL PRIMARY KEY,
  product_id INT NOT NULL REFERENCES products(id),
  warehouse_id INT REFERENCES fulfillment_centers(id),
  movement_type TEXT CHECK (movement_type IN ('IN', 'OUT', 'ADJUSTMENT')),
  quantity INT NOT NULL,
  movement_date TIMESTAMP DEFAULT NOW(),
  notes TEXT
);

-- =====================================================
-- INDEXES FOR PERFORMANCE
-- =====================================================

CREATE INDEX idx_products_sku ON products(sku);
CREATE INDEX idx_products_brand ON products(brand);
CREATE INDEX idx_products_category ON products(category);
CREATE INDEX idx_orders_customer_email ON orders(customer_email);
CREATE INDEX idx_orders_vendor_id ON orders(vendor_id);
CREATE INDEX idx_orders_status ON orders(status);
CREATE INDEX idx_order_items_order_id ON order_items(order_id);

-- =====================================================
-- ROW-LEVEL SECURITY POLICIES
-- =====================================================

-- Enable RLS on orders table
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;

-- Policy: Anonymous users cannot see any orders
CREATE POLICY anon_no_orders ON orders
  FOR ALL
  TO web_anon
  USING (false);

-- Policy: Customers can only see their own orders (filtered by vendor_id from JWT)
CREATE POLICY customer_own_orders ON orders
  FOR SELECT
  TO customer
  USING (
    vendor_id = (current_setting('request.jwt.claims', true)::json->>'vendor_id')::uuid
  );

-- Policy: Customers can insert orders with their own vendor_id
CREATE POLICY customer_insert_orders ON orders
  FOR INSERT
  TO customer
  WITH CHECK (
    vendor_id = (current_setting('request.jwt.claims', true)::json->>'vendor_id')::uuid
  );

-- Policy: Customers can update their own orders
CREATE POLICY customer_update_orders ON orders
  FOR UPDATE
  TO customer
  USING (
    vendor_id = (current_setting('request.jwt.claims', true)::json->>'vendor_id')::uuid
  );

-- Policy: Admins can see and modify all orders
CREATE POLICY admin_all_orders ON orders
  FOR ALL
  TO admin
  USING (true)
  WITH CHECK (true);

-- =====================================================
-- TABLE PERMISSIONS
-- =====================================================

-- Anonymous: can only view products and fulfillment centers
GRANT SELECT ON products, fulfillment_centers TO web_anon;

-- Customer: can view products, centers, and manage their orders
GRANT SELECT ON products, fulfillment_centers, orders, order_items TO customer;
GRANT INSERT ON orders, order_items TO customer;
GRANT UPDATE ON orders TO customer;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO customer;

-- Admin: full access to all tables
GRANT ALL ON ALL TABLES IN SCHEMA public TO admin;
GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO admin;

-- =====================================================
-- VIEWS FOR ANALYTICS
-- =====================================================

CREATE VIEW inventory_summary AS
SELECT
  brand,
  category,
  COUNT(*) as product_count,
  SUM(quantity_in_stock) as total_units,
  SUM(quantity_in_stock * price) as total_value,
  AVG(price) as avg_price
FROM products
GROUP BY brand, category;

GRANT SELECT ON inventory_summary TO web_anon, customer, admin;

CREATE VIEW order_statistics AS
SELECT
  status,
  priority,
  COUNT(*) as order_count,
  SUM(total_amount) as total_revenue,
  AVG(total_amount) as avg_order_value
FROM orders
GROUP BY status, priority;

GRANT SELECT ON order_statistics TO admin;

-- =====================================================
-- SAMPLE DATA
-- =====================================================

-- Insert fulfillment centers
INSERT INTO fulfillment_centers (center_code, center_name, location, max_capacity, current_orders) VALUES
('FC-EAST', 'East Coast Distribution', 'New York, NY', 10000, 3456),
('FC-WEST', 'West Coast Distribution', 'Los Angeles, CA', 8500, 2890),
('FC-CENTRAL', 'Central Hub', 'Chicago, IL', 12000, 4567),
('FC-SOUTH', 'Southern Distribution', 'Atlanta, GA', 7500, 2100);

-- Insert products
INSERT INTO products (sku, product_name, brand, category, description, price, quantity_in_stock, is_featured, warehouse_location) VALUES
('LAPTOP-001', 'Gaming Laptop Pro', 'TechCorp', 'Electronics', 'High-performance gaming laptop with RTX 4080', 1299.99, 45, true, 'FC-EAST-A12'),
('LAPTOP-002', 'Business Ultrabook', 'TechCorp', 'Electronics', 'Lightweight laptop for professionals', 899.99, 120, false, 'FC-CENTRAL-B05'),
('MOUSE-042', 'Wireless Mouse', 'PeripheralPro', 'Accessories', 'Ergonomic wireless mouse', 44.75, 500, false, 'FC-WEST-C22'),
('KEYBOARD-055', 'Mechanical Keyboard RGB', 'PeripheralPro', 'Accessories', 'RGB mechanical keyboard with Cherry MX switches', 129.99, 200, true, 'FC-EAST-A15'),
('MONITOR-030', '4K Ultra HD Monitor 27"', 'DisplayTech', 'Electronics', '4K resolution, HDR support', 399.99, 80, true, 'FC-CENTRAL-D10'),
('HEADSET-012', 'Noise-Cancelling Headset', 'AudioMax', 'Accessories', 'Wireless headset with active noise cancellation', 179.99, 150, false, 'FC-WEST-E05'),
('WEBCAM-008', 'HD Webcam 1080p', 'TechCorp', 'Accessories', 'Full HD webcam for video calls', 69.99, 300, false, 'FC-SOUTH-F12'),
('DESK-LAMP-005', 'LED Desk Lamp', 'HomeOffice', 'Furniture', 'Adjustable LED desk lamp with USB charging', 34.99, 400, false, 'FC-CENTRAL-G08'),
('CHAIR-001', 'Ergonomic Office Chair', 'HomeOffice', 'Furniture', 'Adjustable ergonomic chair with lumbar support', 249.99, 60, true, 'FC-EAST-H20'),
('DESK-MAT-003', 'Large Desk Mat', 'PeripheralPro', 'Accessories', 'Water-resistant desk mat 900x400mm', 24.99, 800, false, 'FC-WEST-J15');

-- Insert orders with different vendors (for multi-tenant demo)
INSERT INTO orders (order_number, customer_name, customer_email, vendor_id, status, priority, total_amount, shipping_address, order_date) VALUES
('ORD-2024-001', 'Alice Johnson', 'alice@example.com', '123e4567-e89b-12d3-a456-426614174000', 'processing', 'express', 1474.98, '123 Main St, Boston, MA 02101', '2024-01-15 09:30:00'),
('ORD-2024-002', 'Bob Smith', 'bob@example.com', '123e4567-e89b-12d3-a456-426614174000', 'shipped', 'standard', 89.50, '456 Oak Ave, Seattle, WA 98101', '2024-01-14 14:20:00'),
('ORD-2024-003', 'Carol Williams', 'carol@example.com', '223e4567-e89b-12d3-a456-426614174111', 'pending', 'overnight', 449.99, '789 Pine Rd, Austin, TX 73301', '2024-01-16 11:45:00'),
('ORD-2024-004', 'David Brown', 'david@example.com', '123e4567-e89b-12d3-a456-426614174000', 'delivered', 'standard', 204.98, '321 Elm St, Portland, OR 97201', '2024-01-10 08:15:00'),
('ORD-2024-005', 'Emma Davis', 'emma@example.com', '223e4567-e89b-12d3-a456-426614174111', 'processing', 'express', 1549.97, '654 Maple Dr, Denver, CO 80201', '2024-01-17 16:30:00');

-- Insert order items
INSERT INTO order_items (order_id, center_id, sku, product_name, quantity, unit_price) VALUES
-- Order 1: Alice's order
(1, 1, 'LAPTOP-001', 'Gaming Laptop Pro', 1, 1299.99),
(1, 1, 'MOUSE-042', 'Wireless Mouse', 2, 44.75),
(1, 1, 'HEADSET-012', 'Noise-Cancelling Headset', 1, 179.99),

-- Order 2: Bob's order
(2, 2, 'MOUSE-042', 'Wireless Mouse', 2, 44.75),

-- Order 3: Carol's order
(3, 3, 'MONITOR-030', '4K Ultra HD Monitor 27"', 1, 399.99),
(3, 3, 'DESK-LAMP-005', 'LED Desk Lamp', 1, 34.99),

-- Order 4: David's order
(4, 1, 'KEYBOARD-055', 'Mechanical Keyboard RGB', 1, 129.99),
(4, 1, 'DESK-MAT-003', 'Large Desk Mat', 3, 24.99),

-- Order 5: Emma's order
(5, 2, 'LAPTOP-002', 'Business Ultrabook', 1, 899.99),
(5, 2, 'CHAIR-001', 'Ergonomic Office Chair', 1, 249.99),
(5, 2, 'MONITOR-030', '4K Ultra HD Monitor 27"', 1, 399.99);

-- Insert inventory movements
INSERT INTO inventory_movements (product_id, warehouse_id, movement_type, quantity, movement_date, notes) VALUES
(1, 1, 'IN', 50, '2024-01-01 10:00:00', 'Initial stock'),
(1, 1, 'OUT', 5, '2024-01-15 09:35:00', 'Sold in order ORD-2024-001'),
(3, 2, 'IN', 500, '2024-01-05 14:00:00', 'Restocking'),
(3, 2, 'OUT', 4, '2024-01-15 09:35:00', 'Sold in orders'),
(5, 3, 'IN', 100, '2024-01-03 11:30:00', 'New shipment'),
(5, 3, 'OUT', 2, '2024-01-16 12:00:00', 'Sold in orders');

-- =====================================================
-- HELPER FUNCTIONS
-- =====================================================

-- Function to update order total based on items
CREATE OR REPLACE FUNCTION update_order_total()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE orders
  SET total_amount = (
    SELECT COALESCE(SUM(quantity * unit_price), 0)
    FROM order_items
    WHERE order_id = NEW.order_id
  )
  WHERE id = NEW.order_id;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger to auto-update order totals
CREATE TRIGGER update_order_total_trigger
AFTER INSERT OR UPDATE OR DELETE ON order_items
FOR EACH ROW
EXECUTE FUNCTION update_order_total();

-- Function to update product updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger to auto-update timestamps
CREATE TRIGGER update_products_updated_at
BEFORE UPDATE ON products
FOR EACH ROW
EXECUTE FUNCTION update_updated_at();

-- =====================================================
-- INITIALIZATION COMPLETE
-- =====================================================

-- Success message
DO $$
BEGIN
  RAISE NOTICE '✅ Database initialized successfully!';
  RAISE NOTICE '📦 Sample data loaded: % products, % orders, % fulfillment centers',
    (SELECT COUNT(*) FROM products),
    (SELECT COUNT(*) FROM orders),
    (SELECT COUNT(*) FROM fulfillment_centers);
END $$;
