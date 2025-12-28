# 🚀 Guia de Início Rápido - Nova Listinha

## ✅ O Que Já Foi Decidido

Baseado nas suas decisões, aqui está o resumo da arquitetura:

1. **Monorepo Híbrido**: Next.js (frontend) + NestJS (backend)
2. **Database**: Supabase self-hosted (PostgreSQL + Auth + Realtime)
3. **Deploy**: Self-hosting no seu servidor caseiro
4. **Features MVP**: 
   - Auth real
   - CRUD de items com price, notes, is_urgent
   - Sistema de família simples
   - Analytics com dados reais
   - Dark mode persistente
   - Purchase history

---

## 📁 O Que Foi Criado

```
✅ supabase/migrations/001_initial_schema.sql  - Schema completo do banco
✅ supabase/docker/docker-compose.yml          - Supabase self-hosted config
✅ supabase/docker/env.example                 - Variáveis de ambiente
✅ ARCHITECTURE.md                             - Documentação arquitetural
✅ AGENTS.md                                   - Guia para agentes/LLMs
```

---

## 🎯 Próximos Passos Práticos

### Passo 1: Configurar Supabase Self-hosted (30 min)

```bash
# 1. Navegar para pasta do Supabase
cd ~/code/nova-listinha/supabase/docker

# 2. Copiar env example
cp env.example .env

# 3. Gerar secrets seguros
echo "JWT_SECRET=$(openssl rand -base64 32)" >> .env
echo "SECRET_KEY_BASE=$(openssl rand -base64 32)" >> .env  
echo "POSTGRES_PASSWORD=$(openssl rand -base64 20)" >> .env

# 4. IMPORTANTE: Editar .env e substituir:
#    - localhost pelo IP do seu servidor (ex: 192.168.1.100)
#    - SUPABASE_PUBLIC_URL=http://192.168.1.100:8000
#    - SITE_URL=http://192.168.1.100:3000
nano .env

# 5. Baixar arquivos necessários do Supabase oficial
# (kong.yml, migrations, etc)
git clone --depth 1 https://github.com/supabase/supabase /tmp/supabase
cp -r /tmp/supabase/docker/volumes ./

# 6. Iniciar Supabase
docker compose up -d

# 7. Verificar se tudo subiu
docker compose ps

# Deve mostrar:
# ✅ supabase-db
# ✅ supabase-auth
# ✅ supabase-rest
# ✅ supabase-realtime
# ✅ supabase-storage
# ✅ supabase-kong
# ✅ supabase-studio
```

### Passo 2: Acessar Supabase Studio (Dashboard)

```bash
# Abrir no navegador:
http://localhost:3001
# ou
http://192.168.1.100:3001

# Login: não precisa (auto-login local)
```

### Passo 3: Rodar Migration (Criar Tabelas)

**Opção A: Via Supabase Studio (Recomendado)**
1. Acessar http://localhost:3001
2. Ir em **SQL Editor**
3. Copiar todo conteúdo de `supabase/migrations/001_initial_schema.sql`
4. Colar e clicar em **Run**
5. ✅ Deve criar todas as tabelas

**Opção B: Via terminal**
```bash
docker exec -i supabase-db psql -U postgres < ~/code/nova-listinha/supabase/migrations/001_initial_schema.sql
```

### Passo 4: Gerar JWT Keys

As keys ANON_KEY e SERVICE_ROLE_KEY precisam ser geradas com seu JWT_SECRET.

**Método 1: Via jwt.io (Manual)**
1. Acessar https://jwt.io
2. Usar HS256
3. Payload para ANON_KEY:
```json
{
  "iss": "supabase",
  "ref": "nova-listinha",
  "role": "anon",
  "iat": 1616199274,
  "exp": 1931775274
}
```
4. Payload para SERVICE_ROLE_KEY:
```json
{
  "iss": "supabase",
  "ref": "nova-listinha",
  "role": "service_role",
  "iat": 1616199274,
  "exp": 1931775274
}
```
5. Colar seu JWT_SECRET na seção "Verify Signature"
6. Copiar os JWTs gerados e atualizar `.env`

