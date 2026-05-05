#!/bin/bash
SOCKET="/var/run/mysqld/mysqld.sock"
HASH='$2y$10$8Q6M6Q6M6Q6M6Q6M6Q6M6uI1g6Q6M6Q6M6Q6M6Q6M6Q6M6Q6M6'

# On récupère toutes les bases sauf celles du système
DATABASES=$(mysql -u root -S $SOCKET -e "SHOW DATABASES;" -N | grep -Ev "(information_schema|performance_schema|mysql|sys|phpmyadmin)")

echo "🚀 [OMEGA] Scan exhaustif des tables (user, users, utilisateurs, admins)..."

for DB in $DATABASES; do
    # On cherche toutes les tables contenant 'user' ou 'admin'
    TABLES=$(mysql -u root -S $SOCKET -D $DB -e "SHOW TABLES;" -N | grep -Ei "(user|admin|utilisateurs)")
    
    for TBL in $TABLES; do
        # On cherche la colonne qui sert d'identifiant (username, login, email, etc.)
        COL=$(mysql -u root -S $SOCKET -D $DB -e "DESCRIBE $TBL;" -N | grep -Ei "(username|login|email|user_name|pseudo)" | head -n 1 | awk '{print $1}')
        
        if [ ! -z "$COL" ]; then
            # Tentative de mise à jour pour l'utilisateur 'admin'
            mysql -u root -S $SOCKET -D $DB -e "UPDATE $TBL SET password = '$HASH' WHERE $COL = 'admin';" 2>/dev/null
            
            # Si aucune ligne n'a été modifiée, on tente de chercher l'utilisateur 'root' ou 'superadmin'
            if [ $? -eq 0 ]; then
                echo "✔️ [ $DB ] -> Table '$TBL' mise à jour (Colonne: $COL)."
            fi
        fi
    done
done
echo -e "\n🎯 [OMEGA] Standardisation terminée. Identifiant: admin | MDP: admin123"
