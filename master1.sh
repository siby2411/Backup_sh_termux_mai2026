#!/bin/bash
# --- MASTER START V5.1 (COMPATIBILITÉ MAXIMALE) ---

launch_app() {
    local name=$1
    local path=$2
    local venv_py="$3/bin/python"
    local cmd=$4
    local log=$5

    echo "Tentative de lancement : $name"
    cd "$path"
    
    # Lancement épuré : pas de 'bash -c', pas de 'exec -a'
    # On lance directement le binaire python du venv sur le fichier
    nohup $venv_py $cmd > "$log" 2>&1 &
    
    sleep 1
}

# Nettoyage préalable
pkill -9 python

# Lancement des Apps (Chemin vers manage.py + port + noreload)
launch_app "IMMO" "/root/shared/htdocs/gestion-immobiliere" "/root/shared/htdocs/gestion-immobiliere/venv" "manage.py runserver 0.0.0.0:8000 --noreload" "/root/logs_immo.log"

launch_app "PORTAIL" "/root/shared/htdocs/portail" "/root/shared/htdocs/portail/venv" "manage.py runserver 0.0.0.0:8001 --noreload" "/root/logs_portail.log"

launch_app "ECOMMERCE" "/root/shared/htdocs/ecommerce/backend/django_app" "/root/shared/htdocs/ecommerce/venv" "manage.py runserver 0.0.0.0:8002 --noreload" "/root/logs_ecom.log"

launch_app "HOTEL" "/root/shared/htdocs/hotel" "/root/shared/htdocs/hotel/venv" "app.py" "/root/logs_hotel.log"

launch_app "COMMERCIAL" "/root/commercial_pandas" "/root/commercial_pandas/venv" "run.py" "/root/logs_commercial.log"

echo "Vérification dans 5 secondes..."
sleep 5
./check_status.sh
