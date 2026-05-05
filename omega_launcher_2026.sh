#!/bin/bash
LOG_DIR="$HOME/logs_apps"
mkdir -p $LOG_DIR

echo "🧹 Nettoyage des anciens processus..."
pkill -9 python3; pkill -9 cloudflared
sleep 4

# Fonction pour lancer une application
start_app() {
    local path=$1
    local port=$2
    local name=$3
    
    if [ -d "$path" ]; then
        cd "$path"
        [ -d "venv" ] && source venv/bin/activate
        
        echo "🚀 Lancement de $name sur port $port..."
        # On utilise --noreload pour stabiliser la RAM
        nohup python manage.py runserver 0.0.0.0:$port --noreload > "$LOG_DIR/$name.log" 2>&1 &
        
        # On force 127.0.0.1 pour le tunnel
        nohup cloudflared tunnel --url http://127.0.0.1:$port > "$LOG_DIR/tunnel_$name.log" 2>&1 &
        deactivate 2>/dev/null
    fi
}

# --- EXÉCUTION ---
start_app "/root/analyse_medicale" 5003 "analyses"
start_app "/root/cabinet_radiologie" 5004 "radiologie"
start_app "/root/clinique_dentaire" 5005 "dentaire"
start_app "/root/shared/htdocs/scanner2026" 8000 "scanner"

echo "⏳ Attente de 15 secondes pour Cloudflare..."
sleep 15

echo -e "\n--- VOS NOUVEAUX LIENS ---"
grep -o 'https://[-a-z0-9.]*\.trycloudflare.com' $LOG_DIR/tunnel_*.log | uniq
