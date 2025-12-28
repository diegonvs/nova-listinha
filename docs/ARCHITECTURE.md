# Arquitetura Técnica - Shopping List App

## Visão Geral

Aplicação React/Next.js usando App Router com arquitetura client-side first. Atualmente não possui backend real, mas projetada para fácil integração futura.

## Estrutura de Componentes

### Hierarquia de Componentes
```
App (page.tsx)
├── LoginScreen
└── ShoppingListScreen (main container)
    ├── Header
    │   ├── SearchBar
    │   └── ProfileMenu
    │       ├── DarkModeToggle
    │       └── LogoutButton
    ├── ItemList
    │   └── ItemCard[]
    │       ├── Checkbox
    │       ├── ItemInfo
    │       ├── QuantityBadge
    │       └── DeleteButton
    ├── AddItemModal
    │   ├── NameInput
    │   ├── QuantityCounter
    │   └── CategorySelect
    ├── AnalyticsScreen
    │   ├── PeriodSelector
    │   ├── TopItemsChart
    │   ├── WeeklyPurchasesChart
    │   ├── CategoryDistribution
    │   └── MostActiveUser
    ├── CategoriesScreen
    │   └── CategoryCard[]
    └── BottomNavigation
```

## Gerenciamento de Estado

### Estado Local (useState)

#### App Level (`app/page.tsx`)
```tsx
const [isLoggedIn, setIsLoggedIn] = useState(false)
```

#### ShoppingListScreen Level
```tsx
// Navegação
const [currentScreen, setCurrentScreen] = useState<"list" | "analytics" | "categories">("list")

// UI State
const [searchQuery, setSearchQuery] = useState("")
const [isAddModalOpen, setIsAddModalOpen] = useState(false)
const [isProfileOpen, setIsProfileOpen] = useState(false)
const [isDarkMode, setIsDarkMode] = useState(false)
const [selectedCategory, setSelectedCategory] = useState<Category | null>(null)

// Data
const [items, setItems] = useState<ShoppingItem[]>([...mockData])
```

### Props Drilling Pattern

#### Exemplo: Lista → Categorias → Lista
```tsx
// ShoppingListScreen passa callback
<CategoriesScreen
  onSelectCategory={(category) => {
    setSelectedCategory(category)
    setCurrentScreen("list")
  }}
/>

// CategoriesScreen usa callback
<Card onClick={() => onSelectCategory(category)}>
```

## Fluxo de Dados

### Adição de Item
```
1. User clica botão "+" 
   → setIsAddModalOpen(true)

2. Modal abre com formulário
   → User preenche e submete

3. Modal chama onAdd(newItem)
   → handleAddItem recebe dados

4. handleAddItem atualiza estado
   → setItems([newItem, ...items])

5. Lista re-renderiza automaticamente
   → Modal fecha (setIsAddModalOpen(false))
```

### Filtro por Categoria
```
1. User navega para "Categorias"
   → setCurrentScreen("categories")

2. User clica em card de categoria
   → CategoriesScreen chama onSelectCategory(category)

3. Parent atualiza estado e volta
   → setSelectedCategory(category)
   → setCurrentScreen("list")

4. Lista filtra itens
   → filteredItems = items.filter(item => 
        !selectedCategory || item.category === selectedCategory
      )
```

### Toggle Dark Mode
```
1. User clica Moon/Sun icon
   → handleToggleDarkMode()

2. Estado atualiza
   → setIsDarkMode(!isDarkMode)

3. DOM atualiza
   → document.documentElement.classList.toggle("dark")

4. CSS variables mudam automaticamente
   → :root vs .dark no globals.css
```

## Padrões de Código

### Convenções de Nomenclatura

#### Componentes
- **PascalCase**: `ShoppingListScreen.tsx`
- **Prefixo descritivo**: `AddItemModal`, `AnalyticsScreen`

#### Funções Handler
```tsx
// Padrão: handle + Ação + Alvo (opcional)
const handleAddItem = (item) => { ... }
const handleDeleteItem = (id) => { ... }
const handleToggleItem = (id) => { ... }
const handleToggleDarkMode = () => { ... }
```

#### Estados
```tsx
// Booleanos: is/has/should prefix
const [isOpen, setIsOpen] = useState(false)
const [hasError, setHasError] = useState(false)

// Arrays: plural
const [items, setItems] = useState([])
const [users, setUsers] = useState([])

// Objetos: singular descritivo
const [selectedItem, setSelectedItem] = useState(null)
const [currentUser, setCurrentUser] = useState(null)
```

### Estrutura de Arquivos

#### Cada Componente
```tsx
"use client"  // Sempre no topo se usa hooks

import type React from "react"  // Tipos primeiro
import { useState } from "react"  // React hooks
import { Button } from "@/components/ui/button"  // UI components
import { Search } from "lucide-react"  // Icons

// Interfaces/Types
interface MyComponentProps {
  // ...
}

type MyType = "option1" | "option2"

// Constants
const SOME_CONSTANT = { ... }

// Component
export default function MyComponent({ props }: MyComponentProps) {
  // State
  const [state, setState] = useState(...)
  
  // Handlers
  const handleAction = () => { ... }
  
  // Effects (se necessário)
  useEffect(() => { ... }, [])
  
  // Early returns
  if (loading) return <Loading />
  
  // Render
  return (
    <div>
      {/* JSX */}
    </div>
  )
}
```

## Otimizações e Performance

### Práticas Atuais

#### Evitar Re-renders Desnecessários
```tsx
// ❌ Não fazer isso
<button onClick={() => handleDelete(item.id)}>

// ✅ Fazer isso
const handleDeleteClick = () => handleDelete(item.id)
<button onClick={handleDeleteClick}>
```

