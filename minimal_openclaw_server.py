#!/usr/bin/env python3
"""
Minimal OpenClaw-like Server
Python alternative when full OpenClaw build is not available
"""

import json
import time
from http.server import HTTPServer, BaseHTTPRequestHandler
from urllib.parse import urlparse, parse_qs
import threading

class MinimalOpenClawHandler(BaseHTTPRequestHandler):
    
    def do_GET(self):
        parsed_path = urlparse(self.path)
        
        if parsed_path.path == '/health':
            self.send_response(200)
            self.send_header('Content-type', 'application/json')
            self.end_headers()
            
            response = {
                'status': 'healthy',
                'service': 'Minimal OpenClaw Server',
                'version': '1.0.0',
                'timestamp': time.time(),
                'endpoints': [
                    'GET /health',
                    'GET /',
                    'GET /api/providers',
                    'GET /api/channels'
                ]
            }
            
            self.wfile.write(json.dumps(response, indent=2).encode())
            
        elif parsed_path.path == '/':
            self.send_response(200)
            self.send_header('Content-type', 'application/json')
            self.end_headers()
            
            response = {
                'name': 'Minimal OpenClaw Server',
                'description': 'Lightweight AI gateway for CascadeProjects',
                'status': 'running',
                'port': 3002,
                'features': [
                    'AI Provider Gateway',
                    'Channel Management',
                    'Message Routing',
                    'Health Monitoring'
                ]
            }
            
            self.wfile.write(json.dumps(response, indent=2).encode())
            
        elif parsed_path.path == '/api/providers':
            self.send_response(200)
            self.send_header('Content-type', 'application/json')
            self.end_headers()
            
            response = {
                'providers': [
                    {
                        'id': 'openai',
                        'name': 'OpenAI',
                        'status': 'available',
                        'models': ['gpt-4', 'gpt-3.5-turbo']
                    },
                    {
                        'id': 'anthropic',
                        'name': 'Anthropic',
                        'status': 'available',
                        'models': ['claude-3-opus', 'claude-3-sonnet']
                    },
                    {
                        'id': 'google',
                        'name': 'Google AI',
                        'status': 'available',
                        'models': ['gemini-pro']
                    }
                ]
            }
            
            self.wfile.write(json.dumps(response, indent=2).encode())
            
        elif parsed_path.path == '/api/channels':
            self.send_response(200)
            self.send_header('Content-type', 'application/json')
            self.end_headers()
            
            response = {
                'channels': [
                    {
                        'id': 'console',
                        'name': 'Console',
                        'type': 'terminal',
                        'status': 'active'
                    },
                    {
                        'id': 'web',
                        'name': 'Web Interface',
                        'type': 'http',
                        'status': 'active'
                    },
                    {
                        'id': 'api',
                        'name': 'API',
                        'type': 'rest',
                        'status': 'active'
                    }
                ]
            }
            
            self.wfile.write(json.dumps(response, indent=2).encode())
            
        else:
            self.send_response(404)
            self.send_header('Content-type', 'application/json')
            self.end_headers()
            
            response = {
                'error': 'Not found',
                'message': f'Endpoint GET {parsed_path.path} not found',
                'available_endpoints': [
                    'GET /health',
                    'GET /',
                    'GET /api/providers',
                    'GET /api/channels'
                ]
            }
            
            self.wfile.write(json.dumps(response, indent=2).encode())
    
    def do_POST(self):
        parsed_path = urlparse(self.path)
        
        if parsed_path.path == '/api/chat':
            content_length = int(self.headers['Content-Length'])
            post_data = self.rfile.read(content_length)
            
            try:
                data = json.loads(post_data.decode('utf-8'))
                message = data.get('message', '')
                provider = data.get('provider', 'openai')
                model = data.get('model', 'gpt-3.5-turbo')
                
                self.send_response(200)
                self.send_header('Content-type', 'application/json')
                self.end_headers()
                
                response = {
                    'id': str(int(time.time())),
                    'provider': provider,
                    'model': model,
                    'response': f'This is a mock response from {provider} using {model}. Original message: "{message}"',
                    'timestamp': time.time(),
                    'usage': {
                        'prompt_tokens': len(message),
                        'completion_tokens': 50,
                        'total_tokens': len(message) + 50
                    }
                }
                
                self.wfile.write(json.dumps(response, indent=2).encode())
                
            except json.JSONDecodeError:
                self.send_response(400)
                self.send_header('Content-type', 'application/json')
                self.end_headers()
                
                response = {
                    'error': 'Invalid JSON',
                    'message': 'Request body contains invalid JSON'
                }
                
                self.wfile.write(json.dumps(response, indent=2).encode())
        else:
            self.send_response(404)
            self.send_header('Content-type', 'application/json')
            self.end_headers()
            
            response = {
                'error': 'Not found',
                'message': f'Endpoint POST {parsed_path.path} not found'
            }
            
            self.wfile.write(json.dumps(response, indent=2).encode())
    
    def log_message(self, format, *args):
        """Override to reduce log noise"""
        pass

def run_server():
    PORT = 3002
    server = HTTPServer(('localhost', PORT), MinimalOpenClawHandler)
    
    print(f"🤖 Minimal OpenClaw Server running on http://localhost:{PORT}")
    print(f"📋 Available endpoints:")
    print(f"  - GET  http://localhost:{PORT}/health")
    print(f"  - GET  http://localhost:{PORT}/")
    print(f"  - GET  http://localhost:{PORT}/api/providers")
    print(f"  - POST http://localhost:{PORT}/api/chat")
    print(f"  - GET  http://localhost:{PORT}/api/channels")
    print(f"\n💡 This is a lightweight alternative to the full OpenClaw build")
    print(f"🔧 For full OpenClaw features, install WSL and run: npm run build")
    
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print(f"\n🛑 Shutting down Minimal OpenClaw Server...")
        server.shutdown()

if __name__ == '__main__':
    run_server()
