# Guia de Desenvolvimento - Shopping List App

Este documento serve como referência para LLMs e desenvolvedores continuarem o desenvolvimento da aplicação.

## Quick Start

### Instalação
```bash
# Clone o projeto
git clone [repository-url]

# Instale dependências
npm install

# Execute em desenvolvimento
npm run dev

# Acesse
http://localhost:3000
```

### Estrutura de Pastas
```
shopping-list-app/
├── app/
│   ├── page.tsx              # Entry point
│   ├── layout.tsx            # Root layout
│   └── globals.css           # Global styles
├── components/
│   ├── login-screen.tsx
│   ├── shopping-list-screen.tsx
│   ├── add-item-modal.tsx
│   ├── analytics-screen.tsx
│   ├── categories-screen.tsx
│   └── ui/                   # shadcn/ui components
├── docs/                     # Esta documentação
└── public/                   # Assets estáticos
```

## Modificações Comuns

### 1. Adicionar Novo Campo ao Item

#### Passo 1: Atualizar Interface
```tsx
// components/shopping-list-screen.tsx
interface ShoppingItem {
  id: string
  name: string
  category: Category
  quantity: number
  checked: boolean
  addedBy: string
  addedByAvatar?: string
  // ADICIONAR AQUI
  price?: number  // Novo campo
  notes?: string  // Novo campo
}
```

#### Passo 2: Atualizar Modal
```tsx
// components/add-item-modal.tsx
export default function AddItemModal({ isOpen, onClose, onAdd }) {
  const [name, setName] = useState("")
  const [price, setPrice] = useState(0)  // ADICIONAR
  
  const handleSubmit = (e) => {
    e.preventDefault()
    onAdd({ 
      name, 
      category, 
      quantity,
      price  // INCLUIR no objeto
    })
  }
  
  // Adicionar input no JSX
  return (
    <div>
      {/* ... campos existentes ... */}
      <Input
        type="number"
        placeholder="Preço (opcional)"
        value={price}
        onChange={(e) => setPrice(Number(e.target.value))}
      />
    </div>
  )
}
```

#### Passo 3: Exibir na Lista
```tsx
// components/shopping-list-screen.tsx
<div className="flex items-center gap-2 mt-1">
  <Badge>{item.category}</Badge>
  {item.price && (
    <span className="text-sm text-muted-foreground">
      R$ {item.price.toFixed(2)}
    </span>
  )}
</div>
```

### 2. Adicionar Nova Tela

#### Passo 1: Criar Componente
```tsx
// components/settings-screen.tsx
"use client"

import { ArrowLeft } from "lucide-react"

interface SettingsScreenProps {
  onBack: () => void
}

export default function SettingsScreen({ onBack }: SettingsScreenProps) {
  return (
    <div className="min-h-screen bg-background">
      <header className="sticky top-0 bg-card border-b border-border z-10 px-4 py-4">
        <div className="flex items-center gap-3">
          <button onClick={onBack} className="ripple rounded-full">
            <ArrowLeft className="w-6 h-6" />
          </button>
          <h1 className="text-2xl font-bold">Configurações</h1>
        </div>
      </header>
      
      <div className="p-4">
        {/* Conteúdo */}
      </div>
    </div>
  )
}
```

#### Passo 2: Adicionar ao Container Principal
```tsx
// components/shopping-list-screen.tsx
const [currentScreen, setCurrentScreen] = useState<
  "list" | "analytics" | "categories" | "settings"  // ADICIONAR
>("list")

// No render
if (currentScreen === "settings") {
  return (
    <>
      <SettingsScreen onBack={() => setCurrentScreen("list")} />
      {renderBottomNav()}
    </>
  )
}
```

#### Passo 3: Adicionar na Bottom Nav (opcional)
```tsx
// renderBottomNav()
<button
  onClick={() => setCurrentScreen("settings")}
  className={`flex flex-col items-center gap-1 ${
    currentScreen === "settings" ? "text-primary" : "text-muted-foreground"
  }`}
>
  <Settings className="w-6 h-6" />
  <span className="text-xs font-medium">Config</span>
</button>
```

### 3. Customizar Categorias

