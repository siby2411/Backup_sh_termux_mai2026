#!/bin/bash

echo "--- [Nettoyage Système] Début de l'opération ---"

# 1. Nettoyage d'APT (fichiers d'installation inutiles)
echo "🧹 Nettoyage des paquets APT..."
apt-get clean
apt-get autoremove -y

# 2. Suppression des caches Python (__pycache__)
# On cherche partout SAUF dans shared/htdocs pour plus de sécurité
echo "🧹 Suppression des caches Python..."
find /root -type d -name "__pycache__" -not -path "/root/shared/htdocs/*" -exec rm -rf {} +

# 3. Vidage des fichiers logs (souvent très lourds)
echo "🧹 Vidage des fichiers logs..."
find /var/log -type f -exec truncate -s 0 {} +

# 4. Suppression des fichiers temporaires
echo "🧹 Nettoyage de /tmp..."
rm -rf /tmp/*

# 5. Suppression des miniatures et fichiers corbeille (si présents)
rm -rf /root/.cache/thumbnails/*

echo "--- [Nettoyage Terminé] ---"
df -h /
