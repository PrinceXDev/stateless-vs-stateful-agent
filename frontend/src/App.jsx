import { useState } from 'react'
import ChatPanel from './components/ChatPanel'
import Header from './components/Header'
import InfoPanel from './components/InfoPanel'

function App() {
  const [sessionId] = useState(() => `session-${Date.now()}`)

  return (
    <div className="min-h-screen bg-gradient-to-br from-gray-900 via-blue-900 to-gray-900">
      <Header />
      
      <div className="container mx-auto px-4 py-8">
        <InfoPanel />
        
        <div className="grid grid-cols-1 lg:grid-cols-2 gap-6 mt-8">
          <ChatPanel
            title="Agent WITHOUT Memory"
            subtitle="Stateless - Forgets Everything"
            agentType="without-memory"
            sessionId={sessionId}
            color="red"
          />
          
          <ChatPanel
            title="Agent WITH Memory"
            subtitle="Oracle AI Database 26ai - Remembers Context"
            agentType="with-memory"
            sessionId={sessionId}
            color="green"
          />
        </div>
      </div>
    </div>
  )
}

export default App
