#!/usr/bin/env python3
"""
Shepa - Simple HTTP Server for Project Access
A lightweight HTTP server to share projects across LAN
"""

import http.server
import socketserver
import os
import sys
from pathlib import Path

def get_local_ip():
    """Get local IP address for LAN access"""
    import socket
    try:
        s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        s.connect(("8.8.8.8", 80))
        ip = s.getsockname()[0]
        s.close()
        return ip
    except:
        return "127.0.0.1"

def main():
    PORT = 8080
    
    # Change to project directory
    project_dir = Path(__file__).parent
    os.chdir(project_dir)
    
    # Create server
    Handler = http.server.SimpleHTTPRequestHandler
    
    print(f"""
╔════════════════════════════════════════╗
║         SHEPA - Project Server         ║
╠════════════════════════════════════════╣
║ Local:    http://localhost:{PORT}       ║
║ LAN:      http://{get_local_ip()}:{PORT}  ║
║ Directory: {project_dir}                 ║
╚════════════════════════════════════════╝
    """)
    
    try:
        with socketserver.TCPServer(("", PORT), Handler) as httpd:
            print(f"Server started at port {PORT}")
            print("Press Ctrl+C to stop the server")
            httpd.serve_forever()
    except KeyboardInterrupt:
        print("\nServer stopped by user")
    except Exception as e:
        print(f"Error: {e}")
        sys.exit(1)

if __name__ == "__main__":
    main()
