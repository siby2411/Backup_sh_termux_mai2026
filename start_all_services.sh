#!/bin/bash

echo "--------------------------------------------------------"
echo "🚀 DÉPLOIMENT DE LA FLOTTE GLOBALE OMEGA SUITE 2026"
echo "--------------------------------------------------------"

# 1. Services de Base
service mariadb start
echo "✅ Base de données MariaDB : OK"

# Fonction pour lancer PHP sans encombrer le terminal
launch_php() {
    php -S 0.0.0.0:$1 -t /root/shared/htdocs/apachewsl2026/$2 > /dev/null 2>&1 &
    echo "  -> [Port $1] $2 : Lancé"
}

# --- PÔLE FINANCE & STRATÉGIE ---
echo "📈 Initialisation Pôle Finance..."
launch_php 8094 "ingenierie"
launch_php 8095 "banque"
launch_php 8096 "syscohada"
launch_php 8097 "syscoa"
launch_php 8098 "gestion_previsionnelle"

# --- PÔLE GESTION COMMERCIALE & PME ---
echo "💼 Initialisation Pôle PME..."
launch_php 8100 "pme"
launch_php 8101 "gestion_commerciale"
launch_php 8102 "ecommerce"
launch_php 8103 "gestion_ecommerciale"
launch_php 8104 "restau"

# --- PÔLE AUTOMOBILE ---
echo "🚗 Initialisation Pôle Auto..."
launch_php 8110 "auto"
launch_php 8111 "gestion_auto"
launch_php 8112 "piece_auto"

# --- PÔLE SERVICES & RH ---
echo "👥 Initialisation Pôle Services..."
launch_php 8093 "gestion_pointage"
launch_php 8091 "gestion_ecole"
launch_php 8092 "pressing"
launch_php 8120 "clinique"

# --- PÔLE ANALYSE & SYNTHÈSE ---
echo "📊 Initialisation Pôle Reporting..."
launch_php 8130 "report"
launch_php 8131 "reporting"
launch_php 8132 "synthesepro"

# 2. Activation du Tunnel Cloudflared
cloudflared tunnel run omega-suite > /dev/null 2>&1 &
echo "--------------------------------------------------------"
echo "🌐 TUNNEL SÉCURISÉ ACTIF | FLOTTE COMPLÈTE OPÉRATIONNELLE"
echo "--------------------------------------------------------"
