#!/bin/bash

# Script pour lancer l'application Node.js dans le répertoire ERP

# Se positionner dans le répertoire du projet
cd /root/projet/Erp/erp || {
    echo "Erreur : Impossible de se positionner dans le répertoire /root/projet/Erp/erp."
    exit 1
}

# Lancer l'application Node.js
echo "Lancement de l'application Node.js..."
node index.js
