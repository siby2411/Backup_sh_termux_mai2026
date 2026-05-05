#!/bin/bash

# --- CONFIGURATION DES COULEURS ---
GREEN='\033[0;32m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
BOLD='\033[1m'
NC='\033[0m'

echo -e "${BLUE}${BOLD}--- DÉMARRAGE GLOBAL DES SERVICES (V5.0 FINAL) ---${NC}"

# 1. BASE DE DONNÉES (PostgreSQL uniquement, sans MySQL)
echo -e "${YELLOW}Démarrage PostgreSQL...${NC}"
chown -R postgres:postgres /var/lib/postgresql/16/main 2>/dev/null
export PGPASSWORD='momo'
su - postgres -c "pg_ctlcluster 16 main start" 2>/dev/null
echo -e "   [OK] PostgreSQL traité."

# 2. FONCTION DE LANCEMENT ROBUSTE
# Utilise le binaire Python du venv directement pour éviter les erreurs d'import
launch_app() {
    local name=$1
    local path=$2
    local venv_path=$3
    local cmd=$4
    local log=$5
    
    echo -e "Lancement de ${BOLD}$name${NC}..."
    
    if [ -d "$path" ]; then
        cd "$path"
        local venv_python="$venv_path/bin/python"
        
        if [ -x "$venv_python" ]; then
            # exec -a permet de renommer le processus dans le terminal
            # -u force python à écrire les logs en temps réel
            nohup bash -c "exec -a $name $venv_python -u $cmd" > "$log" 2>&1 &
            echo -e "   [${GREEN}OK${NC}] Processus détaché avec succès."
        else
            echo -e "   [${RED}ERR${NC}] Venv introuvable dans $venv_path"
        fi
    else
        echo -e "   [${RED}ERR${NC}] Répertoire introuvable : $path"
    fi
}

# 3. LANCEMENT DES 5 APPLICATIONS
# Note: --noreload est ajouté pour Django pour économiser la RAM et éviter les crashs en arrière-plan
launch_app "APP_IMMO" "/root/shared/htdocs/gestion-immobiliere" "/root/shared/htdocs/gestion-immobiliere/venv" "manage.py runserver 0.0.0.0:8000 --noreload" "/root/logs_immo.log"

launch_app "APP_PORTAIL" "/root/shared/htdocs/portail" "/root/shared/htdocs/portail/venv" "manage.py runserver 0.0.0.0:8001 --noreload" "/root/logs_portail.log"

launch_app "APP_HOTEL" "/root/shared/htdocs/hotel" "/root/shared/htdocs/hotel/venv" "app.py" "/root/logs_hotel.log"

launch_app "APP_COMMERCIAL" "/root/commercial_pandas" "/root/commercial_pandas/venv" "run.py" "/root/logs_commercial.log"

launch_app "APP_ECOMMERCE" "/root/shared/htdocs/ecommerce/backend/django_app" "/root/shared/htdocs/ecommerce/venv" "manage.py runserver 0.0.0.0:8002 --noreload" "/root/logs_ecom.log"

# 4. SERVICES COMPLÉMENTAIRES (Omega/PHP)
./start_omega.sh 2>/dev/null

# 5. TABLEAU DE BORD FINAL
echo -e "\n${CYAN}======================================================${NC}"
echo -e "${BOLD}       🌐 RÉCAPITULATIF DES ACCÈS LOCAUX${NC}"
echo -e "${CYAN}======================================================${NC}"
echo -e "${GREEN} 🏠 GESTION IMMO   :${NC} http://localhost:8000"
echo -e "${GREEN} 🏢 PORTAIL        :${NC} http://localhost:8001"
echo -e "${GREEN} 🛒 E-COMMERCE     :${NC} http://localhost:8002"
echo -e "${GREEN} 🏨 HÔTEL          :${NC} http://localhost:5000"
echo -e "${GREEN} 📊 COMMERCIAL     :${NC} http://localhost:5001"
echo -e "${GREEN} 🐘 PHP/OMEGA      :${NC} http://localhost:8080"
echo -e "${CYAN}======================================================${NC}"
echo -e "${YELLOW}Vérification avec : ./check_status.sh${NC}"
