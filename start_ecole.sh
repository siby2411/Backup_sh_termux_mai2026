#!/bin/bash
echo "🎓 Démarrage OMEGA ÉCOLE (Port 8089)..."
pkill -f "0.0.0.0:8089"
cd /root/shared/htdocs/apachewsl2026/report/public
nohup php -S 0.0.0.0:8089 > /root/omega_ecole.log 2>&1 &
echo "✅ Gestion École disponible sur http://localhost:8089/crud_etudiants.php"
