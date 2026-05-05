#!/bin/bash
# ==========================================================
# MASTER START SERVICE - BUSINESS SUITE PRO 2026 (CHEMIN FIXE)
# ==========================================================

# CONFIGURATION DU CHEMIN RÉEL
ROOT_DIR="/root/shared/htdocs/apachewsl2026"
LOG_DIR="$HOME/logs_apps"
mkdir -p $LOG_DIR

echo "--- 🛑 Nettoyage des anciens services PHP ---"
pkill php > /dev/null 2>&1
sleep 1

echo "--- 🚀 Lancement du Portail Central (Hub) ---"
# On lance l'index.php qui est à la racine du dossier apachewsl2026
nohup php -S 0.0.0.0:8000 "$ROOT_DIR/index.php" > $LOG_DIR/portal.log 2>&1 &

echo "--- 🏗️ Lancement des Micro-services ---"

launch() {
    local PORT=$1
    local DIR=$2
    local NAME=$3
    # On vérifie l'existence dans le nouveau chemin ROOT_DIR
    if [ -d "$ROOT_DIR/$DIR" ]; then
        echo "[OK] $NAME sur port $PORT"
        nohup php -S 0.0.0.0:$PORT -t "$ROOT_DIR/$DIR" > "$LOG_DIR/$DIR.log" 2>&1 &
    else
        echo "[❌] Dossier '$DIR' non trouvé dans $ROOT_DIR"
    fi
}

# Mapping des dossiers basé sur votre structure htdocs
launch 8080 "ingenierie" "Ingénierie"
launch 8081 "gestion_auto" "Gestion Auto"
launch 8082 "piece_auto" "Pièces Auto"
launch 8083 "restau" "Restauration"
launch 8084 "pressing" "Pressing"
launch 8085 "ecommerce" "E-commerce"
launch 8086 "gestion_ecole" "Gestion École"
launch 8087 "clinique" "Clinique"
launch 8088 "pme" "PME"
launch 8089 "gestion_pointage" "Pointage"
launch 8090 "synthesepro" "Synthèse Pro"
launch 8091 "report" "Report SYSCOHADA"
launch 8092 "gestion_previsionnelle" "Prévisionnelle"

echo "----------------------------------------------"
echo "✅ Business Suite Pro est en ligne !"
echo "👉 Accès Portail : http://localhost:8000"
echo "----------------------------------------------"
