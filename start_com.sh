#!/bin/bash
echo "💼 Démarrage OMEGA GESTCOM (Port 8088)..."
pkill -f "0.0.0.0:8088"
cd /root/shared/htdocs/apachewsl2026/gestcom/public 2>/dev/null || mkdir -p /root/shared/htdocs/apachewsl2026/gestcom/public
nohup php -S 0.0.0.0:8088 > /root/omega_gestcom.log 2>&1 &
echo "✅ Gestion Commerciale sur http://localhost:8088"
