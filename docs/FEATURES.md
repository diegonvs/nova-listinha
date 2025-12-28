# Funcionalidades - Shopping List App

## 1. Autenticação (Login)

### Localização
`components/login-screen.tsx`

### Funcionalidades
- Campos de email e password
- Botão "Entrar" com validação básica (HTML5)
- Links para "Criar conta" e "Esqueceu senha" (não implementados)
- **Status**: Mock simples, sem backend real

### Estado
```tsx
const [email, setEmail] = useState("")
const [password, setPassword] = useState("")
```

### Callback
```tsx
onLogin: () => void  // Callback para app/page.tsx
```

### Melhorias Futuras
- Integração com backend (Supabase Auth recomendado)
- Validação de formulário
- Mensagens de erro
- Recuperação de senha funcional
- Cadastro de novos usuários

---

## 2. Lista de Compras (Main Screen)

### Localização
`components/shopping-list-screen.tsx`

### Estrutura de Dados
```tsx
interface ShoppingItem {
  id: string              // Identificador único
  name: string            // Nome do produto
  category: Category      // Uma das 5 categorias
  quantity: number        // Quantidade a comprar
  checked: boolean        // Item já comprado?
  addedBy: string         // Nome do usuário
  addedByAvatar?: string  // URL do avatar (opcional)
}

type Category = "Alimentos" | "Bebidas" | "Limpeza" | "Pessoal" | "Outros"
```

### Funcionalidades Principais

#### 2.1 Adicionar Item
- Modal acionado pelo botão "+" no header
- Campos: nome, quantidade (contador), categoria (dropdown)
- Adiciona item no topo da lista
- **Componente**: `add-item-modal.tsx`

#### 2.2 Marcar Item como Comprado
- Checkbox grande (44x44px) em cada item
- Checked: background verde, item com opacity reduzida, texto riscado
- Unchecked: borda verde, background transparente

#### 2.3 Deletar Item Individual
- Botão de lixeira em cada item
- Remove imediatamente sem confirmação

#### 2.4 Deletar Itens Selecionados (Batch)
- Botão flutuante aparece quando ≥ 1 item está checked
- Mostra contador: "Remover Selecionados (N)"
- Remove todos os itens marcados de uma vez

#### 2.5 Busca
- Input no header com ícone de lupa
- Filtra em tempo real pelo nome do item
- Case-insensitive

#### 2.6 Filtro por Categoria
- Acionado ao clicar em um card na tela "Categorias"
- Badge aparece no header mostrando categoria ativa
- Botão "Limpar filtro" para resetar

### Estado Principal
```tsx
const [items, setItems] = useState<ShoppingItem[]>([...])
const [searchQuery, setSearchQuery] = useState("")
const [selectedCategory, setSelectedCategory] = useState<Category | null>(null)
```

### Dados Mock
3 itens pré-carregados:
- Leite Integral (Bebidas, 2x) - Maria
- Pão Francês (Alimentos, 1x, checked) - João  
- Detergente (Limpeza, 3x) - Ana

---

## 3. Modal Adicionar Item

### Localização
`components/add-item-modal.tsx`

### Componentes UI
- **Nome**: Input text com placeholder
- **Quantidade**: Contador com botões -/+ (mínimo 1)
- **Categoria**: Select dropdown com círculos coloridos
- **Ações**: Cancelar (ghost) | Adicionar (primary)

### Comportamento
- Overlay com backdrop semi-transparente
- Clicar fora do modal = fecha
- Botão X = fecha
- Submit sem nome = não adiciona
- Reset dos campos ao fechar

### Animações
```tsx
className="animate-in fade-in duration-200"           // Overlay
className="animate-in zoom-in-95 duration-200"       // Card
```

---

## 4. Analytics

### Localização
`components/analytics-screen.tsx`

### Funcionalidades

#### 4.1 Seletor de Período
- Tabs: Semana | Mês | Ano
- Estado: `const [period, setPeriod] = useState<"week" | "month" | "year">("week")`
- **Status**: Visual only, não altera dados ainda

#### 4.2 Top 5 Itens
- Lista ordenada dos itens mais frequentes
- Barra de progresso proporcional
- Mostra número de vezes que aparece
- **Cálculo**: Conta repetições de `item.name` no array

#### 4.3 Compras da Semana
- Gráfico de barras vertical
- 7 colunas (Seg-Dom)
- Dados mock: valores fixos para demonstração
- Altura proporcional ao maior valor

#### 4.4 Distribuição por Categoria
- Lista de categorias com percentuais
- Barra de progresso horizontal
- Mostra % e quantidade absoluta
- **Cálculo**: `(count / totalItems) * 100`

#### 4.5 Usuário Mais Ativo
- Card destacado com avatar grande
- Mostra nome e quantidade de itens
- **Status**: Dados mock (sempre "Maria, 15 itens")

