#!/bin/bash
# Script de sauvegarde fiable pour le Centre Mamadou Diop

DATE_HEURE=$(date +"%Y%m%d_%H%M%S")
PROJECT_DIR="/root/shared/htdocs/apachewsl2026/centrediop"
BACKUP_NAME="centrediop_$DATE_HEURE"
TEMP_DIR="/tmp/$BACKUP_NAME"
FINAL_ARCHIVE="/sdcard/centrediop/${BACKUP_NAME}.tar.gz"

echo "=========================================="
echo "SAUVEGARDE DU CENTRE MAMADOU DIOP"
echo "Date: $DATE_HEURE"
echo "=========================================="

# Créer dossier temporaire
mkdir -p "$TEMP_DIR"
echo "✅ Dossier temporaire créé"

# Copier les fichiers du projet
echo "📁 Copie des fichiers PHP..."
cp -r "$PROJECT_DIR"/*.php "$TEMP_DIR/" 2>/dev/null
cp -r "$PROJECT_DIR/modules" "$TEMP_DIR/" 2>/dev/null
cp -r "$PROJECT_DIR/includes" "$TEMP_DIR/" 2>/dev/null
cp -r "$PROJECT_DIR/config" "$TEMP_DIR/" 2>/dev/null
cp -r "$PROJECT_DIR/assets" "$TEMP_DIR/" 2>/dev/null
echo "✅ Fichiers copiés"

# Sauvegarder la base
echo "🗄️ Sauvegarde de la base de données..."
mariadb-dump -u root centrediop > "$TEMP_DIR/database.sql"
SQL_SIZE=$(du -h "$TEMP_DIR/database.sql" | cut -f1)
echo "✅ Base sauvegardée ($SQL_SIZE)"

# Créer un fichier README
cat > "$TEMP_DIR/README.txt" << 'INNER_EOF'
SAUVEGARDE DU CENTRE MAMADOU DIOP
Date: $DATE_HEURE

Pour restaurer:
1. mariadb -u root centrediop < database.sql
2. Copier tous les fichiers vers le dossier du projet
3. php -S 0.0.0.0:8000
INNER_EOF

# Créer l'archive
echo "📦 Création de l'archive..."
cd /tmp
tar -czf "$FINAL_ARCHIVE" "$BACKUP_NAME"

# Vérifier l'archive
ARCHIVE_SIZE=$(du -h "$FINAL_ARCHIVE" | cut -f1)
echo "✅ Archive créée: $FINAL_ARCHIVE ($ARCHIVE_SIZE)"

# Nettoyer
rm -rf "$TEMP_DIR"
echo "✅ Nettoyage terminé"

# Afficher le résumé
echo ""
echo "=========================================="
echo "RÉSUMÉ DE LA SAUVEGARDE"
echo "Archive: $(basename $FINAL_ARCHIVE)"
echo "Taille: $ARCHIVE_SIZE"
echo "Emplacement: $FINAL_ARCHIVE"
echo "=========================================="
