#!/bin/bash
echo "🧺 Démarrage OMEGA PRESSING (Port 8087)..."
pkill -f "0.0.0.0:8087"
cd /root/shared/htdocs/apachewsl2026/pressing/public 2>/dev/null || mkdir -p /root/shared/htdocs/apachewsl2026/pressing/public
nohup php -S 0.0.0.0:8087 > /root/omega_pressing.log 2>&1 &
echo "✅ Pressing disponible sur http://localhost:8087"