### Melhorias Futuras
- Integrar seletor de período com dados reais
- Gráficos mais complexos (line charts, pie charts)
- Filtros adicionais (categoria, usuário)
- Comparação entre períodos
- Exportar relatórios

---

## 5. Categorias

### Localização
`components/categories-screen.tsx`

### Funcionalidades

#### 5.1 Listar Categorias
- Cards com círculo colorido + nome + contador
- Mostra quantos itens existem em cada categoria
- **Cálculo**: Reduz array de items contando por categoria

#### 5.2 Filtrar Lista por Categoria
- Ao clicar em um card:
  1. Define `selectedCategory` no parent
  2. Volta para tela "Lista"
  3. Lista mostra apenas itens daquela categoria
  4. Badge de filtro aparece no header

#### 5.3 Botão Adicionar Categoria
- Floating action button (FAB) no canto inferior direito
- **Status**: Não implementado, apenas visual

#### 5.4 Editar Categoria
- Botão de lápis em cada card
- **Status**: Não implementado, apenas visual

### Categorias Fixas
```tsx
const categoryColors: Record<Category, string> = {
  "Alimentos": "#FF6B6B",
  "Bebidas": "#4ECDC4",
  "Limpeza": "#45B7D1",
  "Pessoal": "#FFA07A",
  "Outros": "#95E1D3"
}
```

### Melhorias Futuras
- Adicionar novas categorias dinamicamente
- Editar nome e cor de categorias
- Deletar categorias (com migração de itens)
- Reordenar categorias
- Categorias personalizadas por família

---

## 6. Navegação e UI Global

### 6.1 Bottom Navigation
**Posição**: Fixo no rodapé (todas as telas exceto login)

**Tabs**:
- 📋 Lista (ícone de clipboard)
- 📊 Analytics (ícone de barras)
- 🏷️ Categorias (ícone de tag)

**Comportamento**:
- Persiste em todas as telas
- Tab ativa: `text-primary`
- Tabs inativas: `text-muted-foreground`
- Transição suave de cor

### 6.2 Header com Perfil
**Componentes**:
- Título da tela
- Avatar do usuário (canto direito)

**Menu de Perfil** (dropdown):
- 🌙/☀️ Toggle Dark Mode
- 🚪 Sair (com confirmação)

**Comportamento Dark Mode**:
```tsx
const handleToggleDarkMode = () => {
  setIsDarkMode(!isDarkMode)
  document.documentElement.classList.toggle("dark")
}
```

### 6.3 Floating Action Buttons (FAB)
- **Adicionar item**: Botão "+" no header da lista
- **Remover selecionados**: Aparece quando items.some(i => i.checked)
- **Adicionar categoria**: Botão "+" na tela de categorias

---

## 7. Estados e Persistência

### Estado Atual (Local State)
Toda aplicação usa `useState` do React. **Dados são perdidos ao recarregar.**

### Recomendações para Backend

#### Opção 1: Supabase (Recomendado)
```sql
-- Tabela de usuários (usa Supabase Auth)
-- Tabela de items
CREATE TABLE shopping_items (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  category TEXT NOT NULL,
  quantity INTEGER DEFAULT 1,
  checked BOOLEAN DEFAULT FALSE,
  added_by UUID REFERENCES auth.users(id),
  family_id UUID NOT NULL,
  created_at TIMESTAMP DEFAULT NOW()
);

-- Tabela de famílias
CREATE TABLE families (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL
);

-- Tabela de membros
CREATE TABLE family_members (
  family_id UUID REFERENCES families(id),
  user_id UUID REFERENCES auth.users(id),
  role TEXT DEFAULT 'member'
);
```

#### Opção 2: API Routes + Database
- Next.js API Routes em `/app/api/`
- Endpoints: GET/POST/PUT/DELETE para items
- PostgreSQL (Neon) ou MongoDB

### Sincronização em Tempo Real
Para colaboração familiar, considerar:
- Supabase Realtime
- WebSockets
- Polling (menos eficiente)

---

## 8. Integrações Futuras

### Prioridade Alta
- ✅ **Backend/Database**: Persistência de dados
- ✅ **Autenticação real**: Supabase Auth ou NextAuth
- ✅ **Multi-família**: Suporte para várias famílias

### Prioridade Média
- 📱 **PWA**: Instalável no smartphone
- 🔔 **Notificações**: "João adicionou Leite na lista"
- 📊 **Analytics avançado**: Gráficos reais com dados históricos

### Prioridade Baixa
- 🛒 **Preços**: Adicionar preços estimados
- 🧾 **Recibos**: Scanear nota fiscal
- 🤖 **IA**: Sugestões baseadas em padrões
- 📍 **Geolocalização**: Lembrete ao passar perto do mercado
