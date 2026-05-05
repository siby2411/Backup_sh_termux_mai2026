#!/bin/bash
echo "📊 Démarrage OMEGA REPORTING EXPERT (Port 8085)..."
pkill -f "0.0.0.0:8085"
cd /root/shared/htdocs/apachewsl2026/report/public
nohup php -S 0.0.0.0:8085 > /root/omega_report.log 2>&1 &
echo "✅ Reporting SYSCOHADA sur http://localhost:8085"
