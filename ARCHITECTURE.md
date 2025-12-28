# 🏗️ Nova Listinha - Complete Architecture

## 📋 Architecture Overview

### Final Technology Stack

```
┌─────────────────────────────────────────────────────────┐
│                     MONOREPO                            │
│                                                         │
│  ┌──────────────┐              ┌──────────────┐       │
│  │              │◄────REST─────►│              │       │
│  │   Next.js    │              │   NestJS     │       │
│  │   Frontend   │              │   Backend    │       │
│  │              │              │              │       │
│  └──────┬───────┘              └──────┬───────┘       │
│         │                             │               │
│         └─────────┬───────────────────┘               │
│                   │                                   │
└───────────────────┼───────────────────────────────────┘
                    │
            ┌───────▼────────┐
            │                │
            │   SUPABASE     │
            │  (Self-hosted) │
            │                │
            │  - PostgreSQL  │
            │  - Auth        │
            │  - Realtime    │
            │  - Storage     │
            │                │
            └────────────────┘
```

### Architectural Decisions

| Aspect | Decision | Rationale |
|--------|----------|-----------|
| **Structure** | Hybrid monorepo | Code sharing, better DX |
| **Frontend** | Next.js 14+ (App Router) | Already implemented, SSR, optimizations |
| **Backend** | NestJS | Modular, TypeScript, scalable |
| **Database** | Supabase (self-hosted) | PostgreSQL + Auth + Realtime integrated |
| **Deploy** | Self-hosted (home server) | Full control, local data |
| **Communication** | REST (NestJS) + Realtime (Supabase) | Simplicity + realtime sync |

---

## 📁 Monorepo Structure

```
nova-listinha/
├── apps/
│   ├── web/                           # Next.js Frontend
│   │   ├── app/
│   │   │   ├── (auth)/
│   │   │   │   ├── login/
│   │   │   │   └── register/
│   │   │   ├── (dashboard)/
│   │   │   │   ├── list/
│   │   │   │   ├── analytics/
│   │   │   │   └── categories/
│   │   │   ├── layout.tsx
│   │   │   └── page.tsx
│   │   ├── components/
│   │   │   ├── ui/                   # shadcn/ui
│   │   │   ├── shopping/
│   │   │   │   ├── item-card.tsx
│   │   │   │   ├── add-item-modal.tsx
│   │   │   │   └── item-list.tsx
│   │   │   ├── analytics/
│   │   │   └── layout/
│   │   │       ├── header.tsx
│   │   │       └── bottom-nav.tsx
│   │   ├── lib/
│   │   │   ├── supabase/
│   │   │   │   ├── client.ts        # Client-side Supabase
│   │   │   │   └── server.ts        # Server-side Supabase
│   │   │   ├── api/                 # API client (NestJS)
│   │   │   └── hooks/               # React hooks
│   │   ├── public/
│   │   ├── next.config.ts
│   │   ├── tailwind.config.ts
│   │   └── package.json
│   │
│   └── api/                          # NestJS Backend
│       ├── src/
│       │   ├── main.ts
│       │   ├── app.module.ts
│       │   ├── auth/                # Auth module
│       │   │   ├── auth.controller.ts
│       │   │   ├── auth.service.ts
│       │   │   ├── guards/
│       │   │   ├── strategies/
│       │   │   └── dto/
│       │   ├── items/               # Shopping items module
│       │   │   ├── items.controller.ts
│       │   │   ├── items.service.ts
│       │   │   ├── dto/
│       │   │   └── entities/
│       │   ├── categories/          # Categories module
│       │   │   ├── categories.controller.ts
│       │   │   ├── categories.service.ts
│       │   │   └── dto/
│       │   ├── analytics/           # Analytics module
│       │   │   ├── analytics.controller.ts
│       │   │   ├── analytics.service.ts
│       │   │   └── dto/
│       │   ├── families/            # Family management
│       │   │   ├── families.controller.ts
│       │   │   ├── families.service.ts
│       │   │   └── dto/
│       │   ├── database/            # Database module
│       │   │   ├── database.module.ts
│       │   │   └── supabase.service.ts
│       │   └── common/              # Shared utilities
│       │       ├── filters/
│       │       ├── interceptors/
│       │       └── pipes/
│       ├── test/
│       ├── nest-cli.json
│       ├── tsconfig.json
│       └── package.json
│
├── packages/                         # Shared code
│   ├── types/                       # Shared TypeScript types
│   │   ├── database.ts              # Database types
│   │   ├── api.ts                   # API request/response types
│   │   └── index.ts
│   ├── config/                      # Shared configs
│   │   ├── eslint-config/
│   │   └── tsconfig/
│   └── utils/                       # Shared utilities
│       ├── validators.ts
│       └── formatters.ts
│
├── supabase/                        # Supabase self-hosted
│   ├── docker/
│   │   ├── docker-compose.yml       # ✅ CREATED
│   │   ├── env.example              # ✅ CREATED
│   │   └── kong.yml                 # API Gateway config
│   ├── migrations/
│   │   └── 001_initial_schema.sql   # ✅ CREATED
│   └── volumes/                     # Persistent data
│       ├── db/                      # PostgreSQL data
│       ├── storage/                 # Object storage
│       └── functions/               # Edge functions
│
├── docs/                            # Documentation
│   ├── ARCHITECTURE.md
│   ├── DESIGN-SYSTEM.md
│   ├── DEVELOPMENT-GUIDE.md
│   ├── FEATURES.md
│   └── OVERVIEW.md
│
├── docker-compose.yml               # Full stack orchestration
├── package.json                     # Root package.json (workspaces)
├── turbo.json                       # Turborepo config (optional)
├── AGENTS.md                        # ✅ CREATED
└── README.md
```

