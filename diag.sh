#!/bin/bash
# diagnostic.sh

echo "=== DIAGNOSTIC DES APPLICATIONS ==="

for app in analyse_medicale cabinet_radiologie clinique_dentaire; do
    echo ""
    echo "--- $app ---"
    cd /root/$app
    
    # Vérifier manage.py
    if [ -f "manage.py" ]; then
        echo "✅ manage.py présent"
        
        # Vérifier les dépendances
        if [ -f "requirements.txt" ]; then
            echo "📦 requirements.txt présent"
        fi
        
        # Tester le modèle Django
        python3 manage.py check 2>&1 | head -3
    else
        echo "❌ manage.py absent"
    fi
done

echo ""
echo "=== VÉRIFICATION DES PORTS ==="
netstat -tlnp | grep -E "5003|5004|5005|8000"
