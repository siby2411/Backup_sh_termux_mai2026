#!/bin/bash
echo "Démarrage de PostgreSQL..."
service postgresql restart
# Pour exécuter des commandes en tant qu'utilisateur postgres
su - postgres -c "psql -c 'SELECT version();'"
echo "PostgreSQL est prêt."
