'use client'

import { useEffect, useState } from 'react'
import { createClient } from '@/lib/supabase/client'

export default function TestPage() {
  const [categories, setCategories] = useState([])
  const [loading, setLoading] = useState(true)
  
  useEffect(() => {
    const supabase = createClient()
    
    supabase.from('categories').select('*').then(({ data, error }) => {
      if (error) {
        console.error('Error:', error)
      } else {
        setCategories(data || [])
      }
      setLoading(false)
    })
  }, [])
  
  return (
    <div className="p-8">
      <h1 className="text-2xl font-bold mb-4">✅ Supabase Connection Test</h1>
      {loading ? (
        <p>Loading...</p>
      ) : (
        <>
          <p className="text-green-600 mb-4">Connected! Found {categories.length} categories</p>
          <pre className="bg-gray-100 p-4 rounded">{JSON.stringify(categories, null, 2)}</pre>
        </>
      )}
    </div>
  )
}
