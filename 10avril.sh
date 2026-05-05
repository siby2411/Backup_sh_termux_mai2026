#!/bin/bash
# start_all_apps.sh

LOG_DIR="/root/logs_apps"
mkdir -p "$LOG_DIR"

echo "===================================================="
echo "🚀 DÉMARRAGE DE TOUS LES SERVICES"
echo "===================================================="

# 1. PostgreSQL
echo "1. Démarrage PostgreSQL..."
su - postgres -c "/usr/lib/postgresql/16/bin/pg_ctl -D /var/lib/postgresql/16/main start" 2>/dev/null
sleep 5

# 2. Nettoyage
echo "2. Nettoyage des processus..."
pkill -f "manage.py runserver" 2>/dev/null
pkill -f cloudflared 2>/dev/null
sleep 2

# 3. Lancement des applications Django
lancer_app() {
    local chemin=$1
    local port=$2
    local nom=$3
    
    echo "📦 $nom sur port $port"
    cd "$chemin" || return
    
    if [ -f "venv/bin/python" ]; then
        source venv/bin/activate
    fi
    
    # Démarrer Django
    nohup python3 manage.py runserver 0.0.0.0:$port > "$LOG_DIR/${nom}.log" 2>&1 &
    echo "   PID: $!"
    sleep 3
    
    # Tester
    if curl -s "http://127.0.0.1:$port" > /dev/null 2>&1; then
        echo "   ✅ Répond sur port $port"
    else
        echo "   ⚠️ Vérifier $LOG_DIR/${nom}.log"
    fi
}

lancer_app "/root/analyse_medicale" 5003 "analyses"
lancer_app "/root/cabinet_radiologie" 5004 "radiologie"
lancer_app "/root/clinique_dentaire" 5005 "dentaire"
lancer_app "/root/shared/htdocs/scanner2026" 8000 "scanner"

# 4. Lancement des tunnels Cloudflare
echo ""
echo "🌐 Lancement des tunnels..."
sleep 5

lancer_tunnel() {
    local port=$1
    local nom=$2
    nohup cloudflared tunnel --url http://localhost:$port > "$LOG_DIR/tunnel_${nom}.log" 2>&1 &
    echo "   Tunnel $nom -> port $port"
}

lancer_tunnel 5003 "analyses"
lancer_tunnel 5004 "radiologie"
lancer_tunnel 5005 "dentaire"
lancer_tunnel 8000 "scanner"

# 5. Affichage des URLs
echo ""
echo "⏳ Récupération des URLs (20 sec)..."
sleep 20

echo ""
echo "===================================================="
echo "🌍 URLS D'ACCÈS"
echo "===================================================="

for log in $LOG_DIR/tunnel_*.log; do
    if [ -f "$log" ]; then
        app=$(basename "$log" | sed 's/tunnel_//' | sed 's/.log//')
        url=$(grep -o 'https://[-a-z0-9.]*\.trycloudflare.com' "$log" | head -1)
        if [ -n "$url" ]; then
            printf "%-20s : %s\n" "$app" "$url"
        fi
    fi
done

echo "===================================================="
