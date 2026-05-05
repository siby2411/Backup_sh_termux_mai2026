#!/bin/bash
# fix_analyse_medicale.sh

cd /root/analyse_medicale
source venv/bin/activate

echo "=== CORRECTION analyse_medicale ==="

# Appliquer les migrations
python manage.py migrate --noinput

# Créer superuser
echo "from django.contrib.auth import get_user_model; User = get_user_model(); User.objects.create_superuser('admin', 'admin@example.com', 'admin123') if not User.objects.filter(username='admin').exists() else None" | python manage.py shell

echo "✅ analyse_medicale corrigé"
