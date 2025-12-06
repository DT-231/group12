#!/bin/bash
# Quick start script for development

echo "🚀 Starting CEO Dashboard Development Environment..."

# Check if virtual environment exists
if [ ! -d "venv" ]; then
    echo "📦 Creating virtual environment..."
    python3 -m venv venv
fi

# Activate virtual environment
echo "🔧 Activating virtual environment..."
source venv/bin/activate

# Install dependencies
echo "📥 Installing dependencies..."
pip install -r requirements.txt

# Check .env file
if [ ! -f ".env" ]; then
    echo "⚠️  .env file not found! Copying from .env.example..."
    cp .env.example .env
    echo "✏️  Please edit .env file with your database credentials"
    exit 1
fi

# Start backend server
echo "🌐 Starting FastAPI server..."
echo "📊 API Documentation: http://localhost:8000/api/v1/docs"
python main.py
