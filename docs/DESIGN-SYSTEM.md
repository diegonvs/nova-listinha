# Sistema de Design - Shopping List App

## Paleta de Cores

### Cores Primárias
- **Primary (Verde)**: `#4CAF50` - Ações principais, confirmações
- **Secondary (Azul)**: `#2196F3` - Ações secundárias, informações
- **Accent (Laranja)**: `#FF9800` - Destaques, alertas importantes
- **Destructive (Vermelho)**: `#F44336` - Exclusões, ações destrutivas

### Cores de Categorias
- **Alimentos**: `#FF6B6B` (Vermelho claro)
- **Bebidas**: `#4ECDC4` (Teal/Turquesa)
- **Limpeza**: `#45B7D1` (Azul claro)
- **Pessoal**: `#FFA07A` (Salmão)
- **Outros**: `#95E1D3` (Menta)

### Cores Neutras
- **Background (Light)**: `#FFFFFF`
- **Background (Dark)**: `#121212`
- **Card (Light)**: `#FFFFFF`
- **Card (Dark)**: `#1E1E1E`
- **Muted (Light)**: `#F5F5F5`
- **Muted (Dark)**: `#2C2C2C`
- **Border (Light)**: `#E0E0E0`
- **Border (Dark)**: `#333333`

## Tipografia

### Hierarquia de Texto
- **H1 (Page Title)**: `text-2xl font-bold` (24px)
- **H2 (Section Title)**: `text-xl font-bold` (20px)
- **H3 (Card Title)**: `text-lg font-bold` (18px)
- **Body**: `text-base` (16px)
- **Small**: `text-sm` (14px)
- **Extra Small**: `text-xs` (12px)

### Pesos
- **Bold**: Títulos e destaques importantes
- **Semibold**: Botões e labels de ação
- **Medium**: Subtítulos e metadados
- **Normal**: Corpo de texto

## Espaçamento

### Sistema de Espaçamento Base
- Mínimo de **16px** entre elementos principais
- Padding interno de cards: **16px** (p-4) ou **24px** (p-6)
- Gap entre elementos de lista: **12px** (gap-3)
- Gap entre seções: **16px** (gap-4)

### Áreas de Toque
- **Botões**: Mínimo 44x44px (h-11 w-11 ou equivalente)
- **Checkboxes**: 44x44px (w-11 h-11)
- **Ícones de ação**: 44x44px área de toque
- **Campos de input**: Altura mínima 56px (h-14)

## Componentes UI

### Botões
```tsx
// Primário
<Button className="ripple">Adicionar</Button>

// Secundário
<Button variant="secondary" className="ripple">Cancelar</Button>

// Destrutivo
<Button variant="destructive" className="ripple">Deletar</Button>

// Ghost (transparente)
<Button variant="ghost" className="ripple">Fechar</Button>
```

### Cards
```tsx
<Card className="p-6">
  {/* Conteúdo do card */}
</Card>
```

### Badges (Categorias)
```tsx
<Badge className={categoryColors[category]}>
  {category}
</Badge>
```

### Inputs
```tsx
<Input 
  className="h-14 text-base" 
  placeholder="Buscar itens..."
/>
```

## Animações

### Transições Padrão
- **Duração**: 300ms (ou `transition-all` do Tailwind)
- **Easing**: Padrão do Tailwind (ease-in-out)
- **Propriedades**: background, opacity, transform, shadow

### Efeito Ripple
```css
/* Aplicado via classe .ripple */
@keyframes ripple {
  to {
    transform: scale(4);
    opacity: 0;
  }
}
```

Uso: Adicionar classe `ripple` em botões e elementos interativos

### Animações de Entrada
```tsx
// Modal/Dialog
className="animate-in fade-in zoom-in-95 duration-200"

// Slide-in (bottom sheets)
className="animate-in slide-in-from-bottom duration-300"
```

## Layout

### Estrutura Mobile-First
```tsx
// Container principal
<div className="min-h-screen bg-background flex flex-col">
  {/* Header fixo */}
  <header className="sticky top-0 bg-card border-b">
  
  {/* Conteúdo scrollável */}
  <div className="flex-1 overflow-y-auto pb-24">
  
  {/* Bottom navigation fixo */}
  <nav className="fixed bottom-0 left-0 right-0">
</div>
```

### Grid System
- **Flexbox** preferido para maioria dos layouts
- **Grid** usado apenas para layouts 2D complexos (ex: analytics charts)

## Ícones

### Biblioteca: Lucide React
- Tamanho padrão: `w-6 h-6` (24px)
- Tamanho pequeno: `w-5 h-5` (20px)
- Tamanho ícones de navegação: `w-6 h-6`
- Stroke width: padrão é 2

### Ícones Principais Utilizados
- `ShoppingCart` - Logo/branding
- `Search` - Busca
- `Plus` - Adicionar
- `Trash2` - Deletar
- `User` - Perfil
- `LogOut` - Sair
- `Moon/Sun` - Dark mode toggle
- `ArrowLeft` - Voltar
- `TrendingUp` - Analytics
- `Edit2` - Editar

## Responsividade

### Breakpoints
Aplicação é **mobile-first**, mas suporta tablets/desktop:
- **Mobile**: < 768px (padrão)
- **Tablet**: ≥ 768px (`md:`)
- **Desktop**: ≥ 1024px (`lg:`)

### Max-width de Containers
```tsx
// Para centralizar em telas grandes
className="max-w-md mx-auto"  // 448px
className="max-w-lg mx-auto"  // 512px
```

## Acessibilidade

### Boas Práticas Implementadas
- ✅ Áreas de toque adequadas (44x44px mínimo)
- ✅ Contraste adequado (WCAG AA)
- ✅ Foco visível em elementos interativos
- ✅ Labels em inputs
- ✅ Estados hover/active claros
- ✅ Feedback visual em interações (ripple)

### Melhorias Futuras
- ⚠️ ARIA labels para screen readers
- ⚠️ Navegação por teclado
- ⚠️ Focus management em modais
- ⚠️ Anúncios de mudanças de estado