**Método 2: Via Script Node (Rápido)**
```javascript
// generate-keys.js
const jwt = require('jsonwebtoken');

const secret = 'SEU_JWT_SECRET_AQUI'; // do .env

const anon = jwt.sign({
  iss: 'supabase',
  ref: 'nova-listinha',
  role: 'anon',
  iat: Math.floor(Date.now() / 1000),
  exp: Math.floor(Date.now() / 1000) + (10 * 365 * 24 * 60 * 60) // 10 anos
}, secret);

const service = jwt.sign({
  iss: 'supabase',
  ref: 'nova-listinha',
  role: 'service_role',
  iat: Math.floor(Date.now() / 1000),
  exp: Math.floor(Date.now() / 1000) + (10 * 365 * 24 * 60 * 60)
}, secret);

console.log('ANON_KEY:', anon);
console.log('SERVICE_ROLE_KEY:', service);
```

```bash
node generate-keys.js
```

### Passo 5: Atualizar .env com as Keys

```bash
cd ~/code/nova-listinha/supabase/docker
nano .env

# Atualizar:
ANON_KEY=eyJhbGc... (gerado acima)
SERVICE_ROLE_KEY=eyJhbGc... (gerado acima)
```

### Passo 6: Reiniciar Supabase

```bash
docker compose restart
```

---

## 🧪 Testar se Está Funcionando

### Teste 1: API REST

```bash
# Deve retornar JSON vazio [] (tabela vazia)
curl http://localhost:8000/rest/v1/shopping_items \
  -H "apikey: SEU_ANON_KEY" \
  -H "Authorization: Bearer SEU_ANON_KEY"
```

### Teste 2: Criar Usuário

```bash
# Via Supabase Studio:
# 1. Ir em Authentication > Users
# 2. Add user > Email
# 3. Email: teste@example.com
# 4. Password: senha123
# 5. Auto Confirm: ON
# 6. Create user
```

### Teste 3: Inserir Dado de Teste

```bash
# Via SQL Editor no Studio:
INSERT INTO families (name) VALUES ('Família Teste');

INSERT INTO categories (name, color, icon, is_default) 
VALUES ('Teste', '#FF0000', '🧪', false);

# Verificar:
SELECT * FROM families;
SELECT * FROM categories;
```

---

## 🏗️ Configurar Monorepo (Após Supabase Funcionar)

### Estrutura Atual vs. Futura

**Você tem agora:**
```
nova-listinha/
├── app/                 # Next.js pages
├── components/          # React components
├── lib/                 # Utils
└── package.json
```

**Vamos transformar em:**
```
nova-listinha/
├── apps/
│   ├── web/            # Mover tudo do Next.js aqui
│   └── api/            # Criar NestJS aqui
├── packages/           # Código compartilhado
├── supabase/           # ✅ Já criado
└── package.json        # Root workspace
```

### Passo 1: Criar Workspace Root

```bash
cd ~/code/nova-listinha

# Backup do package.json atual
cp package.json package.json.backup

# Criar novo package.json root
cat > package.json << 'EOF'
{
  "name": "nova-listinha-monorepo",
  "version": "1.0.0",
  "private": true,
  "workspaces": [
    "apps/*",
    "packages/*"
  ],
  "scripts": {
    "dev": "turbo run dev",
    "dev:web": "npm run dev --workspace=@nova-listinha/web",
    "dev:api": "npm run dev --workspace=@nova-listinha/api",
    "build": "turbo run build",
    "lint": "turbo run lint"
  },
  "devDependencies": {
    "turbo": "^1.11.0"
  }
}
EOF

# Instalar turbo
npm install
```

### Passo 2: Reorganizar Next.js

```bash
# Criar diretório apps/web
mkdir -p apps/web

# Mover tudo para apps/web
mv app apps/web/
mv components apps/web/
mv lib apps/web/
mv public apps/web/
mv next.config.ts apps/web/
mv tailwind.config.ts apps/web/
mv postcss.config.mjs apps/web/
mv tsconfig.json apps/web/

# Mover package.json para apps/web e ajustar
mv package.json.backup apps/web/package.json

# Editar apps/web/package.json e adicionar:
# {
#   "name": "@nova-listinha/web",
#   ...
# }
```

