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
# 1. NETTOYAGE COMPLET
# ==============================
echo "🧹 Nettoyage des processus..."
pkill -9 -f "python.*manage.py runserver" 2>/dev/null
pkill -9 -f "cloudflared tunnel" 2>/dev/null
sleep 3

# ==============================
# 2. FONCTION DE LANCEMENT AMÉLIORÉE
# ==============================
lancer_service() {
    local chemin=$1
    local port=$2
    local nom=$3
    
    echo ""
    echo "=========================================="
    echo "📦 Traitement de: $nom"
    echo "=========================================="

    if [ ! -d "$chemin" ]; then
        echo "❌ Dossier introuvable : $chemin"
        return 1
    fi

    cd "$chemin" || return 1
    
    # Vérifier manage.py
    if [ ! -f "manage.py" ]; then
        echo "❌ manage.py introuvable dans $chemin"
        return 1
    fi
    
    # Détection Python
    if [ -f "venv/bin/python" ]; then
        PYTHON="venv/bin/python"
        echo "✅ Utilisation de venv"
    else
        PYTHON="python3"
        echo "✅ Utilisation de python3 système"
    fi
    
    # Tuer les processus existants sur ce port
    fuser -k $port/tcp 2>/dev/null
    
    # Lancer Django sur 0.0.0.0 (important pour cloudflared)
    echo "🚀 Lancement Django sur 0.0.0.0:$port"
    nohup $PYTHON manage.py runserver 0.0.0.0:$port > "$LOG_DIR/${nom}_django.log" 2>&1 &
    local pid=$!
    
    # Attendre le démarrage
    echo "⏳ Attente démarrage (10 sec)..."
    sleep 10
    
    # Vérifier si le serveur répond
    if curl -s "http://127.0.0.1:$port" > /dev/null 2>&1; then
        echo "✅ Serveur $nom répond sur port $port"
    else
        echo "⚠️ Serveur $nom ne répond pas, vérification des logs:"
        tail -10 "$LOG_DIR/${nom}_django.log"
        return 1
    fi
    
    # Lancer tunnel Cloudflare
    echo "🌐 Démarrage tunnel Cloudflare pour $nom..."
    nohup cloudflared tunnel --url http://localhost:$port > "$LOG_DIR/tunnel_${nom}.log" 2>&1 &
    
    echo "✅ $nom lancé (PID: $pid)"
    return 0
}

# ==============================
# 3. DÉMARRAGE DE CHAQUE SERVICE
# ==============================

# Attendre un peu entre chaque pour éviter les conflits
lancer_service "/root/analyse_medicale" 5003 "analyses"
sleep 3

lancer_service "/root/cabinet_radiologie" 5004 "radiologie"
sleep 3

lancer_service "/root/clinique_dentaire" 5005 "dentaire"
sleep 3

lancer_service "$HTDOCS/scanner2026" 8000 "scanner"
sleep 3

# ==============================
# 4. VÉRIFICATION FINALE
# ==============================
echo ""
echo "===================================================="
echo "🔍 VÉRIFICATION DES SERVICES"
echo "===================================================="

for port in 5003 5004 5005 8000; do
    if curl -s "http://127.0.0.1:$port" > /dev/null 2>&1; then
        echo "✅ Port $port: Service actif"
    else
        echo "❌ Port $port: Service INACTIF"
    fi
done

# ==============================
# 5. RÉCUPÉRATION DES URLS
# ==============================
echo ""
echo "⏳ Récupération des URLs Cloudflare (30 sec)..."
sleep 30

echo ""
echo "===================================================="
echo "🌍 URLS D'ACCÈS INTERNET"
echo "===================================================="
printf "%-20s | %s\n" "APPLICATION" "URL"
echo "----------------------------------------------------"

for logfile in $LOG_DIR/tunnel_*.log; do
    if [ -f "$logfile" ]; then
        app=$(basename "$logfile" | sed 's/tunnel_//' | sed 's/.log//')
        url=$(grep -o 'https://[-a-z0-9.]*\.trycloudflare.com' "$logfile" | head -n 1)
        
        if [ -n "$url" ]; then
            printf "%-20s | %s\n" "$app" "$url"
        else
            printf "%-20s | %s\n" "$app" "❌ Tunnel non créé"
        fi
    fi
done

echo "===================================================="
echo "📝 Logs Django: $LOG_DIR/*_django.log"
echo "📝 Logs Tunnels: $LOG_DIR/tunnel_*.log"
