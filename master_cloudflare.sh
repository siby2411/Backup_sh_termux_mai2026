#!/bin/bash

echo "--- Génération des tunnels Cloudflare ---"

# Lancement des tunnels en arrière-plan
nohup cloudflared tunnel --url http://localhost:8000 > /root/cf_immo.log 2>&1 &
nohup cloudflared tunnel --url http://localhost:8001 > /root/cf_portail.log 2>&1 &
nohup cloudflared tunnel --url http://localhost:5000 > /root/cf_hotel.log 2>&1 &

echo "Tunnels lancés. Vérifie les URLs avec : grep 'trycloudflare.com' /root/cf_*.log"
