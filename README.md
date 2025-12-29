# 🛒 Nova Listinha

Collaborative family shopping list web application, built with React/Next.js, NestJS backend, and Supabase.

## 📋 Overview

**Nova Listinha** is a complete solution for managing shared family shopping lists. Developed for home use with focus on simplicity, real-time collaboration, and smart analytics.

### Key Features

- 🏠 **Family Use** - Shared list among family members
- ⚡ **Realtime Sync** - Instant updates across devices
- 📊 **Analytics** - Purchase history and insights
- 🎨 **Dark Mode** - Dark/light theme with persistent preference
- 💰 **Price Management** - Expense tracking (optional)
- 🔐 **Self-hosted** - Full data control

## 🏗️ Architecture

### Tech Stack

```
Frontend:  Next.js 16 + React 19 + TypeScript + Tailwind CSS v4
Backend:   NestJS + TypeScript
Database:  Supabase (self-hosted) - PostgreSQL + Auth + Realtime
UI:        shadcn/ui + Lucide React
```

### Monorepo Structure

```
nova-listinha/
├── apps/
│   ├── web/           # Next.js Frontend
│   └── api/           # NestJS Backend (in development)
├── packages/          # Shared code
│   ├── types/        # TypeScript types
│   └── config/       # Shared configs
├── supabase/          # Self-hosted Supabase
│   ├── docker/        # Docker Compose config
│   └── migrations/    # SQL migrations
├── scripts/           # Automation scripts
└── docs/              # Complete documentation
```

## 🚀 Quick Start

### Prerequisites

- Node.js 18+
- Docker & Docker Compose
- 8GB RAM (minimum for Supabase)

### Automated Setup (Recommended)

```bash
# Run automated setup
bash scripts/setup.sh

# Generate JWT keys
node scripts/generate-jwt-keys.js

# Validate installation
bash scripts/validate-setup.sh
```

### Manual Setup

#### 1. Install Dependencies

```bash
npm install
```

#### 2. Configure Supabase (Self-hosted)

```bash
# Navigate to Supabase folder
cd supabase/docker

# Configure environment variables
cp env.example .env
nano .env  # Edit with your values

# Start Supabase
docker compose up -d

# Check status
docker compose ps
```

#### 3. Apply Migrations

```bash
# Via Supabase Studio (http://localhost:3001)
# SQL Editor → Copy content from supabase/migrations/001_initial_schema.sql → Run

# Or via CLI
docker exec -i supabase-db psql -U postgres < supabase/migrations/001_initial_schema.sql
```

#### 4. Run Application

```bash
# Return to root
cd ../..

# Development
npm run dev:web

# Access:
# Frontend: http://localhost:3000
# Supabase Studio: http://localhost:3001
# Supabase API: http://localhost:8000
```

## 📚 Documentation

### Getting Started
- **[QUICKSTART.md](./QUICKSTART.md)** - One-command automated setup
- **[GETTING_STARTED.md](./GETTING_STARTED.md)** - Complete step-by-step setup guide
- **[SUMMARY.md](./SUMMARY.md)** - Project executive summary

### Architecture and Decisions
- **[ARCHITECTURE.md](./ARCHITECTURE.md)** - Complete system architecture
- **[DECISIONS.md](./DECISIONS.md)** - Architectural decisions and justifications
- **[SYSTEM_DIAGRAM.md](./SYSTEM_DIAGRAM.md)** - Visual architecture diagrams

### For Developers/LLMs
- **[AGENTS.md](./AGENTS.md)** - Quick reference guide
- **[FILES.md](./FILES.md)** - Index of all created files
- **[docs/](./docs/)** - Detailed documentation (features, design system, etc.)

## ✨ Project Status

### ✅ Implemented (Current MVP)

- Complete Next.js interface
- UI Components (shadcn/ui)
- Defined design system
- Dark mode toggle
- Mock data and local state

### 🟡 In Development (Phase 1)

- [x] Supabase self-hosted setup
- [x] Database schema created
- [x] Docker configuration
- [x] Automation scripts
- [x] Monorepo structure
- [ ] Real authentication (replace mock)
- [ ] Data persistence
- [ ] Realtime sync
- [ ] NestJS backend implementation

### 🔵 Next Phases

**Phase 2 (MVP Features):**
- Analytics with real data
- Family system
- Fields: price, notes, is_urgent
- Persistent dark mode

**Phase 3 (Production):**
- PWA (installable)
- Push notifications
- Automatic backups
- Monitoring

## 🎨 Design System

### Color Palette

```
Primary (Green):    #4CAF50  - Main actions
Secondary (Blue):   #2196F3  - Information
Accent (Orange):    #FF9800  - Highlights
Destructive:        #F44336  - Deletions
```

### Categories

```
Food:     #FF6B6B 🍎
Drinks:   #4ECDC4 🥤
Cleaning: #45B7D1 🧹
Personal: #FFA07A 🧴
Other:    #95E1D3 📦
```

## 🛠️ Available Scripts

### Current

```bash
npm run dev:web        # Development (Next.js)
npm run build:web      # Production build
npm run start          # Run build
npm run lint           # Linter
```

### Supabase

```bash
npm run supabase:up    # Start Supabase stack
npm run supabase:down  # Stop Supabase stack
npm run supabase:logs  # View logs
```

### Docker (Full Stack)

```bash
npm run docker:up      # Start all services
npm run docker:down    # Stop all services
npm run docker:logs    # View logs
```

### Utilities

```bash
npm run setup          # Automated setup
bash scripts/validate-setup.sh  # Validate installation
```

## 📦 Main Dependencies

### Frontend (`apps/web/`)
- `next` - React framework
- `react` + `react-dom` - UI library
- `@supabase/ssr` - Supabase client
- `tailwindcss` - Styling
- `lucide-react` - Icons
- `shadcn/ui` - UI components

### Backend (in development - `apps/api/`)
- `@nestjs/core` - Backend framework
- `@supabase/supabase-js` - Supabase client

### Infrastructure
- Docker & Docker Compose
- Supabase (self-hosted)
- PostgreSQL 15

## 🔐 Security

### Implemented
- ✅ Row Level Security (RLS) in schema
- ✅ Role separation (anon vs service_role)
- ✅ Frontend data validation
- ✅ Environment variables isolation
- ✅ JWT-based authentication (Supabase)

### To Implement
- [ ] HTTPS via reverse proxy
- [ ] Firewall configuration
- [ ] Rate limiting
- [ ] Automatic backups

## 🤝 Contributing

This is a personal/family project, but suggestions are welcome!

## 📝 License

This project is private and for personal use.

## 🔗 Useful Links

- [Next.js Docs](https://nextjs.org/docs)
- [NestJS Docs](https://docs.nestjs.com)
- [Supabase Self-hosting](https://supabase.com/docs/guides/self-hosting)
- [shadcn/ui](https://ui.shadcn.com)
- [Tailwind CSS v4](https://tailwindcss.com/docs)

---

**Status:** 🟡 Active Development  
**Version:** 1.0.0-alpha  
**Last Updated:** December 2024
