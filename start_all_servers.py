#!/usr/bin/env python3
"""
Universal Server Starter for CascadeProjects
Starts all available servers in the system
"""

import subprocess
import sys
import time
import os
import json
from pathlib import Path
import threading
import signal

class ServerManager:
    def __init__(self):
        self.servers = {}
        self.base_path = Path(__file__).parent
        self.running = True
        
    def discover_servers(self):
        """Discover all available servers"""
        servers = {
            "AmazeBid": {
                "path": self.base_path / "AmazeBid",
                "command": "npm run dev",
                "port": 5173,
                "type": "node",
                "description": "Main AmazeBid e-commerce platform"
            },
            "AmazeBid-Shop-Bid": {
                "path": self.base_path / "AmazeBid-Shop-Bid-liver-trim", 
                "command": "npm run dev",
                "port": 3000,
                "type": "node",
                "description": "AmazeBid Shop Bid trimmed version"
            },
            "OpenSpace-Frontend": {
                "path": self.base_path / "OpenSpace" / "frontend",
                "command": "npm run dev", 
                "port": 3789,
                "type": "node",
                "description": "OpenSpace dashboard frontend"
            },
            "AI-System": {
                "path": self.base_path,
                "command": "python simple_ai_server.py",
                "port": 8001,
                "type": "python",
                "description": "Simple AI System server"
            },
            "OpenSpace-Core": {
                "path": self.base_path / "OpenSpace",
                "command": "python -m openspace",
                "port": 8080,
                "type": "python", 
                "description": "OpenSpace core system"
            },
            "OpenClaw": {
                "path": self.base_path / "openclaw",
                "command": "npm run dev",
                "port": 3000,
                "type": "node",
                "description": "OpenClaw AI gateway"
            }
        }
        
        # Filter servers that actually exist
        available_servers = {}
        for name, config in servers.items():
            if config["path"].exists():
                if config["type"] == "node" and (config["path"] / "package.json").exists():
                    available_servers[name] = config
                elif config["type"] == "python" and (config["path"] / "__main__.py").exists() or name == "AI-System":
                    available_servers[name] = config
                    
        return available_servers
    
    def start_server(self, name, config):
        """Start a single server"""
        try:
            print(f"🚀 Starting {name}...")
            
            # Change to server directory
            os.chdir(config["path"])
            
            # Start the server
            if config["type"] == "node":
                process = subprocess.Popen(
                    ["npm", "run", "dev"],
                    stdout=subprocess.PIPE,
                    stderr=subprocess.STDOUT,
                    text=True,
                    universal_newlines=True
                )
            else:  # Python
                process = subprocess.Popen(
                    config["command"].split(),
                    stdout=subprocess.PIPE,
                    stderr=subprocess.STDOUT,
                    text=True,
                    universal_newlines=True
                )
            
            self.servers[name] = {
                "process": process,
                "config": config,
                "started": time.time()
            }
            
            print(f"✅ {name} started (PID: {process.pid})")
            
            # Monitor output
            while self.running and process.poll() is None:
                try:
                    line = process.stdout.readline()
                    if line:
                        print(f"[{name}] {line.strip()}")
                except:
                    break
                    
        except Exception as e:
            print(f"❌ Failed to start {name}: {e}")
    
    def check_server_health(self, name, config):
        """Check if server is responding"""
        try:
            import requests
            response = requests.get(f"http://localhost:{config['port']}", timeout=5)
            return response.status_code == 200
        except:
            return False
    
    def start_all(self, servers_to_start=None):
        """Start all servers"""
        discovered_servers = self.discover_servers()
        
        if servers_to_start:
            servers = {k: v for k, v in discovered_servers.items() if k in servers_to_start}
        else:
            servers = discovered_servers
            
        print(f"🔍 Discovered {len(servers)} servers:")
        for name, config in servers.items():
            print(f"  - {name}: {config['description']} (port {config['port']})")
        
        print("\n🚀 Starting servers...")
        
        # Start servers in parallel threads
        threads = []
        for name, config in servers.items():
            thread = threading.Thread(target=self.start_server, args=(name, config))
            thread.daemon = True
            thread.start()
            threads.append(thread)
            time.sleep(2)  # Stagger starts
        
        # Wait a bit for servers to start
        time.sleep(5)
        
        # Check server health
        print("\n🏥 Checking server health...")
        for name, config in servers.items():
            if self.check_server_health(name, config):
                print(f"✅ {name} - http://localhost:{config['port']}")
            else:
                print(f"⚠️  {name} - Not responding yet")
        
        print("\n📊 Server Status Summary:")
        print("┌" + "─" * 60 + "┐")
        print("│" + "SERVER".ljust(25) + "│" + "PORT".ljust(8) + "│" + "STATUS".ljust(25) + "│")
        print("├" + "─" * 60 + "┤")
        
        for name, config in servers.items():
            status = "🟢 Running" if name in self.servers else "🔴 Stopped"
            print(f"│{name.ljust(25)}│{str(config['port']).ljust(8)}│{status.ljust(25)}│")
        
        print("└" + "─" * 60 + "┘")
        
        # Keep running
        try:
            print("\n🔄 Monitoring servers... (Press Ctrl+C to stop all)")
            while self.running:
                time.sleep(1)
        except KeyboardInterrupt:
            print("\n🛑 Stopping all servers...")
            self.stop_all()
    
    def stop_all(self):
        """Stop all servers"""
        self.running = False
        for name, server_info in self.servers.items():
            try:
                process = server_info["process"]
                print(f"🛑 Stopping {name}...")
                process.terminate()
                process.wait(timeout=5)
                print(f"✅ {name} stopped")
            except Exception as e:
                print(f"❌ Error stopping {name}: {e}")
    
    def list_servers(self):
        """List all discovered servers"""
        servers = self.discover_servers()
        print(f"🔍 Found {len(servers)} servers:")
        for name, config in servers.items():
            print(f"  - {name}: {config['description']} (port {config['port']})")

def main():
    manager = ServerManager()
    
    if len(sys.argv) > 1:
        if sys.argv[1] == "list":
            manager.list_servers()
        elif sys.argv[1] == "start":
            servers_to_start = sys.argv[2:] if len(sys.argv) > 2 else None
            manager.start_all(servers_to_start)
        else:
            print("Usage: python start_all_servers.py [list|start] [server1 server2 ...]")
    else:
        manager.start_all()

if __name__ == "__main__":
    main()
