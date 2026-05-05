#!/bin/bash
LOG_DIR="/root/logs_apps"
mkdir -p $LOG_DIR

# Fonction de lancement robuste
start_app() {
    local path=$1; local port=$2; local name=$3
    echo "--- Tentative sur $name (Port $port) ---"
    if [ -d "$path" ]; then
        cd "$path"
        [ -d "venv" ] && source venv/bin/activate
        # Lancement de Django
        nohup python manage.py runserver 0.0.0.0:$port --noreload > "$LOG_DIR/$name.log" 2>&1 &
        sleep 2
        # Lancement du Tunnel
        nohup cloudflared tunnel --url http://127.0.0.1:$port > "$LOG_DIR/tunnel_$name.log" 2>&1 &
        echo "✅ Instance $name lancée."
        deactivate 2>/dev/null
    fi
}

# On relance les deux manquantes
start_app "/root/analyse_medicale" 5003 "analyses"
start_app "/root/cabinet_radiologie" 5004 "radiologie"

# On relance aussi la dentaire et le scanner pour avoir tous les liens frais
start_app "/root/clinique_dentaire" 5005 "dentaire"
start_app "/root/shared/htdocs/scanner2026" 8000 "scanner"

echo "⏳ Attente de 15s pour les URLs..."
sleep 15
echo -e "\n--- RÉCAPITULATIF DES LIENS ---"
grep -o 'https://[-a-z0-9.]*\.trycloudflare.com' $LOG_DIR/tunnel_*.log
