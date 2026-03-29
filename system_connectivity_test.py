#!/usr/bin/env python3
"""
System Connectivity Test Suite
Tests all server connections and API interactions
"""

import asyncio
import aiohttp
import json
import time
from datetime import datetime
from typing import Dict, List, Any

class SystemConnectivityTester:
    """Test connectivity between all system components"""
    
    def __init__(self):
        self.services = {
            "amazebid_ai_main": {
                "url": "http://localhost:3000",
                "name": "AmazeBid AI Main Server",
                "endpoints": ["/", "/health", "/generate-image", "/corporate/execute-workflow"]
            },
            "amazebid_ai_v100": {
                "url": "http://localhost:8000", 
                "name": "AmazeBid AI V100 Server",
                "endpoints": ["/", "/health", "/generate-image", "/process-task"]
            },
            "unified_api_gateway": {
                "url": "http://localhost:9000",
                "name": "Unified API Gateway", 
                "endpoints": ["/", "/api/v1/health", "/api/v1/integrated/search/intelligent"]
            },
            "ecommerce_backend": {
                "url": "http://localhost:3001",
                "name": "E-commerce Backend",
                "endpoints": ["/", "/api/products", "/api/health"]
            },
            "ai_system_backend": {
                "url": "http://localhost:8001",
                "name": "AI System Backend",
                "endpoints": ["/", "/health", "/api/kol-ai"]
            }
        }
        
        self.test_results = {}
        self.start_time = datetime.now()
    
    async def test_service_connectivity(self, session: aiohttp.ClientSession, service_key: str, service_config: Dict):
        """Test connectivity to a single service"""
        results = {
            "service": service_config["name"],
            "url": service_config["url"],
            "status": "offline",
            "response_time": None,
            "endpoints": {},
            "error": None
        }
        
        try:
            # Test main endpoint
            start_time = time.time()
            async with session.get(f"{service_config['url']}/", timeout=aiohttp.ClientTimeout(total=10)) as response:
                response_time = time.time() - start_time
                results["response_time"] = round(response_time, 3)
                results["status"] = "online" if response.status == 200 else "error"
                
                # Test all endpoints
                for endpoint in service_config["endpoints"]:
                    try:
                        endpoint_start = time.time()
                        async with session.get(f"{service_config['url']}{endpoint}", timeout=aiohttp.ClientTimeout(total=10)) as ep_response:
                            endpoint_time = time.time() - endpoint_start
                            results["endpoints"][endpoint] = {
                                "status": ep_response.status,
                                "response_time": round(endpoint_time, 3),
                                "content_type": ep_response.headers.get("content-type", "unknown")
                            }
                    except Exception as e:
                        results["endpoints"][endpoint] = {
                            "status": "error",
                            "error": str(e),
                            "response_time": None
                        }
                        
        except Exception as e:
            results["error"] = str(e)
            
        return results
    
    async def test_api_interactions(self, session: aiohttp.ClientSession):
        """Test API interactions between services"""
        interaction_tests = {
            "gateway_to_ai": {
                "description": "API Gateway → AmazeBid AI",
                "test": self.test_gateway_to_ai_interaction
            },
            "ai_to_ecommerce": {
                "description": "AmazeBid AI → E-commerce",
                "test": self.test_ai_to_ecommerce_interaction
            },
            "cross_service_data_flow": {
                "description": "Cross-service data flow",
                "test": self.test_cross_service_data_flow
            }
        }
        
        interaction_results = {}
        for test_name, test_config in interaction_tests.items():
            try:
                result = await test_config["test"](session)
                interaction_results[test_name] = {
                    "description": test_config["description"],
                    "status": "success",
                    "result": result
                }
            except Exception as e:
                interaction_results[test_name] = {
                    "description": test_config["description"],
                    "status": "error",
                    "error": str(e)
                }
        
        return interaction_results
    
    async def test_gateway_to_ai_interaction(self, session: aiohttp.ClientSession):
        """Test API Gateway to AmazeBid AI interaction"""
        # Test if gateway can reach AI service
        gateway_url = "http://localhost:9000"
        ai_url = "http://localhost:8000"
        
        # Test basic connectivity
        async with session.get(f"{gateway_url}/api/v1/health") as response:
            gateway_health = await response.json()
            
        # Test integrated endpoint (should call AI service)
        test_params = {"query": "test product", "include_ai_content": True}
        async with session.get(f"{gateway_url}/api/v1/integrated/search/intelligent", params=test_params) as response:
            search_result = await response.json()
            
        return {
            "gateway_health": gateway_health,
            "search_integration": "success" if response.status == 200 else "failed",
            "ai_service_reachable": gateway_health.get("services", {}).get("amazebid_ai") == "healthy"
        }
    
    async def test_ai_to_ecommerce_interaction(self, session: aiohttp.ClientSession):
        """Test AmazeBid AI to E-commerce interaction"""
        # This would test AI service calling e-commerce APIs
        ai_url = "http://localhost:8000"
        ecommerce_url = "http://localhost:3001"
        
        # Test if AI can reach e-commerce (simulated)
        try:
            async with session.get(f"{ecommerce_url}/api/products") as response:
                if response.status == 200:
                    products = await response.json()
                    return {"status": "success", "products_count": len(products) if isinstance(products, list) else 1}
                else:
                    return {"status": "error", "status_code": response.status}
        except Exception as e:
            return {"status": "error", "error": str(e)}
    
    async def test_cross_service_data_flow(self, session: aiohttp.ClientSession):
        """Test complete data flow across services"""
        # Simulate a complete workflow: Product → AI Enhancement → Gateway Response
        test_product_id = "test_001"
        
        # Step 1: Try to get product from e-commerce
        try:
            async with session.get(f"http://localhost:3001/api/products/{test_product_id}") as response:
                if response.status == 200:
                    product = await response.json()
                    
                    # Step 2: Try to generate AI content
                    ai_request = {
                        "product_data": product,
                        "content_types": ["description", "marketing_copy"],
                        "language": "vi"
                    }
                    
                    async with session.post("http://localhost:8000/generate-content", json=ai_request) as ai_response:
                        if ai_response.status == 200:
                            ai_content = await ai_response.json()
                            return {
                                "status": "success",
                                "workflow_complete": True,
                                "product_enhanced": True,
                                "ai_content_generated": True
                            }
                        else:
                            return {"status": "error", "step": "ai_generation", "status_code": ai_response.status}
                else:
                    return {"status": "error", "step": "product_fetch", "status_code": response.status}
        except Exception as e:
            return {"status": "error", "error": str(e)}
    
    async def run_comprehensive_test(self):
        """Run comprehensive connectivity test"""
        print("🚀 Starting System Connectivity Test")
        print("=" * 60)
        
        async with aiohttp.ClientSession() as session:
            # Test all services
            print("\n📡 Testing Service Connectivity...")
            connectivity_tasks = []
            for service_key, service_config in self.services.items():
                task = asyncio.create_task(
                    self.test_service_connectivity(session, service_key, service_config)
                )
                connectivity_tasks.append((service_key, task))
            
            # Wait for all connectivity tests
            for service_key, task in connectivity_tasks:
                result = await task
                self.test_results[service_key] = result
                
                status_icon = "✅" if result["status"] == "online" else "❌"
                print(f"{status_icon} {result['service']}: {result['status']}")
                if result["response_time"]:
                    print(f"   ⏱️ Response time: {result['response_time']}s")
            
            # Test API interactions
            print("\n🔄 Testing API Interactions...")
            interaction_results = await self.test_api_interactions(session)
            self.test_results["interactions"] = interaction_results
            
            for test_name, result in interaction_results.items():
                status_icon = "✅" if result["status"] == "success" else "❌"
                print(f"{status_icon} {result['description']}: {result['status']}")
            
            # Generate summary
            self.generate_test_summary()
    
    def generate_test_summary(self):
        """Generate comprehensive test summary"""
        end_time = datetime.now()
        total_time = (end_time - self.start_time).total_seconds()
        
        online_services = sum(1 for r in self.test_results.values() 
                             if isinstance(r, dict) and r.get("status") == "online")
        total_services = len([k for k in self.test_results.keys() if k != "interactions"])
        
        successful_interactions = sum(1 for r in self.test_results.get("interactions", {}).values() 
                                   if r.get("status") == "success")
        total_interactions = len(self.test_results.get("interactions", {}))
        
        summary = {
            "test_timestamp": self.start_time.isoformat(),
            "total_test_time": round(total_time, 2),
            "services": {
                "total": total_services,
                "online": online_services,
                "offline": total_services - online_services,
                "connectivity_rate": round((online_services / total_services) * 100, 1) if total_services > 0 else 0
            },
            "interactions": {
                "total": total_interactions,
                "successful": successful_interactions,
                "failed": total_interactions - successful_interactions,
                "success_rate": round((successful_interactions / total_interactions) * 100, 1) if total_interactions > 0 else 0
            },
            "overall_status": "healthy" if online_services == total_services and successful_interactions == total_interactions else "degraded",
            "detailed_results": self.test_results
        }
        
        # Save results
        with open("system_connectivity_report.json", "w") as f:
            json.dump(summary, f, indent=2)
        
        # Print summary
        print("\n" + "=" * 60)
        print("📊 CONNECTIVITY TEST SUMMARY")
        print("=" * 60)
        print(f"⏱️ Total Test Time: {summary['total_test_time']} seconds")
        print(f"🖥️ Services: {summary['services']['online']}/{summary['services']['total']} online ({summary['services']['connectivity_rate']}%)")
        print(f"🔄 Interactions: {summary['interactions']['successful']}/{summary['interactions']['total']} successful ({summary['interactions']['success_rate']}%)")
        print(f"🏥 Overall Status: {summary['overall_status'].upper()}")
        
        if summary['overall_status'] != 'healthy':
            print("\n⚠️ Issues found:")
            for service_key, result in self.test_results.items():
                if service_key == "interactions":
                    for test_name, test_result in result.items():
                        if test_result.get("status") != "success":
                            print(f"   ❌ {test_result['description']}: {test_result.get('error', 'Unknown error')}")
                elif isinstance(result, dict) and result.get("status") != "online":
                    print(f"   ❌ {result['service']}: {result.get('error', 'Connection failed')}")
        
        print(f"\n💾 Detailed report saved to: system_connectivity_report.json")
        
        return summary

async def main():
    """Main test function"""
    tester = SystemConnectivityTester()
    await tester.run_comprehensive_test()

if __name__ == "__main__":
    asyncio.run(main())
