#!/bin/bash

echo "🛑 Arrêt d'Omega Business Suite..."

pkill -f "manage.py runserver" 2>/dev/null
pkill -f cloudflared 2>/dev/null

sleep 2

echo "✅ Tous les services sont arrêtés"
