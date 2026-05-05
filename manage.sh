cat << 'EOF' > /root/docbash/manage.sh
#!/bin/bash

# --- CONFIGURATION DES SERVICES (Ajoute tes nouvelles apps ici) ---
# Format: "Nom|Dossier|Commande|Port"
SERVICES=(
    "Immobilier|/root/shared/htdocs/gestion-immobiliere|python3 manage.py runserver 0.0.0.0:8000 --noreload|8000"
    "Portail|/root/shared/htdocs/portail|python3 manage.py runserver 0.0.0.0:8001 --noreload|8001"
    "E-commerce|/root/shared/htdocs/ecommerce/backend/django_app|python3 manage.py runserver 0.0.0.0:5002 --noreload|5002"
    "Hotel|/root/shared/htdocs/hotel|python3 app.py|5000"
)

echo "🛠️  DEVELOPER CONTROL PANEL"
for i in "${!SERVICES[@]}"; do
    IFS='|' read -r name dir cmd port <<< "${SERVICES[$i]}"
    echo "$((i+1))) Relancer $name (Port $port)"
done
echo "q) Quitter"

read -p "Choix : " choice

if [[ $choice =~ ^[0-9]+$ ]] && [ $choice -le ${#SERVICES[@]} ]; then
    index=$((choice-1))
    IFS='|' read -r name dir cmd port <<< "${SERVICES[$index]}"
    
    echo "🔄 Relance de $name..."
    fuser -k $port/tcp 2>/dev/null
    cd "$dir" && nohup $cmd > "/root/logs_${name,,}.log" 2>&1 &
    echo "✅ Terminé."
fi
EOF
