# 🚀 Nova Listinha - Quick Start

Complete family shopping list application with Next.js, NestJS, and Supabase.

## ⚡ Automated Setup (Recommended)

```bash
# Run the automated setup script
bash scripts/setup.sh

# Generate JWT keys
node scripts/generate-jwt-keys.js

# Validate everything is working
bash scripts/validate-setup.sh
```

That's it! 🎉

## 📋 What the Setup Script Does

1. ✅ Checks prerequisites (Node.js 18+, Docker, Docker Compose)
2. ✅ Installs monorepo dependencies
3. ✅ Configures Supabase (creates .env, generates secrets)
4. ✅ Starts Supabase stack (11 services)
5. ✅ Applies database migrations
6. ✅ Validates setup

## 🎯 After Setup

### Access Points

- **Supabase Studio**: http://localhost:3001
- **Supabase API**: http://localhost:8000
- **Next.js (dev)**: http://localhost:3000
- **NestJS (dev)**: http://localhost:4000

### Development Commands

```bash
# Start Next.js development
npm run dev:web

# Start NestJS development (when created)
npm run dev:api

# Start both simultaneously
npm run dev

# View Supabase logs
npm run supabase:logs

# Stop Supabase
npm run supabase:down
```

### Production Deployment (Docker)

```bash
# Build and start all services
docker-compose up -d

# View logs
docker-compose logs -f

# Stop all services
docker-compose down
```

## 📁 Project Structure

```
nova-listinha/
├── apps/
│   ├── web/              # Next.js Frontend
│   └── api/              # NestJS Backend (to be created)
├── packages/             # Shared code
│   ├── types/           # TypeScript types
│   └── config/          # Shared configs
├── supabase/
│   ├── docker/          # Supabase Docker setup
│   └── migrations/      # Database migrations
├── scripts/
│   ├── setup.sh         # Automated setup
│   ├── validate-setup.sh # Validation script
│   └── generate-jwt-keys.js # JWT key generator
├── docker-compose.yml   # Full stack orchestration
└── package.json         # Monorepo root
```

## 🛠️ Manual Setup

If you prefer to set up manually, follow the detailed guide in [GETTING_STARTED.md](./GETTING_STARTED.md).

## 📚 Documentation

- [GETTING_STARTED.md](./GETTING_STARTED.md) - Detailed setup guide
- [ARCHITECTURE.md](./ARCHITECTURE.md) - System architecture
- [DECISIONS.md](./DECISIONS.md) - Architectural decisions
- [SUMMARY.md](./SUMMARY.md) - Executive summary
- [AGENTS.md](./AGENTS.md) - Agent reference guide

## 🆘 Troubleshooting

### Supabase won't start

```bash
# Check Docker is running
docker ps

# View Supabase logs
cd supabase/docker && docker compose logs

# Restart Supabase
cd supabase/docker && docker compose restart
```

### Database tables not created

```bash
# Reapply migrations
docker exec -i supabase-db psql -U postgres < supabase/migrations/001_initial_schema.sql
```

### Port conflicts

If ports 3000, 3001, 4000, 5432, or 8000 are already in use:

```bash
# Find what's using the port
lsof -i :3000

# Kill the process or change ports in docker-compose.yml
```

## 🔐 Security

For production:
- Change all default passwords in `supabase/docker/.env`
- Use strong JWT secrets
- Enable firewall
- Setup HTTPS with reverse proxy

## 📞 Next Steps

After setup:
1. Explore Supabase Studio at http://localhost:3001
2. Start developing with `npm run dev:web`
3. Read [ARCHITECTURE.md](./ARCHITECTURE.md) to understand the system
4. Check [GETTING_STARTED.md](./GETTING_STARTED.md) for detailed guides

---

**Status:** 🟢 Ready for Development  
**Version:** 1.0.0-alpha  
**Last Updated:** December 2024

