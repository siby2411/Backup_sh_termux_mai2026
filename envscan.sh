#!/bin/bash
echo "--- Initialisation de l'environnement OMEGA ---"

# 1. Aller dans le dossier du projet
cd /root/shared/htdocs/scanner2026

# 2. Activer l'environnement virtuel
source venv/bin/activate

# 3. Message de confirmation
echo "Statut : (venv) ACTIVÉ"
echo "Position : $(pwd)"
echo "--- Prêt pour le développement ---"

# Lancer un shell interactif
exec bash
