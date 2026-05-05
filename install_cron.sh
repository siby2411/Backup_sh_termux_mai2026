#!/bin/bash
# Script d'installation de la tâche cron pour sauvegardes automatiques

echo "Installation de la tâche cron pour sauvegardes automatiques..."
echo ""

# Sauvegarde quotidienne à 2h du matin
CRON_JOB="0 2 * * * /root/sauvegarde_quotidienne.sh >> /sdcard/centrediop1/logs/cron.log 2>&1"

# Vérifier si la tâche existe déjà
if crontab -l 2>/dev/null | grep -q "sauvegarde_quotidienne"; then
    echo "⚠️ Une tâche de sauvegarde existe déjà."
    echo "Voulez-vous la remplacer ? (o/N)"
    read -r response
    if [[ "$response" =~ ^[Oo]$ ]]; then
        (crontab -l 2>/dev/null | grep -v "sauvegarde_quotidienne"; echo "$CRON_JOB") | crontab -
        echo "✅ Tâche cron mise à jour."
    else
        echo "❌ Installation annulée."
        exit 0
    fi
else
    (crontab -l 2>/dev/null; echo "$CRON_JOB") | crontab -
    echo "✅ Tâche cron ajoutée avec succès."
fi

echo ""
echo "📋 Tâche planifiée: Tous les jours à 2h00"
echo "📁 Sauvegardes dans: /sdcard/centrediop1/"
echo "📊 Logs dans: /sdcard/centrediop1/logs/"

echo ""
echo "Pour tester immédiatement: /root/sauvegarde_quotidienne.sh"
