#!/bin/bash
echo "Vérification des répertoires OMEGA..."
PROJETS=("ecommerce" "gestion_ecole" "syscohada" "gestion_auto" "pme" "restau" "reporting")
BASE="/root/shared/htdocs/apachewsl2026"

for p in "${PROJETS[@]}"; do
    if [ -d "$BASE/$p" ]; then
        echo "✅ $p : Présent"
    else
        echo "❌ $p : Manquant dans $BASE"
    fi
done