#### Permitir Adicionar Categorias Dinâmicas
```tsx
// Criar novo type dinâmico
type Category = string  // Em vez de union type fixa

// State para categorias customizadas
const [categories, setCategories] = useState<
  { name: string; color: string }[]
>([
  { name: "Alimentos", color: "#FF6B6B" },
  { name: "Bebidas", color: "#4ECDC4" },
  // ...
])

// Função para adicionar categoria
const handleAddCategory = (name: string, color: string) => {
  setCategories(prev => [...prev, { name, color }])
}

// Usar no Select
<SelectContent>
  {categories.map(cat => (
    <SelectItem key={cat.name} value={cat.name}>
      <div className="flex items-center gap-3">
        <div 
          className="w-4 h-4 rounded-full" 
          style={{ backgroundColor: cat.color }}
        />
        {cat.name}
      </div>
    </SelectItem>
  ))}
</SelectContent>
```

### 4. Integrar com Supabase

#### Passo 1: Instalar Dependências
```bash
npm install @supabase/supabase-js @supabase/ssr
```

#### Passo 2: Configurar Cliente
```tsx
// lib/supabase.ts
import { createClient } from '@supabase/supabase-js'

export const supabase = createClient(
  process.env.NEXT_PUBLIC_SUPABASE_URL!,
  process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!
)
```

#### Passo 3: Criar Tabelas
```sql
-- No Supabase SQL Editor
CREATE TABLE shopping_items (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  category TEXT NOT NULL,
  quantity INTEGER DEFAULT 1,
  checked BOOLEAN DEFAULT FALSE,
  added_by UUID REFERENCES auth.users(id),
  family_id UUID NOT NULL,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

-- Índices
CREATE INDEX idx_family_items ON shopping_items(family_id);
CREATE INDEX idx_checked ON shopping_items(checked);
```

#### Passo 4: Substituir useState por Supabase
```tsx
// components/shopping-list-screen.tsx
import { supabase } from '@/lib/supabase'
import { useEffect } from 'react'

export default function ShoppingListScreen() {
  const [items, setItems] = useState<ShoppingItem[]>([])
  const [loading, setLoading] = useState(true)
  
  // Carregar items do Supabase
  useEffect(() => {
    async function loadItems() {
      const { data, error } = await supabase
        .from('shopping_items')
        .select('*')
        .order('created_at', { ascending: false })
      
      if (data) setItems(data)
      setLoading(false)
    }
    
    loadItems()
    
    // Realtime subscription
    const channel = supabase
      .channel('shopping-items')
      .on('postgres_changes', 
        { event: '*', schema: 'public', table: 'shopping_items' },
        (payload) => {
          if (payload.eventType === 'INSERT') {
            setItems(prev => [payload.new as ShoppingItem, ...prev])
          } else if (payload.eventType === 'DELETE') {
            setItems(prev => prev.filter(item => item.id !== payload.old.id))
          } else if (payload.eventType === 'UPDATE') {
            setItems(prev => prev.map(item => 
              item.id === payload.new.id ? payload.new as ShoppingItem : item
            ))
          }
        }
      )
      .subscribe()
    
    return () => {
      supabase.removeChannel(channel)
    }
  }, [])
  
  // Adicionar item
  const handleAddItem = async (item: Omit<ShoppingItem, "id">) => {
    const { data, error } = await supabase
      .from('shopping_items')
      .insert([item])
      .select()
      .single()
    
    if (data) {
      // Realtime vai atualizar automaticamente
    }
  }
  
  // Toggle checked
  const handleToggleItem = async (id: string) => {
    const item = items.find(i => i.id === id)
    const { error } = await supabase
      .from('shopping_items')
      .update({ checked: !item?.checked })
      .eq('id', id)
  }
  
  // Deletar
  const handleDeleteItem = async (id: string) => {
    const { error } = await supabase
      .from('shopping_items')
      .delete()
      .eq('id', id)
  }
}
```

### 5. Adicionar Autenticação

#### Com Supabase Auth
```tsx
// app/page.tsx
"use client"

import { useState, useEffect } from "react"
import { supabase } from "@/lib/supabase"
import type { User } from "@supabase/supabase-js"

export default function Home() {
  const [user, setUser] = useState<User | null>(null)
  
  useEffect(() => {
    // Check session
    supabase.auth.getSession().then(({ data: { session } }) => {
      setUser(session?.user ?? null)
    })
    
    // Listen to auth changes
    const { data: { subscription } } = supabase.auth.onAuthStateChange(
      (_event, session) => {
        setUser(session?.user ?? null)
      }
    )
    
    return () => subscription.unsubscribe()
  }, [])
  
  return (
    <main>
      {!user ? (
        <LoginScreen />
      ) : (
        <ShoppingListScreen user={user} />
      )}
    </main>
  )
}
```

