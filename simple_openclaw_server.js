#!/usr/bin/env node

/**
 * Simple OpenClaw-like Server
 * A lightweight alternative when full OpenClaw build is not available
 */

const express = require('express');
const cors = require('cors');
const path = require('path');

const app = express();
const PORT = 3002; // Alternative port to avoid conflicts

// Middleware
app.use(cors());
app.use(express.json());

// Basic OpenClaw-like endpoints
app.get('/health', (req, res) => {
    res.json({
        status: 'healthy',
        service: 'Simple OpenClaw Server',
        version: '1.0.0',
        timestamp: new Date().toISOString(),
        endpoints: [
            'GET /health',
            'GET /',
            'GET /api/providers',
            'POST /api/chat',
            'GET /api/channels'
        ]
    });
});

app.get('/', (req, res) => {
    res.json({
        name: 'Simple OpenClaw Server',
        description: 'Lightweight AI gateway for CascadeProjects',
        status: 'running',
        port: PORT,
        features: [
            'AI Provider Gateway',
            'Channel Management',
            'Message Routing',
            'Health Monitoring'
        ]
    });
});

// Mock providers endpoint
app.get('/api/providers', (req, res) => {
    res.json({
        providers: [
            {
                id: 'openai',
                name: 'OpenAI',
                status: 'available',
                models: ['gpt-4', 'gpt-3.5-turbo']
            },
            {
                id: 'anthropic',
                name: 'Anthropic',
                status: 'available',
                models: ['claude-3-opus', 'claude-3-sonnet']
            },
            {
                id: 'google',
                name: 'Google AI',
                status: 'available',
                models: ['gemini-pro']
            }
        ]
    });
});

// Mock chat endpoint
app.post('/api/chat', (req, res) => {
    const { message, provider, model } = req.body;
    
    res.json({
        id: Date.now().toString(),
        provider: provider || 'openai',
        model: model || 'gpt-3.5-turbo',
        response: `This is a mock response from ${provider || 'openai'} using ${model || 'gpt-3.5-turbo'}. Original message: "${message}"`,
        timestamp: new Date().toISOString(),
        usage: {
            prompt_tokens: message ? message.length : 0,
            completion_tokens: 50,
            total_tokens: message ? message.length + 50 : 50
        }
    });
});

// Mock channels endpoint
app.get('/api/channels', (req, res) => {
    res.json({
        channels: [
            {
                id: 'console',
                name: 'Console',
                type: 'terminal',
                status: 'active'
            },
            {
                id: 'web',
                name: 'Web Interface',
                type: 'http',
                status: 'active'
            },
            {
                id: 'api',
                name: 'API',
                type: 'rest',
                status: 'active'
            }
        ]
    });
});

// Error handling
app.use((err, req, res, next) => {
    console.error('Error:', err);
    res.status(500).json({
        error: 'Internal server error',
        message: err.message,
        timestamp: new Date().toISOString()
    });
});

// 404 handler
app.use((req, res) => {
    res.status(404).json({
        error: 'Not found',
        message: `Endpoint ${req.method} ${req.path} not found`,
        available_endpoints: [
            'GET /health',
            'GET /',
            'GET /api/providers',
            'POST /api/chat',
            'GET /api/channels'
        ]
    });
});

// Start server
app.listen(PORT, () => {
    console.log(`🤖 Simple OpenClaw Server running on http://localhost:${PORT}`);
    console.log(`📋 Available endpoints:`);
    console.log(`  - GET  http://localhost:${PORT}/health`);
    console.log(`  - GET  http://localhost:${PORT}/`);
    console.log(`  - GET  http://localhost:${PORT}/api/providers`);
    console.log(`  - POST http://localhost:${PORT}/api/chat`);
    console.log(`  - GET  http://localhost:${PORT}/api/channels`);
    console.log(`\n💡 This is a lightweight alternative to the full OpenClaw build`);
    console.log(`🔧 For full OpenClaw features, install WSL and run: npm run build`);
});

// Graceful shutdown
process.on('SIGINT', () => {
    console.log('\n🛑 Shutting down Simple OpenClaw Server...');
    process.exit(0);
});

process.on('SIGTERM', () => {
    console.log('\n🛑 Shutting down Simple OpenClaw Server...');
    process.exit(0);
});
