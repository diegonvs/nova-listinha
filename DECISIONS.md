# 📊 System Design - Nova Listinha: Decisões e Implementação

## 🎯 Decisões Arquiteturais Finais

### 1. Arquitetura: Monorepo Híbrido ✅

**Decisão:** Next.js (frontend) + NestJS (backend) em monorepo

**Estrutura:**
```
nova-listinha/
├── apps/
│   ├── web/          # Next.js 14+ (já existente)
│   └── api/          # NestJS (a criar)
├── packages/         # Código compartilhado
└── supabase/         # Self-hosted
```

**Justificativa:**
- Mantém trabalho já feito no Next.js
- NestJS para lógica de negócio complexa
- Compartilhamento de tipos TypeScript
- DX melhor (desenvolvimento unificado)

---

### 2. Backend/Database: Supabase Self-hosted ✅

**Decisão:** PostgreSQL via Supabase self-hosted no servidor caseiro

**O que o Supabase oferece (self-hosted = cloud):**
| Recurso | Disponível | Notas |
|---------|------------|-------|
| PostgreSQL 15+ | ✅ | Banco completo |
| PostgREST | ✅ | Auto-generated REST API |
| GoTrue Auth | ✅ | JWT, OAuth, Magic Links |
| Realtime | ✅ | WebSocket subscriptions |
| Storage | ✅ | Object storage (S3-like) |
| Edge Functions | ✅ | Deno runtime |
| Dashboard UI | ✅ | Studio interface |
| Row Level Security | ✅ | Security nativa |
| Automatic backups | ❌ | Você configura |
| Managed updates | ❌ | Você atualiza |

**Requisitos Hardware:**
```yaml
Recomendado:
  CPU: 4 cores
  RAM: 8 GB (Supabase ~3-4GB idle)
  Storage: 50-100 GB SSD
  Rede: 100 Mbps
```

---

### 3. Sistema Multi-usuário: Lista Compartilhada Simples ✅

**Decisão:** 1 família = 1 lista compartilhada

**Schema:**
- `families` - A casa/família
- `family_members` - Usuários na família (role: admin/member)
- `shopping_items` - Itens da lista
- `user_profiles` - Dados extras dos usuários

**Futura evolução:** Múltiplas listas por família (Fase 2)

---

### 4. Campos do Banco de Dados ✅

**Decisão:** Incluir todos os campos solicitados

**Tabela `shopping_items`:**
```sql
- price DECIMAL(10,2)          ✅ Preço por unidade
- notes TEXT                   ✅ Observações do usuário
- is_urgent BOOLEAN            ✅ Flag de prioridade
```

**Tabela `purchase_history`:**
```sql
✅ Separada para analytics
✅ Populada automaticamente via trigger
✅ Mantém histórico mesmo após deletar item
```

**Categorias:**
```sql
✅ Globais (compartilhadas entre famílias)
✅ 5 categorias padrão:
   - Alimentos (#FF6B6B)
   - Bebidas (#4ECDC4)
   - Limpeza (#45B7D1)
   - Pessoal (#FFA07A)
   - Outros (#95E1D3)
```

---

### 5. Features MVP (Fase 1) ✅

**Decisão:** Implementar em 2-3 semanas

**Funcionalidades:**
- ✅ Auth real (Supabase Auth substituindo mock)
- ✅ CRUD de items com persistência
- ✅ Campos: price, notes, is_urgent
- ✅ Sistema de família básico
- ✅ Realtime sync entre dispositivos
- ✅ Analytics com dados reais (purchase_history)
- ✅ Dark mode persistente (salvo no user_profile)
- ✅ Busca e filtros funcionais

**Não incluído no MVP:**
- ❌ Múltiplas listas
- ❌ Notificações push
- ❌ PWA instalável
- ❌ OCR de nota fiscal

---

### 6. Deploy: Self-hosting Caseiro ✅

**Decisão:** Servidor em casa, controle total

**Infraestrutura:**
```
Servidor Caseiro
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

**Acesso:**
- Local: `http://192.168.1.X:3000`
- Rede externa: Via reverse proxy (Nginx/Caddy) com HTTPS

---

## 📋 Schema Completo do Banco

### Tabelas Criadas

```sql
families              -- Famílias/households
user_profiles         -- Perfis estendidos dos usuários
family_members        -- Relação usuário-família
categories            -- Categorias de items (global)
shopping_items        -- Items da lista (main table)
purchase_history      -- Histórico de compras (analytics)
```

### Features do Schema

**Row Level Security (RLS):**
- ✅ Usuários só veem dados da própria família
- ✅ Admins podem gerenciar família
- ✅ Categorias são públicas (read-only)

**Triggers Automáticos:**
- ✅ `updated_at` atualizado automaticamente
- ✅ Items marcados como comprados vão para `purchase_history`

**Views para Analytics:**
- ✅ `top_purchased_items` - Top 10 items mais comprados
- ✅ `category_breakdown` - Distribuição por categoria
- ✅ `user_activity` - Atividade por usuário

**Indexes para Performance:**
- ✅ `shopping_items(family_id)` - Queries por família
- ✅ `shopping_items(checked)` - Filtrar comprados
- ✅ `purchase_history(purchased_at)` - Analytics temporais

---

## 🛠️ Arquivos Criados

### 1. Schema do Banco
**`supabase/migrations/001_initial_schema.sql`**
- 450+ linhas de SQL
- Tabelas completas
- RLS policies
- Triggers e functions
- Views para analytics
- Comentários detalhados

### 2. Docker Compose do Supabase
**`supabase/docker/docker-compose.yml`**
- Stack completo do Supabase
- 11 serviços configurados
- Health checks
- Volumes persistentes
- Networks isoladas

