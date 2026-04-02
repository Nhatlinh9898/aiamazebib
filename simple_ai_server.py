from http.server import HTTPServer, BaseHTTPRequestHandler
import json
import uuid
import urllib.parse

class AIRequestHandler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == '/health':
            self.send_response(200)
            self.send_header('Content-type', 'application/json')
            self.send_header('Access-Control-Allow-Origin', '*')
            self.end_headers()
            response = {"status": "healthy", "models": ["SDXL", "SVD"]}
            self.wfile.write(json.dumps(response).encode())
            
        elif self.path == '/api/v1/health':
            self.send_response(200)
            self.send_header('Content-type', 'application/json')
            self.send_header('Access-Control-Allow-Origin', '*')
            self.end_headers()
            response = {
                "status": "healthy", 
                "available_models": ["sdxl_base", "realvis_xl", "svd"],
                "gpu_available": True
            }
            self.wfile.write(json.dumps(response).encode())
        else:
            self.send_response(404)
            self.end_headers()
    
    def do_POST(self):
        if self.path == '/api/generate/image':
            content_length = int(self.headers['Content-Length'])
            post_data = self.rfile.read(content_length)
            
            self.send_response(200)
            self.send_header('Content-type', 'application/json')
            self.send_header('Access-Control-Allow-Origin', '*')
            self.end_headers()
            
            task_id = str(uuid.uuid4())
            response = {
                "task_id": task_id,
                "status": "completed",
                "output_path": f"mock_image_{task_id}.png"
            }
            self.wfile.write(json.dumps(response).encode())
            
        elif self.path == '/api/generate/video':
            content_length = int(self.headers['Content-Length'])
            post_data = self.rfile.read(content_length)
            
            self.send_response(200)
            self.send_header('Content-type', 'application/json')
            self.send_header('Access-Control-Allow-Origin', '*')
            self.end_headers()
            
            task_id = str(uuid.uuid4())
            response = {
                "task_id": task_id,
                "status": "completed", 
                "output_path": f"mock_video_{task_id}.mp4"
            }
            self.wfile.write(json.dumps(response).encode())
            
        elif self.path == '/api/ai/generate-kol-video':
            content_length = int(self.headers['Content-Length'])
            post_data = self.rfile.read(content_length)
            
            self.send_response(200)
            self.send_header('Content-type', 'application/json')
            self.send_header('Access-Control-Allow-Origin', '*')
            self.end_headers()
            
            job_id = str(uuid.uuid4())
            response = {
                "job_id": job_id,
                "status": "completed",
                "output_path": f"mock_kol_video_{job_id}.mp4"
            }
            self.wfile.write(json.dumps(response).encode())
            
        else:
            self.send_response(404)
            self.end_headers()
    
    def do_OPTIONS(self):
        self.send_response(200)
        self.send_header('Access-Control-Allow-Origin', '*')
        self.send_header('Access-Control-Allow-Methods', 'GET, POST, OPTIONS')
        self.send_header('Access-Control-Allow-Headers', 'Content-Type')
        self.end_headers()

def run_server():
    server_address = ('', 8001)
    httpd = HTTPServer(server_address, AIRequestHandler)
    print('🤖 Simple AI System running on http://localhost:8001')
    print('📋 Endpoints:')
    print('  - GET  /health')
    print('  - GET  /api/v1/health')
    print('  - POST /api/generate/image')
    print('  - POST /api/generate/video')
    print('  - POST /api/ai/generate-kol-video')
    httpd.serve_forever()

if __name__ == '__main__':
    run_server()
