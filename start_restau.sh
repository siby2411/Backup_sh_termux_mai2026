#!/bin/bash
echo "🍽️ Démarrage OMEGA RESTAU (Port 8086)..."
pkill -f "0.0.0.0:8086"
cd /root/shared/htdocs/apachewsl2026/restau/public 2>/dev/null || mkdir -p /root/shared/htdocs/apachewsl2026/restau/public
nohup php -S 0.0.0.0:8086 > /root/omega_restau.log 2>&1 &
echo "✅ Restaurant disponible sur http://localhost:8086"
