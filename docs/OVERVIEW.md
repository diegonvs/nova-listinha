# Shopping List App - Visão Geral do Projeto

## Descrição
Aplicação web de lista de compras familiar colaborativa, desenvolvida em React/Next.js com design minimalista e mobile-first.

## Objetivo
Permitir que famílias gerenciem listas de compras compartilhadas, com suporte para:
- Múltiplos usuários adicionando itens
- Categorização de produtos
- Análise de padrões de compra
- Interface otimizada para dispositivos móveis

## Stack Tecnológica
- **Framework**: Next.js 14+ (App Router)
- **Linguagem**: TypeScript
- **Estilização**: Tailwind CSS v4
- **Componentes UI**: shadcn/ui
- **Ícones**: Lucide React
- **Analytics**: Vercel Analytics

## Estrutura de Arquivos
```
/app
  ├── page.tsx           # Ponto de entrada (controla login/dashboard)
  ├── layout.tsx         # Layout raiz com metadados
  └── globals.css        # Estilos globais e variáveis CSS

/components
  ├── login-screen.tsx           # Tela de autenticação
  ├── shopping-list-screen.tsx   # Tela principal (lista + navegação)
  ├── add-item-modal.tsx         # Modal para adicionar itens
  ├── analytics-screen.tsx       # Tela de análises e estatísticas
  ├── categories-screen.tsx      # Tela de gestão de categorias
  └── /ui                        # 50+ componentes shadcn/ui
```

## Fluxo da Aplicação
1. **Login** → Usuário autentica (mock, sem validação real)
2. **Lista Principal** → Visualiza/adiciona/marca/deleta itens
3. **Analytics** → Visualiza estatísticas de uso (acesso via bottom nav)
4. **Categorias** → Gerencia e filtra por categorias (acesso via bottom nav)

## Características Principais
✅ Interface em português brasileiro
✅ Modo claro/escuro com toggle
✅ Navegação inferior persistente (3 tabs)
✅ Busca e filtros em tempo real
✅ Efeitos ripple em interações
✅ Animações suaves (300ms)
✅ Design touch-friendly (mínimo 44x44px)
✅ Espaçamento generoso (mínimo 16px)
