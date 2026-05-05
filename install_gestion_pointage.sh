#!/bin/bash

# Couleurs pour le terminal
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}=== Installation & Lancement : Gestion Pointage Omega ===${NC}"

# 1. Vérification du dossier QR Codes
if [ ! -d "qrcodes" ]; then
    echo -e "${GREEN}[1/3] Création du dossier qrcodes...${NC}"
    mkdir -p qrcodes
    chmod 777 qrcodes
else
    echo -e "${GREEN}[1/3] Dossier qrcodes déjà présent.${NC}"
fi

# 2. Vérification de l'autoload (Composer)
if [ ! -f "vendor/autoload.php" ]; then
    echo -e "${GREEN}[2/3] Installation des dépendances via Composer...${NC}"
    php composer.phar install --no-dev
else
    echo -e "${GREEN}[2/3] Dépendances Composer OK.${NC}"
fi

# 3. Lancement du serveur sur un port spécifique
PORT=8081
IP=$(hostname -I | awk '{print $1}')

echo -e "${BLUE}=== Serveur prêt ! ===${NC}"
echo -e "Accédez à l'application via : http://$IP:$PORT"
echo -e "Ou localement : http://localhost:$PORT"
echo -e "Appuyez sur CTRL+C pour arrêter le serveur."
echo -e "-------------------------------------------"

# Lancement du serveur PHP intégré
php -S 0.0.0.0:$PORT
