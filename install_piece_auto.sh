#!/bin/bash

# --- CONFIGURATION DES VARIABLES ---
PROJECT_ROOT="/root/shared/htdocs/apachewsl2026/piece_auto"
PORT=8091
DB_NAME="piece_auto"

echo "🚀 Démarrage de l'installation de OMEGA PIÈCE AUTO sur le port $PORT..."

# 1. CRÉATION DE L'ARBORESCENCE DE RÉPERTOIRES
mkdir -p $PROJECT_ROOT/config
mkdir -p $PROJECT_ROOT/includes
mkdir -p $PROJECT_ROOT/public/assets
mkdir -p $PROJECT_ROOT/public/modules

# 2. INITIALISATION DE LA BASE DE DONNÉES MARIADB
echo "📦 Initialisation de la base de données MariaDB..."
mysql -u root <<SQL_EOF
CREATE DATABASE IF NOT EXISTS $DB_NAME;
USE $DB_NAME;

-- Table des Marques
CREATE TABLE IF NOT EXISTS MARQUES_AUTO (
    id_marque INT AUTO_INCREMENT PRIMARY KEY,
    nom_marque VARCHAR(50) NOT NULL,
    logo_url VARCHAR(255)
) ENGINE=InnoDB;

-- Table des Pièces
CREATE TABLE IF NOT EXISTS PIECES (
    id_piece INT AUTO_INCREMENT PRIMARY KEY,
    reference_sku VARCHAR(50) UNIQUE NOT NULL,
    nom_piece VARCHAR(100) NOT NULL,
    id_marque INT,
    prix_achat DECIMAL(10,2),
    prix_vente DECIMAL(10,2),
    stock_actuel INT DEFAULT 0,
    FOREIGN KEY (id_marque) REFERENCES MARQUES_AUTO(id_marque)
) ENGINE=InnoDB;

-- Table des Clients
CREATE TABLE IF NOT EXISTS CLIENTS (
    id_client INT AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    email VARCHAR(100)
) ENGINE=InnoDB;

-- Table des Commandes
CREATE TABLE IF NOT EXISTS COMMANDE_VENTE (
    id_commande_vente INT AUTO_INCREMENT PRIMARY KEY,
    id_client INT,
    total_commande DECIMAL(10,2),
    date_commande DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_client) REFERENCES CLIENTS(id_client)
) ENGINE=InnoDB;

-- Insertion de données initiales
INSERT IGNORE INTO MARQUES_AUTO (nom_marque) VALUES ('Brembo'), ('Bosch'), ('Michelin'), ('Valeo');
INSERT IGNORE INTO CLIENTS (nom, email) VALUES ('Garage OMEGA', 'contact@omega.sn');
SQL_EOF

# 3. GÉNÉRATION DU FICHIER DE CONNEXION BDD
cat << 'PHP_EOF' > $PROJECT_ROOT/config/Database.php
<?php
class Database {
    private $host = "localhost";
    private $db_name = "piece_auto";
    private $username = "root";
    private $password = ""; 
    public $conn;

    public function getConnection() {
        $this->conn = null;
        try {
            $this->conn = new PDO("mysql:host=" . $this->host . ";dbname=" . $this->db_name, \$this->username, \$this->password);
            \$this->conn->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
            \$this->conn->exec("set names utf8");
        } catch(PDOException \$e) { echo "Erreur: " . \$e->getMessage(); }
        return \$this->conn;
    }
}
?>
PHP_EOF

# 4. GÉNÉRATION DU FICHIER DE BYPASS AUTHENTIFICATION
cat << 'PHP_EOF' > $PROJECT_ROOT/includes/auth_check.php
<?php
if (session_status() == PHP_SESSION_NONE) { session_start(); }
if (!isset(\$_SESSION['user_id'])) {
    \$_SESSION['user_id'] = 1;
    \$_SESSION['username'] = 'Admin_Auto';
    \$_SESSION['role'] = 'admin';
}
?>
PHP_EOF

# 5. INJECTION DE LA SÉCURITÉ DANS LES FICHIERS PHP AVEC SED
echo "🛠️ Injection du module auth_check dans les fichiers publics..."
# On cherche tous les fichiers .php dans public/ et on insère la ligne après l'ouverture <?php
find $PROJECT_ROOT/public -name "*.php" -exec sed -i "2i require_once __DIR__ . '/../includes/auth_check.php';" {} \;

# 6. LANCEMENT DU SERVEUR SUR LE PORT 8091
echo "--------------------------------------------------------"
echo "✅ Installation terminée avec succès !"
echo "🌐 Accès application : http://localhost:$PORT"
echo "--------------------------------------------------------"

# Lancement automatique (décommentez pour lancer immédiatement)
# php -S 0.0.0.0:$PORT -t $PROJECT_ROOT/public
