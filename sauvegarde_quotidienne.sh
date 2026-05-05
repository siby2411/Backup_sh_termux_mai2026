#!/bin/bash
# Script de sauvegarde automatique quotidienne

# Configuration
DATE_HEURE=$(date +"%Y%m%d_%H%M%S")
JOUR_SEMAINE=$(date +"%A")
MOIS=$(date +"%B")
ANNEE=$(date +"%Y")

# Couleurs pour l'affichage
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Dossiers
BASE_DIR="/sdcard/centrediop1"
PROJECT_DIR="/root/shared/htdocs/apachewsl2026/centrediop"
DB_NAME="centrediop"
LOG_FILE="$BASE_DIR/logs/sauvegardes.log"

# Créer les dossiers nécessaires
mkdir -p "$BASE_DIR/quotidiennes" "$BASE_DIR/hebdomadaires" "$BASE_DIR/mensuelles" "$BASE_DIR/logs" 2>/dev/null

# Fonction de logging
log_message() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

# Fonction d'affichage
print_header() {
    clear
    echo -e "${BLUE}"
    echo "╔══════════════════════════════════════════════════════════════╗"
    echo "║                                                              ║"
    echo "║   SAUVEGARDE AUTOMATIQUE - CENTRE MAMADOU DIOP              ║"
    echo "║                                                              ║"
    echo "║   Date: $(date '+%d/%m/%Y %H:%M:%S')                ║"
    echo "║   Jour: $JOUR_SEMAINE                                       ║"
    echo "║                                                              ║"
    echo "╚══════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

# Vérification des prérequis
verifier_prerequis() {
    log_message "${YELLOW}🔍 Vérification des prérequis...${NC}"
    
    if [ ! -d "$PROJECT_DIR" ]; then
        log_message "${RED}❌ Erreur: Dossier projet non trouvé $PROJECT_DIR${NC}"
        exit 1
    fi
    
    if ! command -v mariadb-dump &> /dev/null; then
        log_message "${RED}❌ Erreur: mariadb-dump non installé${NC}"
        exit 1
    fi
    
    if ! mariadb -u root -e "USE $DB_NAME" 2>/dev/null; then
        log_message "${RED}❌ Erreur: Connexion à la base $DB_NAME impossible${NC}"
        exit 1
    fi
    
    log_message "${GREEN}✅ Prérequis OK${NC}"
}

# Sauvegarde des fichiers
sauvegarder_fichiers() {
    local type_sauvegarde=$1
    local archive_name="centrediop_fichiers_${type_sauvegarde}_$DATE_HEURE.tar.gz"
    
    log_message "${YELLOW}📁 Sauvegarde des fichiers ($type_sauvegarde)...${NC}"
    
    cd "$PROJECT_DIR"
    tar -czf "$BASE_DIR/$type_sauvegarde/$archive_name" \
        --exclude="*.log" \
        --exclude="*.tmp" \
        --exclude=".git" \
        . 2>/dev/null
    
    if [ $? -eq 0 ]; then
        local size=$(du -h "$BASE_DIR/$type_sauvegarde/$archive_name" | cut -f1)
        log_message "${GREEN}   ✅ Fichiers sauvegardés: $archive_name ($size)${NC}"
        return 0
    else
        log_message "${RED}   ❌ Erreur lors de la sauvegarde des fichiers${NC}"
        return 1
    fi
}

# Sauvegarde de la base de données
sauvegarder_base() {
    local type_sauvegarde=$1
    local sql_name="centrediop_base_${type_sauvegarde}_$DATE_HEURE.sql"
    
    log_message "${YELLOW}🗄️ Sauvegarde de la base de données ($type_sauvegarde)...${NC}"
    
    mariadb-dump -u root \
        --single-transaction \
        --routines \
        --triggers \
        "$DB_NAME" > "$BASE_DIR/$type_sauvegarde/$sql_name" 2>/dev/null
    
    if [ $? -eq 0 ]; then
        gzip -f "$BASE_DIR/$type_sauvegarde/$sql_name"
        local size=$(du -h "$BASE_DIR/$type_sauvegarde/${sql_name}.gz" | cut -f1)
        log_message "${GREEN}   ✅ Base sauvegardée: ${sql_name}.gz ($size)${NC}"
        return 0
    else
        log_message "${RED}   ❌ Erreur lors de la sauvegarde de la base${NC}"
        return 1
    fi
}

# Déterminer le type de sauvegarde
determiner_type() {
    local jour_num=$(date +%u)
    local jour_mois=$(date +%d)
    
    if [ "$jour_mois" = "01" ]; then
        echo "mensuelles"
    elif [ "$jour_num" -eq 7 ]; then
        echo "hebdomadaires"
    else
        echo "quotidiennes"
    fi
}

# Nettoyage des anciennes sauvegardes
nettoyer_anciennes() {
    local type_sauvegarde=$1
    local jours_conservation=30
    
    log_message "${YELLOW}🧹 Nettoyage des sauvegardes de plus de $jours_conservation jours...${NC}"
    
    find "$BASE_DIR/$type_sauvegarde" -name "*.gz" -type f -mtime +$jours_conservation -delete
    find "$BASE_DIR/$type_sauvegarde" -name "*.sql" -type f -mtime +$jours_conservation -delete
}

# Fonction principale
main() {
    print_header
    
    TYPE_SAUVEGARDE=$(determiner_type)
    log_message "${BLUE}=== DÉBUT DE LA SAUVEGARDE $TYPE_SAUVEGARDE ===${NC}"
    
    verifier_prerequis
    sauvegarder_fichiers "$TYPE_SAUVEGARDE"
    sauvegarder_base "$TYPE_SAUVEGARDE"
    nettoyer_anciennes "$TYPE_SAUVEGARDE"
    
    echo -e "\n${GREEN}"
    echo "╔══════════════════════════════════════════════════════════════╗"
    echo "║                                                              ║"
    echo "║   SAUVEGARDE TERMINÉE AVEC SUCCÈS !                         ║"
    echo "║                                                              ║"
    echo "║   Type: $TYPE_SAUVEGARDE                                    ║"
    echo "║   Date: $(date '+%d/%m/%Y %H:%M:%S')               ║"
    echo "║                                                              ║"
    echo "╚══════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
    
    echo -e "\n${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo "  📊 ESPACE DISQUE SUR LA CARTE SD:"
    df -h /sdcard | tail -1 | awk '{print "     Total: " $2 "\n     Utilisé: " $3 "\n     Libre: " $4}'
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    
    log_message "${GREEN}✅ Sauvegarde $TYPE_SAUVEGARDE terminée avec succès${NC}"
}

main
