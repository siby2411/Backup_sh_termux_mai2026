#!/bin/bash

# --- Étape 1 : Choisir le projet source ---
echo "Liste des projets disponibles dans /root :"
ls -d /root/*/ | xargs -n 1 basename
echo
read -p "Entrez le nom du projet à copier (ex: clinic, erp, école) : " PROJET

SRC="/root/$PROJET"
if [ ! -d "$SRC" ]; then
    echo "Le projet $PROJET n'existe pas dans /root."
    exit 1
fi

# --- Étape 2 : Choisir ou créer le répertoire de destination ---
PRIM_DIR="/storage/self/primary"

echo
echo "Répertoires existants dans $PRIM_DIR :"
ls -d $PRIM_DIR/*/ 2>/dev/null | xargs -n 1 basename
echo
read -p "Entrez le nom du répertoire de destination (existant ou nouveau) : " DEST_NAME

DEST="$PRIM_DIR/$DEST_NAME"

# Crée le répertoire de destination si nécessaire
mkdir -p "$DEST"

# --- Étape 3 : Copier le projet ---
cp -r "$SRC"/* "$DEST"

echo
echo "✅ Le projet '$PROJET' a été copié dans '$DEST'."
