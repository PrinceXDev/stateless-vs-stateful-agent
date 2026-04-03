# 🧠 AI Memory Agent Demo

> **Your AI agent works perfectly... until the next session. Then it forgets everything.**

This project demonstrates the critical difference between **stateless AI agents** (without memory) and **stateful AI agents** (with memory) using in-memory storage with fallback to Oracle AI Database 26ai.

## 🎯 The Problem

Most AI agents are **stateless by design**:

- They forget everything after each response
- No context from previous conversations
- Can't build on past interactions
- Start from zero every time

## ✨ The Solution

Build agents with **semantic memory**:

- ✅ Remember conversations across sessions
- ✅ Understand context semantically
- ✅ Retrieve relevant past knowledge
- ✅ Build on previous interactions

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                     Frontend (React)                         │
│  Side-by-side comparison UI with real-time chat             │
└─────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────┐
│                  Backend (FastAPI)                           │
│  ┌──────────────────┐         ┌──────────────────┐         │
│  │ Agent WITHOUT    │         │ Agent WITH       │         │
│  │ Memory           │         │ Memory           │         │
│  │ (Stateless)      │         │ (In-Memory)      │         │
│  └──────────────────┘         └──────────────────┘         │
└─────────────────────────────────────────────────────────────┘
                                  │
                                  ▼
                    ┌──────────────────────────┐
                    │  OpenRouter API          │
                    │  Llama 3.2 3B Instruct   │
                    └──────────────────────────┘
```

## 🚀 Quick Start (10 Minutes)

### Prerequisites

- Python 3.10+
- Node.js 18+
- OpenRouter API Key (free tier available)

### Step 1: Clone and Navigate

```powershell
cd "d:\Training\2k26-Prep\AI Memory Agent"
```

### Step 2: Configure Backend (2 minutes)

```powershell
cd backend

# Create .env file from example
copy .env.example .env

# Edit .env and add your OpenRouter API key
notepad .env
```

**Add to `.env`:**

```env
OPENAI_API_KEY=your-openrouter-api-key-here
OPENAI_API_BASE=https://openrouter.ai/api/v1
```

### Step 3: Install Backend Dependencies

```powershell
# Install Python packages
pip install -r requirements.txt
```

### Step 4: Start Backend

```powershell
# Start the backend server
python main.py
```

**Wait for:**

```
INFO:     Uvicorn running on http://0.0.0.0:8000
```

**Test it:**

```powershell
# In another terminal
curl http://localhost:8000/health
# Should return: {"status":"healthy"}
```

### Step 5: Install Frontend Dependencies

Open another terminal:

```powershell
cd "d:\Training\2k26-Prep\AI Memory Agent\frontend"

# Install Node packages
npm install
```

### Step 6: Start Frontend

```powershell
npm run dev
```

**Frontend will be available at:** `http://localhost:3000`

## 🧪 Try the Demo

### Test Scenario

Open `http://localhost:3000` in your browser and try this:

**In BOTH panels, type:**

1. **First message:**

   ```
   My name is Sarah and I'm a data scientist
   ```

2. **Second message:**

   ```
   What's the weather like today?
   ```

3. **Third message:**
   ```
   What's my name and what do I do?
   ```

### Expected Results

| Agent WITHOUT Memory                                        | Agent WITH Memory                                      |
| ----------------------------------------------------------- | ------------------------------------------------------ |
| ❌ "I don't have information about your name or profession" | ✅ "Your name is Sarah and you're a data scientist" 🧠 |
| Forgets immediately                                         | Remembers using in-memory storage                      |
| No context                                                  | Full context awareness                                 |

## 🔍 How It Works

### Agent WITHOUT Memory

```python
def chat(user_input: str):
    # Simple stateless processing
    prompt = "You are a helpful assistant."
    result = llm.invoke({"input": user_input})
    return result.content
    # ❌ No memory storage
    # ❌ No context retrieval
```

### Agent WITH Memory

```python
def chat(user_input: str, session_id: str):
    # 1. Retrieve relevant memories from in-memory storage
    memory_context = self._retrieve_relevant_memory(user_input, session_id)

    # 2. Build enhanced prompt with context
    prompt = f"""You remember: {memory_context}
    User: {user_input}"""

    # 3. Execute with context
    result = llm.invoke({"input": prompt})

    # 4. Store this conversation for future retrieval
    self._store_conversation(session_id, user_input, result.content)

    return result.content
```

### Memory Storage

The agent WITH memory stores conversations in a simple in-memory list:

```python
self.memory_store = [
    {
        "session_id": "session-123",
        "user_input": "My name is Sarah",
        "response": "Nice to meet you, Sarah!",
        "timestamp": "2026-04-03T12:00:00"
    }
]
```

When you ask a question, it retrieves the last 3 relevant conversations from the same session.

## 📊 Key Differences

| Feature           | Without Memory | With Memory               |
| ----------------- | -------------- | ------------------------- |
| **State**         | Stateless      | Stateful                  |
| **Context**       | None           | Full conversation history |
| **Storage**       | None           | In-memory list            |
| **Persistence**   | No             | Yes (within session)      |
| **Cross-message** | No             | Yes                       |

## 🛠️ Tech Stack

### Backend

- **LangChain**: Agent orchestration
- **FastAPI**: REST API
- **OpenRouter**: LLM API (Llama 3.2 3B)
- **Python 3.10+**: Core language

