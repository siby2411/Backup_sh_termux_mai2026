#!/bin/bash
# --- NETTOYAGE ---
echo "🧹 Nettoyage des processus..."
pkill -9 python3
pkill -9 mysqld
sleep 2

# --- BASE DE DONNÉES ---
echo "🗄️ Démarrage de MySQL..."
mkdir -p /var/run/mysqld && chown mysql:mysql /var/run/mysqld
mysqld_safe --user=mysql --skip-grant-tables --skip-networking=0 --address=127.0.0.1 > /dev/null 2>&1 &
sleep 12

# --- SERVICES DJANGO (Série 8000) ---
echo "🚀 Lancement Gestion Immobilière (8000)..."
cd /root/shared/htdocs/gestion-immobiliere && nohup python3 manage.py runserver 0.0.0.0:8000 --noreload > /root/logs_immo.log 2>&1 &
sleep 4

echo "🚀 Lancement Portail (8001)..."
cd /root/shared/htdocs/portail && nohup python3 manage.py runserver 0.0.0.0:8001 --noreload > /root/logs_portail.log 2>&1 &
sleep 4

echo "🚀 Lancement E-commerce Principal (8002)..."
cd /root/shared/htdocs/ecommerce/backend/django_app && nohup python3 manage.py runserver 0.0.0.0:8002 --noreload > /root/logs_ecom_8002.log 2>&1 &
sleep 5

# --- SERVICES MIXTES (Série 5000) ---
echo "🚀 Lancement Hôtel (5000)..."
cd /root/shared/htdocs/hotel && nohup python3 app.py > /root/logs_hotel.log 2>&1 &
sleep 3

echo "🚀 Lancement Commercial (5001)..."
cd /root/commercial_pandas && export FLASK_APP=run.py && nohup flask run --host=0.0.0.0 --port=5001 > /root/logs_commercial.log 2>&1 &
sleep 3

echo "🚀 Lancement E-commerce Miroir (5002)..."
cd /root/shared/htdocs/ecommerce/backend/django_app && nohup python3 manage.py runserver 0.0.0.0:5002 --noreload > /root/logs_ecom_5002.log 2>&1 &

echo "----------------------------------------"
echo "✅ ARCHITECTURE COMPLÈTE EN LIGNE !"
echo "----------------------------------------"
echo "Ports actifs : 8000, 8001, 8002, 5000, 5001, 5002"
