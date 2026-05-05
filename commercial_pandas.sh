#!/bin/bash

# Configuration du projet
PROJECT_NAME="commercial_pandas"
mkdir -p $PROJECT_NAME/{app,uploads,exports/invoices,static,templates,logs}
cd $PROJECT_NAME

# Création de l'environnement virtuel
python3 -m venv venv
source venv/bin/activate

# Installation des librairies optimisées pour Termux
pip install flask flask-sqlalchemy flask-login pandas openpyxl fpdf2 loguru psycopg2-binary flask-wtf

# --- CRÉATION DES FICHIERS CORE ---

cat <<EOF > config.py
import os
class Config:
    SQLALCHEMY_DATABASE_URI = 'postgresql://postgres@localhost/commercial_db'
    SECRET_KEY = os.urandom(24)
    UPLOAD_FOLDER = 'uploads'
    MAIL_SERVER = 'smtp.gmail.com'
    MAIL_PORT = 587
EOF

# --- MODÈLES SQLALCHEMY ---
cat <<EOF > app/models.py
from flask_sqlalchemy import SQLAlchemy
from flask_login import UserMixin

db = SQLAlchemy()

class User(UserMixin, db.Model):
    id = db.Column(db.Integer, primary_key=True)
    username = db.Column(db.String(80), unique=True)
    password = db.Column(db.String(120))
    region = db.Column(db.String(50))

class Sale(db.Model):
    id = db.Column(db.Integer, primary_key=True)
    date = db.Column(db.DateTime)
    montant = db.Column(db.Float)
    region = db.Column(db.String(50))
    user_id = db.Column(db.Integer, db.ForeignKey('user.id'))
EOF

# --- LOGIQUE DASHBOARD & KPI (PANDAS) ---
cat <<EOF > app/analytics.py
import pandas as pd
from .models import Sale

def get_kpi_data():
    sales = Sale.query.all()
    if not sales: return {}, []
    
    df = pd.DataFrame([{
        'region': s.region, 
        'montant': s.montant, 
        'date': s.date
    } for s in sales])
    
    kpi = {
        'ca_total': df['montant'].sum(),
        'ca_par_region': df.groupby('region')['montant'].sum().to_dict(),
        'regions': list(df['region'].unique())
    }
    return kpi
EOF

# --- TEMPLATE DASHBOARD (CHART.JS) ---
cat <<EOF > templates/dashboard.html
<!DOCTYPE html>
<html>
<head>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
</head>
<body class="bg-light">
    <div class="container mt-4">
        <h2>Tableau de Bord Commercial</h2>
        <div class="row mt-4">
            <div class="col-md-4">
                <div class="card p-3 shadow-sm">
                    <h5>CA Global</h5>
                    <h2 class="text-primary">{{ kpi.ca_total }} €</h2>
                </div>
            </div>
            <div class="col-md-8">
                <canvas id="regionChart"></canvas>
            </div>
        </div>
    </div>
    <script>
        const ctx = document.getElementById('regionChart');
        new Chart(ctx, {
            type: 'bar',
            data: {
                labels: {{ kpi.regions|tojson }},
                datasets: [{
                    label: 'CA par Région',
                    data: {{ kpi.ca_par_region.values()|list|tojson }},
                    backgroundColor: '#36A2EB'
                }]
            }
        });
    </script>
</body>
</html>
EOF

echo "Initialisation terminée. Activez l'env avec 'source venv/bin/activate' et lancez l'app."
