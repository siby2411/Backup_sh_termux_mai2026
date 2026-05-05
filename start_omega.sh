#!/bin/bash
ROOT_DIR="$HOME/shared/htdocs/apachewsl2026"
pkill -9 php
echo "🚀 Lancement de l'écosystème Business 2026..."

# Fonction intelligente de lancement
launch() {
    local folder=$1
    local port=$2
    if [ -d "$ROOT_DIR/$folder" ]; then
        # Check si dossier public existe (Frameworks)
        if [ -d "$ROOT_DIR/$folder/public" ]; then
            cd "$ROOT_DIR/$folder/public" && nohup php -S localhost:$port > /dev/null 2>&1 &
        else
            cd "$ROOT_DIR/$folder" && nohup php -S localhost:$port > /dev/null 2>&1 &
        fi
        echo "✅ Port $port -> $folder"
    fi
}

# Attribution des ports 8080-8089
cd "$ROOT_DIR" && nohup php -S localhost:8080 > /dev/null 2>&1 & # Portail
launch "restau" 8081
launch "pressing" 8082
launch "gestion_auto" 8083
launch "banque" 8084
launch "report" 8085
launch "clinique" 8086
launch "gestion_ecole" 8087
launch "ecommerce" 8088
launch "pme" 8089

# Autres (accessibles via le portail en sous-dossiers du 8080 ou ports additionnels)
echo "----------------------------------------------------"
echo "Portail accessible sur http://localhost:8080"
