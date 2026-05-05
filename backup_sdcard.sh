#!/bin/bash

# Chemins source et destination
SOURCE_DIR="/root/shared/htdocs"
BACKUP_DEST="/sdcard/Backup général"
DATE=$(date +%Y-%m-%d_%H-%M)
FILE_NAME="backup_apps_$DATE.tar.gz"

# S'assurer que le dossier de destination existe
mkdir -p "$BACKUP_DEST"

echo "--- Début du Backup vers la mémoire interne ---"

# On compresse en excluant les venv (trop lourds)
tar --exclude='venv' --exclude='__pycache__' -czvf "$BACKUP_DEST/$FILE_NAME" \
    -C $SOURCE_DIR gestion-immobiliere \
    -C $SOURCE_DIR portail \
    -C $SOURCE_DIR hotel \
    -C /root master_start.sh master_cloudflare.sh backup_apps.sh

echo "-------------------------------------------"
echo "[SUCCÈS] Archive créée : $BACKUP_DEST/$FILE_NAME"
echo "Taille : $(du -h "$BACKUP_DEST/$FILE_NAME" | cut -f1)"
