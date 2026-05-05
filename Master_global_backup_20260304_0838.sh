#!/bin/bash

# --- CONFIGURATION DES CHEMINS ---
HTDOCS="$HOME/shared/htdocs"
ROOT_DIR="$HOME"
LOG_DIR="$HOME/logs_apps"
mkdir -p $LOG_DIR

echo "===================================================="
echo "🌍 MASTER GLOBAL SYSTEM 2026 - ARCHITECTURE UNIFIÉE"
echo "===================================================="

# --- 1. NETTOYAGE RADICAL ---
echo "🧹 Nettoyage des processus en cours..."
pkill -9 php; pkill -9 python3; pkill -9 flask; pkill -9 mysqld
sleep 2

# --- 2. INFRASTRUCTURE BASE DE DONNÉES ---
echo "🗄️ Initialisation de MariaDB..."
mkdir -p /var/run/mysqld && chown mysql:mysql /var/run/mysqld
mysqld_safe --user=mysql --skip-grant-tables --skip-networking=0 --address=127.0.0.1 > /dev/null 2>&1 &
sleep 10

# --- 3. MOTEUR DE LANCEMENT INTELLIGENT ---
launch_service() {
    local folder=$1
    local port=$2
    local path=""

    # Recherche l'emplacement du projet
    if [ -d "$HTDOCS/$folder" ]; then
        path="$HTDOCS/$folder"
    elif [ -d "$ROOT_DIR/$folder" ]; then
        path="$ROOT_DIR/$folder"
    fi

    if [ ! -z "$path" ]; then
        cd "$path"
        echo "🚀 Démarrage de [$folder]..."
        
        # Cas 1: Django
        if [ -f "manage.py" ]; then
            nohup python3 manage.py runserver 0.0.0.0:$port --noreload > $LOG_DIR/$folder.log 2>&1 &
        # Cas 2: Flask (run.py)
        elif [ -f "run.py" ]; then
            export FLASK_APP=run.py
            nohup flask run --host=0.0.0.0 --port=$port > $LOG_DIR/$folder.log 2>&1 &
        # Cas 3: Python Standard (app.py)
        elif [ -f "app.py" ]; then
            nohup python3 app.py > $LOG_DIR/$folder.log 2>&1 &
        # Cas 4: PHP (Si appelé via cette fonction)
        else
            nohup php -S localhost:$port > /dev/null 2>&1 &
        fi
        echo "  ✅ Connecté sur Port $port"
        sleep 2
    else
        echo "  ⚠️ Erreur : Dossier [$folder] non localisé."
    fi
}

# --- 4. DÉPLOIEMENT DES PÔLES ---

echo "--- [PÔLE MÉDICAL & SANTÉ] ---"
launch_service "analyse_medicale" 8003
launch_service "cabinet_radiologie" 8004
launch_service "clinique_dentaire" 8005

echo "--- [PÔLE IMMO & GESTION] ---"
launch_service "gestion-immobiliere" 8000
launch_service "portail" 8001
launch_service "hotel" 5000
launch_service "commercial_pandas" 5001

echo "--- [PÔLE PHP APACHEWSL2026] ---"
# Lancement manuel pour les sous-répertoires spécifiques PHP
if [ -d "$HTDOCS/apachewsl2026" ]; then
    cd "$HTDOCS/apachewsl2026"
    nohup php -S localhost:8080 > /dev/null 2>&1 &
    echo "  ✅ Portail PHP Central : 8080"
    
    # Lancement des modules PHP critiques
    [ -d "restau" ] && cd restau && nohup php -S localhost:8081 > /dev/null 2>&1 & && echo "  ✅ Restau : 8081"
    [ -d "pressing" ] && cd ../pressing && nohup php -S localhost:8082 > /dev/null 2>&1 & && echo "  ✅ Pressing : 8082"
    [ -d "clinique" ] && cd ../clinique && nohup php -S localhost:8086 > /dev/null 2>&1 & && echo "  ✅ Clinique Générale : 8086"
fi

echo "===================================================="
echo "✅ MASTER GLOBAL : DÉPLOIEMENT TERMINÉ"
echo "👉 Accès Portail : http://localhost:8080"
echo "===================================================="
