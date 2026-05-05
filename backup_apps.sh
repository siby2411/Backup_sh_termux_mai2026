#!/bin/bash

# Configuration des chemins
SOURCE_DIR="/root/shared/htdocs"
BACKUP_DIR="/root/shared/htdocs/backups"
DATE=$(date +%Y-%m-%d_%H-%M)
FILE_NAME="backup_full_$DATE.tar.gz"

# Créer le dossier backup s'il n'existe pas
mkdir -p $BACKUP_DIR

echo "--- Début de la sauvegarde ($DATE) ---"

# Compression des dossiers d'applications et des scripts .sh
# On exclut les dossiers venv et __pycache__ pour gagner de la place
tar --exclude='venv' --exclude='__pycache__' -czvf $BACKUP_DIR/$FILE_NAME \
    -C $SOURCE_DIR gestion-immobiliere \
    -C $SOURCE_DIR portail \
    -C $SOURCE_DIR hotel \
    -C /root master_start.sh master_cloudflare.sh backup_apps.sh

echo "-------------------------------------------"
echo "[OK] Sauvegarde terminée : $BACKUP_DIR/$FILE_NAME"
echo "Taille du fichier : $(du -h $BACKUP_DIR/$FILE_NAME | cut -f1)"
