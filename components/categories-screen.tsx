"use client"

import { ArrowLeft, Plus, Edit2 } from "lucide-react"
import { Button } from "@/components/ui/button"
import { Card } from "@/components/ui/card"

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

interface CategoriesScreenProps {
  onBack: () => void
  items: ShoppingItem[]
  onSelectCategory: (category: Category) => void
}

const categoryColors: Record<Category, string> = {
  Alimentos: "#FF6B6B",
  Bebidas: "#4ECDC4",
  Limpeza: "#45B7D1",
  Pessoal: "#FFA07A",
  Outros: "#95E1D3",
}

export default function CategoriesScreen({ onBack, items, onSelectCategory }: CategoriesScreenProps) {
  // Calculate item count per category
  const categoryCounts = items.reduce(
    (acc, item) => {
      acc[item.category] = (acc[item.category] || 0) + 1
      return acc
    },
    {} as Record<string, number>,
  )

  const categories = Object.keys(categoryColors) as Category[]

  return (
    <div className="min-h-screen bg-background">
      {/* Header */}
      <header className="sticky top-0 bg-card border-b border-border z-10 px-4 py-4">
        <div className="flex items-center gap-3">
          <button
            onClick={onBack}
            className="w-11 h-11 rounded-full hover:bg-muted flex items-center justify-center ripple transition-colors"
          >
            <ArrowLeft className="w-6 h-6" />
          </button>
          <h1 className="text-2xl font-bold">Categorias</h1>
        </div>
      </header>

      {/* Content */}
      <div className="p-4 space-y-3 pb-24">
        {categories.map((category) => {
          const count = categoryCounts[category] || 0
          return (
            <Card
              key={category}
              onClick={() => onSelectCategory(category)}
              className="p-5 flex items-center gap-4 hover:shadow-md transition-shadow cursor-pointer ripple"
            >
              {/* Color Circle */}
              <div
                className="w-14 h-14 rounded-full flex-shrink-0"
                style={{ backgroundColor: categoryColors[category] }}
              />

              {/* Category Info */}
              <div className="flex-1 min-w-0">
                <h3 className="text-lg font-bold">{category}</h3>
                <p className="text-sm text-muted-foreground">
                  {count} {count === 1 ? "item" : "itens"}
                </p>
              </div>

              {/* Edit Button */}
              <button className="w-11 h-11 rounded-full hover:bg-muted flex items-center justify-center ripple transition-colors flex-shrink-0">
                <Edit2 className="w-5 h-5 text-muted-foreground" />
              </button>
            </Card>
          )
        })}
      </div>

      {/* Floating Add Button */}
      <div className="fixed bottom-24 right-4">
        <Button size="lg" className="w-14 h-14 rounded-full shadow-lg ripple">
          <Plus className="w-6 h-6" />
        </Button>
      </div>
    </div>
  )
}
