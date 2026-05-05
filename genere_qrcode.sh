#!/usr/bin/env python3
import os
import psycopg2
import qrcode
import csv

# -------------------------
# Configuration
# -------------------------
DB_HOST = "localhost"
DB_PORT = 5432
DB_NAME = "scanner"
DB_USER = "postgres"
DB_PASSWORD = "momo"

# Répertoire de sauvegarde des QR codes
QR_DIR = "/storage/self/primary/ScannerBackup/qrcodes"

# Créer le dossier si il n'existe pas
os.makedirs(QR_DIR, exist_ok=True)

# Fichier CSV de correspondance
CSV_FILE = os.path.join(QR_DIR, "employes_qrcodes.csv")

# -------------------------
# Connexion à la base
# -------------------------
conn = psycopg2.connect(
    host=DB_HOST,
    port=DB_PORT,
    database=DB_NAME,
    user=DB_USER,
    password=DB_PASSWORD
)
cur = conn.cursor()

# Récupérer tous les employés
cur.execute("SELECT id, nom, prenom FROM employes;")
employes = cur.fetchall()

# -------------------------
# Génération des QR codes
# -------------------------
with open(CSV_FILE, "w", newline="") as csvfile:
    writer = csv.writer(csvfile)
    writer.writerow(["ID", "Nom", "Prenom", "QRCode"])

    for emp in employes:
        emp_id, nom, prenom = emp
        qr_data = f"{nom} {prenom} - ID: {emp_id}"

        # Créer le QR code
        qr = qrcode.QRCode(version=1, box_size=10, border=5)
        qr.add_data(qr_data)
        qr.make(fit=True)
        img = qr.make_image(fill='black', back_color='white')

        # Nom du fichier QR code
        filename = f"{prenom}_{nom}_{emp_id}.png"
        filepath = os.path.join(QR_DIR, filename)
        img.save(filepath)

        # Ajouter au CSV
        writer.writerow([emp_id, nom, prenom, filename])

        print(f"QR code généré : {filename}")

# -------------------------
# Fermeture connexion
# -------------------------
cur.close()
conn.close()

print(f"\nTous les QR codes sont sauvegardés dans : {QR_DIR}")
print(f"CSV de correspondance : {CSV_FILE}")
