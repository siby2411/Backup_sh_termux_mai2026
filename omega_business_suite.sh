#!/bin/bash

# =============================================
# OMEGA BUSINESS SUITE - DÉMARRAGE COMPLET
# Clinique Dentaire | Scanner | Analyse | Radiologie
# =============================================

LOG_DIR="/root/logs_apps"
HTDOCS="/root/shared/htdocs"

mkdir -p "$LOG_DIR"

# Couleurs
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}====================================================${NC}"
echo -e "${BLUE}🚀 OMEGA BUSINESS SUITE - DÉMARRAGE${NC}"
echo -e "${BLUE}====================================================${NC}"

# 1. Nettoyage
echo -e "${YELLOW}🧹 Nettoyage des processus...${NC}"
pkill -f "manage.py runserver" 2>/dev/null
pkill -f cloudflared 2>/dev/null
sleep 3
echo -e "${GREEN}✅ Nettoyage terminé${NC}"

# 2. Lancement des applications
echo -e "${YELLOW}🚀 Lancement des applications...${NC}"

# Scanner (port 8000)
cd $HTDOCS/scanner2026
source venv/bin/activate 2>/dev/null
nohup python3 manage.py runserver 0.0.0.0:8000 > $LOG_DIR/scanner.log 2>&1 &
echo -e "   📱 Scanner (Omega CRM) → ${GREEN}port 8000${NC}"

# Analyse médicale (port 8001)
cd /root/analyse_medicale
source venv/bin/activate 2>/dev/null
nohup python3 manage.py runserver 0.0.0.0:8001 > $LOG_DIR/analyse.log 2>&1 &
echo -e "   📱 Analyse médicale → ${GREEN}port 8001${NC}"

# Cabinet radiologie (port 8002)
cd /root/cabinet_radiologie
source venv/bin/activate 2>/dev/null
nohup python3 manage.py runserver 0.0.0.0:8002 > $LOG_DIR/radio.log 2>&1 &
echo -e "   📱 Cabinet radiologie → ${GREEN}port 8002${NC}"

# Clinique dentaire (port 8003)
cd /root/clinique_dentaire
source venv/bin/activate 2>/dev/null
nohup python3 manage.py runserver 0.0.0.0:8003 > $LOG_DIR/dentaire.log 2>&1 &
echo -e "   📱 Clinique dentaire → ${GREEN}port 8003${NC}"

# 3. Attente démarrage
echo -e "${YELLOW}⏳ Attente du démarrage des serveurs (12 sec)...${NC}"
sleep 12

# 4. Vérification des services
echo -e "${BLUE}🔍 Vérification des services:${NC}"
for port in 8000 8001 8002 8003; do
    if curl -s http://127.0.0.1:$port > /dev/null 2>&1; then
        echo -e "   ✅ Port $port: ${GREEN}ACTIF${NC}"
    else
        echo -e "   ❌ Port $port: ${RED}INACTIF${NC}"
    fi
done

# 5. Lancement des tunnels Cloudflare
echo -e "${YELLOW}🌐 Lancement des tunnels Cloudflare...${NC}"

nohup cloudflared tunnel --url http://localhost:8000 > $LOG_DIR/tunnel_scanner.log 2>&1 &
echo -e "   🔗 Tunnel Scanner (port 8000)"

nohup cloudflared tunnel --url http://localhost:8001 > $LOG_DIR/tunnel_analyse.log 2>&1 &
echo -e "   🔗 Tunnel Analyse (port 8001)"

nohup cloudflared tunnel --url http://localhost:8002 > $LOG_DIR/tunnel_radio.log 2>&1 &
echo -e "   🔗 Tunnel Radiologie (port 8002)"

nohup cloudflared tunnel --url http://localhost:8003 > $LOG_DIR/tunnel_dentaire.log 2>&1 &
echo -e "   🔗 Tunnel Dentaire (port 8003)"

# 6. Attente génération URLs
echo -e "${YELLOW}⏳ Génération des URLs Cloudflare (25 sec)...${NC}"
sleep 25

# 7. Affichage des URLs
echo -e ""
echo -e "${BLUE}====================================================${NC}"
echo -e "${GREEN}🌍 URLS D'ACCÈS PUBLIC${NC}"
echo -e "${BLUE}====================================================${NC}"

get_url() {
    local log=$1
    local name=$2
    if [ -f "$log" ]; then
        url=$(grep -o 'https://[-a-z0-9]*\.trycloudflare\.com' "$log" | head -1)
        if [ -n "$url" ]; then
            echo -e "   ${GREEN}🔗 $name:${NC} $url"
        else
            echo -e "   ${RED}❌ $name: Tunnel en attente${NC}"
        fi
    fi
}

get_url "$LOG_DIR/tunnel_scanner.log" "Scanner (Omega CRM)"
get_url "$LOG_DIR/tunnel_analyse.log" "Analyse médicale"
get_url "$LOG_DIR/tunnel_radio.log" "Cabinet radiologie"
get_url "$LOG_DIR/tunnel_dentaire.log" "Clinique dentaire"

echo -e ""
echo -e "${BLUE}====================================================${NC}"
echo -e "${GREEN}✅ OMEGA BUSINESS SUITE OPÉRATIONNELLE${NC}"
echo -e "${BLUE}====================================================${NC}"
echo -e "📝 Logs: $LOG_DIR/"
echo -e "🛑 Arrêt: pkill -f 'manage.py runserver' && pkill -f cloudflared"
echo -e "${BLUE}====================================================${NC}"
