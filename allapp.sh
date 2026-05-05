#!/bin/bash

# Dossier racine de vos projets
ROOT_DIR="$HOME/shared/htdocs/apachewsl2026"

echo "🚀 Démarrage de l'écosystème Business Suite 2026..."

# Fonction pour lancer un serveur si le dossier existe
launch_app() {
    local folder=$1
    local port=$2
    if [ -d "$ROOT_DIR/$folder" ]; then
        cd "$ROOT_DIR/$folder" && nohup php -S localhost:$port > /dev/null 2>&1 &
        echo "✅ $folder lancé sur http://localhost:$port"
    fi
}

# 1. Le Portail Principal (votre index.php)
cd "$ROOT_DIR" && nohup php -S localhost:8080 > /dev/null 2>&1 &
echo "🏠 PORTAIL CENTRAL : http://localhost:8080"

# 2. Vos Applications Business
launch_app "pressing" 8081
launch_app "restau" 8082
launch_app "gestion_auto" 8083
launch_app "banque" 8084
launch_app "report" 8085
launch_app "clinique" 8086
launch_app "gestion_ecole" 8087
launch_app "ecommerce" 8088
launch_app "pme" 8089

echo "----------------------------------------------------"
echo "Tapez 'pkill php' pour tout arrêter."
