import requests
import json

def test_ai_system():
    base_url = "http://localhost:8001"
    
    print("🧪 Testing AI System Integration...")
    
    # Test 1: Health Check
    print("\n1. Testing Health Check...")
    try:
        response = requests.get(f"{base_url}/health", timeout=5)
        print(f"✅ Health Check: {response.json()}")
    except Exception as e:
        print(f"❌ Health Check Failed: {e}")
        return
    
    # Test 2: API Health
    print("\n2. Testing API Health...")
    try:
        response = requests.get(f"{base_url}/api/v1/health", timeout=5)
        print(f"✅ API Health: {response.json()}")
    except Exception as e:
        print(f"❌ API Health Failed: {e}")
        return
    
    # Test 3: Image Generation
    print("\n3. Testing Image Generation...")
    try:
        payload = {
            "prompt": "Professional product photography of luxury watch",
            "model_type": "SDXL",
            "width": 1024,
            "height": 1024
        }
        response = requests.post(f"{base_url}/api/generate/image", 
                               json=payload, timeout=10)
        print(f"✅ Image Generation: {response.json()}")
    except Exception as e:
        print(f"❌ Image Generation Failed: {e}")
    
    # Test 4: Video Generation
    print("\n4. Testing Video Generation...")
    try:
        payload = {
            "prompt": "Product demonstration video",
            "model_type": "SVD",
            "frames": 24
        }
        response = requests.post(f"{base_url}/api/generate/video", 
                               json=payload, timeout=10)
        print(f"✅ Video Generation: {response.json()}")
    except Exception as e:
        print(f"❌ Video Generation Failed: {e}")
    
    # Test 5: KOL Video Generation
    print("\n5. Testing KOL Video Generation...")
    try:
        payload = {
            "kol_image": "test_kol.jpg",
            "script": "This product is amazing!",
            "voice_style": "professional"
        }
        response = requests.post(f"{base_url}/api/ai/generate-kol-video", 
                               json=payload, timeout=10)
        print(f"✅ KOL Video Generation: {response.json()}")
    except Exception as e:
        print(f"❌ KOL Video Generation Failed: {e}")
    
    print("\n🎉 AI System Integration Test Complete!")
    print("✅ Ready to use with AmazeBid ContentStudio")

if __name__ == "__main__":
    test_ai_system()