### 3. Configuração de Ambiente
**`supabase/docker/env.example`**
- Todas as variáveis necessárias
- Comentários explicativos
- Guia de geração de secrets
- Instruções de deploy caseiro

### 4. Documentação
**`ARCHITECTURE.md`**
- Arquitetura completa
- Estrutura do monorepo
- Setup passo-a-passo
- Segurança e monitoramento

**`GETTING_STARTED.md`**
- Guia prático de início
- Comandos copy-paste
- Troubleshooting
- Checklist de conclusão

**`AGENTS.md`** (atualizado)
- Referência para LLMs
- Decisões arquiteturais
- Convenções de código

---

## 🔄 Divisão de Responsabilidades

### Next.js (Frontend)
```typescript
// Usa Supabase DIRETO para:
- ✅ CRUD simples via PostgREST
- ✅ Realtime subscriptions
- ✅ Auth (login/logout/register)
- ✅ Upload de avatares (Storage)

// Chama NestJS para:
- ✅ Analytics complexos
- ✅ Operações em batch
- ✅ Lógica de negócio customizada
```

### NestJS (Backend)
```typescript
// Usa Supabase Service Client para:
- ✅ Queries complexas
- ✅ Aggregações
- ✅ Validações de negócio
- ✅ Jobs assíncronos
- ✅ Integrações externas
```

### Supabase
```sql
-- Fornece:
- ✅ PostgreSQL (dados)
- ✅ PostgREST (API auto-gerada)
- ✅ GoTrue (autenticação)
- ✅ Realtime (subscriptions)
- ✅ Storage (arquivos)
- ✅ RLS (segurança)
```

---

## 📅 Timeline Estimado

### ✅ Fase 0: Planejamento (CONCLUÍDO)
- Decisões arquiteturais: ✅
- Schema do banco: ✅
- Docker config: ✅
- Documentação: ✅

### 🟡 Fase 1: Setup Inicial (Esta Semana)
```bash
Dia 1-2: Setup Supabase
  - Configurar .env
  - Rodar docker-compose
  - Aplicar migrations
  - Testar conexões

Dia 3-4: Monorepo
  - Criar estrutura apps/
  - Reorganizar Next.js
  - Criar NestJS base
  - Configurar workspaces

Dia 5-7: Integrações
  - Conectar Next.js → Supabase
  - Conectar NestJS → Supabase
  - Criar módulos base NestJS
  - Testar comunicação
```

### 🔵 Fase 2: Features MVP (2 Semanas)
```bash
Semana 1:
  - Auth real (substituir mock)
  - CRUD items via NestJS
  - Realtime no frontend
  - Sistema de famílias

Semana 2:
  - Analytics com dados reais
  - Dark mode persistente
  - Price, notes, is_urgent
  - Testes básicos
```

### 🟢 Fase 3: Produção (Mês 2)
```bash
- PWA (installable)
- Notificações push
- Backups automáticos
- Monitoramento
- CI/CD
```

---

## 🎓 Tecnologias e Versões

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

## 🔐 Segurança Implementada

### No Schema
- ✅ Row Level Security (RLS) em todas as tabelas
- ✅ Policies baseadas em família do usuário
- ✅ Service role separado do anon role
- ✅ Triggers SECURITY DEFINER

### No Deploy
- ⚠️ A implementar: Firewall (UFW)
- ⚠️ A implementar: HTTPS via Nginx/Caddy
- ⚠️ A implementar: Backups automáticos
- ⚠️ A implementar: Rate limiting

---

## 📊 Comparação: System Design vs. Implementado

| Aspecto | Proposta LLM | Decisão Final | Status |
|---------|--------------|---------------|--------|
| Backend | Express | NestJS | ✅ Melhor estrutura |
| Estrutura | Separado | Monorepo | ✅ DX melhor |
| Database | PostgreSQL standalone | Supabase self-hosted | ✅ Mais features |
| Auth | JWT manual | GoTrue (Supabase) | ✅ Menos código |
| Realtime | WebSockets manual | Supabase Realtime | ✅ Built-in |
| Deploy | Docker Compose | Docker Compose | ✅ Mesmo |
| Monorepo | Não mencionado | Turborepo/Workspaces | ✅ Adicionado |

---

## 🚀 Como Usar Esta Documentação

### Para Começar Agora:
1. Leia `GETTING_STARTED.md`
2. Execute os comandos passo-a-passo
3. Verifique checklist de conclusão

### Para Entender Arquitetura:
1. Leia `ARCHITECTURE.md`
2. Consulte `AGENTS.md` para convenções
3. Veja schema em `supabase/migrations/`

### Para LLMs/Agentes:
1. **SEMPRE** leia `AGENTS.md` primeiro
2. Consulte este arquivo para decisões
3. Respeite estrutura e convenções

---

## 📞 Próximos Passos Práticos

**O que fazer agora:**

1. **Setup Supabase** (30 min)
   ```bash
   cd supabase/docker
   cp env.example .env
   # Editar .env com IPs e secrets
   docker compose up -d
   ```

2. **Aplicar Migrations** (5 min)
   ```bash
   # Via Studio UI ou psql
   docker exec -i supabase-db psql -U postgres < supabase/migrations/001_initial_schema.sql
   ```

3. **Configurar Monorepo** (1 hora)
   ```bash
   # Criar estrutura apps/
   # Reorganizar Next.js
   # Criar NestJS
   ```

4. **Testar Conexões** (15 min)
   ```bash
   # Testar Supabase API
   # Testar Next.js
   # Testar NestJS
   ```

**Quer que eu crie scripts de setup automatizados ou ajude com algum passo específico?** 🚀

---

**Documentação criada:** Dezembro 2024  
**Versão:** 1.0.0  
**Baseado em:** Decisões do usuário + System Design proposto

