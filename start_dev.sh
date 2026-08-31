#!/bin/bash
export PYTHONPATH=./apps
export DJANGO_SETTINGS_MODULE=maxkb.settings
export MAXKB_CONFIG_TYPE=ENV
export MAXKB_DB_NAME=maxkb
export MAXKB_DB_HOST=127.0.0.1
export MAXKB_DB_PORT=5432
export MAXKB_DB_USER=root
export MAXKB_DB_PASSWORD="Password123@postgres"
export MAXKB_REDIS_HOST=127.0.0.1
export MAXKB_REDIS_PORT=6379
export MAXKB_REDIS_PASSWORD=""
export MAXKB_DEBUG=True
export SERVER_NAME=web

echo "🚀 正在启动 煤小聪 专属开发后端 (端口8088)..."
./venv/bin/python main.py dev
