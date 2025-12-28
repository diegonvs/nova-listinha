-- =====================================================
-- NOVA LISTINHA - Initial Database Schema
-- =====================================================
-- This migration creates the complete database structure
-- for the family shopping list application.
--
-- Features:
-- - Multi-user family support (single shared list)
-- - Categories with colors
-- - Shopping items with price, notes, urgency
-- - Purchase history for analytics
-- - Row Level Security (RLS) enabled
-- =====================================================

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- =====================================================
-- FAMILIES TABLE
-- =====================================================
-- Represents a household/family unit
-- Each family has one shared shopping list
CREATE TABLE families (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- USER PROFILES TABLE
-- =====================================================
-- Extends Supabase Auth users with additional info
-- References auth.users (managed by Supabase Auth)
CREATE TABLE user_profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  avatar_url TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- FAMILY MEMBERS TABLE
-- =====================================================
-- Links users to families with roles
-- Junction table for many-to-many relationship
CREATE TABLE family_members (
  family_id UUID NOT NULL REFERENCES families(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  role TEXT NOT NULL DEFAULT 'member' CHECK (role IN ('admin', 'member')),
  joined_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  PRIMARY KEY (family_id, user_id)
);

-- =====================================================
-- CATEGORIES TABLE
-- =====================================================
-- Global categories for organizing items
-- Includes default Portuguese categories
CREATE TABLE categories (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL UNIQUE,
  color TEXT NOT NULL, -- Hex color code (e.g., #FF6B6B)
  icon TEXT, -- Optional: emoji or icon name
  display_order INTEGER DEFAULT 0,
  is_default BOOLEAN DEFAULT FALSE, -- System default categories
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Insert default categories
INSERT INTO categories (name, color, icon, is_default, display_order) VALUES
  ('Alimentos', '#FF6B6B', '🍎', TRUE, 1),
  ('Bebidas', '#4ECDC4', '🥤', TRUE, 2),
  ('Limpeza', '#45B7D1', '🧹', TRUE, 3),
  ('Pessoal', '#FFA07A', '🧴', TRUE, 4),
  ('Outros', '#95E1D3', '📦', TRUE, 5);

-- =====================================================
-- SHOPPING ITEMS TABLE
-- =====================================================
-- Main table for shopping list items
-- Includes all requested fields: price, notes, is_urgent
CREATE TABLE shopping_items (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  family_id UUID NOT NULL REFERENCES families(id) ON DELETE CASCADE,
  
  -- Basic item info
  name TEXT NOT NULL,
  quantity INTEGER NOT NULL DEFAULT 1 CHECK (quantity > 0),
  category_id UUID REFERENCES categories(id) ON DELETE SET NULL,
  
  -- Purchase status
  checked BOOLEAN NOT NULL DEFAULT FALSE,
  checked_by UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  checked_at TIMESTAMP WITH TIME ZONE,
  
  -- Additional fields (as requested)
  price DECIMAL(10,2), -- Price per unit in local currency
  notes TEXT, -- User notes: "marca X", "usar cupom", etc.
  is_urgent BOOLEAN NOT NULL DEFAULT FALSE, -- Priority flag
  
  -- Audit fields
  added_by UUID NOT NULL REFERENCES auth.users(id) ON DELETE SET NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- PURCHASE HISTORY TABLE
-- =====================================================
-- Archive of completed purchases for analytics
-- Populated when items are marked as purchased
CREATE TABLE purchase_history (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  family_id UUID NOT NULL REFERENCES families(id) ON DELETE CASCADE,
  
  -- Item snapshot at purchase time
  item_name TEXT NOT NULL,
  quantity INTEGER NOT NULL DEFAULT 1,
  category_id UUID REFERENCES categories(id) ON DELETE SET NULL,
  price DECIMAL(10,2),
  
  -- Purchase info
  purchased_by UUID NOT NULL REFERENCES auth.users(id) ON DELETE SET NULL,
  purchased_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- INDEXES FOR PERFORMANCE
-- =====================================================
-- Optimize common queries

-- Shopping items indexes
CREATE INDEX idx_shopping_items_family ON shopping_items(family_id);
CREATE INDEX idx_shopping_items_checked ON shopping_items(checked);
CREATE INDEX idx_shopping_items_created ON shopping_items(created_at DESC);
CREATE INDEX idx_shopping_items_urgent ON shopping_items(is_urgent) WHERE is_urgent = TRUE;

-- Purchase history indexes
CREATE INDEX idx_purchase_history_family ON purchase_history(family_id);
CREATE INDEX idx_purchase_history_date ON purchase_history(purchased_at DESC);
CREATE INDEX idx_purchase_history_category ON purchase_history(category_id);

-- Family members index
CREATE INDEX idx_family_members_user ON family_members(user_id);

-- =====================================================
-- UPDATED_AT TRIGGER FUNCTION
-- =====================================================
-- Automatically update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Apply trigger to tables with updated_at
CREATE TRIGGER update_families_updated_at
  BEFORE UPDATE ON families
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_user_profiles_updated_at
  BEFORE UPDATE ON user_profiles
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_shopping_items_updated_at
  BEFORE UPDATE ON shopping_items
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- =====================================================
-- ROW LEVEL SECURITY (RLS)
-- =====================================================
-- Enable RLS on all tables
ALTER TABLE families ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE family_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE shopping_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE purchase_history ENABLE ROW LEVEL SECURITY;

-- =====================================================
-- RLS POLICIES
-- =====================================================

-- USER PROFILES: Users can read all profiles, update only their own
CREATE POLICY "Anyone can view user profiles"
  ON user_profiles FOR SELECT
  USING (TRUE);

CREATE POLICY "Users can update own profile"
  ON user_profiles FOR UPDATE
  USING (auth.uid() = id);

CREATE POLICY "Users can insert own profile"
  ON user_profiles FOR INSERT
  WITH CHECK (auth.uid() = id);

-- FAMILIES: Users can only see families they belong to
CREATE POLICY "Users can view their families"
  ON families FOR SELECT
  USING (
    id IN (
      SELECT family_id FROM family_members 
      WHERE user_id = auth.uid()
    )
  );

-- Family admins can update family info
CREATE POLICY "Family admins can update family"
  ON families FOR UPDATE
  USING (
    id IN (
      SELECT family_id FROM family_members 
      WHERE user_id = auth.uid() AND role = 'admin'
    )
  );

-- FAMILY MEMBERS: Can view members of their own families
CREATE POLICY "Users can view family members"
  ON family_members FOR SELECT
  USING (
    family_id IN (
      SELECT family_id FROM family_members 
      WHERE user_id = auth.uid()
    )
  );

-- CATEGORIES: Everyone can read categories (global)
CREATE POLICY "Anyone can view categories"
  ON categories FOR SELECT
  USING (TRUE);

-- SHOPPING ITEMS: Users can only access items from their family
CREATE POLICY "Family members can view items"
  ON shopping_items FOR SELECT
  USING (
    family_id IN (
      SELECT family_id FROM family_members 
      WHERE user_id = auth.uid()
    )
  );

CREATE POLICY "Family members can insert items"
  ON shopping_items FOR INSERT
  WITH CHECK (
    family_id IN (
      SELECT family_id FROM family_members 
      WHERE user_id = auth.uid()
    )
    AND added_by = auth.uid()
  );

CREATE POLICY "Family members can update items"
  ON shopping_items FOR UPDATE
  USING (
    family_id IN (
      SELECT family_id FROM family_members 
      WHERE user_id = auth.uid()
    )
  );

CREATE POLICY "Family members can delete items"
  ON shopping_items FOR DELETE
  USING (
    family_id IN (
      SELECT family_id FROM family_members 
      WHERE user_id = auth.uid()
    )
  );

-- PURCHASE HISTORY: Read-only for family members
CREATE POLICY "Family members can view purchase history"
  ON purchase_history FOR SELECT
  USING (
    family_id IN (
      SELECT family_id FROM family_members 
      WHERE user_id = auth.uid()
    )
  );

-- System can insert into purchase history (via triggers/functions)
CREATE POLICY "System can insert purchase history"
  ON purchase_history FOR INSERT
  WITH CHECK (TRUE);

-- =====================================================
-- HELPER FUNCTIONS
-- =====================================================

-- Function to archive item to purchase history when checked
CREATE OR REPLACE FUNCTION archive_purchased_item()
RETURNS TRIGGER AS $$
BEGIN
  -- Only archive if item was just checked (not unchecked)
  IF NEW.checked = TRUE AND (OLD.checked = FALSE OR OLD.checked IS NULL) THEN
    INSERT INTO purchase_history (
      family_id,
      item_name,
      quantity,
      category_id,
      price,
      purchased_by,
      purchased_at
    ) VALUES (
      NEW.family_id,
      NEW.name,
      NEW.quantity,
      NEW.category_id,
      NEW.price,
      NEW.checked_by,
      NEW.checked_at
    );
  END IF;
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger to auto-archive on check
CREATE TRIGGER archive_on_purchase
  AFTER UPDATE OF checked ON shopping_items
  FOR EACH ROW
  EXECUTE FUNCTION archive_purchased_item();

-- =====================================================
-- INITIAL SETUP FUNCTION
-- =====================================================
-- Helper function to create first family for new user
CREATE OR REPLACE FUNCTION create_initial_family_for_user(
  user_id UUID,
  family_name TEXT DEFAULT 'Minha Família'
)
RETURNS UUID AS $$
DECLARE
  new_family_id UUID;
BEGIN
  -- Create family
  INSERT INTO families (name)
  VALUES (family_name)
  RETURNING id INTO new_family_id;
  
  -- Add user as admin
  INSERT INTO family_members (family_id, user_id, role)
  VALUES (new_family_id, user_id, 'admin');
  
  RETURN new_family_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- =====================================================
-- VIEWS FOR ANALYTICS
-- =====================================================

-- View: Most purchased items (last 30 days)
CREATE VIEW top_purchased_items AS
SELECT 
  item_name,
  COUNT(*) as purchase_count,
  SUM(quantity) as total_quantity,
  AVG(price) as avg_price
FROM purchase_history
WHERE purchased_at > NOW() - INTERVAL '30 days'
GROUP BY item_name
ORDER BY purchase_count DESC
LIMIT 10;

-- View: Category breakdown
CREATE VIEW category_breakdown AS
SELECT 
  c.name as category_name,
  c.color as category_color,
  COUNT(ph.id) as purchase_count,
  SUM(ph.quantity) as total_items,
  SUM(ph.price * ph.quantity) as total_spent
FROM categories c
LEFT JOIN purchase_history ph ON c.id = ph.category_id
WHERE ph.purchased_at > NOW() - INTERVAL '30 days'
GROUP BY c.id, c.name, c.color
ORDER BY purchase_count DESC;

-- View: User activity
CREATE VIEW user_activity AS
SELECT 
  up.id,
  up.name,
  up.avatar_url,
  COUNT(DISTINCT si.id) as items_added,
  COUNT(DISTINCT ph.id) as items_purchased
FROM user_profiles up
LEFT JOIN shopping_items si ON up.id = si.added_by
LEFT JOIN purchase_history ph ON up.id = ph.purchased_by
WHERE si.created_at > NOW() - INTERVAL '30 days'
   OR ph.purchased_at > NOW() - INTERVAL '30 days'
GROUP BY up.id, up.name, up.avatar_url
ORDER BY items_added DESC;

-- =====================================================
-- COMMENTS FOR DOCUMENTATION
-- =====================================================
COMMENT ON TABLE families IS 'Represents household units sharing a shopping list';
COMMENT ON TABLE user_profiles IS 'Extended user information beyond Supabase Auth';
COMMENT ON TABLE family_members IS 'Links users to families with role-based access';
COMMENT ON TABLE categories IS 'Global categories for item organization';
COMMENT ON TABLE shopping_items IS 'Active shopping list items';
COMMENT ON TABLE purchase_history IS 'Archive of completed purchases for analytics';

COMMENT ON COLUMN shopping_items.price IS 'Price per unit in local currency (optional)';
COMMENT ON COLUMN shopping_items.notes IS 'User notes like brand, coupon, etc (optional)';
COMMENT ON COLUMN shopping_items.is_urgent IS 'Priority flag for urgent items';

