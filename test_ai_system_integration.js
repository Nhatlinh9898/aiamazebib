// Test AI System Integration Script
// Run this script to verify AI System endpoints are working

const BASE_URL = 'http://localhost:8001';

async function testAISystemHealth() {
    console.log('🔍 Testing AI System Health...');
    
    try {
        const response = await fetch(`${BASE_URL}/api/v1/health`, {
            method: 'GET',
            timeout: 5000
        });
        
        if (response.ok) {
            const health = await response.json();
            console.log('✅ AI System is healthy:', health);
            return true;
        } else {
            console.log('❌ AI System health check failed:', response.status);
            return false;
        }
    } catch (error) {
        console.log('❌ AI System not reachable:', error.message);
        return false;
    }
}

async function testImageGeneration() {
    console.log('🎨 Testing Image Generation...');
    
    try {
        const response = await fetch(`${BASE_URL}/api/generate/image`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
            },
            body: JSON.stringify({
                prompt: 'Professional product photography of a luxury watch, studio lighting, 4K resolution',
                width: 1024,
                height: 1024,
                steps: 25,
                cfg_scale: 7.5,
                seed: -1,
                model_type: 'SDXL'
            }),
            timeout: 30000
        });
        
        if (response.ok) {
            const result = await response.json();
            console.log('✅ Image generation started:', result);
            console.log('📋 Task ID:', result.task_id);
            console.log('🔗 Download URL:', `${BASE_URL}/api/generate/download/${result.task_id}`);
            return result;
        } else {
            console.log('❌ Image generation failed:', response.status);
            const error = await response.text();
            console.log('Error details:', error);
            return null;
        }
    } catch (error) {
        console.log('❌ Image generation error:', error.message);
        return null;
    }
}

async function testVideoGeneration() {
    console.log('🎬 Testing Video Generation...');
    
    try {
        const response = await fetch(`${BASE_URL}/api/generate/video`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
            },
            body: JSON.stringify({
                prompt: 'Professional product video showing a smartphone features, smooth camera movements',
                width: 512,
                height: 512,
                frames: 24,
                steps: 20,
                cfg_scale: 7.5,
                seed: -1,
                model_type: 'SVD'
            }),
            timeout: 60000
        });
        
        if (response.ok) {
            const result = await response.json();
            console.log('✅ Video generation started:', result);
            console.log('📋 Task ID:', result.task_id);
            console.log('🔗 Download URL:', `${BASE_URL}/api/generate/download/${result.task_id}`);
            return result;
        } else {
            console.log('❌ Video generation failed:', response.status);
            const error = await response.text();
            console.log('Error details:', error);
            return null;
        }
    } catch (error) {
        console.log('❌ Video generation error:', error.message);
        return null;
    }
}

async function testKOLVideoGeneration() {
    console.log('🎭 Testing KOL Video Generation...');
    
    try {
        const response = await fetch(`${BASE_URL}/api/ai/generate-kol-video`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
            },
            body: JSON.stringify({
                kol_image: 'https://example.com/kol-photo.jpg', // Replace with actual image
                script: 'This amazing product really changed my life! Highly recommend it.',
                voice_style: 'professional',
                product_info: {
                    title: 'Luxury Watch',
                    category: 'electronics',
                    description: 'Premium smartwatch with health tracking'
                }
            }),
            timeout: 120000 // 2 minutes for KOL video
        });
        
        if (response.ok) {
            const result = await response.json();
            console.log('✅ KOL video generation started:', result);
            console.log('📋 Job ID:', result.job_id);
            console.log('🔗 Download URL:', `${BASE_URL}/api/ai/download/${result.job_id}`);
            return result;
        } else {
            console.log('❌ KOL video generation failed:', response.status);
            const error = await response.text();
            console.log('Error details:', error);
            return null;
        }
    } catch (error) {
        console.log('❌ KOL video generation error:', error.message);
        return null;
    }
}

async function checkTaskStatus(taskId) {
    console.log(`📋 Checking task status for: ${taskId}`);
    
    try {
        const response = await fetch(`${BASE_URL}/api/generate/status/${taskId}`, {
            method: 'GET',
            timeout: 5000
        });
        
        if (response.ok) {
            const status = await response.json();
            console.log('📊 Task Status:', status);
            return status;
        } else {
            console.log('❌ Failed to check task status:', response.status);
            return null;
        }
    } catch (error) {
        console.log('❌ Task status check error:', error.message);
        return null;
    }
}

async function runIntegrationTests() {
    console.log('🚀 Starting AI System Integration Tests...\n');
    
    // Test 1: Health Check
    const isHealthy = await testAISystemHealth();
    console.log('');
    
    if (!isHealthy) {
        console.log('❌ AI System is not available. Please check if the AI System is running on localhost:8001');
        console.log('💡 To start AI System: cd ai_system/amaze_bid_integration && docker-compose up -d');
        return;
    }
    
    // Test 2: Image Generation
    const imageResult = await testImageGeneration();
    console.log('');
    
    // Test 3: Video Generation  
    const videoResult = await testVideoGeneration();
    console.log('');
    
    // Test 4: KOL Video Generation (optional)
    const kolResult = await testKOLVideoGeneration();
    console.log('');
    
    // Test 5: Check task status if we have results
    if (imageResult?.task_id) {
        await checkTaskStatus(imageResult.task_id);
        console.log('');
    }
    
    if (videoResult?.task_id) {
        await checkTaskStatus(videoResult.task_id);
        console.log('');
    }
    
    console.log('🎉 Integration tests completed!');
    console.log('\n📋 Summary:');
    console.log('- ✅ AI System Health:', isHealthy ? 'PASS' : 'FAIL');
    console.log('- ✅ Image Generation:', imageResult ? 'PASS' : 'FAIL');
    console.log('- ✅ Video Generation:', videoResult ? 'PASS' : 'FAIL');
    console.log('- ✅ KOL Video Generation:', kolResult ? 'PASS' : 'FAIL');
    
    console.log('\n🔗 Next Steps:');
    console.log('1. If all tests pass, the AI System integration is ready!');
    console.log('2. Update AmazeBid frontend to use AI System endpoints');
    console.log('3. Test the complete integration in the ContentStudioModal');
}

// Run tests if this script is executed directly
if (typeof window === 'undefined') {
    // Node.js environment
    runIntegrationTests().catch(console.error);
} else {
    // Browser environment
    console.log('🌐 Running in browser. Use runIntegrationTests() function manually.');
    window.runAIIntegrationTests = runIntegrationTests;
}

// Export for use in other modules
if (typeof module !== 'undefined' && module.exports) {
    module.exports = {
        testAISystemHealth,
        testImageGeneration,
        testVideoGeneration,
        testKOLVideoGeneration,
        checkTaskStatus,
        runIntegrationTests
    };
}
