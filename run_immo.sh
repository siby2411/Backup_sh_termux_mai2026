#!/bin/bash

export PYTHONPATH="/usr/local/lib/python3.12/dist-packages:$PYTHONPATH"
cd /root/shared/htdocs/gestion-immobiliere
source venv/bin/activate
python manage.py runserver 0.0.0.0:8000
