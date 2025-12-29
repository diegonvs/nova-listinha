# 🚀 Development Roadmap - Next Steps

Now that infrastructure is ready, here's your development roadmap:

## ✅ Current Status

```
✅ Monorepo structure (apps/web, apps/api, packages)
✅ Supabase running (PostgreSQL + Auth + Realtime + Storage)
✅ Database schema applied (6 tables + RLS + triggers + views)
✅ JWT keys configured
✅ Next.js with mock data
✅ Supabase client files created
```

---

## 📅 Phase 1: Next.js + Supabase Integration (1-2 days)

### Step 1.1: Install Dependencies ✅

```bash
cd apps/web
npm install @supabase/supabase-js @supabase/ssr
```

### Step 1.2: Configure Environment Variables

```bash
cd apps/web

# Copy example
cp .env.local.example .env.local

# Edit .env.local with your keys
nano .env.local
```

Add your actual keys from `supabase/docker/.env`:
```env
NEXT_PUBLIC_SUPABASE_URL=http://localhost:8000
NEXT_PUBLIC_SUPABASE_ANON_KEY=your-actual-anon-key-here
```

### Step 1.3: Replace Mock Authentication

**Files to modify:**
- `components/login-screen.tsx` - Use Supabase Auth
- `app/page.tsx` - Check real auth state

**Example:**
```typescript
// In login-screen.tsx
import { createClient } from '@/lib/supabase/client'

const supabase = createClient()

const handleLogin = async (email: string, password: string) => {
  const { data, error } = await supabase.auth.signInWithPassword({
    email,
    password,
  })
  
  if (error) {
    console.error('Login error:', error)
    return
  }
  
  // Success! User is logged in
  onLogin()
}
```

### Step 1.4: Create Auth Context

Create `contexts/auth-context.tsx`:
```typescript
'use client'

import { createContext, useContext, useEffect, useState } from 'react'
import { createClient } from '@/lib/supabase/client'
import type { User } from '@supabase/supabase-js'

interface AuthContextType {
  user: User | null
  loading: boolean
}

const AuthContext = createContext<AuthContextType>({
  user: null,
  loading: true,
})

export function AuthProvider({ children }: { children: React.ReactNode }) {
  const [user, setUser] = useState<User | null>(null)
  const [loading, setLoading] = useState(true)
  const supabase = createClient()

  useEffect(() => {
    // Get initial session
    supabase.auth.getSession().then(({ data: { session } }) => {
      setUser(session?.user ?? null)
      setLoading(false)
    })

    // Listen for auth changes
    const {
      data: { subscription },
    } = supabase.auth.onAuthStateChange((_event, session) => {
      setUser(session?.user ?? null)
    })

    return () => subscription.unsubscribe()
  }, [])

  return (
    <AuthContext.Provider value={{ user, loading }}>
      {children}
    </AuthContext.Provider>
  )
}

export const useAuth = () => useContext(AuthContext)
```

### Step 1.5: Fetch Real Data

Replace mock items with real database queries:

```typescript
// In shopping-list-screen.tsx
import { createClient } from '@/lib/supabase/client'

const supabase = createClient()

// Fetch items
const { data: items, error } = await supabase
  .from('shopping_items')
  .select(`
    *,
    category:categories(name, color),
    added_by_profile:user_profiles(display_name, avatar_url)
  `)
  .eq('family_id', userFamilyId)
  .order('created_at', { ascending: false })

// Add item
const { data, error } = await supabase
  .from('shopping_items')
  .insert({
    name: 'Milk',
    category_id: categoryId,
    quantity: 2,
    family_id: userFamilyId,
    added_by: userId,
  })
  .select()
  .single()

// Update item (mark as purchased)
const { error } = await supabase
  .from('shopping_items')
  .update({ checked: true })
  .eq('id', itemId)

// Delete item
const { error } = await supabase
  .from('shopping_items')
  .delete()
  .eq('id', itemId)
```

### Step 1.6: Add Realtime Subscriptions

```typescript
// Listen for changes
useEffect(() => {
  const channel = supabase
    .channel('shopping_items_changes')
    .on(
      'postgres_changes',
      {
        event: '*',
        schema: 'public',
        table: 'shopping_items',
        filter: `family_id=eq.${familyId}`,
      },
      (payload) => {
        console.log('Change received!', payload)
        // Refresh items list
        fetchItems()
      }
    )
    .subscribe()

  return () => {
    supabase.removeChannel(channel)
  }
}, [familyId])
```

---

## 📅 Phase 2: Create NestJS Backend (2-3 days)

### Step 2.1: Install NestJS CLI

```bash
npm install -g @nestjs/cli
```

### Step 2.2: Create NestJS App

```bash
cd apps
nest new api

# Choose npm as package manager
# Move into api directory
cd api
```

### Step 2.3: Install Dependencies

