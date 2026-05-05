cat << 'EOF' > /root/reload_portail.sh
#!/bin/bash
echo "🔄 Relance isolée du Portail (8001)..."

# 1. On tue uniquement le processus qui contient "portail" dans son chemin
pkill -9 -f "shared/htdocs/portail"

# 2. Petite pause pour libérer le port
sleep 2

# 3. Relance uniquement le Portail
cd /root/shared/htdocs/portail && nohup python3 manage.py runserver 0.0.0.0:8001 --noreload > /root/logs_portail.log 2>&1 &

echo "✅ Portail relancé sur le port 8001. Les autres services sont intacts."
EOF

chmod +x /root/reload_portail.sh
