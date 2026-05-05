#!/bin/bash
# fix_postgresql.sh

echo "=== CORRECTION POSTGRESQL ==="

# Arrêter PostgreSQL s'il tourne
service postgresql stop 2>/dev/null

# Corriger les permissions
chown -R postgres:postgres /var/lib/postgresql/16/main
chmod 700 /var/lib/postgresql/16/main

# Démarrer avec l'utilisateur postgres
su - postgres -c "/usr/lib/postgresql/16/bin/pg_ctl -D /var/lib/postgresql/16/main -l /var/log/postgresql/postgresql.log start"

# Attendre le démarrage
sleep 5

# Vérifier
if pg_isready -h localhost -p 5432; then
    echo "✅ PostgreSQL démarré avec succès"
    
    # Créer les bases de données si nécessaire
    su - postgres -c "psql -c \"CREATE DATABASE analyse_medicale;\" 2>/dev/null"
    su - postgres -c "psql -c \"CREATE DATABASE cabinet_radiologie;\" 2>/dev/null"
    su - postgres -c "psql -c \"CREATE DATABASE clinique_dentaire;\" 2>/dev/null"
    
    echo "✅ Bases de données créées"
else
    echo "❌ PostgreSQL ne démarre pas"
    tail -20 /var/log/postgresql/postgresql.log
fi
