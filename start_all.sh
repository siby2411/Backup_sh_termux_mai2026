#!/bin/bash
# Script de lancement massif Business Suite Pro 2026

echo "--- Nettoyage des ports existants ---"
pkill php

echo "--- Lancement des Services ---"

# Syntaxe : php -S localhost:PORT -t ./NOM_DOSSIER &

php -S localhost:8000 index.php & # Le Portail Hub
php -S localhost:8080 -t ./ingenierie &
php -S localhost:8081 -t ./gestion_auto &
php -S localhost:8082 -t ./piece_auto &
php -S localhost:8083 -t ./restau &
php -S localhost:8084 -t ./pressing &
php -S localhost:8085 -t ./ecommerce &
php -S localhost:8086 -t ./gestion_ecole &
php -S localhost:8087 -t ./clinique &
php -S localhost:8088 -t ./pme &
php -S localhost:8089 -t ./gestion_pointage &
php -S localhost:8090 -t ./synthesepro &
php -S localhost:8091 -t ./report &
php -S localhost:8092 -t ./gestion_previsionnelle &

echo "🚀 Tous les services sont lancés !"
echo "👉 Accédez au portail sur http://localhost:8000"

