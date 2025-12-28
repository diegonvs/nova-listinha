# Agent Reference Guide - Shopping List App

> **IMPORTANT**: Read this file before making any modifications or providing insights about the application.

## 📋 Quick Overview

Collaborative family shopping list web application developed in React/Next.js with App Router. Client-side first architecture, no real backend yet, but designed for easy future integration.

**Main Stack:**
- Next.js 14+ (App Router)
- TypeScript
- Tailwind CSS v4
- shadcn/ui
- Lucide React

**Current Status:** Functional MVP with mock data. Mock authentication, local state only (no persistence).

---

## 🏗️ Architecture and Structure

### Folder Structure
```
/app
  ├── page.tsx           # Entry point (controls login/dashboard)
  ├── layout.tsx         # Root layout
  └── globals.css        # Global styles and CSS variables

/components
  ├── login-screen.tsx           # Authentication screen (mock)
  ├── shopping-list-screen.tsx   # Main container with navigation
  ├── add-item-modal.tsx         # Modal to add items
  ├── analytics-screen.tsx       # Analytics screen
  ├── categories-screen.tsx      # Categories screen
  └── /ui                        # shadcn/ui components

/docs                          # Complete documentation
/lib
  └── utils.ts                  # Utilities (cn helper)
```

### Component Hierarchy
```
App (page.tsx)
├── LoginScreen (if not logged in)
└── ShoppingListScreen (if logged in) - MAIN CONTAINER
    ├── Header
    │   ├── SearchBar
    │   └── ProfileMenu (DarkModeToggle, LogoutButton)
    ├── ItemList
    │   └── ItemCard[] (Checkbox, ItemInfo, QuantityBadge, DeleteButton)
    ├── AddItemModal
    ├── AnalyticsScreen
    ├── CategoriesScreen
    └── BottomNavigation (persistent)
```

### State Management

**Current Pattern:** Props drilling + local useState

**State at App Level (`app/page.tsx`):**
- `isLoggedIn` (boolean)

**State in ShoppingListScreen:**
- `currentScreen`: "list" | "analytics" | "categories"
- `searchQuery` (string)
- `isAddModalOpen` (boolean)
- `isProfileOpen` (boolean)
- `isDarkMode` (boolean)
- `selectedCategory` (Category | null)
- `items` (ShoppingItem[])

**⚠️ Data is lost on reload** - Local state only, no persistence.

---

## 📦 Data Models

### ShoppingItem
```typescript
interface ShoppingItem {
  id: string
  name: string
  category: Category
  quantity: number
  checked: boolean
  addedBy: string
  addedByAvatar?: string
}

type Category = "Alimentos" | "Bebidas" | "Limpeza" | "Pessoal" | "Outros"
```

### Initial Mock Data
3 pre-loaded items for demonstration:
- Leite Integral (Bebidas, 2x) - Maria
- Pão Francês (Alimentos, 1x, checked) - João
- Detergente (Limpeza, 3x) - Ana

---

## 🎨 Design System

### Primary Colors
- **Primary (Green)**: `#4CAF50` - Main actions
- **Secondary (Blue)**: `#2196F3` - Secondary actions
- **Accent (Orange)**: `#FF9800` - Highlights
- **Destructive (Red)**: `#F44336` - Deletions

### Category Colors (fixed)
- Alimentos: `#FF6B6B`
- Bebidas: `#4ECDC4`
- Limpeza: `#45B7D1`
- Pessoal: `#FFA07A`
- Outros: `#95E1D3`

### Dark Mode Colors
- Background Dark: `#121212`
- Card Dark: `#1E1E1E`
- Muted Dark: `#2C2C2C`
- Border Dark: `#333333`

### Typography
- H1: `text-2xl font-bold` (24px)
- H2: `text-xl font-bold` (20px)
- H3: `text-lg font-bold` (18px)
- Body: `text-base` (16px)
- Small: `text-sm` (14px)

