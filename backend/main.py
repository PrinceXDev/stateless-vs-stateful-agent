"""
FastAPI Backend for AI Memory Agent Demo
Demonstrates the difference between agents with and without memory.
"""

from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from typing import Optional
import uuid

from agent_without_memory import AgentWithoutMemory
from agent_with_memory import AgentWithMemory

app = FastAPI(
    title="AI Memory Agent Demo",
    description="Compare AI agents with and without memory using Oracle AI Database 26ai"
)

# CORS middleware for frontend
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Initialize both agents
agent_without_memory = AgentWithoutMemory()
agent_with_memory = AgentWithMemory()

# Request/Response models
class ChatRequest(BaseModel):
    message: str
    session_id: Optional[str] = None

class ChatResponse(BaseModel):
    response: str
    session_id: str
    agent_type: str
    has_memory: bool
    memory_retrieved: Optional[bool] = None
    timestamp: str

@app.get("/")
async def root():
    return {
        "message": "AI Memory Agent Demo API",
        "endpoints": {
            "without_memory": "/chat/without-memory",
            "with_memory": "/chat/with-memory",
            "info": "/info"
        }
    }

@app.post("/chat/without-memory", response_model=ChatResponse)
async def chat_without_memory(request: ChatRequest):
    """
    Chat with agent WITHOUT memory.
    Each message is independent - no context from previous conversations.
    """
    try:
        session_id = request.session_id or str(uuid.uuid4())
        result = agent_without_memory.chat(request.message, session_id)
        
        return ChatResponse(
            response=result["response"],
            session_id=result["session_id"],
            agent_type="without_memory",
            has_memory=False,
            timestamp=result["timestamp"]
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@app.post("/chat/with-memory", response_model=ChatResponse)
async def chat_with_memory(request: ChatRequest):
    """
    Chat with agent WITH memory.
    Remembers past conversations and provides contextual responses.
    """
    try:
        session_id = request.session_id or str(uuid.uuid4())
        result = agent_with_memory.chat(request.message, session_id)
        
        return ChatResponse(
            response=result["response"],
            session_id=result["session_id"],
            agent_type="with_memory",
            has_memory=True,
            memory_retrieved=result.get("memory_retrieved"),
            timestamp=result["timestamp"]
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@app.get("/info")
async def get_info():
    """Get information about both agents."""
    return {
        "without_memory": agent_without_memory.get_info(),
        "with_memory": agent_with_memory.get_info()
    }

@app.get("/health")
async def health_check():
    return {"status": "healthy"}

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