### Frontend

- **React 18**: UI framework
- **Vite**: Build tool
- **Tailwind CSS**: Styling
- **Axios**: HTTP client

## 📁 Project Structure

```
AI Memory Agent/
├── backend/
│   ├── agent_without_memory.py    # Stateless agent
│   ├── agent_with_memory.py       # Stateful agent with memory
│   ├── main.py                    # FastAPI server
│   ├── config.py                  # Configuration
│   ├── requirements.txt           # Python dependencies
│   ├── .env.example              # Environment template
│   └── start.bat                 # Windows startup script
├── frontend/
│   ├── src/
│   │   ├── components/
│   │   │   ├── ChatPanel.jsx     # Chat interface
│   │   │   ├── Header.jsx        # Header component
│   │   │   └── InfoPanel.jsx     # Info panel
│   │   ├── App.jsx               # Main app
│   │   ├── main.jsx              # Entry point
│   │   └── index.css             # Styles
│   ├── package.json              # Node dependencies
│   └── vite.config.js            # Vite configuration
├── scripts/
│   ├── setup_oracle.ps1          # Oracle setup (optional)
│   ├── start_backend.ps1         # Backend startup
│   └── start_frontend.ps1        # Frontend startup
└── README.md                     # This file
```

## 🔧 API Endpoints

### `POST /chat/without-memory`

Chat with stateless agent (no memory)

**Request:**

```json
{
  "message": "My name is John",
  "session_id": "optional-session-id"
}
```

**Response:**

```json
{
  "response": "Hello! How can I help you?",
  "session_id": "session-123",
  "agent_type": "without_memory",
  "has_memory": false,
  "timestamp": "2026-04-03T12:00:00"
}
```

### `POST /chat/with-memory`

Chat with stateful agent (with memory)

**Request:**

```json
{
  "message": "What's my name?",
  "session_id": "session-123"
}
```

**Response:**

```json
{
  "response": "Your name is John!",
  "session_id": "session-123",
  "agent_type": "with_memory",
  "has_memory": true,
  "memory_retrieved": true,
  "timestamp": "2026-04-03T12:00:00"
}
```

### `GET /info`

Get information about both agents

### `GET /health`

Health check endpoint

## 🐛 Troubleshooting

### Backend Won't Start

**Error: "Port 8000 already in use"**

```powershell
# Kill the process using port 8000
taskkill /F /IM python.exe

# Or find and kill specific process
Get-NetTCPConnection -LocalPort 8000 | Select-Object -ExpandProperty OwningProcess | Stop-Process -Force
```

**Error: "Module not found"**

```powershell
cd backend
pip install -r requirements.txt
```

### Frontend Won't Start

**Error: "Cannot find module"**

```powershell
cd frontend
rm -r node_modules
npm install
```

**Error: "Port 3000 already in use"**

```powershell
# Kill the process
Get-Process -Id (Get-NetTCPConnection -LocalPort 3000).OwningProcess | Stop-Process
```

### Connection Errors

**"Could not connect to backend"**

1. Check if backend is running: `curl http://localhost:8000/health`
2. Refresh the browser page
3. Check browser console for errors

**"OpenRouter API Error"**

1. Verify your API key in `backend/.env`
2. Check if you have credits: https://openrouter.ai/credits
3. Try a different model if current one is unavailable

## 🎓 Learning Points

1. **Stateless vs Stateful**: Understand the fundamental difference between agents that forget vs remember
2. **Memory Implementation**: How to store and retrieve conversation context
3. **LangChain Integration**: Building agents with LangChain framework
4. **OpenRouter API**: Using alternative LLM providers
5. **Real-world Application**: Why memory matters for production AI systems

## 💡 Advanced: Oracle AI Database Integration (Optional)

For production use with persistent storage and semantic search, you can integrate Oracle AI Database 26ai:

### Setup Oracle (Optional)

```powershell
# Pull Oracle Database
docker pull container-registry.oracle.com/database/free:latest

# Run Oracle
docker run -d --name oracle-26ai -p 1521:1521 -e ORACLE_PWD=Learn123 container-registry.oracle.com/database/free:latest

# Wait for startup (2-3 minutes)
docker logs -f oracle-26ai
```

The agent will automatically use Oracle if available, otherwise falls back to in-memory storage.

## 📝 LinkedIn Post Template

```
🧠 Your AI agent works perfectly... until the next session. Then it forgets everything.

Not because your code failed.
Not because the LLM is bad.
But because AI agents are stateless by design.

I built a side-by-side demo showing the difference:

❌ Agent WITHOUT Memory
→ Forgets your name immediately
→ No context awareness
→ Starts from zero every time

✅ Agent WITH Memory
→ Remembers conversations
→ Retrieves relevant context
→ Builds on past interactions

Tech stack:
• LangChain for agent orchestration
• OpenRouter API (Llama 3.2)
• FastAPI + React
• In-memory storage with Oracle fallback

The difference is dramatic. Try the demo yourself!

[Your GitHub Link]

#AI #MachineLearning #LangChain #OpenRouter #Agents
```

## 🔗 Resources

- [LangChain Documentation](https://python.langchain.com/)
- [OpenRouter API](https://openrouter.ai/)
- [FastAPI Documentation](https://fastapi.tiangolo.com/)
- [React Documentation](https://react.dev/)

---

Built with ❤️ to demonstrate the power of AI agents with memory
