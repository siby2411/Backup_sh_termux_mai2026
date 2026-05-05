#!/bin/bash
echo "--- Lancement des Tunnels Cloudflare ---"
nohup cloudflared tunnel --url http://localhost:8000 > /root/cf_immo.log 2>&1 &
nohup cloudflared tunnel --url http://localhost:8001 > /root/cf_portail.log 2>&1 &
nohup cloudflared tunnel --url http://localhost:5000 > /root/cf_hotel.log 2>&1 &
nohup cloudflared tunnel --url http://localhost:5001 > /root/cf_commercial.log 2>&1 &
nohup cloudflared tunnel --url http://localhost:8002 > /root/cf_ecom.log 2>&1 &
echo "Vérifie les liens avec : grep 'trycloudflare.com' /root/cf_*.log"