```tsx
// components/login-screen.tsx (atualizar)
const handleLogin = async (e: React.FormEvent) => {
  e.preventDefault()
  
  const { data, error } = await supabase.auth.signInWithPassword({
    email,
    password
  })
  
  if (error) {
    alert(error.message)
  }
}

const handleSignUp = async () => {
  const { data, error } = await supabase.auth.signUp({
    email,
    password
  })
  
  if (error) {
    alert(error.message)
  } else {
    alert("Verifique seu email para confirmar o cadastro!")
  }
}
```

## Debugging

### Console Logs Úteis
```tsx
// Ver estado atual
console.log("[v0] Items:", items)
console.log("[v0] Filtered items:", filteredItems)
console.log("[v0] Selected category:", selectedCategory)

// Ver eventos
const handleAddItem = (item) => {
  console.log("[v0] Adding item:", item)
  setItems([item, ...items])
}

// Ver re-renders
useEffect(() => {
  console.log("[v0] Component rendered, items count:", items.length)
}, [items])
```

### React DevTools
1. Instalar extensão no Chrome/Firefox
2. Inspecionar componentes
3. Ver props e state em tempo real
4. Editar valores para testar

### Erros Comuns

#### "Cannot read property of undefined"
```tsx
// ❌ Problema
const item = items.find(i => i.id === id)
console.log(item.name)  // item pode ser undefined

// ✅ Solução
const item = items.find(i => i.id === id)
if (item) {
  console.log(item.name)
}

// Ou usar optional chaining
console.log(item?.name)
```

#### "Too many re-renders"
```tsx
// ❌ Problema
<button onClick={setIsOpen(true)}>  // Executa imediatamente

// ✅ Solução
<button onClick={() => setIsOpen(true)}>  // Arrow function
```

#### "Hydration mismatch"
```tsx
// ❌ Problema (servidor ≠ cliente)
<div>{new Date().toLocaleString()}</div>

// ✅ Solução
const [mounted, setMounted] = useState(false)
useEffect(() => setMounted(true), [])

if (!mounted) return null
return <div>{new Date().toLocaleString()}</div>
```

## Deploy

### Vercel (Recomendado)
```bash
# Instalar CLI
npm i -g vercel

# Deploy
vercel

# Produção
vercel --prod
```

### Variáveis de Ambiente
```bash
# .env.local (NÃO commitar)
NEXT_PUBLIC_SUPABASE_URL=your_url
NEXT_PUBLIC_SUPABASE_ANON_KEY=your_key
```

No Vercel Dashboard:
1. Settings → Environment Variables
2. Adicionar cada variável
3. Redeploy

## Próximos Passos Sugeridos

### Curto Prazo (1-2 semanas)
1. ✅ Integrar Supabase para persistência
2. ✅ Implementar autenticação real
3. ✅ Adicionar sistema de famílias
4. ✅ Toast notifications para feedback
5. ✅ Loading states e skeletons

### Médio Prazo (1-2 meses)
1. 📱 Transformar em PWA (instalável)
2. 🔔 Push notifications
3. 📊 Analytics reais com dados históricos
4. 💰 Sistema de preços e orçamento
5. 🤝 Convites para família via email

### Longo Prazo (3+ meses)
1. 🧾 Scanner de nota fiscal
2. 🤖 Sugestões via IA
3. 📍 Geolocalização e lembretes
4. 🔄 Histórico de compras
5. 📈 Relatórios e exportação

## Recursos Adicionais

### Documentações
- [Next.js Docs](https://nextjs.org/docs)
- [Tailwind CSS](https://tailwindcss.com/docs)
- [shadcn/ui](https://ui.shadcn.com)
- [Supabase Docs](https://supabase.com/docs)
- [Lucide Icons](https://lucide.dev)

### Tutoriais Relevantes
- [Next.js + Supabase Authentication](https://supabase.com/docs/guides/auth/auth-helpers/nextjs)
- [Real-time Subscriptions](https://supabase.com/docs/guides/realtime)
- [PWA with Next.js](https://ducanh-next-pwa.vercel.app)

### Comunidade
- [Supabase Discord](https://discord.supabase.com)
- [Next.js Discord](https://nextjs.org/discord)
- [v0.dev Community](https://v0.dev)
