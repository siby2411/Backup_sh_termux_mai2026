#!/bin/bash

echo "===================================================="
echo "🐘 POSTGRESQL PROOT FIX MODE"
echo "===================================================="

pkill -9 postgres

echo "🚀 Démarrage PostgreSQL (pg_ctl)..."

su - postgres -c "/usr/lib/postgresql/16/bin/pg_ctl \
-D /var/lib/postgresql/16/main \
-l /var/log/postgresql/postgresql.log \
start"

sleep 3

echo "🔍 Test connexion..."
su - postgres -c "psql -c '\l'"

echo "===================================================="
echo "✅ DONE"
echo "===================================================="
