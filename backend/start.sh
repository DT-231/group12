#!/bin/bash
# Simple start script - ensures we're in the right directory

cd "$(dirname "$0")"
echo "Starting from directory: $(pwd)"
echo "Using .env file at: $(pwd)/.env"

# Kill any existing process on port 8000
lsof -ti:8000 | xargs kill -9 2>/dev/null

# Start backend
exec ./venv/bin/python main.py
