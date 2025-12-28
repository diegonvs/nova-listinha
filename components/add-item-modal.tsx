"use client"

import type React from "react"

import { useState } from "react"
import { Button } from "@/components/ui/button"
import { Input } from "@/components/ui/input"
import { X, Plus, Minus } from "lucide-react"
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select"

type Category = "Alimentos" | "Bebidas" | "Limpeza" | "Pessoal" | "Outros"

interface AddItemModalProps {
  isOpen: boolean
  onClose: () => void
  onAdd: (item: { name: string; category: Category; quantity: number }) => void
}

const categoryColors: Record<Category, string> = {
  Alimentos: "#FF6B6B",
  Bebidas: "#4ECDC4",
  Limpeza: "#45B7D1",
  Pessoal: "#FFA07A",
  Outros: "#95E1D3",
}

export default function AddItemModal({ isOpen, onClose, onAdd }: AddItemModalProps) {
  const [name, setName] = useState("")
  const [quantity, setQuantity] = useState(1)
  const [category, setCategory] = useState<Category>("Alimentos")

  if (!isOpen) return null

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault()
    if (name.trim()) {
      onAdd({ name: name.trim(), category, quantity })
      setName("")
      setQuantity(1)
      setCategory("Alimentos")
      onClose()
    }
  }

  const handleClose = () => {
    setName("")
    setQuantity(1)
    setCategory("Alimentos")
    onClose()
  }

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center p-4 animate-in fade-in duration-200">
      {/* Overlay */}
      <div className="absolute inset-0 bg-black/50" onClick={handleClose} />

      {/* Modal Card */}
      <div className="relative bg-card rounded-2xl shadow-2xl w-full max-w-md animate-in zoom-in-95 duration-200">
        <form onSubmit={handleSubmit}>
          {/* Header */}
          <div className="flex items-center justify-between p-6 border-b border-border">
            <h2 className="text-2xl font-bold">Adicionar Item</h2>
            <button
              type="button"
              onClick={handleClose}
              className="w-11 h-11 rounded-full hover:bg-muted flex items-center justify-center ripple transition-colors"
            >
              <X className="w-6 h-6" />
            </button>
          </div>

          {/* Content */}
          <div className="p-6 space-y-6">
            {/* Name Input */}
            <div className="space-y-2">
              <label className="text-sm font-medium text-foreground">Nome do Item</label>
              <Input
                type="text"
                placeholder="Ex: Arroz, Feijão, Café..."
                value={name}
                onChange={(e) => setName(e.target.value)}
                className="h-14 text-base"
                autoFocus
                required
              />
            </div>

            {/* Quantity Counter */}
            <div className="space-y-2">
              <label className="text-sm font-medium text-foreground">Quantidade</label>
              <div className="flex items-center gap-4">
                <button
                  type="button"
                  onClick={() => setQuantity(Math.max(1, quantity - 1))}
                  className="w-14 h-14 rounded-xl bg-muted hover:bg-muted/80 flex items-center justify-center ripple transition-colors"
                >
                  <Minus className="w-6 h-6" />
                </button>
                <div className="flex-1 h-14 rounded-xl bg-muted flex items-center justify-center">
                  <span className="text-2xl font-bold">{quantity}</span>
                </div>
                <button
                  type="button"
                  onClick={() => setQuantity(quantity + 1)}
                  className="w-14 h-14 rounded-xl bg-muted hover:bg-muted/80 flex items-center justify-center ripple transition-colors"
                >
                  <Plus className="w-6 h-6" />
                </button>
              </div>
            </div>

            {/* Category Dropdown */}
            <div className="space-y-2">
              <label className="text-sm font-medium text-foreground">Categoria</label>
              <Select value={category} onValueChange={(value) => setCategory(value as Category)}>
                <SelectTrigger className="h-14 text-base">
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  {(Object.keys(categoryColors) as Category[]).map((cat) => (
                    <SelectItem key={cat} value={cat} className="text-base py-3">
                      <div className="flex items-center gap-3">
                        <div className="w-4 h-4 rounded-full" style={{ backgroundColor: categoryColors[cat] }} />
                        {cat}
                      </div>
                    </SelectItem>
                  ))}
                </SelectContent>
              </Select>
            </div>
          </div>

          {/* Actions */}
          <div className="flex gap-3 p-6 border-t border-border">
            <Button
              type="button"
              variant="ghost"
              onClick={handleClose}
              className="flex-1 h-14 text-base font-semibold ripple"
            >
              Cancelar
            </Button>
            <Button type="submit" className="flex-1 h-14 text-base font-semibold ripple">
              Adicionar
            </Button>
          </div>
        </form>
      </div>
    </div>
  )
}
