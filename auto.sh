#!/bin/bash

# Restart Apache service
echo "Restarting Apache..."
service apache2 restart

# Start MySQL service
echo "Starting MySQL..."
mysqld &

# Wait for services to start
sleep 5

# Open the web application in the default browser
echo "Opening the web application..."
termux-open-url http://localhost:8081/automobile

echo "All done!"
