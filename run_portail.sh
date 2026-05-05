#!/bin/bash
cd /root/shared/htdocs/portail
source venv/bin/activate
python manage.py runserver 0.0.0.0:8001
