#!/bin/bash
# 1. Nettoyage
pkill -9 python3
pkill -9 mysqld
sleep 2

# 2. Relance Propre de MySQL
mkdir -p /var/run/mysqld && chown mysql:mysql /var/run/mysqld
mysqld_safe --user=mysql --skip-grant-tables --skip-networking=0 --address=127.0.0.1 &
echo "Attente MySQL (15s)..."
sleep 15

# 3. Lancement un par un (La règle d'or)
echo "Démarrage E-commerce (8002)..."
cd /root/shared/htdocs/ecommerce/backend/django_app && nohup python3 manage.py runserver 0.0.0.0:8002 --noreload > /root/logs_ecom.log 2>&1 &
sleep 8

echo "Démarrage Hôtel (5000)..."
cd /root/shared/htdocs/hotel && nohup python3 app.py > /root/logs_hotel.log 2>&1 &
sleep 4

# Lancement des autres
cd /root/shared/htdocs/portail && nohup python3 manage.py runserver 0.0.0.0:8001 --noreload > /root/logs_portail.log 2>&1 &
cd /root/shared/htdocs/gestion-immobiliere && nohup python3 manage.py runserver 0.0.0.0:8000 --noreload > /root/logs_immo.log 2>&1 &
cd /root/commercial_pandas && nohup python3 run.py > /root/logs_commercial.log 2>&1 &