---

## 🔌 Communication Between Layers

### 1. Frontend → Backend (NestJS)
```typescript
// Next.js Client Component
import { api } from '@/lib/api'

const items = await api.items.getAll()
```

### 2. Backend → Database (Supabase)
```typescript
// NestJS Service
import { SupabaseService } from '@/database/supabase.service'

const { data } = await this.supabase
  .from('shopping_items')
  .select('*')
```

### 3. Frontend → Database (Direct for Realtime)
```typescript
// Next.js for Realtime subscriptions
import { createClient } from '@/lib/supabase/client'

supabase
  .channel('items')
  .on('postgres_changes', 
    { event: '*', schema: 'public', table: 'shopping_items' },
    (payload) => console.log(payload)
  )
  .subscribe()
```

---

## 🛠️ Complete Setup

### Prerequisites

```bash
# Your server needs:
- Docker & Docker Compose
- Node.js 18+
- Git
- 8GB RAM minimum
- 50GB SSD storage
```

### Step 1: Clone and Install

```bash
# Clone repository
cd ~/code/nova-listinha

# Install dependencies (monorepo)
npm install
```

### Step 2: Configure Supabase Self-hosted

```bash
# Navigate to Supabase directory
cd supabase/docker

# Copy env.example to .env
cp env.example .env

# Generate secrets
echo "JWT_SECRET=$(openssl rand -base64 32)" >> .env
echo "SECRET_KEY_BASE=$(openssl rand -base64 32)" >> .env
echo "POSTGRES_PASSWORD=$(openssl rand -base64 20)" >> .env

# Configure IPs (replace localhost with server IP)
# Edit .env:
# SUPABASE_PUBLIC_URL=http://192.168.1.X:8000
# SITE_URL=http://192.168.1.X:3000

# Start Supabase
docker compose up -d

# Check if everything is running
docker compose ps

# Access Supabase Studio (Dashboard)
# http://localhost:3001 or http://192.168.1.X:3001
```

### Step 3: Run Migrations

```bash
# Via Supabase Studio UI:
# 1. Access http://localhost:3001
# 2. SQL Editor
# 3. Paste content from supabase/migrations/001_initial_schema.sql
# 4. Run

# Or via psql:
docker exec -i supabase-db psql -U postgres < supabase/migrations/001_initial_schema.sql
```

### Step 4: Configure Next.js

```bash
# apps/web/.env.local
NEXT_PUBLIC_SUPABASE_URL=http://192.168.1.X:8000
NEXT_PUBLIC_SUPABASE_ANON_KEY=your-anon-key-from-supabase-env
NEXT_PUBLIC_API_URL=http://localhost:4000
```

### Step 5: Configure NestJS

