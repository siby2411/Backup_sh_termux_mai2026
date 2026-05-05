#!/bin/bash
pkill -9 python3
pkill -9 python
pkill -9 mysqld
sleep 2

echo "Démarrage de MySQL en mode TCP..."
# On force MySQL à écouter sur le port 3306
mysqld_safe --user=mysql --skip-grant-tables --bind-address=127.0.0.1 > /dev/null 2>&1 &

echo "Attente de synchronisation (12 secondes)..."
sleep 12

echo "Lancement des services..."
cd /root/shared/htdocs/portail && nohup python3 manage.py runserver 0.0.0.0:8001 --noreload > /root/logs_portail.log 2>&1 &
cd /root/shared/htdocs/gestion-immobiliere && nohup python3 manage.py runserver 0.0.0.0:8000 --noreload > /root/logs_immo.log 2>&1 &
cd /root/shared/htdocs/ecommerce/backend/django_app && nohup python3 manage.py runserver 0.0.0.0:8002 --noreload > /root/logs_ecom.log 2>&1 &
cd /root/shared/htdocs/hotel && nohup python3 app.py > /root/logs_hotel.log 2>&1 &
cd /root/commercial_pandas && nohup python3 run.py > /root/logs_commercial.log 2>&1 &

echo "Terminé. Vérification des ports..."
sleep 5
netstat -tuln | grep -E "8000|8001|8002|5000|5001"
