#!/usr/bin/env python3
"""
Simple AI Assistant using Ollama local models
Alternative to OpenClaw when gateway fails
"""

import requests
import json
import sys

class SimpleAIAssistant:
    def __init__(self, model="mistral:7b", base_url="http://127.0.0.1:11434"):
        self.model = model
        self.base_url = base_url
        self.conversation_history = []
    
    def chat(self, message, stream=False):
        """Send message to Ollama and get response"""
        url = f"{self.base_url}/api/generate"
        
        payload = {
            "model": self.model,
            "prompt": message,
            "stream": stream
        }
        
        try:
            response = requests.post(url, json=payload, timeout=120)
            response.raise_for_status()
            
            if stream:
                # Handle streaming response
                for line in response.iter_lines():
                    if line:
                        data = json.loads(line)
                        if "response" in data:
                            print(data["response"], end="", flush=True)
                        if data.get("done"):
                            print()
                            break
            else:
                # Handle single response
                data = response.json()
                return data.get("response", "No response")
                
        except requests.exceptions.RequestException as e:
            return f"Error: {e}"
    
    def list_models(self):
        """List available models"""
        url = f"{self.base_url}/api/tags"
        try:
            response = requests.get(url)
            response.raise_for_status()
            data = response.json()
            return [model["name"] for model in data["models"]]
        except requests.exceptions.RequestException as e:
            return f"Error: {e}"
    
    def interactive_mode(self):
        """Start interactive chat mode"""
        print(f"🤖 Simple AI Assistant - Model: {self.model}")
        print("Type 'quit' to exit, 'models' to list models, 'switch <model>' to change model")
        print("-" * 50)
        
        while True:
            try:
                user_input = input("You: ").strip()
                
                if user_input.lower() == 'quit':
                    print("Goodbye! 👋")
                    break
                elif user_input.lower() == 'models':
                    models = self.list_models()
                    print(f"Available models: {', '.join(models)}")
                elif user_input.lower().startswith('switch '):
                    model_name = user_input[7:].strip()
                    if model_name in self.list_models():
                        self.model = model_name
                        print(f"Switched to {model_name}")
                    else:
                        print(f"Model {model_name} not found")
                else:
                    print("AI: ", end="", flush=True)
                    response = self.chat(user_input)
                    print(response)
                    print()
                    
            except KeyboardInterrupt:
                print("\nGoodbye! 👋")
                break
            except Exception as e:
                print(f"Error: {e}")

if __name__ == "__main__":
    assistant = SimpleAIAssistant()
    
    if len(sys.argv) > 1:
        if sys.argv[1] == "list":
            models = assistant.list_models()
            print("Available models:")
            for model in models:
                print(f"  - {model}")
        elif sys.argv[1] == "chat":
            if len(sys.argv) > 2:
                message = " ".join(sys.argv[2:])
                response = assistant.chat(message)
                print(f"Response: {response}")
            else:
                assistant.interactive_mode()
        else:
            print("Usage:")
            print("  python simple_ai_assistant.py list")
            print("  python simple_ai_assistant.py chat [message]")
            print("  python simple_ai_assistant.py chat  # interactive mode")
    else:
        assistant.interactive_mode()
