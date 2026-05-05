#!/bin/bash
clear
echo "╔═══════════════════════════════════════════╗"
echo "║   OMEGA INFORMATIQUE CONSULTING           ║"
echo "║   Mr MOHAMED SIBY (Version V3 Stable)     ║"
echo "╚═══════════════════════════════════════════╝"

# --- RÉPARATION PRÉVENTIVE ---
echo "⚡ Nettoyage des verrous système..."
rm -f /var/lib/mysql/*.pid
rm -f /var/lib/mysql/mysql.sock
rm -f /var/run/mysqld/mysqld.sock
mkdir -p /var/run/mysqld
chown -R mysql:mysql /var/run/mysqld /var/lib/mysql
chmod 777 /var/run/mysqld

# --- DÉMARRAGE MYSQL ---
if ps aux | grep -q "[m]ysqld"; then
    echo "✓ MySQL/MariaDB: Déjà actif"
else
    echo "⚡ Tentative de démarrage forcée de MySQL..."
    mysqld_safe --datadir=/var/lib/mysql --socket=/var/run/mysqld/mysqld.sock > /dev/null 2>&1 &
    
    # Attente intelligente de la création du socket
    RETRIES=10
    while [ $RETRIES -gt 0 ]; do
        if [ -S /var/run/mysqld/mysqld.sock ]; then break; fi
        echo -n "."
        sleep 1
        let RETRIES-=1
    done
    echo ""
fi

# --- VÉRIFICATION RÉELLE ---
if [ -S /var/run/mysqld/mysqld.sock ]; then
    echo "✅ MySQL est opérationnel."
else
    echo "❌ ÉCHEC MySQL : Consultez tail -n 20 /var/log/mysql/error.log"
fi

# --- SERVEUR PHP ---
pkill -f "php -S" 2>/dev/null
echo "⚡ Démarrage PHP (Dossier htdocs)..."
cd /root/storage/shared/htdocs 2>/dev/null || cd /sdcard/htdocs
nohup php -S 0.0.0.0:8080 > /tmp/omega-web.log 2>&1 &
sleep 2
echo "✓ Serveur Web PHP: Actif (Port 8080)"

echo "═══════════════════════════════════════════"
echo "🔗 ACCÈS : http://localhost:8080"
echo "═══════════════════════════════════════════"
