#!/bin/bash

# --- COULEURS ---
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

echo -e "${YELLOW}${BOLD}--- PHASE DE NETTOYAGE (RESET TOTAL) ---${NC}"

# 1. Arrêt de tous les services
echo "Fermeture des processus..."
pkill -9 -f python 2>/dev/null
pkill -9 -f apache2 2>/dev/null
pkill -9 -f mysqld 2>/dev/null
pkill -9 -f postgres 2>/dev/null
pkill -9 -f cloudflared 2>/dev/null

sleep 2
echo -e "${GREEN}[OK] Environnement nettoyé.${NC}"

# 2. Relancement du Master
/root/master_start.sh

echo -e "${CYAN}Stabilisation des services (7s)...${NC}"
sleep 7

# 3. Fonction de vérification avec diagnostic de Log
check_status_with_log() {
    local port=$1
    local name=$2
    local log_file=$3

    (echo > /dev/tcp/127.0.0.1/$port) >/dev/null 2>&1
    if [ $? -eq 0 ]; then
        echo -e "Port ${BOLD}$port${NC} ($name) : ${GREEN}EN LIGNE ✅${NC}"
    else
        echo -e "Port ${BOLD}$port${NC} ($name) : ${RED}ALERTE - CRASHÉ ❌${NC}"
        if [ -f "$log_file" ]; then
            echo -e "${YELLOW}--- DERNIÈRES ERREURS DÉTECTÉES POUR $name ---${NC}"
            tail -n 15 "$log_file" | grep -iE "error|exception|fail|traceback" || tail -n 5 "$log_file"
            echo -e "${YELLOW}------------------------------------------${NC}"
        else
            echo -e "${RED}Log introuvable : $log_file${NC}"
        fi
    fi
}

echo -e "\n${YELLOW}${BOLD}--- DIAGNOSTIC SANTÉ & LOGS ---${NC}"
echo "------------------------------------------------------"

# Vérification des Apps Python avec leurs logs respectifs
check_status_with_log 8000 "GESTION IMMO" "/root/logs_immo.log"
check_status_with_log 8001 "PORTAIL" "/root/logs_portail.log"
check_status_with_log 8002 "E-COMMERCE" "/root/logs_ecom.log"
check_status_with_log 5000 "HÔTEL" "/root/logs_hotel.log"
check_status_with_log 5001 "COMMERCIAL" "/root/logs_commercial.log"

# Vérification des services de base (sans logs spécifiques ici)
(echo > /dev/tcp/127.0.0.1/8080) >/dev/null 2>&1 && echo -e "Port 8080 (OMEGA) : ${GREEN}OK${NC}" || echo -e "Port 8080 (OMEGA) : ${RED}HORS LIGNE${NC}"
(echo > /dev/tcp/127.0.0.1/3306) >/dev/null 2>&1 && echo -e "Port 3306 (MYSQL) : ${GREEN}OK${NC}" || echo -e "Port 3306 (MYSQL) : ${RED}HORS LIGNE${NC}"
(echo > /dev/tcp/127.0.0.1/5432) >/dev/null 2>&1 && echo -e "Port 5432 (POSTGRES) : ${GREEN}OK${NC}" || echo -e "Port 5432 (POSTGRES) : ${RED}HORS LIGNE${NC}"

echo "------------------------------------------------------"
