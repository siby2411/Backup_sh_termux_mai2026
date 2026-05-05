#!/bin/bash

# ==============================
# CONFIGURATION
# ==============================
LOG_DIR="/root/logs_apps"
HTDOCS="/root/shared/htdocs"

mkdir -p "$LOG_DIR"

echo "===================================================="
echo "🚀 LANCEMENT OMEGA - APPLICATIONS PYTHON + CLOUDFLARE"
echo "===================================================="

# ==============================
# 1. NETTOYAGE (SANS TOUCHER APACHE/MARIADB)
# ==============================
echo "🧹 Nettoyage des processus Python et tunnels..."
pkill -9 python3 2>/dev/null
pkill -9 python 2>/dev/null
pkill -9 cloudflared 2>/dev/null
sleep 3

# ==============================
# 2. FONCTION DE LANCEMENT
# ==============================
lancer_service() {
    local chemin=$1
    local port=$2
    local nom=$3

    if [ -d "$chemin" ]; then
        echo "🚀 Démarrage de $nom (Port $port)..."
        cd "$chemin" || return

        # Détection automatique du Python (venv ou système)
        if [ -f "venv/bin/python" ]; then
            PYTHON="venv/bin/python"
        else
            PYTHON="python3"
        fi

        # Vérifie si projet Django
        if [ -f "manage.py" ]; then
            nohup $PYTHON manage.py runserver 127.0.0.1:$port --noreload > "$LOG_DIR/$nom.log" 2>&1 &
        else
            echo "⚠️  manage.py introuvable dans $nom"
            return
        fi

        sleep 5

        # Tunnel Cloudflare
        echo "🌐 Tunnel Cloudflare pour $nom..."
        nohup cloudflared tunnel --url http://127.0.0.1:$port > "$LOG_DIR/tunnel_$nom.log" 2>&1 &

        sleep 3
        echo "  [OK] $nom lancé"
    else
        echo "❌ Dossier introuvable : $chemin"
    fi
}

# ==============================
# 3. LANCEMENT DES APPLICATIONS
# ==============================

# Apps dans /root
lancer_service "/root/analyse_medicale" 5003 "analyses"
lancer_service "/root/cabinet_radiologie" 5004 "radiologie"
lancer_service "/root/clinique_dentaire" 5005 "dentaire"

# App dans htdocs
lancer_service "$HTDOCS/scanner2026" 8000 "scanner"

# ==============================
# 4. AFFICHAGE DES URLS
# ==============================
echo -e "\n⏳ Génération des URLs Cloudflare..."
sleep 15

echo -e "\n===================================================="
echo "🌍 URLS D’ACCÈS INTERNET"
echo "===================================================="
printf "%-15s | %s\n" "APPLICATION" "URL"
echo "----------------------------------------------------"

for logfile in $LOG_DIR/tunnel_*.log; do
    app=$(basename "$logfile" | sed 's/tunnel_//' | sed 's/.log//')
    url=$(grep -o 'https://[-a-z0-9.]*\.trycloudflare.com' "$logfile" | head -n 1)

    if [ -z "$url" ]; then
        printf "%-15s | %s\n" "$app" "⏳ En attente..."
    else
        printf "%-15s | %s\n" "$app" "$url"
    fi
done

echo "===================================================="