```bash
cd apps/api
npm install @supabase/supabase-js
npm install @nestjs/config
npm install class-validator class-transformer
```

### Step 2.4: Create Modules Structure

```bash
cd apps/api

# Create modules
nest g module items
nest g module categories
nest g module analytics
nest g module families
nest g module auth

# Create controllers
nest g controller items
nest g controller categories
nest g controller analytics
nest g controller families

# Create services
nest g service items
nest g service categories
nest g service analytics
nest g service families
nest g service auth
```

### Step 2.5: Configure Supabase Client

Create `apps/api/src/supabase/supabase.service.ts`:
```typescript
import { Injectable } from '@nestjs/common';
import { createClient, SupabaseClient } from '@supabase/supabase-js';
import { ConfigService } from '@nestjs/config';

@Injectable()
export class SupabaseService {
  private supabase: SupabaseClient;

  constructor(private configService: ConfigService) {
    this.supabase = createClient(
      this.configService.get('SUPABASE_URL'),
      this.configService.get('SUPABASE_SERVICE_KEY'),
    );
  }

  getClient(): SupabaseClient {
    return this.supabase;
  }
}
```

### Step 2.6: Create Sample Endpoint

```typescript
// apps/api/src/analytics/analytics.controller.ts
import { Controller, Get, Query } from '@nestjs/common';
import { AnalyticsService } from './analytics.service';

@Controller('analytics')
export class AnalyticsController {
  constructor(private readonly analyticsService: AnalyticsService) {}

  @Get('top-items')
  async getTopItems(@Query('familyId') familyId: string) {
    return this.analyticsService.getTopPurchasedItems(familyId);
  }

  @Get('category-breakdown')
  async getCategoryBreakdown(@Query('familyId') familyId: string) {
    return this.analyticsService.getCategoryBreakdown(familyId);
  }
}
```

---

## 📅 Phase 3: Connect Frontend to Backend (1 day)

### Step 3.1: Update Next.js to Call NestJS API

```typescript
// For complex analytics
const response = await fetch('http://localhost:4000/analytics/top-items?familyId=' + familyId);
const topItems = await response.json();
```

### Step 3.2: Update Docker Compose

The root `docker-compose.yml` is already configured for NestJS.

Just create `apps/api/Dockerfile`:
```dockerfile
FROM node:18-alpine

WORKDIR /app

COPY package*.json ./
RUN npm ci

COPY . .
RUN npm run build

EXPOSE 4000

CMD ["npm", "run", "start:prod"]
```

---

## 📅 Quick Win Tasks (Start Here!)

### 1. Test Supabase Connection (15 min)

Create `apps/web/app/test/page.tsx`:
```typescript
'use client'

import { useEffect, useState } from 'react'
import { createClient } from '@/lib/supabase/client'

export default function TestPage() {
  const [categories, setCategories] = useState([])
  
  useEffect(() => {
    const supabase = createClient()
    
    supabase.from('categories').select('*').then(({ data, error }) => {
      if (error) {
        console.error('Error:', error)
      } else {
        setCategories(data || [])
      }
    })
  }, [])
  
  return (
    <div className="p-8">
      <h1 className="text-2xl font-bold mb-4">Supabase Connection Test</h1>
      <pre>{JSON.stringify(categories, null, 2)}</pre>
    </div>
  )
}
```

Access: http://localhost:3000/test

### 2. Create Sign Up Flow (30 min)

Add registration to `login-screen.tsx`.

### 3. Replace One Component with Real Data (1 hour)

Start with categories screen - simplest one.

---

## 🎯 Recommended Order

**Week 1:**
1. ✅ Configure Supabase clients (DONE)
2. Test connection with /test page
3. Replace authentication (login/signup)
4. Fetch and display real categories
5. Fetch and display real shopping items

**Week 2:**
1. Implement add/edit/delete items
2. Add Realtime subscriptions
3. Implement family system
4. Add price, notes, is_urgent fields

**Week 3:**
1. Create NestJS basic structure
2. Implement analytics endpoints
3. Connect frontend to NestJS
4. Polish UI/UX

---

## 🔗 Useful Resources

- [Supabase Next.js Guide](https://supabase.com/docs/guides/auth/server-side/nextjs)
- [NestJS Documentation](https://docs.nestjs.com/)
- [Supabase Realtime](https://supabase.com/docs/guides/realtime)
- [Row Level Security](https://supabase.com/docs/guides/auth/row-level-security)

---

## 🆘 Need Help?

If you get stuck, check:
1. `ARCHITECTURE.md` - System architecture
2. `AGENTS.md` - Code conventions
3. Supabase Studio logs: http://localhost:3001

---

**Next Command to Run:**

```bash
cd apps/web
npm install @supabase/supabase-js @supabase/ssr
```

Then create `.env.local` with your Supabase keys!

Good luck! 🚀

