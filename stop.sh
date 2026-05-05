#!/bin/bash

# Arrêter le service Apache2
echo "Stopping Apache2..."
apachectl stop

# Vérifier si Apache2 s'est arrêté
if pgrep apache2 > /dev/null
then
    echo "Failed to stop Apache2."
else
    echo "Apache2 stopped successfully."
fi

# Arrêter le service MySQL
echo "Stopping MySQL..."
mysqladmin -u root -p shutdown

# Vérifier si MySQL s'est arrêté
if pgrep mysqld > /dev/null
then
    echo "Failed to stop MySQL."
else
    echo "MySQL stopped successfully."
fi
