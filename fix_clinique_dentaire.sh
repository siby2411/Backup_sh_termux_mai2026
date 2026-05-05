#!/bin/bash
# fix_clinique_dentaire.sh

cd /root/clinique_dentaire
source venv/bin/activate

echo "=== CORRECTION clinique_dentaire ==="

# Commenter la ligne problématique dans admin.py
if [ -f "core/admin.py" ]; then
    # Sauvegarde
    cp core/admin.py core/admin.py.bak
    
    # Commenter les lignes avec ArticleInventaire
    sed -i 's/^@admin.register(ArticleInventaire)/# @admin.register(ArticleInventaire)/g' core/admin.py
    sed -i 's/^class ArticleInventaireAdmin/# class ArticleInventaireAdmin/g' core/admin.py
    
    echo "✅ admin.py corrigé"
fi

# Appliquer les migrations
python manage.py migrate --noinput

# Créer superuser
echo "from django.contrib.auth import get_user_model; User = get_user_model(); User.objects.create_superuser('admin', 'admin@example.com', 'admin123') if not User.objects.filter(username='admin').exists() else None" | python manage.py shell

echo "✅ clinique_dentaire corrigé"
