#!/bin/bash

# 1. On répare le chemin de recherche de Python
export PYTHONPATH="/usr/local/lib/python3.12/dist-packages:$PYTHONPATH"

echo "--- [Hôtel] Démarrage de l'application ---"

# 2. On s'assure que le service de base de données est lancé
# (Si ton app utilise MySQL/MariaDB)
service mariadb start 2>/dev/null || service mysql start 2>/dev/null

# 3. Lancement de l'application Python
python3 /root/shared/htdocs/hotel/app.py
