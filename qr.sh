#!/bin/bash

# Répertoire source dans le chroot
SRC_DIR="/root/scanner/static/qrcodes"

# Répertoire de destination Android accessible depuis Termux
DST_DIR="/storage/self/primary/ScannerBackup/qrcodes"

# Crée le répertoire de destination s'il n'existe pas
mkdir -p "$DST_DIR"

# Copie tous les fichiers
cp -v "$SRC_DIR"/* "$DST_DIR"/
