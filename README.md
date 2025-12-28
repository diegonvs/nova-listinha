# 🛒 Nova Listinha

Aplicação web colaborativa de lista de compras familiar, desenvolvida em React/Next.js com backend NestJS e Supabase.

## 📋 Visão Geral

**Nova Listinha** é uma solução completa para gerenciar listas de compras compartilhadas em família. Desenvolvida para uso doméstico com foco em simplicidade, colaboração em tempo real e analytics inteligentes.

### Principais Características

- 🏠 **Uso Familiar** - Lista compartilhada entre membros da família
- ⚡ **Realtime Sync** - Atualizações instantâneas entre dispositivos
- 📊 **Analytics** - Histórico de compras e insights
- 🎨 **Dark Mode** - Tema escuro/claro com preferência persistente
- 💰 **Gestão de Preços** - Controle de gastos (opcional)
- 🔐 **Self-hosted** - Controle total dos dados

## 🏗️ Arquitetura

### Stack Tecnológica

```
Frontend:  Next.js 16 + React 19 + TypeScript + Tailwind CSS v4
Backend:   NestJS + TypeScript
Database:  Supabase (self-hosted) - PostgreSQL + Auth + Realtime
UI:        shadcn/ui + Lucide React
```

### Estrutura do Monorepo

```
nova-listinha/
├── apps/
│   ├── web/           # Next.js Frontend
│   └── api/           # NestJS Backend (em desenvolvimento)
├── packages/          # Código compartilhado
├── supabase/          # Self-hosted Supabase
│   ├── docker/        # Docker Compose config
│   └── migrations/    # SQL migrations
└── docs/              # Documentação completa
```

## 🚀 Quick Start

### Pré-requisitos

- Node.js 18+
- Docker & Docker Compose
- 8GB RAM (mínimo para Supabase)

### 1. Instalar Dependências

```bash
npm install
```

### 2. Configurar Supabase (Self-hosted)

```bash
# Navegar para pasta do Supabase
cd supabase/docker

# Configurar variáveis de ambiente
cp env.example .env
nano .env  # Editar com seus valores

# Iniciar Supabase
docker compose up -d

# Verificar status
docker compose ps
```

### 3. Aplicar Migrations

```bash
# Via Supabase Studio (http://localhost:3001)
# SQL Editor → Copiar conteúdo de supabase/migrations/001_initial_schema.sql → Run
```

### 4. Rodar Aplicação

```bash
# Voltar para raiz
cd ../..

# Desenvolvimento
npm run dev

# Acessar:
# Frontend: http://localhost:3000
# Supabase Studio: http://localhost:3001
# Supabase API: http://localhost:8000
```

## 📚 Documentação

### Para Começar
- **[GETTING_STARTED.md](./GETTING_STARTED.md)** - Guia passo-a-passo de setup completo
- **[SUMMARY.md](./SUMMARY.md)** - Resumo executivo do projeto

### Arquitetura e Decisões
- **[ARCHITECTURE.md](./ARCHITECTURE.md)** - Arquitetura completa do sistema
- **[DECISIONS.md](./DECISIONS.md)** - Decisões arquiteturais e justificativas

### Para Desenvolvedores/LLMs
- **[AGENTS.md](./AGENTS.md)** - Guia de referência rápida
- **[docs/](./docs/)** - Documentação detalhada (features, design system, etc.)

## ✨ Status do Projeto

### ✅ Implementado (MVP Atual)

- Interface completa em Next.js
- Componentes UI (shadcn/ui)
- Design system definido
- Dark mode toggle
- Mock data e estado local

### 🟡 Em Desenvolvimento (Fase 1)

- [ ] Supabase self-hosted
- [ ] Schema do banco (✅ criado, ⏳ aplicar)
- [ ] Auth real (substituir mock)
- [ ] Persistência de dados
- [ ] Realtime sync
- [ ] Backend NestJS

### 🔵 Próximas Fases

**Fase 2 (MVP Features):**
- Analytics com dados reais
- Sistema de famílias
- Campos: price, notes, is_urgent
- Dark mode persistente

**Fase 3 (Produção):**
- PWA (instalável)
- Notificações push
- Backups automáticos
- Monitoramento

## 🎨 Design System

### Paleta de Cores

```
Primary (Verde):    #4CAF50  - Ações principais
Secondary (Azul):   #2196F3  - Informações
Accent (Laranja):   #FF9800  - Destaques
Destructive:        #F44336  - Exclusões
```

### Categorias

```
Alimentos: #FF6B6B 🍎
Bebidas:   #4ECDC4 🥤
Limpeza:   #45B7D1 🧹
Pessoal:   #FFA07A 🧴
Outros:    #95E1D3 📦
```

## 🛠️ Scripts Disponíveis

```bash
npm run dev         # Desenvolvimento (Next.js)
npm run build       # Build produção
npm run start       # Rodar build
npm run lint        # Linter
```

### Scripts Futuros (Monorepo)

```bash
npm run dev:web     # Next.js dev
npm run dev:api     # NestJS dev
npm run dev         # Ambos simultaneamente
```

## 📦 Principais Dependências

### Frontend
- `next` - Framework React
- `react` + `react-dom` - UI library
- `@supabase/ssr` - Supabase client
- `tailwindcss` - Styling
- `lucide-react` - Ícones
- `shadcn/ui` - Componentes UI

### Backend (em desenvolvimento)
- `@nestjs/core` - Framework backend
- `@supabase/supabase-js` - Supabase client

## 🔐 Segurança

### Implementado
- ✅ Row Level Security (RLS) no schema
- ✅ Separação de roles (anon vs service_role)
- ✅ Validação de dados no frontend

### A Implementar
- [ ] HTTPS via reverse proxy
- [ ] Firewall configurado
- [ ] Rate limiting
- [ ] Backups automáticos

## 🤝 Contribuindo

Este é um projeto pessoal/familiar, mas sugestões são bem-vindas!

## 📝 Licença

Este projeto é privado e de uso pessoal.

## 🔗 Links Úteis

- [Next.js Docs](https://nextjs.org/docs)
- [NestJS Docs](https://docs.nestjs.com)
- [Supabase Self-hosting](https://supabase.com/docs/guides/self-hosting)
- [shadcn/ui](https://ui.shadcn.com)

---

**Status:** 🟡 Em Desenvolvimento Ativo  
**Versão:** 1.0.0-alpha  
**Última atualização:** Dezembro 2024
