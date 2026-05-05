cat << 'EOF' > /root/docbash/stop_all.sh
#!/bin/bash
echo "🛑 Arrêt des services Python..."
pkill -9 python3
pkill -9 flask

echo "🗄️ Fermeture sécurisée de MySQL..."
mysqladmin -u root -h 127.0.0.1 shutdown 2>/dev/null || pkill -9 mysqld

echo "🧹 Nettoyage des fichiers temporaires..."
rm -f /var/run/mysqld/mysqld.sock

echo "✅ Système arrêté proprement."
EOF
chmod +x /root/docbash/stop_all.sh
