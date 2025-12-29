# 📊 System Design - Nova Listinha: Decisions and Implementation

## 🎯 Final Architectural Decisions

### 1. Architecture: Hybrid Monorepo ✅

**Decision:** Next.js (frontend) + NestJS (backend) in monorepo

**Structure:**
```
nova-listinha/
├── apps/
│   ├── web/          # Next.js 14+ (existing)
│   └── api/          # NestJS (to be created)
├── packages/         # Shared code
└── supabase/         # Self-hosted
```

**Justification:**
- Preserves existing Next.js work
- NestJS for complex business logic
- TypeScript types sharing
- Better DX (unified development)

---

### 2. Backend/Database: Supabase Self-hosted ✅

**Decision:** PostgreSQL via Supabase self-hosted on home server

**What Supabase offers (self-hosted = cloud):**
| Feature | Available | Notes |
|---------|-----------|-------|
| PostgreSQL 15+ | ✅ | Complete database |
| PostgREST | ✅ | Auto-generated REST API |
| GoTrue Auth | ✅ | JWT, OAuth, Magic Links |
| Realtime | ✅ | WebSocket subscriptions |
| Storage | ✅ | Object storage (S3-like) |
| Edge Functions | ✅ | Deno runtime |
| Dashboard UI | ✅ | Studio interface |
| Row Level Security | ✅ | Native security |
| Automatic backups | ❌ | You configure |
| Managed updates | ❌ | You update |

**Hardware Requirements:**
```yaml
Recommended:
  CPU: 4 cores
  RAM: 8 GB (Supabase ~3-4GB idle)
  Storage: 50-100 GB SSD
  Network: 100 Mbps
```

---

### 3. Multi-user System: Simple Shared List ✅

**Decision:** 1 family = 1 shared list

**Schema:**
- `families` - The household/family
- `family_members` - Users in family (role: admin/member)
- `shopping_items` - List items
- `user_profiles` - Extra user data

**Future evolution:** Multiple lists per family (Phase 2)

---

### 4. Database Fields ✅

**Decision:** Include all requested fields

**Table `shopping_items`:**
```sql
- price DECIMAL(10,2)          ✅ Price per unit
- notes TEXT                   ✅ User observations
- is_urgent BOOLEAN            ✅ Priority flag
```

**Table `purchase_history`:**
```sql
✅ Separated for analytics
✅ Auto-populated via trigger
✅ Keeps history even after deleting item
```

**Categories:**
```sql
✅ Global (shared between families)
✅ 5 default categories:
   - Food (#FF6B6B)
   - Drinks (#4ECDC4)
   - Cleaning (#45B7D1)
   - Personal (#FFA07A)
   - Other (#95E1D3)
```

---

### 5. MVP Features (Phase 1) ✅

**Decision:** Implement in 2-3 weeks

**Features:**
- ✅ Real auth (Supabase Auth replacing mock)
- ✅ Items CRUD with persistence
- ✅ Fields: price, notes, is_urgent
- ✅ Basic family system
- ✅ Realtime sync between devices
- ✅ Analytics with real data (purchase_history)
- ✅ Persistent dark mode (saved in user_profile)
- ✅ Functional search and filters

**Not included in MVP:**
- ❌ Multiple lists
- ❌ Push notifications
- ❌ Installable PWA
- ❌ Receipt OCR

---

### 6. Deploy: Home Self-hosting ✅

**Decision:** Home server, full control

**Infrastructure:**
```
Home Server
├── Supabase Stack (Docker Compose)
│   ├── PostgreSQL :5432
│   ├── Kong (API Gateway) :8000
│   ├── Auth (GoTrue) :9999
│   ├── Realtime :4000
│   ├── Storage :5000
│   └── Studio (Dashboard) :3001
├── NestJS Backend :4000
└── Next.js Frontend :3000
```

**Access:**
- Local: `http://192.168.1.X:3000`
- External network: Via reverse proxy (Nginx/Caddy) with HTTPS

---

## 📋 Complete Database Schema

### Created Tables

```sql
families              -- Families/households
user_profiles         -- Extended user profiles
family_members        -- User-family relationship
categories            -- Item categories (global)
shopping_items        -- List items (main table)
purchase_history      -- Purchase history (analytics)
```

### Schema Features

**Row Level Security (RLS):**
- ✅ Users only see their own family's data
- ✅ Admins can manage family
- ✅ Categories are public (read-only)

**Automatic Triggers:**
- ✅ `updated_at` updated automatically
- ✅ Items marked as purchased go to `purchase_history`

**Analytics Views:**
- ✅ `top_purchased_items` - Top 10 most purchased items
- ✅ `category_breakdown` - Distribution by category
- ✅ `user_activity` - Activity per user

**Performance Indexes:**
- ✅ `shopping_items(family_id)` - Queries by family
- ✅ `shopping_items(checked)` - Filter purchased
- ✅ `purchase_history(purchased_at)` - Temporal analytics

---

## 🛠️ Created Files

### 1. Database Schema
**`supabase/migrations/001_initial_schema.sql`**
- 450+ lines of SQL
- Complete tables
- RLS policies
- Triggers and functions
- Analytics views
- Detailed comments

### 2. Supabase Docker Compose
**`supabase/docker/docker-compose.yml`**
- Complete Supabase stack
- 11 configured services
- Health checks
- Persistent volumes
- Isolated networks

### 3. Environment Configuration
**`supabase/docker/env.example`**
- All necessary variables
- Explanatory comments
- Secrets generation guide
- Home deployment instructions

### 4. Documentation
**`ARCHITECTURE.md`**
- Complete architecture
- Monorepo structure
- Step-by-step setup
- Security and monitoring