#### Filtered Arrays
```tsx
// Computa apenas quando dependências mudam
const filteredItems = items.filter(item => {
  const matchesSearch = item.name.toLowerCase().includes(searchQuery.toLowerCase())
  const matchesCategory = !selectedCategory || item.category === selectedCategory
  return matchesSearch && matchesCategory
})
```

### Oportunidades de Melhoria

#### useMemo para Computações Pesadas
```tsx
const categoryStats = useMemo(() => {
  return items.reduce((acc, item) => {
    acc[item.category] = (acc[item.category] || 0) + 1
    return acc
  }, {} as Record<Category, number>)
}, [items])
```

#### useCallback para Handlers Passados como Props
```tsx
const handleAddItem = useCallback((item: ShoppingItem) => {
  setItems(prev => [item, ...prev])
}, [])
```

#### React.memo para Componentes Pesados
```tsx
const ItemCard = React.memo(({ item, onToggle, onDelete }) => {
  return (
    // ... JSX
  )
})
```

## Integração com Backend

### Estrutura Recomendada

#### 1. Context Provider para Estado Global
```tsx
// contexts/ShoppingContext.tsx
export const ShoppingProvider = ({ children }) => {
  const [items, setItems] = useState([])
  const [user, setUser] = useState(null)
  
  // API calls
  const addItem = async (item) => {
    const response = await fetch('/api/items', {
      method: 'POST',
      body: JSON.stringify(item)
    })
    const newItem = await response.json()
    setItems(prev => [newItem, ...prev])
  }
  
  return (
    <ShoppingContext.Provider value={{ items, addItem, user }}>
      {children}
    </ShoppingContext.Provider>
  )
}
```

#### 2. Custom Hooks para Data Fetching
```tsx
// hooks/useItems.ts
export function useItems() {
  const [items, setItems] = useState([])
  const [loading, setLoading] = useState(true)
  
  useEffect(() => {
    fetch('/api/items')
      .then(res => res.json())
      .then(data => {
        setItems(data)
        setLoading(false)
      })
  }, [])
  
  return { items, loading }
}
```

#### 3. API Routes (Next.js)
```tsx
// app/api/items/route.ts
export async function GET(request: Request) {
  const items = await db.items.findMany()
  return Response.json(items)
}

export async function POST(request: Request) {
  const body = await request.json()
  const item = await db.items.create({ data: body })
  return Response.json(item)
}
```

### Estratégias de Sincronização

#### Optimistic Updates
```tsx
const handleToggleItem = async (id: string) => {
  // 1. Atualiza UI imediatamente
  setItems(items.map(item => 
    item.id === id ? { ...item, checked: !item.checked } : item
  ))
  
  // 2. Sincroniza com backend
  try {
    await fetch(`/api/items/${id}`, {
      method: 'PATCH',
      body: JSON.stringify({ checked: !item.checked })
    })
  } catch (error) {
    // 3. Reverte se falhar
    setItems(items.map(item => 
      item.id === id ? { ...item, checked: item.checked } : item
    ))
  }
}
```

#### Real-time com Supabase
```tsx
useEffect(() => {
  const channel = supabase
    .channel('shopping-items')
    .on('postgres_changes', 
      { event: '*', schema: 'public', table: 'shopping_items' },
      (payload) => {
        if (payload.eventType === 'INSERT') {
          setItems(prev => [payload.new, ...prev])
        }
        // ... outros eventos
      }
    )
    .subscribe()
  
  return () => {
    supabase.removeChannel(channel)
  }
}, [])
```

## Testes (Recomendações)

### Estrutura Sugerida
```
/__tests__
  /components
    login-screen.test.tsx
    shopping-list-screen.test.tsx
    add-item-modal.test.tsx
  /utils
    filters.test.ts
    calculations.test.ts
  /integration
    shopping-flow.test.tsx
```

### Exemplo de Teste
```tsx
// __tests__/components/add-item-modal.test.tsx
import { render, screen, fireEvent } from '@testing-library/react'
import AddItemModal from '@/components/add-item-modal'

describe('AddItemModal', () => {
  it('should call onAdd with correct data', () => {
    const mockOnAdd = jest.fn()
    render(<AddItemModal isOpen={true} onAdd={mockOnAdd} onClose={() => {}} />)
    
    fireEvent.change(screen.getByPlaceholderText(/nome/i), {
      target: { value: 'Arroz' }
    })
    fireEvent.click(screen.getByText(/adicionar/i))
    
    expect(mockOnAdd).toHaveBeenCalledWith(
      expect.objectContaining({ name: 'Arroz' })
    )
  })
})
```

## Segurança

### Considerações Atuais
- ❌ Sem autenticação real
- ❌ Sem validação de dados
- ❌ Sem proteção CSRF
- ❌ Sem rate limiting

### Recomendações para Produção
```tsx
// Validação com Zod
import { z } from 'zod'

const itemSchema = z.object({
  name: z.string().min(1).max(100),
  category: z.enum(["Alimentos", "Bebidas", "Limpeza", "Pessoal", "Outros"]),
  quantity: z.number().int().positive(),
})

// Uso
try {
  const validatedItem = itemSchema.parse(inputData)
  // Prosseguir com item validado
} catch (error) {
  // Mostrar erro de validação
}
```

### Row Level Security (Supabase)
```sql
-- Apenas membros da família podem ver itens
CREATE POLICY "Family members can view items"
  ON shopping_items FOR SELECT
  USING (
    family_id IN (
      SELECT family_id FROM family_members 
      WHERE user_id = auth.uid()
    )
  );
