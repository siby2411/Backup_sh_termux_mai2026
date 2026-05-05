#!/bin/bash

# --- CONFIGURATION ---
HTDOCS="$HOME/shared/htdocs"
ROOT_DIR="$HOME"
LOG_DIR="$HOME/logs_apps"
mkdir -p $LOG_DIR

echo "===================================================="
echo "☁️  MASTER GLOBAL CLOUDFLARE - ACCÈS INTERNET"
echo "===================================================="

# --- 1. NETTOYAGE ---
echo "🧹 Arrêt des services et des tunnels existants..."
pkill -9 php; pkill -9 python3; pkill -9 flask; pkill -9 mysqld; pkill -9 cloudflared
sleep 2

# --- 2. BASE DE DONNÉES ---
echo "🗄️ Démarrage MariaDB..."
mkdir -p /var/run/mysqld && chown mysql:mysql /var/run/mysqld
mysqld_safe --user=mysql --skip-grant-tables --skip-networking=0 --address=127.0.0.1 > /dev/null 2>&1 &
sleep 8

# --- 3. FONCTION DE LANCEMENT LOCAL ---
launch_local() {
    local folder=$1
    local port=$2
    local path=""
    [ -d "$HTDOCS/$folder" ] && path="$HTDOCS/$folder" || path="$ROOT_DIR/$folder"

    if [ -d "$path" ]; then
        cd "$path"
        if [ -f "manage.py" ]; then
            nohup python3 manage.py runserver 0.0.0.0:$port --noreload > $LOG_DIR/$folder.log 2>&1 &
        elif [ -f "app.py" ] || [ -f "run.py" ]; then
            local entry=$( [ -f "run.py" ] && echo "run.py" || echo "app.py" )
            nohup python3 -m flask --app $entry run --host=0.0.0.0 --port=$port > $LOG_DIR/$folder.log 2>&1 &
        else
            nohup php -S 0.0.0.0:$port > /dev/null 2>&1 &
        fi
        echo "  [OK] $folder démarré localement (Port $port)"
    fi
}

# --- 4. DÉMARRAGE DES SERVICES ---
echo "🚀 Lancement de la flotte d'applications..."
launch_local "apachewsl2026" 8080
launch_local "gestion-immobiliere" 8000
launch_local "analyse_medicale" 8003
launch_local "cabinet_radiologie" 8004
launch_local "clinique_dentaire" 8005
launch_local "hotel" 5005
launch_local "commercial_pandas" 5006
sleep 5

# --- 5. EXPOSITION CLOUDFLARE ET RÉCUPÉRATION URL ---
declare -A TUNNELS
expose() {
    local port=$1
    local name=$2
    echo "🌐 Ouverture du tunnel pour : $name..."
    nohup cloudflared tunnel --url http://localhost:$port > $LOG_DIR/tunnel_$name.log 2>&1 &
}

# Lancer les tunnels
expose 8080 "PORTAIL_CENTRAL"
expose 8000 "IMMOBILIER"
expose 8003 "ANALYSES_MED"
expose 8004 "RADIOLOGIE"
expose 8005 "DENTAIRE"
expose 5005 "HOTEL"
expose 5006 "COMMERCIAL"

echo "⏳ Génération des liens Internet (veuillez patienter)..."
sleep 12 # Temps nécessaire à Cloudflare pour répondre

# --- 6. AFFICHAGE DU TABLEAU DES URLS ---
echo -e "\n===================================================="
echo -e "🔗 VOS APPLICATIONS SONT ACCESSIBLES ICI :"
echo -e "===================================================="
printf "%-20s | %s\n" "APPLICATION" "URL CLOUDFLARE"
echo "----------------------------------------------------"

for logfile in $LOG_DIR/tunnel_*.log; do
    app_name=$(basename "$logfile" .log | sed 's/tunnel_//')
    # Extraction de l'URL dans le log
    url=$(grep -o 'https://[-a-z0-9.]*\.trycloudflare.com' "$logfile" | head -n 1)
    
    if [ -z "$url" ]; then
        printf "%-20s | %s\n" "$app_name" "⏳ En attente ou erreur..."
    else
        printf "%-20s | %s\n" "$app_name" "$url"
    fi
done
echo -e "====================================================\n"

