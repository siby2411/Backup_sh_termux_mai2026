#!/bin/bash

ROOT_DIR="/root"
LOG_DIR="$HOME/logs_apps"
mkdir -p $LOG_DIR

echo "===================================================="
echo "☁️  MASTER GLOBAL CLOUDFLARE - ACCÈS INTERNET"
echo "===================================================="

# --- 1. NETTOYAGE ---
echo "🧹 Arrêt des services et des tunnels existants..."
pkill -9 python3; pkill -9 flask; pkill -9 cloudflared
sleep 2

# --- 2. DÉMARRAGE DE POSTGRESQL ---
echo "🐘 Démarrage de PostgreSQL..."
service postgresql restart
sleep 5

# --- 3. FONCTION DE LANCEMENT LOCAL ---
launch_local() {
    local folder=$1
    local port=$2
    local path="$ROOT_DIR/$folder"

    # Cas spécial pour scanner2026
    if [ "$folder" = "scanner2026" ]; then
        path="/root/shared/htdocs/scanner2026"
    fi

    if [ -d "$path" ]; then
        cd "$path" || { echo "  [ERREUR] Impossible d'accéder à $path"; return 1; }

        if [ -f "manage.py" ]; then
            echo "  [INFO] Activation de l'environnement virtuel pour $folder..."
            source venv/bin/activate
            echo "  [INFO] Installation de Django si nécessaire..."
            pip install django > /dev/null 2>&1
            echo "  [INFO] Démarrage de Django pour $folder (port $port)..."
            nohup python manage.py runserver 0.0.0.0:$port --noreload > $LOG_DIR/$folder.log 2>&1 &
        elif [ -f "app.py" ] || [ -f "run.py" ]; then
            local entry=$( [ -f "run.py" ] && echo "run.py" || echo "app.py" )
            echo "  [INFO] Démarrage de Flask pour $folder (port $port)..."
            nohup python3 -m flask --app $entry run --host=0.0.0.0 --port=$port > $LOG_DIR/$folder.log 2>&1 &
        else
            echo "  [ERREUR] Aucun fichier de démarrage (manage.py/app.py/run.py) trouvé dans $folder"
            return 1
        fi
        sleep 3
        # Vérification simplifiée (sans ss/netstat)
        if pgrep -f "python.*$port" > /dev/null; then
            echo "  [OK] $folder démarré avec succès (Port $port)"
        else
            echo "  [ERREUR] $folder n'a pas démarré sur le port $port (voir $LOG_DIR/$folder.log)"
        fi
    else
        echo "  [ERREUR] Dossier $folder introuvable"
    fi
}

# --- 4. DÉMARRAGE DES SERVICES ---
echo "🚀 Lancement de la flotte d'applications..."
launch_local "analyse_medicale" 5007
launch_local "cabinet_radiologie" 5004
launch_local "clinique_dentaire" 5008
launch_local "scanner2026" 5009
sleep 5

# --- 5. EXPOSITION CLOUDFLARE ---
declare -A TUNNELS
expose() {
    local port=$1
    local name=$2
    echo "🌐 Ouverture du tunnel pour : $name..."
    nohup cloudflared tunnel --url http://localhost:$port > $LOG_DIR/tunnel_$name.log 2>&1 &
}

expose 5007 "ANALYSES_MED"
expose 5004 "RADIOLOGIE"
expose 5008 "DENTAIRE"
expose 5009 "SCANNER2026"

echo "⏳ Génération des liens Internet (veuillez patienter)..."
sleep 12

# --- 6. AFFICHAGE DES URLS ---
echo -e "\n===================================================="
echo -e "🔗 VOS APPLICATIONS SONT ACCESSIBLES ICI :"
echo -e "===================================================="
printf "%-20s | %s\n" "APPLICATION" "URL CLOUDFLARE"
echo "----------------------------------------------------"

for logfile in $LOG_DIR/tunnel_*.log; do
    app_name=$(basename "$logfile" .log | sed 's/tunnel_//')
    url=$(grep -o 'https://[-a-z0-9.]*\.trycloudflare.com' "$logfile" | head -n 1)
    if [ -z "$url" ]; then
        printf "%-20s | %s\n" "$app_name" "⏳ En attente ou erreur..."
    else
        printf "%-20s | %s\n" "$app_name" "$url"
    fi
done
echo -e "====================================================\n"