```bash
# apps/api/.env
SUPABASE_URL=http://192.168.1.X:8000
SUPABASE_SERVICE_KEY=your-service-key-from-supabase-env
JWT_SECRET=same-as-supabase-jwt-secret
PORT=4000
```

### Step 6: Run Application

```bash
# Back to root
cd ~/code/nova-listinha

# Development (both simultaneously)
npm run dev

# Or separately:
npm run dev:web    # Next.js on :3000
npm run dev:api    # NestJS on :4000
```

---

## 🔐 Security (Home Server)

### Security Checklist

- [ ] **Firewall configured**
  ```bash
  # UFW (Ubuntu)
  sudo ufw allow 22/tcp      # SSH
  sudo ufw allow 3000/tcp    # Next.js
  sudo ufw allow 4000/tcp    # NestJS
  sudo ufw allow 8000/tcp    # Supabase API
  sudo ufw allow 3001/tcp    # Supabase Studio (local network only)
  sudo ufw enable
  ```

- [ ] **HTTPS with Reverse Proxy**
  ```nginx
  # Nginx config example
  server {
    listen 443 ssl;
    server_name listinha.local;
    
    ssl_certificate /path/to/cert.pem;
    ssl_certificate_key /path/to/key.pem;
    
    location / {
      proxy_pass http://localhost:3000;
    }
    
    location /api {
      proxy_pass http://localhost:4000;
    }
  }
  ```

- [ ] **Automatic PostgreSQL backups**
  ```bash
  # Daily cron job
  0 2 * * * docker exec supabase-db pg_dump -U postgres postgres > /backups/db-$(date +\%Y\%m\%d).sql
  ```

- [ ] **Strong passwords in production**
- [ ] **Rate limiting in NestJS**
- [ ] **CORS properly configured**

---

## 📊 Monitoring

### Health Checks

```bash
# Supabase
curl http://localhost:8000/rest/v1/

# NestJS
curl http://localhost:4000/health

# Next.js
curl http://localhost:3000
```

### Logs

```bash
# Supabase logs
docker compose -f supabase/docker/docker-compose.yml logs -f

# NestJS logs
npm run dev:api

# Next.js logs
npm run dev:web
```

---

## 🚀 Next Steps

### Phase 1: Initial Setup (This Week)
1. ✅ Create monorepo structure
2. ✅ Configure Supabase self-hosted
3. ✅ Database migrations
4. ⬜ Create NestJS base modules
5. ⬜ Integrate Next.js with Supabase
6. ⬜ Implement real Auth

### Phase 2: MVP Features (Next 2 Weeks)
1. ⬜ Items CRUD via NestJS
2. ⬜ Realtime sync in frontend
3. ⬜ Family system
4. ⬜ Analytics with real data
5. ⬜ Persistent dark mode
6. ⬜ Unit tests

### Phase 3: Production (Month 2)
1. ⬜ PWA (installable)
2. ⬜ Push notifications
3. ⬜ Automatic backup
4. ⬜ Monitoring (Grafana?)
5. ⬜ CI/CD pipeline

---

## 📚 Resources

### Technical Documentation
- [Next.js Docs](https://nextjs.org/docs)
- [NestJS Docs](https://docs.nestjs.com)
- [Supabase Self-hosting](https://supabase.com/docs/guides/self-hosting)
- [Docker Compose](https://docs.docker.com/compose/)

### Useful Tools
- Supabase Studio: `http://localhost:3001`
- NestJS Swagger: `http://localhost:4000/api` (after setup)
- PostgreSQL Client: `psql -h localhost -p 5432 -U postgres`

---

## 🎯 Important Notes

### Why NestJS + Supabase?

**NestJS handles:**
- Complex business logic
- Custom validations
- Heavy aggregations
- Async jobs
- External integrations

**Supabase handles:**
- Simple CRUD (via PostgREST)
- Authentication (GoTrue)
- Realtime subscriptions
- File storage
- Row Level Security

### When to use each?

```typescript
// ✅ Use Supabase directly (frontend) for:
- List simple items
- Add item
- Mark as purchased
- Realtime subscriptions

// ✅ Use NestJS for:
- Complex analytics
- Send notifications
- Batch processing
- Custom business logic
- Integrations (email, etc)
```

---

**Author:** AI Assistant  
**Date:** December 2024  
**Version:** 1.0.0
