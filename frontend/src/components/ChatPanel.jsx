import { useState, useRef, useEffect } from 'react'
import axios from 'axios'

const API_URL = 'http://localhost:8000'

function ChatPanel({ title, subtitle, agentType, sessionId, color }) {
  const [messages, setMessages] = useState([])
  const [input, setInput] = useState('')
  const [loading, setLoading] = useState(false)
  const messagesEndRef = useRef(null)

  const scrollToBottom = () => {
    messagesEndRef.current?.scrollIntoView({ behavior: 'smooth' })
  }

  useEffect(() => {
    scrollToBottom()
  }, [messages])

  const sendMessage = async (e) => {
    e.preventDefault()
    if (!input.trim() || loading) return

    const userMessage = input.trim()
    setInput('')
    
    setMessages(prev => [...prev, { role: 'user', content: userMessage }])
    setLoading(true)

    try {
      const response = await axios.post(`${API_URL}/chat/${agentType}`, {
        message: userMessage,
        session_id: sessionId
      })

      setMessages(prev => [...prev, {
        role: 'assistant',
        content: response.data.response,
        hasMemory: response.data.has_memory,
        memoryRetrieved: response.data.memory_retrieved
      }])
    } catch (error) {
      console.error('Error:', error)
      setMessages(prev => [...prev, {
        role: 'error',
        content: 'Error: Could not connect to backend. Make sure the server is running.'
      }])
    } finally {
      setLoading(false)
    }
  }

  const colorClasses = {
    red: {
      border: 'border-red-500/50',
      bg: 'bg-red-500/20',
      text: 'text-red-400',
      button: 'bg-red-500 hover:bg-red-600',
      message: 'bg-red-500/10 border-red-500/30'
    },
    green: {
      border: 'border-green-500/50',
      bg: 'bg-green-500/20',
      text: 'text-green-400',
      button: 'bg-green-500 hover:bg-green-600',
      message: 'bg-green-500/10 border-green-500/30'
    }
  }

  const colors = colorClasses[color]

  return (
    <div className={`bg-white/5 backdrop-blur-sm border ${colors.border} rounded-xl overflow-hidden flex flex-col h-[600px]`}>
      <div className={`${colors.bg} border-b ${colors.border} p-4`}>
        <h2 className={`text-xl font-bold ${colors.text}`}>{title}</h2>
        <p className="text-gray-300 text-sm mt-1">{subtitle}</p>
      </div>

      <div className="flex-1 overflow-y-auto p-4 space-y-4">
        {messages.length === 0 && (
          <div className="text-center text-gray-400 mt-8">
            <div className="text-4xl mb-2">💬</div>
            <p>Start chatting to see the difference!</p>
          </div>
        )}

        {messages.map((msg, idx) => (
          <div key={idx} className={`${msg.role === 'user' ? 'text-right' : 'text-left'}`}>
            <div className={`inline-block max-w-[80%] rounded-lg p-3 ${
              msg.role === 'user'
                ? 'bg-blue-500 text-white'
                : msg.role === 'error'
                ? 'bg-red-500/20 border border-red-500/50 text-red-300'
                : `${colors.message} border text-gray-100`
            }`}>
              <div className="text-sm whitespace-pre-wrap">{msg.content}</div>
              
              {msg.role === 'assistant' && msg.hasMemory && msg.memoryRetrieved && (
                <div className="mt-2 pt-2 border-t border-white/10">
                  <div className="flex items-center space-x-1 text-xs text-green-400">
                    <span>🧠</span>
                    <span>Memory Retrieved</span>
                  </div>
                </div>
              )}
            </div>
          </div>
        ))}

        {loading && (
          <div className="text-left">
            <div className={`inline-block ${colors.message} border rounded-lg p-3`}>
              <div className="flex space-x-2">
                <div className="w-2 h-2 bg-gray-400 rounded-full animate-bounce"></div>
                <div className="w-2 h-2 bg-gray-400 rounded-full animate-bounce" style={{ animationDelay: '0.1s' }}></div>
                <div className="w-2 h-2 bg-gray-400 rounded-full animate-bounce" style={{ animationDelay: '0.2s' }}></div>
              </div>
            </div>
          </div>
        )}

        <div ref={messagesEndRef} />
      </div>

      <form onSubmit={sendMessage} className="p-4 border-t border-white/10">
        <div className="flex space-x-2">
          <input
            type="text"
            value={input}
            onChange={(e) => setInput(e.target.value)}
            placeholder="Type your message..."
            className="flex-1 bg-white/10 border border-white/20 rounded-lg px-4 py-2 text-white placeholder-gray-400 focus:outline-none focus:border-white/40"
            disabled={loading}
          />
          <button
            type="submit"
            disabled={loading || !input.trim()}
            className={`${colors.button} text-white px-6 py-2 rounded-lg font-semibold disabled:opacity-50 disabled:cursor-not-allowed transition-colors`}
          >
            Send
          </button>
        </div>
      </form>
    </div>
  )
}

export default ChatPanel