**`GETTING_STARTED.md`**
- Practical getting started guide
- Copy-paste commands
- Troubleshooting
- Completion checklist

**`AGENTS.md`** (updated)
- Reference for LLMs
- Architectural decisions
- Code conventions

---

## 🔄 Division of Responsibilities

### Next.js (Frontend)
```typescript
// Uses Supabase DIRECTLY for:
- ✅ Simple CRUD via PostgREST
- ✅ Realtime subscriptions
- ✅ Auth (login/logout/register)
- ✅ Avatar uploads (Storage)

// Calls NestJS for:
- ✅ Complex analytics
- ✅ Batch operations
- ✅ Custom business logic
```

### NestJS (Backend)
```typescript
// Uses Supabase Service Client for:
- ✅ Complex queries
- ✅ Aggregations
- ✅ Business validations
- ✅ Async jobs
- ✅ External integrations
```

### Supabase
```sql
-- Provides:
- ✅ PostgreSQL (data)
- ✅ PostgREST (auto-generated API)
- ✅ GoTrue (authentication)
- ✅ Realtime (subscriptions)
- ✅ Storage (files)
- ✅ RLS (security)
```

---

## 📅 Estimated Timeline

### ✅ Phase 0: Planning (COMPLETED)
- Architectural decisions: ✅
- Database schema: ✅
- Docker config: ✅
- Documentation: ✅

### 🟡 Phase 1: Initial Setup (This Week)
```bash
Day 1-2: Supabase Setup
  - Configure .env
  - Run docker-compose
  - Apply migrations
  - Test connections

Day 3-4: Monorepo
  - Create apps/ structure
  - Reorganize Next.js
  - Create base NestJS
  - Configure workspaces

Day 5-7: Integrations
  - Connect Next.js → Supabase
  - Connect NestJS → Supabase
  - Create base NestJS modules
  - Test communication
```

### 🔵 Phase 2: MVP Features (2 Weeks)
```bash
Week 1:
  - Real auth (replace mock)
  - Items CRUD via NestJS
  - Realtime on frontend
  - Family system

Week 2:
  - Analytics with real data
  - Persistent dark mode
  - Price, notes, is_urgent
  - Basic tests
```

### 🟢 Phase 3: Production (Month 2)
```bash
- PWA (installable)
- Push notifications
- Automatic backups
- Monitoring
- CI/CD
```

---

## 🎓 Technologies and Versions

```json
{
  "frontend": {
    "next": "16.0.10",
    "react": "19.2.0",
    "typescript": "^5",
    "@supabase/ssr": "latest"
  },
  "backend": {
    "@nestjs/core": "^10",
    "@supabase/supabase-js": "latest",
    "typescript": "^5"
  },
  "database": {
    "supabase": "self-hosted",
    "postgresql": "15.1",
    "postgrest": "11.2.2",
    "gotrue": "2.132.3"
  },
  "infra": {
    "docker": "^24",
    "docker-compose": "^2"
  }
}
```

---

## 🔐 Implemented Security

### In Schema
- ✅ Row Level Security (RLS) on all tables
- ✅ Family-based user policies
- ✅ Service role separated from anon role
- ✅ SECURITY DEFINER triggers

### In Deployment
- ⚠️ To implement: Firewall (UFW)
- ⚠️ To implement: HTTPS via Nginx/Caddy
- ⚠️ To implement: Automatic backups
- ⚠️ To implement: Rate limiting

---

## 📊 Comparison: System Design vs. Implemented

| Aspect | LLM Proposal | Final Decision | Status |
|---------|--------------|---------------|--------|
| Backend | Express | NestJS | ✅ Better structure |
| Structure | Separated | Monorepo | ✅ Better DX |
| Database | PostgreSQL standalone | Supabase self-hosted | ✅ More features |
| Auth | Manual JWT | GoTrue (Supabase) | ✅ Less code |
| Realtime | Manual WebSockets | Supabase Realtime | ✅ Built-in |
| Deploy | Docker Compose | Docker Compose | ✅ Same |
| Monorepo | Not mentioned | Turborepo/Workspaces | ✅ Added |

---

## 🚀 How to Use This Documentation

### To Start Now:
1. Read `GETTING_STARTED.md`
2. Execute commands step-by-step
3. Verify completion checklist

### To Understand Architecture:
1. Read `ARCHITECTURE.md`
2. Consult `AGENTS.md` for conventions
3. See schema in `supabase/migrations/`

### For LLMs/Agents:
1. **ALWAYS** read `AGENTS.md` first
2. Consult this file for decisions
3. Respect structure and conventions

---

## 📞 Practical Next Steps

**What to do now:**

1. **Setup Supabase** (30 min)
   ```bash
   cd supabase/docker
   cp env.example .env
   # Edit .env with IPs and secrets
   docker compose up -d
   ```

2. **Apply Migrations** (5 min)
   ```bash
   # Via Studio UI or psql
   docker exec -i supabase-db psql -U postgres < supabase/migrations/001_initial_schema.sql
   ```

3. **Configure Monorepo** (1 hour)
   ```bash
   # Create apps/ structure
   # Reorganize Next.js
   # Create NestJS
   ```

4. **Test Connections** (15 min)
   ```bash
   # Test Supabase API
   # Test Next.js
   # Test NestJS
   ```

**✅ Or use automated setup:**
```bash
bash scripts/setup.sh
node scripts/generate-jwt-keys.js
bash scripts/validate-setup.sh
```

---

**Documentation created:** December 2024  
**Version:** 1.0.0  
**Based on:** User decisions + Proposed system design
