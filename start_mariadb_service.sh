#!/bin/bash
echo "--- Démarrage MariaDB (Mode Service) ---"

# Correction des permissions avant lancement
mkdir -p /var/lib/mysql
chown -R mysql:mysql /var/lib/mysql

# Tentative de démarrage par le gestionnaire de services
service mysql stop 2>/dev/null
service mysql start

if [ $? -eq 0 ]; then
    echo "[OK] MariaDB service actif."
else
    echo "[ERREUR] Échec du service. Utilise la version Socket."
fi
