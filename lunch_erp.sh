#!/bin/bash

# Script pour lancer l'application Node.js dans le répertoire ERP

# Chemin exact avec espace
TARGET_DIR="/root/projet Erp/erp"

# Se positionner dans le répertoire du projet
cd "$TARGET_DIR" || {
    echo "Erreur : Impossible de se positionner dans le répertoire $TARGET_DIR."
    exit 1
}

# Lancer l'application Node.js
echo "Lancement de l'application Node.js depuis $TARGET_DIR..."
node index.js
