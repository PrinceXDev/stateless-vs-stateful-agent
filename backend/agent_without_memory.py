"""
Agent WITHOUT Memory - Stateless Implementation
This agent forgets everything after each session.
"""

from langchain_openai import ChatOpenAI
from langchain_core.prompts import ChatPromptTemplate
from datetime import datetime
from config import config

class AgentWithoutMemory:
    def __init__(self):
        self.session_count = 0
        self.llm = ChatOpenAI(
            model="meta-llama/llama-3.2-3b-instruct",  # Cheap model on OpenRouter
            temperature=0, 
            api_key=config.OPENAI_API_KEY,
            base_url=config.OPENAI_API_BASE
        )
        
    def chat(self, user_input: str, session_id: str) -> dict:
        """
        Process user input without any memory.
        Each call is independent - no context from previous messages.
        """
        self.session_count += 1
        
        # Simple prompt with NO memory
        prompt = ChatPromptTemplate.from_messages([
            ("system", "You are a helpful assistant."),
            ("human", "{input}")
        ])
        
        chain = prompt | self.llm
        
        result = chain.invoke({
            "input": user_input
        })
        
        return {
            "response": result.content,
            "session_id": session_id,
            "session_count": self.session_count,
            "has_memory": False,
            "timestamp": datetime.now().isoformat()
        }
    
    def get_info(self) -> dict:
        return {
            "type": "Agent WITHOUT Memory",
            "description": "Stateless agent - forgets everything after each response",
            "memory_enabled": False,
            "session_count": self.session_count
        }
