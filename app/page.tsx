"use client"

import { useState } from "react"
import LoginScreen from "@/components/login-screen"
import ShoppingListScreen from "@/components/shopping-list-screen"

export default function Home() {
  const [isLoggedIn, setIsLoggedIn] = useState(false)

  return (
    <main className="min-h-screen">
      {!isLoggedIn ? <LoginScreen onLogin={() => setIsLoggedIn(true)} /> : <ShoppingListScreen />}
    </main>
  )
}
