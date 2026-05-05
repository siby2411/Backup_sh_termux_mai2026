#!/bin/bash
# /root/start_omega.sh

LOG_DIR="/root/logs_apps"
HTDOCS="/root/shared/htdocs"

mkdir -p "$LOG_DIR"

echo "🚀 Démarrage Omega Business Suite..."

# Nettoyage
pkill -f "manage.py runserver" 2>/dev/null
pkill -f cloudflared 2>/dev/null
sleep 2

# Lancement des applications
cd $HTDOCS/scanner2026 && source venv/bin/activate && nohup python3 manage.py runserver 0.0.0.0:8000 > $LOG_DIR/scanner.log 2>&1 &
cd /root/analyse_medicale && source venv/bin/activate && nohup python3 manage.py runserver 0.0.0.0:8001 > $LOG_DIR/analyse.log 2>&1 &
cd /root/cabinet_radiologie && source venv/bin/activate && nohup python3 manage.py runserver 0.0.0.0:8002 > $LOG_DIR/radio.log 2>&1 &
cd /root/clinique_dentaire && source venv/bin/activate && nohup python3 manage.py runserver 0.0.0.0:8003 > $LOG_DIR/dentaire.log 2>&1 &

sleep 8

# Tunnels
nohup cloudflared tunnel --url http://localhost:8000 > $LOG_DIR/tunnel_scanner.log 2>&1 &
nohup cloudflared tunnel --url http://localhost:8001 > $LOG_DIR/tunnel_analyse.log 2>&1 &
nohup cloudflared tunnel --url http://localhost:8002 > $LOG_DIR/tunnel_radio.log 2>&1 &
nohup cloudflared tunnel --url http://localhost:8003 > $LOG_DIR/tunnel_dentaire.log 2>&1 &

sleep 30

echo ""
echo "🌍 URLS D'ACCÈS:"
echo "   Scanner: $(grep -o 'https://[-a-z0-9]*\.trycloudflare\.com' $LOG_DIR/tunnel_scanner.log | head -1)"
echo "   Analyse: $(grep -o 'https://[-a-z0-9]*\.trycloudflare\.com' $LOG_DIR/tunnel_analyse.log | head -1)"
echo "   Radio:   $(grep -o 'https://[-a-z0-9]*\.trycloudflare\.com' $LOG_DIR/tunnel_radio.log | head -1)"
echo "   Dentaire: $(grep -o 'https://[-a-z0-9]*\.trycloudflare\.com' $LOG_DIR/tunnel_dentaire.log | head -1)"
echo ""
echo "✅ Omega Business Suite démarrée"