### Spacing
- Minimum 16px between main elements
- Card padding: 16px (p-4) or 24px (p-6)
- Gap between items: 12px (gap-3)
- Touch areas: minimum 44x44px

### Animations
- Default duration: 300ms
- Ripple effect on buttons (`.ripple` class)
- Modal: `animate-in fade-in zoom-in-95 duration-200`

### Icons
- Library: Lucide React
- Default size: `w-6 h-6` (24px)
- Stroke width: 2 (default)

---

## ✨ Implemented Features

### 1. Authentication (Mock)
- **File:** `components/login-screen.tsx`
- Email/password fields
- Basic HTML5 validation
- **Status:** No real backend, just `onLogin()` callback

### 2. Shopping List (Main)
- **File:** `components/shopping-list-screen.tsx`
- ✅ Add item (modal)
- ✅ Mark/unmark as purchased (checkbox)
- ✅ Delete individual item
- ✅ Delete multiple selected items (batch)
- ✅ Real-time search
- ✅ Filter by category

### 3. Add Item Modal
- **File:** `components/add-item-modal.tsx`
- Fields: name, quantity (counter -/+), category (select)
- Validation: name required
- Reset on close

### 4. Analytics
- **File:** `components/analytics-screen.tsx`
- Top 5 most frequent items
- Weekly purchases chart (7 days)
- Category distribution (%)
- Most active user (mock)
- **Status:** Period selector visual only (doesn't change data)

### 5. Categories
- **File:** `components/categories-screen.tsx`
- List categories with item count
- Click category → filters main list
- **Status:** Add/edit buttons not implemented (visual only)

### 6. Navigation and Global UI
- Fixed Bottom Navigation (3 tabs: List, Analytics, Categories)
- Header with search and profile
- Profile menu: toggle dark mode, logout
- Dark mode: toggle on `document.documentElement.classList`

---

## 🔄 Main Flows

### Add Item
```
1. User clicks "+" button → setIsAddModalOpen(true)
2. Modal opens → User fills form
3. Submit → onAdd(newItem)
4. handleAddItem → setItems([newItem, ...items])
5. Modal closes → setIsAddModalOpen(false)
```

### Filter by Category
```
1. User navigates to "Categories" → setCurrentScreen("categories")
2. User clicks category card → onSelectCategory(category)
3. Parent updates: setSelectedCategory(category) + setCurrentScreen("list")
4. List filters: items.filter(item => !selectedCategory || item.category === selectedCategory)
```

### Toggle Dark Mode
```
1. User clicks Moon/Sun → handleToggleDarkMode()
2. setIsDarkMode(!isDarkMode)
3. document.documentElement.classList.toggle("dark")
4. CSS variables change automatically (globals.css)
```

---

## 📝 Code Conventions

### Naming
- **Components**: PascalCase (`ShoppingListScreen.tsx`)
- **Handlers**: `handle + Action + Target` (`handleAddItem`, `handleDeleteItem`)
- **Boolean States**: `is/has/should` prefix (`isOpen`, `hasError`)
- **Arrays**: plural (`items`, `users`)
- **Objects**: singular (`selectedItem`, `currentUser`)

### Component Structure
```typescript
"use client"  // Always at top if using hooks

import type React from "react"  // Types first
import { useState } from "react"
import { Button } from "@/components/ui/button"
import { Search } from "lucide-react"

interface MyComponentProps { /* ... */ }

export default function MyComponent({ props }: MyComponentProps) {
  // State
  const [state, setState] = useState(...)
  
  // Handlers
  const handleAction = () => { ... }
  
  // Effects
  useEffect(() => { ... }, [])
  
  // Render
  return <div>{/* JSX */}</div>
}
```

### Patterns to Avoid
```typescript
// ❌ Don't use inline arrow functions in onClick
<button onClick={() => handleDelete(item.id)}>

// ✅ Create named handler
const handleDeleteClick = () => handleDelete(item.id)
<button onClick={handleDeleteClick}>
```

---

## 🚀 Common Modifications

### Add New Field to Item
1. Update `ShoppingItem` interface in `shopping-list-screen.tsx`
2. Add field in modal `add-item-modal.tsx` (state + input)
3. Include field in modal's `handleSubmit`
4. Display field in list (ItemCard)

### Add New Screen
1. Create component in `components/new-screen.tsx`
2. Add type to `currentScreen`: `"list" | "analytics" | "categories" | "new"`
3. Add conditional in render: `if (currentScreen === "new") return <NewScreen />`
4. (Optional) Add to bottom nav

### Integrate Backend (Supabase)
1. Install: `npm install @supabase/supabase-js @supabase/ssr`
2. Create `lib/supabase.ts` with client
3. Create SQL tables in Supabase
4. Replace `useState` with `useEffect` + `supabase.from().select()`
5. Add Realtime subscriptions for automatic sync
6. Implement optimistic updates

---

## ⚠️ Current Limitations

- ❌ No real authentication (mock only)
- ❌ No persistence (local state, lost on reload)
- ❌ No robust data validation
- ❌ No error handling
- ❌ No loading states
- ❌ Analytics with mock data
- ❌ Add/edit category buttons not functional
- ❌ No real family/multi-user system

---

## 🔮 Recommended Roadmap

### Short Term (1-2 weeks)
1. Integrate Supabase (persistence + auth)
2. Implement real authentication
3. Family system
4. Toast notifications
5. Loading states and skeletons

### Medium Term (1-2 months)
1. PWA (installable)
2. Push notifications
3. Analytics with real historical data
4. Price/budget system
5. Family invites via email

### Long Term (3+ months)
1. Receipt scanner
2. AI suggestions
3. Geolocation and reminders
4. Purchase history
5. Reports and export

---

## 🛠️ Useful Commands

```bash
# Development
npm run dev          # http://localhost:3000

# Build
npm run build
npm start

# Deploy (Vercel)
vercel
vercel --prod
```

---

## 📚 Resources and References

### Complete Documentation
- `docs/ARCHITECTURE.md` - Detailed technical architecture
- `docs/DESIGN-SYSTEM.md` - Complete design system
- `docs/DEVELOPMENT-GUIDE.md` - Development guide with examples
- `docs/FEATURES.md` - Detailed features
- `docs/OVERVIEW.md` - Project overview

### External Links
- [Next.js Docs](https://nextjs.org/docs)
- [Tailwind CSS](https://tailwindcss.com/docs)
- [shadcn/ui](https://ui.shadcn.com)
- [Supabase Docs](https://supabase.com/docs)
- [Lucide Icons](https://lucide.dev)

---

## 🎯 Guidelines for Agents

### Before Modifying
1. ✅ **ALWAYS read this file first**
2. ✅ Read relevant documentation files in `docs/`
3. ✅ Understand current structure before proposing changes
4. ✅ Check if similar pattern already exists
5. ✅ Maintain consistency with existing conventions

### When Modifying
1. ✅ Follow naming conventions
2. ✅ Maintain consistent component structure
3. ✅ Use existing UI components (`/components/ui`)
4. ✅ Respect color and spacing system
5. ✅ Keep dark mode compatible
6. ✅ Add "use client" when using hooks
7. ✅ TypeScript: define interfaces/types clearly

### When Adding Features
1. ✅ Check if it conflicts with existing features
2. ✅ Consider future backend integration
3. ✅ Maintain mobile-first approach
4. ✅ Add visual feedback (animations/states)
5. ✅ Consider accessibility (touch areas, contrast)

### Debugging
- Use console.log with `[v0]` prefix for traceability
- Check React DevTools for state/props
- Test dark mode when implementing new screens
- Verify filters/search work correctly

---

**Last update:** Consolidation of all documents in `docs/`  
**Version:** 1.0.0

