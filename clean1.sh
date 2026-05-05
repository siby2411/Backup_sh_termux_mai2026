#!/bin/bash
echo "--- OMEGA SHIELD : Maintenance Système ---"

# 1. Purge des logs MySQL restants
mysql -u root -p123 -e "PURGE BINARY LOGS BEFORE NOW();" 2>/dev/null

# 2. Vidage physique des fichiers binlog orphelins
rm -f /var/lib/mysql/binlog.[0-9]*

# 3. Réduction des logs d'erreurs (souvent énormes après un crash)
truncate -s 0 /var/log/mysql/error.log
truncate -s 0 /tmp/omega-web.log

# 4. Nettoyage du cache APT et Pip
apt-get clean
rm -rf /root/.cache/pip/*

echo "--- Nettoyage terminé ---"
df -h /data | grep userdata
