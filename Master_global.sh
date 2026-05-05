#!/bin/bash
HTDOCS="$HOME/shared/htdocs"
LOG_DIR="$HOME/logs_apps"
mkdir -p $LOG_DIR

echo "🧹 NETTOYAGE & LIBÉRATION ESPACE..."
pkill -9 php; pkill -9 python3; pkill -9 mysqld
rm -rf $LOG_DIR/*.log
find /var/log -type f -delete 2>/dev/null

echo "🗄️ DÉMARRAGE MARIADB..."
mysqld_safe --user=mysql --skip-grant-tables --skip-networking=0 --address=127.0.0.1 > /dev/null 2>&1 &
sleep 8

echo "🚀 LANCEMENT DES SERVICES..."
# 1. Scanner 2026 (avec venv)
if [ -d "$HTDOCS/scanner2026" ]; then
    cd "$HTDOCS/scanner2026"
    source venv/bin/activate && nohup python3 manage.py runserver 0.0.0.0:8006 --noreload > $LOG_DIR/scanner.log 2>&1 &
    echo "  ✅ Scanner2026 : Port 8006"
fi

# 2. Pressing & PHP
if [ -d "$HTDOCS/apachewsl2026/pressing" ]; then
    cd "$HTDOCS/apachewsl2026/pressing"
    nohup php -S 0.0.0.0:8082 > /dev/null 2>&1 &
    echo "  ✅ Pressing Management : Port 8082"
fi

# 3. Portail Central
[ -d "$HTDOCS/apachewsl2026" ] && cd "$HTDOCS/apachewsl2026" && nohup php -S 0.0.0.0:8080 > /dev/null 2>&1 &

echo "===================================================="
echo "✅ MISSION 05/03/2026 TERMINÉE"
echo "👉 Accès Pressing : http://localhost:8082"
echo "👉 Accès Scanner : http://localhost:8006"
echo "===================================================="