### Passo 3: Criar NestJS Backend

```bash
# Instalar Nest CLI
npm install -g @nestjs/cli

# Criar app NestJS
cd apps/
nest new api

# Quando perguntar package manager: npm

# Voltar pra raiz
cd ..

# Editar apps/api/package.json e adicionar:
# {
#   "name": "@nova-listinha/api",
#   ...
# }
```

### Passo 4: Configurar Supabase Client no Next.js

```bash
# Instalar Supabase no Next.js
cd apps/web
npm install @supabase/supabase-js @supabase/ssr

# Criar lib/supabase/client.ts
mkdir -p lib/supabase
```

**apps/web/lib/supabase/client.ts:**
```typescript
import { createBrowserClient } from '@supabase/ssr'

export const createClient = () =>
  createBrowserClient(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!
  )
```

**apps/web/lib/supabase/server.ts:**
```typescript
import { createServerClient } from '@supabase/ssr'
import { cookies } from 'next/headers'

export const createClient = () => {
  const cookieStore = cookies()

  return createServerClient(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!,
    {
      cookies: {
        get(name: string) {
          return cookieStore.get(name)?.value
        },
      },
    }
  )
}
```

**apps/web/.env.local:**
```bash
NEXT_PUBLIC_SUPABASE_URL=http://192.168.1.100:8000
NEXT_PUBLIC_SUPABASE_ANON_KEY=seu-anon-key-aqui
NEXT_PUBLIC_API_URL=http://localhost:4000
```

### Passo 5: Configurar NestJS com Supabase

```bash
cd apps/api
npm install @supabase/supabase-js
```

**apps/api/src/database/supabase.service.ts:**
```typescript
import { Injectable } from '@nestjs/common';
import { createClient, SupabaseClient } from '@supabase/supabase-js';

@Injectable()
export class SupabaseService {
  private supabase: SupabaseClient;

  constructor() {
    this.supabase = createClient(
      process.env.SUPABASE_URL,
      process.env.SUPABASE_SERVICE_KEY,
    );
  }

  getClient(): SupabaseClient {
    return this.supabase;
  }
}
```

**apps/api/.env:**
```bash
SUPABASE_URL=http://192.168.1.100:8000
SUPABASE_SERVICE_KEY=seu-service-key-aqui
JWT_SECRET=mesmo-jwt-secret-do-supabase
PORT=4000
```

---

## ✅ Checklist de Conclusão

Após seguir todos os passos, você deve ter:

- [ ] Supabase rodando: http://localhost:3001
- [ ] PostgreSQL com todas as tabelas criadas
- [ ] JWT keys geradas e configuradas
- [ ] Monorepo configurado com workspaces
- [ ] Next.js em `apps/web` conectado ao Supabase
- [ ] NestJS em `apps/api` conectado ao Supabase
- [ ] Consegue rodar `npm run dev:web` e `npm run dev:api`

---

## 🆘 Troubleshooting

### Supabase não inicia

```bash
# Ver logs
docker compose -f supabase/docker/docker-compose.yml logs

# Verificar portas em uso
sudo lsof -i :5432  # PostgreSQL
sudo lsof -i :8000  # Kong

# Limpar tudo e começar de novo
docker compose down -v
docker compose up -d
```

### Erro de conexão no Supabase

```bash
# Verificar se PostgreSQL está aceitando conexões
docker exec supabase-db psql -U postgres -c "SELECT 1"

# Deve retornar: 1
```

### JWT inválido

- Verificar se JWT_SECRET é o mesmo em `.env` e ao gerar as keys
- Regenerar ANON_KEY e SERVICE_ROLE_KEY com o secret correto

---

## 📞 Próximo Passo

Depois que tudo estiver funcionando, podemos:

1. **Implementar Auth real** (trocar mock por Supabase Auth)
2. **Criar endpoints NestJS** para Items, Categories, Analytics
3. **Integrar Realtime** no frontend para sync automático
4. **Adicionar campos novos** (price, notes, is_urgent)

**Quer que eu continue com algum desses?** 🚀

