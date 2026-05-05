#!/bin/bash

# Déplacez-vous dans le répertoire 'myproject'
cd ~/myproject || { echo "Le répertoire 'myproject' n'existe pas. Veuillez vérifier le chemin."; exit 1; }

# Activez l'environnement virtuel 'myenv'
if [ -d "myenv" ]; then
    source myenv/bin/activate
else
    echo "L'environnement virtuel 'myenv' n'existe pas. Veuillez le créer avec 'python -m venv myenv'."
    exit 1
fi

# Vérifiez si Jupyter est installé
if ! command -v jupyter &> /dev/null
then
    echo "Jupyter n'est pas installé. Installez-le avec 'pip install jupyter'."
    exit
fi

# Démarre Jupyter Notebook
jupyter notebook --ip=0.0.0.0 --no-browser --allow-root

# Afficher un message une fois terminé
echo "Jupyter Notebook est terminé."
