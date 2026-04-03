import React from 'react'

function Header() {
  return (
    <header className="bg-black/30 backdrop-blur-sm border-b border-white/10">
      <div className="container mx-auto px-4 py-6">
        <div className="flex items-center justify-between">
          <div>
            <h1 className="text-3xl font-bold text-white mb-2">
              🧠 AI Memory Agent Demo
            </h1>
            <p className="text-gray-300 text-sm">
              Compare agents with and without memory using Oracle AI Database 26ai
            </p>
          </div>
          
          <div className="hidden md:flex items-center space-x-4">
            <div className="bg-red-500/20 border border-red-500/50 rounded-lg px-4 py-2">
              <div className="text-red-400 text-xs font-semibold">WITHOUT MEMORY</div>
              <div className="text-white text-xs">Stateless</div>
            </div>
            <div className="text-white text-2xl">VS</div>
            <div className="bg-green-500/20 border border-green-500/50 rounded-lg px-4 py-2">
              <div className="text-green-400 text-xs font-semibold">WITH MEMORY</div>
              <div className="text-white text-xs">Oracle AI 26ai</div>
            </div>
          </div>
        </div>
      </div>
    </header>
  )
}

export default Header
