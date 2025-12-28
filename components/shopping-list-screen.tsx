"use client"

import { useState } from "react"
import { Search, Plus, Trash2, User, LogOut, Moon, Sun } from "lucide-react"
import { Button } from "@/components/ui/button"
import { Input } from "@/components/ui/input"
import { Avatar, AvatarFallback, AvatarImage } from "@/components/ui/avatar"
import { Badge } from "@/components/ui/badge"
import AddItemModal from "@/components/add-item-modal"
import AnalyticsScreen from "@/components/analytics-screen"
import CategoriesScreen from "@/components/categories-screen"

type Category = "Alimentos" | "Bebidas" | "Limpeza" | "Pessoal" | "Outros"

interface ShoppingItem {
  id: string
  name: string
  category: Category
  quantity: number
  checked: boolean
  addedBy: string
  addedByAvatar?: string
}

const categoryColors: Record<Category, string> = {
  Alimentos: "bg-[#FF6B6B] text-white",
  Bebidas: "bg-[#4ECDC4] text-white",
  Limpeza: "bg-[#45B7D1] text-white",
  Pessoal: "bg-[#FFA07A] text-white",
  Outros: "bg-[#95E1D3] text-white",
}

export default function ShoppingListScreen() {
  const [currentScreen, setCurrentScreen] = useState<"list" | "analytics" | "categories">("list")
  const [searchQuery, setSearchQuery] = useState("")
  const [isAddModalOpen, setIsAddModalOpen] = useState(false)
  const [isProfileOpen, setIsProfileOpen] = useState(false)
  const [isDarkMode, setIsDarkMode] = useState(false)
  const [selectedCategory, setSelectedCategory] = useState<Category | null>(null)

  const handleToggleItem = (id: string) => {
    setItems(items.map((item) => (item.id === id ? { ...item, checked: !item.checked } : item)))
  }

  const handleDeleteItem = (id: string) => {
    setItems(items.filter((item) => item.id !== id))
  }

  const handleAddItem = (item: Omit<ShoppingItem, "id" | "checked" | "addedBy" | "addedByAvatar">) => {
    const newItem: ShoppingItem = {
      ...item,
      id: Date.now().toString(),
      checked: false,
      addedBy: "Você",
    }
    setItems([newItem, ...items])
  }

  const handleRemoveSelected = () => {
    setItems(items.filter((item) => !item.checked))
  }

  const handleToggleDarkMode = () => {
    setIsDarkMode(!isDarkMode)
    document.documentElement.classList.toggle("dark")
  }

  const handleLogout = () => {
    if (confirm("Deseja realmente sair?")) {
      window.location.reload()
    }
  }

  const [items, setItems] = useState<ShoppingItem[]>([
    {
      id: "1",
      name: "Leite Integral",
      category: "Bebidas",
      quantity: 2,
      checked: false,
      addedBy: "Maria",
      addedByAvatar: "/diverse-woman-portrait.png",
    },
    {
      id: "2",
      name: "Pão Francês",
      category: "Alimentos",
      quantity: 1,
      checked: true,
      addedBy: "João",
      addedByAvatar: "/man.jpg",
    },
    {
      id: "3",
      name: "Detergente",
      category: "Limpeza",
      quantity: 3,
      checked: false,
      addedBy: "Ana",
      addedByAvatar: "/young-woman-smiling.png",
    },
  ])

  const filteredItems = items.filter((item) => {
    const matchesSearch = item.name.toLowerCase().includes(searchQuery.toLowerCase())
    const matchesCategory = !selectedCategory || item.category === selectedCategory
    return matchesSearch && matchesCategory
  })

  const checkedCount = items.filter((item) => item.checked).length

  const renderBottomNav = () => {
    return (
      <nav className="fixed bottom-0 left-0 right-0 bg-card border-t border-border px-4 py-3 safe-bottom">
        <div className="flex items-center justify-around max-w-md mx-auto">
          <button
            onClick={() => setCurrentScreen("list")}
            className={`flex flex-col items-center gap-1 min-w-[44px] min-h-[44px] justify-center ripple rounded-lg px-4 py-2 transition-colors ${
              currentScreen === "list" ? "text-primary" : "text-muted-foreground"
            }`}
          >
            <svg className="w-6 h-6" fill="none" viewBox="0 0 24 24" stroke="currentColor">
              <path
                strokeLinecap="round"
                strokeLinejoin="round"
                strokeWidth={2}
                d="M9 5H7a2 2 0 00-2 2v12a2 2 0 002 2h10a2 2 0 002-2V7a2 2 0 00-2-2h-2M9 5a2 2 0 002 2h2a2 2 0 002-2M9 5a2 2 0 012-2h2a2 2 0 012 2"
              />
            </svg>
            <span className="text-xs font-medium">Lista</span>
          </button>

          <button
            onClick={() => setCurrentScreen("analytics")}
            className={`flex flex-col items-center gap-1 min-w-[44px] min-h-[44px] justify-center ripple rounded-lg px-4 py-2 transition-colors ${
              currentScreen === "analytics" ? "text-primary" : "text-muted-foreground"
            }`}
          >
            <svg className="w-6 h-6" fill="none" viewBox="0 0 24 24" stroke="currentColor">
              <path
                strokeLinecap="round"
                strokeLinejoin="round"
                strokeWidth={2}
                d="M9 19v-6a2 2 0 00-2-2H5a2 2 0 00-2 2v6a2 2 0 002 2h2a2 2 0 002-2zm0 0V9a2 2 0 012-2h2a2 2 0 012 2v10m-6 0a2 2 0 002 2h2a2 2 0 002-2m0 0V5a2 2 0 012-2h2a2 2 0 012 2v14a2 2 0 01-2 2h-2a2 2 0 01-2-2z"
              />
            </svg>
            <span className="text-xs font-medium">Analytics</span>
          </button>

          <button
            onClick={() => setCurrentScreen("categories")}
            className={`flex flex-col items-center gap-1 min-w-[44px] min-h-[44px] justify-center ripple rounded-lg px-4 py-2 transition-colors ${
              currentScreen === "categories" ? "text-primary" : "text-muted-foreground"
            }`}
          >
            <svg className="w-6 h-6" fill="none" viewBox="0 0 24 24" stroke="currentColor">
              <path
                strokeLinecap="round"
                strokeLinejoin="round"
                strokeWidth={2}
                d="M7 7h.01M7 3h5c.512 0 1.024.195 1.414.586l7 7a2 2 0 010 2.828l-7 7a2 2 0 01-2.828 0l-7-7A1.994 1.994 0 013 12V7a4 4 0 014-4z"
              />
            </svg>
            <span className="text-xs font-medium">Categorias</span>
          </button>
        </div>
      </nav>
    )
  }

  if (currentScreen === "analytics") {
    return (
      <>
        <AnalyticsScreen onBack={() => setCurrentScreen("list")} items={items} />
        {renderBottomNav()}
      </>
    )
  }

  if (currentScreen === "categories") {
    return (
      <>
        <CategoriesScreen
          onBack={() => setCurrentScreen("list")}
          items={items}
          onSelectCategory={(category) => {
            setSelectedCategory(category)
            setCurrentScreen("list")
          }}
        />
        {renderBottomNav()}
      </>
    )
  }

  return (
    <div className="min-h-screen bg-background flex flex-col">
      {/* Fixed Header */}
      <header className="sticky top-0 bg-card border-b border-border z-10 px-4 py-4 space-y-4">
        <div className="flex items-center justify-between">
          <h1 className="text-2xl font-bold">Minha Lista</h1>
          <div className="relative">
            <button onClick={() => setIsProfileOpen(!isProfileOpen)} className="ripple rounded-full">
              <Avatar className="w-11 h-11">
                <AvatarImage src="/abstract-geometric-shapes.png" />
                <AvatarFallback>
                  <User className="w-6 h-6" />
                </AvatarFallback>
              </Avatar>
            </button>

            {isProfileOpen && (
              <>
                <div className="fixed inset-0 z-20" onClick={() => setIsProfileOpen(false)} />

                <div className="absolute right-0 mt-2 w-56 bg-card border border-border rounded-lg shadow-lg z-30 overflow-hidden">
                  <button
                    onClick={handleToggleDarkMode}
                    className="w-full flex items-center gap-3 px-4 py-3 hover:bg-muted transition-colors ripple"
                  >
                    {isDarkMode ? <Sun className="w-5 h-5" /> : <Moon className="w-5 h-5" />}
                    <span className="font-medium">{isDarkMode ? "Modo Claro" : "Modo Escuro"}</span>
                  </button>
                  <div className="border-t border-border" />
                  <button
                    onClick={handleLogout}
                    className="w-full flex items-center gap-3 px-4 py-3 hover:bg-destructive/10 text-destructive transition-colors ripple"
                  >
                    <LogOut className="w-5 h-5" />
                    <span className="font-medium">Sair</span>
                  </button>
                </div>
              </>
            )}
          </div>
        </div>

        {selectedCategory && (
          <div className="flex items-center gap-2">
            <span className="text-sm text-muted-foreground">Filtrando por:</span>
            <Badge className={categoryColors[selectedCategory]} variant="secondary">
              {selectedCategory}
            </Badge>
            <button onClick={() => setSelectedCategory(null)} className="text-sm text-primary hover:underline">
              Limpar filtro
            </button>
          </div>
        )}

        <div className="flex gap-3">
          <div className="relative flex-1">
            <Search className="absolute left-4 top-1/2 transform -translate-y-1/2 text-muted-foreground w-5 h-5" />
            <Input
              type="search"
              placeholder="Buscar itens..."
              value={searchQuery}
              onChange={(e) => setSearchQuery(e.target.value)}
              className="pl-12 h-12 text-base"
            />
          </div>
          <Button size="lg" className="h-12 w-12 p-0 ripple" onClick={() => setIsAddModalOpen(true)}>
            <Plus className="w-6 h-6" />
          </Button>
        </div>
      </header>

      {/* Scrollable List */}
      <div className="flex-1 overflow-y-auto px-4 pb-24">
        {filteredItems.length === 0 ? (
          <div className="flex flex-col items-center justify-center py-16 space-y-4">
            <div className="w-24 h-24 rounded-full bg-muted flex items-center justify-center">
              <Search className="w-12 h-12 text-muted-foreground" />
            </div>
            <p className="text-muted-foreground text-center">
              {searchQuery ? "Nenhum item encontrado" : "Sua lista está vazia"}
            </p>
          </div>
        ) : (
          <div className="space-y-3 py-4">
            {filteredItems.map((item) => (
              <div
                key={item.id}
                className={`bg-card border border-border rounded-lg p-4 flex items-center gap-4 transition-all ${
                  item.checked ? "opacity-60" : ""
                }`}
              >
                <button
                  onClick={() => handleToggleItem(item.id)}
                  className="flex-shrink-0 w-11 h-11 rounded-full border-2 border-primary flex items-center justify-center ripple transition-colors"
                  style={{
                    backgroundColor: item.checked ? "#4CAF50" : "transparent",
                  }}
                >
                  {item.checked && (
                    <svg className="w-6 h-6 text-white" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                      <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={3} d="M5 13l4 4L19 7" />
                    </svg>
                  )}
                </button>

                <div className="flex-1 min-w-0">
                  <h3
                    className={`text-lg font-medium ${
                      item.checked ? "line-through text-muted-foreground" : "text-foreground"
                    }`}
                  >
                    {item.name}
                  </h3>
                  <div className="flex items-center gap-2 mt-1">
                    <Badge className={categoryColors[item.category]} variant="secondary">
                      {item.category}
                    </Badge>
                    <span className="text-sm text-muted-foreground">•</span>
                    <div className="flex items-center gap-1">
                      <Avatar className="w-5 h-5">
                        <AvatarImage src={item.addedByAvatar || "/placeholder.svg"} />
                        <AvatarFallback className="text-xs">{item.addedBy[0]}</AvatarFallback>
                      </Avatar>
                      <span className="text-sm text-muted-foreground">{item.addedBy}</span>
                    </div>
                  </div>
                </div>

                <div className="flex-shrink-0 w-10 h-10 rounded-full bg-secondary flex items-center justify-center">
                  <span className="text-sm font-bold text-secondary-foreground">{item.quantity}</span>
                </div>

                <button
                  onClick={() => handleDeleteItem(item.id)}
                  className="flex-shrink-0 w-11 h-11 rounded-lg hover:bg-destructive/10 flex items-center justify-center ripple transition-colors"
                >
                  <Trash2 className="w-5 h-5 text-destructive" />
                </button>
              </div>
            ))}
          </div>
        )}
      </div>

      {/* Floating Remove Button */}
      {checkedCount > 0 && (
        <div className="fixed bottom-20 left-0 right-0 px-4 z-10">
          <Button
            onClick={handleRemoveSelected}
            className="w-full h-14 text-base font-semibold bg-destructive hover:bg-destructive/90 ripple shadow-lg"
          >
            <Trash2 className="w-5 h-5 mr-2" />
            Remover Selecionados ({checkedCount})
          </Button>
        </div>
      )}

      {/* Bottom Navigation */}
      {renderBottomNav()}

      {/* Add Item Modal */}
      <AddItemModal isOpen={isAddModalOpen} onClose={() => setIsAddModalOpen(false)} onAdd={handleAddItem} />
    </div>
  )
}
