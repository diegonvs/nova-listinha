# 📊 System Overview Diagram

Visual representation of the complete Nova Listinha architecture.

## 🏗️ Complete System Architecture

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                           HOME SERVER (Docker Host)                          │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                               │
│  ┌─────────────────────────────────────────────────────────────────────┐   │
│  │                      Docker Network: app-network                     │   │
│  ├─────────────────────────────────────────────────────────────────────┤   │
│  │                                                                       │   │
│  │  ┌──────────────────┐      ┌──────────────────┐                    │   │
│  │  │   Next.js (Web)  │      │  NestJS (API)    │                    │   │
│  │  │   Port: 3000     │◄────►│  Port: 4000      │                    │   │
│  │  │                  │      │                  │                    │   │
│  │  │  - React UI      │      │  - REST API      │                    │   │
│  │  │  - Tailwind CSS  │      │  - Business      │                    │   │
│  │  │  - SSR/SSG       │      │    Logic         │                    │   │
│  │  │  - Auth Client   │      │  - Validation    │                    │   │
│  │  └────────┬─────────┘      └────────┬─────────┘                    │   │
│  │           │                         │                              │   │
│  │           │                         │                              │   │
│  │           └─────────────┬───────────┘                              │   │
│  │                         │                                          │   │
│  │                         ▼                                          │   │
│  │           ┌──────────────────────────────┐                        │   │
│  │           │   Supabase Stack (Kong)      │                        │   │
│  │           │   Port: 8000                 │                        │   │
│  │           │                              │                        │   │
│  │           │  - API Gateway               │                        │   │
│  │           │  - Rate Limiting             │                        │   │
│  │           │  - Request Routing           │                        │   │
│  │           └─────────────┬────────────────┘                        │   │
│  │                         │                                          │   │
│  │        ┌────────────────┼────────────────┐                        │   │
│  │        │                │                │                        │   │
│  │        ▼                ▼                ▼                        │   │
│  │  ┌──────────┐    ┌───────────┐    ┌──────────┐                  │   │
│  │  │ GoTrue   │    │ PostgREST │    │ Realtime │                  │   │
│  │  │ (Auth)   │    │ (REST)    │    │ (WS)     │                  │   │
│  │  │          │    │           │    │          │                  │   │
│  │  │ - JWT    │    │ - Auto    │    │ - Live   │                  │   │
│  │  │ - Login  │    │   CRUD    │    │   Sync   │                  │   │
│  │  │ - Users  │    │ - RLS     │    │ - PG Pub │                  │   │
│  │  └────┬─────┘    └─────┬─────┘    └────┬─────┘                  │   │
│  │       │                │               │                         │   │
│  │       └────────────────┼───────────────┘                         │   │
│  │                        │                                         │   │
│  │                        ▼                                         │   │
│  │          ┌──────────────────────────────┐                       │   │
│  │          │  PostgreSQL Database          │                       │   │
│  │          │  Port: 5432 (internal)        │                       │   │
│  │          │                               │                       │   │
│  │          │  Tables:                      │                       │   │
│  │          │  - families                   │                       │   │
│  │          │  - user_profiles              │                       │   │
│  │          │  - family_members             │                       │   │
│  │          │  - categories                 │                       │   │
│  │          │  - shopping_items             │                       │   │
│  │          │  - purchase_history           │                       │   │
│  │          │                               │                       │   │
│  │          │  Features:                    │                       │   │
│  │          │  - RLS Policies               │                       │   │
│  │          │  - Triggers                   │                       │   │
│  │          │  - Views                      │                       │   │
│  │          │  - Indexes                    │                       │   │
│  │          └───────────────────────────────┘                       │   │
│  │                                                                   │   │
│  │  ┌────────────────────────────────────────────────────────────┐ │   │
│  │  │              Additional Supabase Services                   │ │   │
│  │  ├────────────────────────────────────────────────────────────┤ │   │
│  │  │  - Storage (Port: 5000)         - File uploads             │ │   │
│  │  │  - Studio (Port: 3001)          - Dashboard UI             │ │   │
│  │  │  - Functions (Port: 9000)       - Edge Functions           │ │   │
│  │  │  - Meta (Port: 8080)            - Metadata API             │ │   │
│  │  │  - Analytics (Logflare)         - Logs & Metrics           │ │   │
│  │  └────────────────────────────────────────────────────────────┘ │   │
│  │                                                                   │   │
│  └───────────────────────────────────────────────────────────────────┘   │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
                                     ▲
                                     │
                                     │ HTTP/HTTPS
                                     │
                              ┌──────┴──────┐
                              │   Clients   │
                              │             │
                              │ - Browser   │
                              │ - Mobile    │
                              │ - Tablet    │
                              └─────────────┘
```

## 🔄 Data Flow Examples

### 1. User Login

```
Browser → Next.js (3000) → Supabase Kong (8000) → GoTrue → PostgreSQL
    ↓                                                            ↓
    ← ← ← ← ← JWT Token ← ← ← ← ← ← ← ← ← ← ← ← ← ← ← ← ← ← ← ←
```

### 2. Add Shopping Item

```
Browser → Next.js → NestJS API (4000) → Validation
                         ↓
                    Supabase PostgREST (8000) → RLS Check → PostgreSQL
                         ↓
                    Realtime Event → WebSocket → All Clients (Live Update)
```

### 3. Analytics Query

```
Browser → Next.js → NestJS API (4000)
                         ↓
                    Complex Query → PostgreSQL Views
                         ↓
                    Aggregated Data → JSON Response → Browser
