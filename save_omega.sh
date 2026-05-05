#!/bin/bash
DATE=$(date +%Y-%m-%d_%Hh%M)
DEST="/root/shared/htdocs/apachewsl2026/backups"
mkdir -p $DEST

echo "💾 Sauvegarde OMEGA (Correctif MariaDB)..."

# Exportation avec désactivation des statistiques de colonnes (pour éviter l'erreur 1109)
mysqldump -h 127.0.0.1 -P 3306 --all-databases     --single-transaction --quick --lock-tables=false     --column-statistics=0 > $DEST/backup_full_$DATE.sql

if [ $? -eq 0 ]; then
    SIZE=$(du -sh $DEST/backup_full_$DATE.sql | cut -f1)
    echo "✅ Sauvegarde réussie !"
    echo "📂 Emplacement : $DEST/backup_full_$DATE.sql"
    echo "📊 Taille du fichier : $SIZE"
else
    echo "❌ Échec de la sauvegarde."
fi
