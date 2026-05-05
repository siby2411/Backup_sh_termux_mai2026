#!/data/data/com.termux/files/usr/bin/bash

# Répertoire source
SRC="/root/clinic"

# Date du jour au format YYYY-MM-DD
DATE=$(date +"%Y-%m-%d")

# Répertoire de destination avec date
DEST="/storage/self/primary/cliniqueok_$DATE"

# Création du dossier destination s’il n’existe pas
mkdir -p "$DEST"

echo "📂 Sauvegarde en cours dans $DEST ..."

# Copie des répertoires et fichiers
cp -r "$SRC/public" "$DEST"
cp -r "$SRC/routes" "$DEST"
cp -r "$SRC/index.js" "$DEST"

echo "✅ Sauvegarde terminée !"