```

## 📦 Monorepo Structure

```
nova-listinha/
│
├── apps/                           # Applications
│   ├── web/                       # Next.js Frontend
│   │   ├── app/                  # Pages (App Router)
│   │   ├── components/           # React Components
│   │   ├── lib/                  # Utils & Hooks
│   │   ├── Dockerfile            # Production Build
│   │   └── package.json          # Dependencies
│   │
│   └── api/                       # NestJS Backend
│       ├── src/                  # Source Code
│       │   ├── main.ts
│       │   ├── app.module.ts
│       │   ├── auth/            # Auth Module
│       │   ├── items/           # Items Module
│       │   ├── categories/      # Categories Module
│       │   ├── analytics/       # Analytics Module
│       │   └── database/        # DB Module
│       ├── Dockerfile
│       └── package.json
│
├── packages/                      # Shared Code
│   ├── types/                    # TypeScript Types
│   │   ├── database.types.ts
│   │   ├── api.types.ts
│   │   └── index.ts
│   │
│   └── config/                   # Shared Configs
│       ├── eslint-config.js
│       └── tsconfig.json
│
├── supabase/                      # Supabase Setup
│   ├── docker/                   # Docker Config
│   │   ├── docker-compose.yml
│   │   ├── .env
│   │   └── env.example
│   │
│   └── migrations/               # SQL Migrations
│       ├── 001_initial_schema.sql
│       └── 002_add_indexes.sql
│
├── scripts/                       # Automation Scripts
│   ├── setup.sh                  # Automated Setup
│   ├── validate-setup.sh         # Validation
│   └── generate-jwt-keys.js      # JWT Generator
│
├── docker-compose.yml             # Full Stack
├── package.json                   # Monorepo Root
└── README.md
```

## 🚀 Deployment Options

### Option 1: Automated Setup (Development)

```bash
bash scripts/setup.sh
node scripts/generate-jwt-keys.js
npm run dev
```

### Option 2: Docker Compose (Production)

```bash
docker-compose up -d
```

### Option 3: Manual (Custom)

```bash
# Start Supabase
cd supabase/docker && docker compose up -d

# Start Next.js
cd apps/web && npm run build && npm start

# Start NestJS
cd apps/api && npm run build && npm run start:prod
```

## 🔐 Security Layers

```
┌─────────────────────────────────────────┐
│  1. Network Layer (Firewall)            │
│     - UFW rules                         │
│     - Port restrictions                 │
└──────────────┬──────────────────────────┘
               │
┌──────────────▼──────────────────────────┐
│  2. API Gateway (Kong)                  │
│     - Rate limiting                     │
│     - Request validation                │
└──────────────┬──────────────────────────┘
               │
┌──────────────▼──────────────────────────┐
│  3. Authentication (GoTrue + JWT)       │
│     - Token validation                  │
│     - User sessions                     │
└──────────────┬──────────────────────────┘
               │
┌──────────────▼──────────────────────────┐
│  4. Authorization (RLS Policies)        │
│     - Family-based access               │
│     - Row-level permissions             │
└──────────────┬──────────────────────────┘
               │
┌──────────────▼──────────────────────────┐
│  5. Database (PostgreSQL)               │
│     - Encrypted connections             │
│     - Prepared statements               │
└─────────────────────────────────────────┘
```

## 📊 Monitoring Stack

```
┌─────────────────────────────────────────┐
│  Docker Stats                           │
│  - Resource usage                       │
│  - Container health                     │
└──────────────┬──────────────────────────┘
               │
┌──────────────▼──────────────────────────┐
│  Supabase Studio (3001)                 │
│  - Database browser                     │
│  - Table viewer                         │
│  - Query editor                         │
└──────────────┬──────────────────────────┘
               │
┌──────────────▼──────────────────────────┐
│  Logflare (Analytics)                   │
│  - Request logs                         │
│  - Error tracking                       │
│  - Performance metrics                  │
└─────────────────────────────────────────┘
```

## 🎯 Quick Reference

### Ports

| Service          | Port | Access      |
|-----------------|------|-------------|
| Next.js         | 3000 | Public      |
| Supabase Studio | 3001 | Admin       |
| NestJS API      | 4000 | Public      |
| PostgreSQL      | 5432 | Internal    |
| Supabase API    | 8000 | Public      |
| Storage         | 5000 | Public      |
| Functions       | 9000 | Internal    |

### Commands

```bash
# Setup
bash scripts/setup.sh

# Development
npm run dev:web          # Start Next.js
npm run dev:api          # Start NestJS
npm run dev              # Start both

# Supabase
npm run supabase:up      # Start
npm run supabase:down    # Stop
npm run supabase:logs    # Logs

# Docker
npm run docker:up        # Start all
npm run docker:down      # Stop all
npm run docker:logs      # View logs

# Validation
bash scripts/validate-setup.sh
```

### Environment Variables

**Supabase** (`supabase/docker/.env`):
- `POSTGRES_PASSWORD` - Database password
- `JWT_SECRET` - JWT signing secret
- `ANON_KEY` - Public API key
- `SERVICE_ROLE_KEY` - Admin API key

**Next.js** (`apps/web/.env.local`):
- `NEXT_PUBLIC_SUPABASE_URL` - Supabase URL
- `NEXT_PUBLIC_SUPABASE_ANON_KEY` - Public key
- `NEXT_PUBLIC_API_URL` - NestJS URL

**NestJS** (`apps/api/.env`):
- `SUPABASE_URL` - Supabase URL
- `SUPABASE_SERVICE_KEY` - Service key
- `JWT_SECRET` - JWT secret
- `PORT` - API port

---

**See also:**
- [GETTING_STARTED.md](./GETTING_STARTED.md) - Setup guide
- [ARCHITECTURE.md](./ARCHITECTURE.md) - Technical details
- [QUICKSTART.md](./QUICKSTART.md) - Quick start

