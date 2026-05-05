#!/bin/bash
# Script to restart PostgreSQL and return to root user

# Restart PostgreSQL service
service postgresql restart

# Switch to postgres user to perform database operations
su - postgres -c "psql"

# Return to root user
exit
