#!/bin/bash

echo "--- Démarrage de MariaDB ---"

# On s'assure que les dossiers de sockets existent (souvent requis en Proot)
mkdir -p /run/mysqld
chown mysql:mysql /run/mysqld

# Démarrage du service
service mariadb restart

# Vérification du statut
if [ $? -eq 0 ]; then
    echo "[OK] MariaDB est opérationnel."
    # Optionnel : Connexion test rapide
    mysql -u root -e "SELECT VERSION();"
else
    echo "[ERREUR] MariaDB n'a pas pu démarrer."
fi
