#!/bin/bash
echo "--- DÉMARRAGE GLOBAL (5 APPS + DB) ---"

# Services de base
./start_omega.sh
service postgresql restart

# Lancement des Apps en arrière-plan
source /root/shared/htdocs/gestion-immobiliere/venv/bin/activate && nohup python /root/shared/htdocs/gestion-immobiliere/manage.py runserver 0.0.0.0:8000 > /root/logs_immo.log 2>&1 &
echo "[OK] Immo (8000)"

source /root/shared/htdocs/portail/venv/bin/activate && nohup python /root/shared/htdocs/portail/manage.py runserver 0.0.0.0:8001 > /root/logs_portail.log 2>&1 &
echo "[OK] Portail (8001)"

source /root/shared/htdocs/hotel/venv/bin/activate && nohup python /root/shared/htdocs/hotel/app.py > /root/logs_hotel.log 2>&1 &
echo "[OK] Hôtel (5000)"

source /root/commercial_pandas/venv/bin/activate && nohup python /root/commercial_pandas/run.py > /root/logs_commercial.log 2>&1 &
echo "[OK] Commercial Pandas (5001)"

source /root/shared/htdocs/ecommerce/venv/bin/activate && nohup python /root/shared/htdocs/ecommerce/backend/django_app/manage.py runserver 0.0.0.0:8002 > /root/logs_ecom.log 2>&1 &
echo "[OK] E-commerce (8002)"

echo "--- TOUT EST LANCÉ ---"
