#!/bin/bash

echo "===================================================="
echo "🐘 POSTGRESQL (MODE SERVICE - STABLE)"
echo "===================================================="

# Démarrage PostgreSQL via service
echo "🚀 Restart PostgreSQL..."
service postgresql restart

sleep 3

# Vérifier que le port 5432 est actif
if ss -tuln | grep -q ":5432"; then
    echo "✅ PostgreSQL est actif sur le port 5432"
else
    echo "❌ ERREUR: PostgreSQL ne démarre pas"
    exit 1
fi

# Test connexion
echo "🔍 Test connexion..."
su - postgres -c "psql -c '\l'"

echo "===================================================="
echo "✅ PostgreSQL prêt"
echo "===================================================="
