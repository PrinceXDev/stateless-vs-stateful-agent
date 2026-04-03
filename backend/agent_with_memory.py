"""
Agent WITH Memory - Stateful Implementation using Oracle AI Database 26ai
This agent remembers conversations across sessions using semantic search.
"""

from langchain_openai import ChatOpenAI, OpenAIEmbeddings
from langchain_core.prompts import ChatPromptTemplate
from langchain_oracledb import OracleVS
from datetime import datetime
import oracledb
from config import config

class AgentWithMemory:
    def __init__(self):
        self.llm = ChatOpenAI(
            model="meta-llama/llama-3.2-3b-instruct",  # Cheap model on OpenRouter
            temperature=0, 
            api_key=config.OPENAI_API_KEY,
            base_url=config.OPENAI_API_BASE
        )
        try:
            self.embeddings = OpenAIEmbeddings(
                model="text-embedding-3-small",
                api_key=config.OPENAI_API_KEY
            )
        except:
            self.embeddings = None
        self.session_count = 0
        self.vector_store = None
        self.memory_store = []  # Fallback in-memory storage
        self._initialize_oracle_connection()
        
    def _initialize_oracle_connection(self):
        """Initialize Oracle AI Database connection with vector store."""
        try:
            # Create connection
            connection = oracledb.connect(
                user=config.ORACLE_USER,
                password=config.ORACLE_PASSWORD,
                dsn=config.oracle_dsn
            )
            
            # Initialize vector store for semantic memory
            self.vector_store = OracleVS(
                client=connection,
                embedding_function=self.embeddings,
                table_name="agent_memory",
                distance_strategy="COSINE"
            )
            
            print("[SUCCESS] Oracle AI Database connected successfully")
            
        except Exception as e:
            print(f"[WARNING] Oracle/Embedding connection failed: {e}")
            print("[INFO] Agent will use in-memory storage instead")
            # Use simple in-memory dictionary as fallback
            self.vector_store = None
            self.memory_store = []  # Simple list to store conversations
    
    def _store_conversation(self, session_id: str, user_input: str, response: str):
        """Store conversation in Oracle AI Database with semantic embeddings."""
        if self.vector_store:
            try:
                # Create a rich context document
                conversation_text = f"""
                Session: {session_id}
                Time: {datetime.now().isoformat()}
                User: {user_input}
                Assistant: {response}
                """
                
                metadata = {
                    "session_id": session_id,
                    "user_input": user_input,
                    "response": response,
                    "timestamp": datetime.now().isoformat()
                }
                
                # Store with semantic embeddings
                self.vector_store.add_texts(
                    texts=[conversation_text],
                    metadatas=[metadata]
                )
                
            except Exception as e:
                print(f"Memory storage error: {e}")
        else:
            # Fallback: Store in memory
            self.memory_store.append({
                "session_id": session_id,
                "user_input": user_input,
                "response": response,
                "timestamp": datetime.now().isoformat()
            })
    
    def _retrieve_relevant_memory(self, query: str, session_id: str, k: int = 3) -> str:
        """Retrieve semantically similar past conversations."""
        if self.vector_store:
            try:
                # Semantic search for relevant past conversations
                docs = self.vector_store.similarity_search(
                    query,
                    k=k,
                    filter={"session_id": session_id}
                )
                
                if not docs:
                    return ""
                
                # Format retrieved memories
                memory_context = "\n\n=== RELEVANT PAST CONVERSATIONS ===\n"
                for i, doc in enumerate(docs, 1):
                    memory_context += f"\n[Memory {i}]\n{doc.page_content}\n"
                
                return memory_context
                
            except Exception as e:
                print(f"Memory retrieval error: {e}")
                return ""
        else:
            # Fallback: Retrieve from in-memory storage
            relevant_memories = [
                m for m in self.memory_store 
                if m["session_id"] == session_id
            ]
            
            if not relevant_memories:
                return ""
            
            # Format retrieved memories (last 3)
            memory_context = "\n\n=== RELEVANT PAST CONVERSATIONS ===\n"
            for i, mem in enumerate(relevant_memories[-k:], 1):
                memory_context += f"\n[Memory {i}]\n"
                memory_context += f"Time: {mem['timestamp']}\n"
                memory_context += f"User: {mem['user_input']}\n"
                memory_context += f"Assistant: {mem['response']}\n"
            
            return memory_context
    
    def chat(self, user_input: str, session_id: str) -> dict:
        """
        Process user input WITH memory.
        Retrieves relevant past conversations and maintains context.
        """
        self.session_count += 1
        
        # Retrieve relevant memories using semantic search
        memory_context = self._retrieve_relevant_memory(user_input, session_id)
        
        # Enhanced prompt with memory
        prompt = ChatPromptTemplate.from_messages([
            ("system", f"""You are a helpful assistant with perfect memory.
            
You can remember past conversations and use that context to provide better responses.

{memory_context}

Use the above memories to provide contextual responses. Reference past conversations when relevant."""),
            ("human", "{input}")
        ])
        
        chain = prompt | self.llm
        
        # Execute chain
        result = chain.invoke({
            "input": user_input
        })
        
        response = result.content
        
        # Store this conversation for future retrieval
        self._store_conversation(session_id, user_input, response)
        
        return {
            "response": response,
            "session_id": session_id,
            "session_count": self.session_count,
            "has_memory": True,
            "memory_retrieved": bool(memory_context),
            "timestamp": datetime.now().isoformat()
        }
    
    def get_info(self) -> dict:
        return {
            "type": "Agent WITH Memory",
            "description": "Stateful agent - remembers conversations using Oracle AI Database 26ai",
            "memory_enabled": True,
            "vector_store_active": self.vector_store is not None,
            "session_count": self.session_count
        }
