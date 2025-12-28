"use client"

import { useState } from "react"
import { ArrowLeft, TrendingUp, Users } from "lucide-react"
import { Card } from "@/components/ui/card"
import { Avatar, AvatarFallback, AvatarImage } from "@/components/ui/avatar"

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

interface AnalyticsScreenProps {
  onBack: () => void
  items: ShoppingItem[]
}

export default function AnalyticsScreen({ onBack, items }: AnalyticsScreenProps) {
  const [period, setPeriod] = useState<"week" | "month" | "year">("week")

  // Calculate top items
  const itemCounts = items.reduce(
    (acc, item) => {
      acc[item.name] = (acc[item.name] || 0) + 1
      return acc
    },
    {} as Record<string, number>,
  )

  const topItems = Object.entries(itemCounts)
    .sort(([, a], [, b]) => b - a)
    .slice(0, 5)

  // Calculate category stats
  const categoryStats = items.reduce(
    (acc, item) => {
      acc[item.category] = (acc[item.category] || 0) + 1
      return acc
    },
    {} as Record<string, number>,
  )

  const totalItems = items.length
  const categoryPercentages = Object.entries(categoryStats).map(([category, count]) => ({
    category,
    percentage: Math.round((count / totalItems) * 100),
    count,
  }))

  // Mock weekly purchases
  const weeklyData = [
    { day: "Seg", count: 5 },
    { day: "Ter", count: 8 },
    { day: "Qua", count: 3 },
    { day: "Qui", count: 12 },
    { day: "Sex", count: 7 },
    { day: "Sáb", count: 15 },
    { day: "Dom", count: 4 },
  ]

  const maxCount = Math.max(...weeklyData.map((d) => d.count))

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
          <h1 className="text-2xl font-bold">Analytics</h1>
        </div>
      </header>

      {/* Content */}
      <div className="p-4 space-y-4 pb-24">
        {/* Period Selector */}
        <div className="flex gap-2 p-1 bg-muted rounded-lg">
          <button
            onClick={() => setPeriod("week")}
            className={`flex-1 py-3 px-4 rounded-md text-sm font-semibold transition-all ripple ${
              period === "week" ? "bg-primary text-primary-foreground shadow-sm" : "text-muted-foreground"
            }`}
          >
            Semana
          </button>
          <button
            onClick={() => setPeriod("month")}
            className={`flex-1 py-3 px-4 rounded-md text-sm font-semibold transition-all ripple ${
              period === "month" ? "bg-primary text-primary-foreground shadow-sm" : "text-muted-foreground"
            }`}
          >
            Mês
          </button>
          <button
            onClick={() => setPeriod("year")}
            className={`flex-1 py-3 px-4 rounded-md text-sm font-semibold transition-all ripple ${
              period === "year" ? "bg-primary text-primary-foreground shadow-sm" : "text-muted-foreground"
            }`}
          >
            Ano
          </button>
        </div>

        {/* Top 5 Items */}
        <Card className="p-6">
          <div className="flex items-center gap-2 mb-4">
            <TrendingUp className="w-5 h-5 text-primary" />
            <h2 className="text-xl font-bold">Top 5 Itens</h2>
          </div>
          <div className="space-y-3">
            {topItems.map(([name, count], index) => (
              <div key={name} className="flex items-center gap-3">
                <div className="w-8 h-8 rounded-full bg-primary text-primary-foreground flex items-center justify-center font-bold text-sm">
                  {index + 1}
                </div>
                <div className="flex-1">
                  <p className="font-medium">{name}</p>
                  <div className="w-full bg-muted rounded-full h-2 mt-1">
                    <div
                      className="bg-primary h-2 rounded-full transition-all duration-300"
                      style={{ width: `${(count / topItems[0][1]) * 100}%` }}
                    />
                  </div>
                </div>
                <span className="text-sm font-semibold text-muted-foreground">{count}x</span>
              </div>
            ))}
          </div>
        </Card>

        {/* Weekly Purchases Chart */}
        <Card className="p-6">
          <h2 className="text-xl font-bold mb-4">Compras da Semana</h2>
          <div className="flex items-end justify-between gap-2 h-40">
            {weeklyData.map((data) => (
              <div key={data.day} className="flex-1 flex flex-col items-center gap-2">
                <div className="w-full bg-muted rounded-t-lg relative" style={{ height: "100%" }}>
                  <div
                    className="absolute bottom-0 w-full bg-secondary rounded-t-lg transition-all duration-300"
                    style={{ height: `${(data.count / maxCount) * 100}%` }}
                  />
                </div>
                <span className="text-xs font-medium text-muted-foreground">{data.day}</span>
              </div>
            ))}
          </div>
        </Card>

        {/* Category Distribution */}
        <Card className="p-6">
          <h2 className="text-xl font-bold mb-4">Por Categoria</h2>
          <div className="space-y-4">
            {categoryPercentages.map(({ category, percentage, count }) => (
              <div key={category}>
                <div className="flex justify-between mb-2">
                  <span className="font-medium">{category}</span>
                  <span className="text-sm text-muted-foreground">
                    {percentage}% ({count})
                  </span>
                </div>
                <div className="w-full bg-muted rounded-full h-3">
                  <div
                    className="bg-accent h-3 rounded-full transition-all duration-300"
                    style={{ width: `${percentage}%` }}
                  />
                </div>
              </div>
            ))}
          </div>
        </Card>

        {/* Most Active User */}
        <Card className="p-6">
          <div className="flex items-center gap-2 mb-4">
            <Users className="w-5 h-5 text-primary" />
            <h2 className="text-xl font-bold">Mais Ativo</h2>
          </div>
          <div className="flex items-center gap-4">
            <Avatar className="w-16 h-16">
              <AvatarImage src="/diverse-woman-portrait.png" />
              <AvatarFallback>MA</AvatarFallback>
            </Avatar>
            <div>
              <p className="text-xl font-bold">Maria</p>
              <p className="text-sm text-muted-foreground">15 itens adicionados</p>
            </div>
          </div>
        </Card>
      </div>
    </div>
  )
}
