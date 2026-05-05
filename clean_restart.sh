#!/bin/bash
echo "🧹 Nettoyage profond du système..."
# Arrêt des services
pkill -9 php; pkill -9 python3; pkill -9 mysqld; pkill -9 cloudflared

# Suppression des logs et caches
rm -rf ~/logs_apps/*.log
rm -rf ~/shared/htdocs/scanner2026/venv/var/log/* 2>/dev/null
find /var/log -type f -delete
find $HOME -name "__pycache__" -exec rm -rf {} +
find $HOME -name "*.sql" -mtime +1 -delete

# MariaDB : Nettoyage des fichiers binaires de log (si activés)
rm -f /var/lib/mysql/mysql-bin.*

echo "🗄️ Redémarrage de MariaDB..."
mkdir -p /var/run/mysqld && chown mysql:mysql /var/run/mysqld
mysqld_safe --user=mysql --skip-grant-tables --skip-networking=0 --address=127.0.0.1 > /dev/null 2>&1 &
sleep 5
echo "✅ Espace libéré et MariaDB prêt."
