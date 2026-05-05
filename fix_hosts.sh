#!/bin/bash

# Liste des répertoires de vos applications
APPS=("/root/analyse_medicale" "/root/cabinet_radiologie" "/root/clinique_dentaire" "/root/shared/htdocs/scanner2026")

echo "🛠️ Mise à jour de ALLOWED_HOSTS dans les settings.py..."

for APP_PATH in "${APPS[@]}"; do
    # Localisation du fichier settings.py (cherche dans le sous-dossier du projet)
    SETTINGS_FILE=$(find "$APP_PATH" -name "settings.py")

    if [ -f "$SETTINGS_FILE" ]; then
        echo "✅ Modification de : $SETTINGS_FILE"
        
        # 1. On crée une sauvegarde par sécurité (.bak)
        cp "$SETTINGS_FILE" "${SETTINGS_FILE}.bak"
        
        # 2. Utilisation de sed pour remplacer la ligne ALLOWED_HOSTS
        # Cette commande cherche la ligne commençant par ALLOWED_HOSTS et la remplace entièrement
        sed -i "s/^ALLOWED_HOSTS = .*/ALLOWED_HOSTS = ['.trycloudflare.com', 'localhost', '127.0.0.1', '0.0.0.0']/" "$SETTINGS_FILE"
    else
        echo "❌ Fichier settings.py non trouvé dans $APP_PATH"
    fi
done

echo "✨ Terminé. Vous pouvez maintenant relancer votre script de démarrage."
