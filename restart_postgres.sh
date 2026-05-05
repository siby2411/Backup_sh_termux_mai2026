#!/data/data/com.termux/files/usr/bin/bash

# 1. Auto-détection des chemins
PG_BIN=$(which pg_ctl)
PG_DATA=$(find /data/data/com.termux -name "postgresql.conf" | sed 's/\/postgresql.conf//' | head -n 1)

echo "--- [PostgreSQL] Diagnostic ---"
echo "Binaire trouvé : $PG_BIN"
echo "Données trouvées : $PG_DATA"

# Vérification si les chemins ont été trouvés
if [ -z "$PG_BIN" ] || [ -z "$PG_DATA" ]; then
    echo "❌ Erreur : Impossible de localiser PostgreSQL. Est-il installé ?"
    exit 1
fi

echo "--- Tentative de redémarrage ---"

# 2. Nettoyage préventif du verrou (PID)
rm -f "$PG_DATA/postmaster.pid"

# 3. Exécution avec les chemins détectés
su postgres -c "$PG_BIN -D $PG_DATA restart -w" || su postgres -c "$PG_BIN -D $PG_DATA start"

if [ $? -eq 0 ]; then
    echo "✅ PostgreSQL est opérationnel."
else
    echo "❌ Échec du démarrage. Vérifie les logs dans $PG_DATA/pg_log"
fi
