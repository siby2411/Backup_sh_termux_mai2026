#!/bin/bash
echo "--- Démarrage de PostgreSQL (via l'utilisateur postgres) ---"
su - postgres -c "/usr/lib/postgresql/16/bin/pg_ctl -D /var/lib/postgresql/16/main -l /var/log/postgresql/postgresql-16-main.log restart"

echo "--- Activation de l'environnement OMEGA ---"
cd /root/shared/htdocs/scanner2026
source venv/bin/activate

echo "--- Lancement du serveur sur le réseau ---"
python manage.py runserver 0.0.0.0:8000
