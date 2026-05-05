#!/bin/bash
echo "--- Nettoyage des processus existants ---"
pkill -9 mysqld
pkill -9 python3
sleep 2

echo "--- Configuration de l'environnement MySQL ---"
# Création des dossiers nécessaires pour Proot
mkdir -p /var/lib/mysql /var/run/mysqld /var/log/mysql
chown -R mysql:mysql /var/lib/mysql /var/run/mysqld

echo "--- Démarrage de MySQL (Mode TCP 127.0.0.1) ---"
# Lancement en arrière-plan avec les bons paramètres de réseau
mysqld_safe --user=mysql --skip-grant-tables --skip-networking=0 --address=127.0.0.1 > /dev/null 2>&1 &

echo "--- Attente de disponibilité (15 secondes) ---"
sleep 15

# Vérification finale
if mysqladmin -h 127.0.0.1 ping >/dev/null 2>&1; then
    echo "✅ MySQL est prêt sur 127.0.0.1:3306"
else
    echo "❌ Erreur : MySQL n'a pas pu démarrer."
fi
