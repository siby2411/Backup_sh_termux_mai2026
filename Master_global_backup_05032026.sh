#!/bin/bash

# --- CONFIGURATION DES CHEMINS ---
HTDOCS="$HOME/shared/htdocs"
ROOT_DIR="$HOME"
LOG_DIR="$HOME/logs_apps"
mkdir -p $LOG_DIR

echo "===================================================="
echo "🌍 MASTER GLOBAL SYSTEM 2026 - FIX FLASK PORTS"
echo "===================================================="

# --- 1. NETTOYAGE RADICAL ---
echo "🧹 Nettoyage complet (Python, PHP, Flask, MariaDB)..."
pkill -9 php; pkill -9 python3; pkill -9 flask; pkill -9 mysqld
# Nettoyage forcé des ports récalcitrants
for port in 5000 5001 5005 5006 8000 8080; do
    fuser -k $port/tcp > /dev/null 2>&1
done
sleep 2

# --- 2. INFRASTRUCTURE BASE DE DONNÉES ---
echo "🗄️ Démarrage MariaDB..."
mkdir -p /var/run/mysqld && chown mysql:mysql /var/run/mysqld
mysqld_safe --user=mysql --skip-grant-tables --skip-networking=0 --address=127.0.0.1 > /dev/null 2>&1 &
sleep 10

# --- 3. MOTEUR DE LANCEMENT ---
launch_service() {
    local folder=$1
    local port=$2
    local path=""

    if [ -d "$HTDOCS/$folder" ]; then path="$HTDOCS/$folder"
    elif [ -d "$ROOT_DIR/$folder" ]; then path="$ROOT_DIR/$folder"
    fi

    if [ ! -z "$path" ]; then
        cd "$path"
        echo "🚀 Lancement de [$folder] sur Port $port..."
        
        if [ -f "manage.py" ]; then
            # Django
            nohup python3 manage.py runserver 0.0.0.0:$port --noreload > $LOG_DIR/$folder.log 2>&1 &
        elif [ -f "app.py" ] || [ -f "run.py" ]; then
            # Flask : On force l'hôte 0.0.0.0 et on désactive le debugger pour la stabilité
            local entry_file=$( [ -f "run.py" ] && echo "run.py" || echo "app.py" )
            nohup python3 -m flask --app $entry_file run --host=0.0.0.0 --port=$port --no-debugger > $LOG_DIR/$folder.log 2>&1 &
        else
            # PHP
            nohup php -S 0.0.0.0:$port > /dev/null 2>&1 &
        fi
        echo "  ✅ Lancé avec succès."
        sleep 3
    else
        echo "  ⚠️ Dossier [$folder] introuvable."
    fi
}

# --- 4. DÉPLOIEMENT ---

echo "--- [POLÊS PYTHON / DJANGO] ---"
launch_service "gestion-immobiliere" 8000
launch_service "analyse_medicale" 8003
launch_service "cabinet_radiologie" 8004
launch_service "clinique_dentaire" 8005

echo "--- [POLÊS FLASK - PORTS DÉCALÉS] ---"
# On évite 5000/5001 qui sont souvent bloqués par Android
launch_service "hotel" 5005
launch_service "commercial_pandas" 5006

echo "--- [PÔLE PHP] ---"
if [ -d "$HTDOCS/apachewsl2026" ]; then
    cd "$HTDOCS/apachewsl2026"
    nohup php -S 0.0.0.0:8080 > /dev/null 2>&1 &
    echo "  ✅ Portail Central : 8080"
    [ -d "restau" ] && cd restau && nohup php -S 0.0.0.0:8081 > /dev/null 2>&1 & && echo "  ✅ Restau : 8081"
    [ -d "pressing" ] && cd ../pressing && nohup php -S 0.0.0.0:8082 > /dev/null 2>&1 & && echo "  ✅ Pressing : 8082"
fi

echo "===================================================="
echo "✅ SYSTÈME MASTER GLOBAL PRÊT"
echo "👉 Hôtel est maintenant sur : http://localhost:5005"
echo "👉 Commercial est maintenant sur : http://localhost:5006"
echo "===================================================="
