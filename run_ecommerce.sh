#!/bin/bash
echo "--- [E-commerce] Initialisation ---"

# 1. On lance PostgreSQL au cas où
su postgres -c "pg_ctl -D /data/data/com.termux/files/usr/var/lib/postgresql restart" 2>/dev/null

# 2. On se place dans le dossier du projet
cd /root/shared/htdocs/ecommerce/backend/django_app

# 3. On lance avec le venv
/root/shared/htdocs/ecommerce/venv/bin/python3 manage.py runserver 0.0.0.0:8001
