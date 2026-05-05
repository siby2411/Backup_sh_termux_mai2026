#!/bin/bash

# Configuration OMEGA CONSULTING
DB_NAME="pharmacie"
BACKUP_DIR="/root/backups/pharmacie"
DATE=$(date +%Y-%m-%d_%Hh%M)
FILENAME="${BACKUP_DIR}/backup_${DB_NAME}_${DATE}.sql.gz"

# Création de la sauvegarde compressée (SQL -> GZIP)
# Note: On utilise --user et --password si nécessaire
mysqldump -u root $DB_NAME | gzip > $FILENAME

# Vérification du succès
if [ $? -eq 0 ]; then
    echo "[$(date)] Succès : Sauvegarde créée -> $FILENAME"
else
    echo "[$(date)] ERREUR : La sauvegarde a échoué"
    exit 1
fi

# NETTOYAGE : Supprimer les sauvegardes de plus de 7 jours
find $BACKUP_DIR -type f -name "*.sql.gz" -mtime +7 -delete
echo "[$(date)] Nettoyage des anciennes sauvegardes effectué."
