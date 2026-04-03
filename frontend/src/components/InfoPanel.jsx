import React from 'react'

function InfoPanel() {
  return (
    <div className="bg-white/5 backdrop-blur-sm border border-white/10 rounded-xl p-6">
      <h2 className="text-xl font-bold text-white mb-4">
        🎯 Try This Demo
      </h2>
      
      <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
        <div className="bg-blue-500/10 border border-blue-500/30 rounded-lg p-4">
          <div className="text-blue-400 font-semibold mb-2">Step 1</div>
          <div className="text-gray-300 text-sm">
            Tell both agents your name: "My name is John"
          </div>
        </div>
        
        <div className="bg-purple-500/10 border border-purple-500/30 rounded-lg p-4">
          <div className="text-purple-400 font-semibold mb-2">Step 2</div>
          <div className="text-gray-300 text-sm">
            Ask something else: "What's the weather like?"
          </div>
        </div>
        
        <div className="bg-orange-500/10 border border-orange-500/30 rounded-lg p-4">
          <div className="text-orange-400 font-semibold mb-2">Step 3</div>
          <div className="text-gray-300 text-sm">
            Ask: "What's my name?" - See the difference!
          </div>
        </div>
      </div>
      
      <div className="mt-4 p-4 bg-yellow-500/10 border border-yellow-500/30 rounded-lg">
        <div className="flex items-start space-x-2">
          <span className="text-yellow-400 text-xl">💡</span>
          <div className="text-gray-300 text-sm">
            <strong className="text-yellow-400">Key Insight:</strong> The agent WITHOUT memory will forget your name immediately. 
            The agent WITH memory uses Oracle AI Database 26ai to store and retrieve context semantically.
          </div>
        </div>
      </div>
    </div>
  )
}

export default InfoPanel
