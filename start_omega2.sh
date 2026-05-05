#!/bin/bash
clear
echo "╔═══════════════════════════════════════════╗"
echo "║   OMEGA INFORMATIQUE CONSULTING           ║"
echo "║   Mr MOHAMED SIBY                         ║"
echo "║   Développement Web & Science des Données ║"
echo "╚═══════════════════════════════════════════╝"
echo ""

# 1. Démarrer MySQL si pas déjà actif
if ps aux | grep -q "[m]ysqld"; then
    echo "✓ MySQL/MariaDB: Déjà actif"
else
    echo "⚡ Démarrage MySQL/MariaDB..."
    mysqld_safe --datadir=/var/lib/mysql &
    sleep 3
    echo "✓ MySQL/MariaDB: Démarré"
fi

# 2. Arrêter les anciens serveurs PHP
pkill -f "php -S" 2>/dev/null

# 3. Démarrer le serveur Web PHP
echo "⚡ Démarrage serveur Web PHP..."
cd ~/storage/shared/htdocs
nohup php -S 0.0.0.0:8080 > /tmp/omega-web.log 2>&1 &

sleep 2

# 4. Vérification
if curl -s http://localhost:8080 > /dev/null 2>&1; then
    echo "✓ Serveur Web PHP: Actif (port 8080)"
else
    echo "✗ Serveur Web PHP: Erreur"
fi

echo ""
echo "═══════════════════════════════════════════"
echo "📱 ACCÈS WEB (depuis navigateur Android):"
echo "   → http://localhost:8080"
echo "   → http://localhost:8080/phpmyadmin"
echo ""
echo "🗄️  MYSQL:"
echo "   Utilisateur : root"
echo "   Mot de passe: 123"
echo "   Port        : 3306"
echo ""
echo "📋 COMMANDES UTILES:"
echo "   MySQL  : mysql -u root -p"
echo "   Logs   : tail -f /tmp/omega-web.log"
echo "   Arrêter: ~/stop_omega.sh"
echo "═══════════════════════════════════════════"
echo ""
