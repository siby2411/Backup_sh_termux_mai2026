#!/bin/bash
cd /root/shared/htdocs/hotel
# Note: Assure-toi qu'un venv existe ici aussi
source venv/bin/activate 
python app.py
# Si app.py ne gère pas le port, utilise : python app.py --port=5000
