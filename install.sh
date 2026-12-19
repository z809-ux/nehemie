#!/bin/bash
# 🏛️ NÉHÉMIE v3.0 - Script d'installation one-liner
# Usage : bash -c "$(curl -fsSL https://raw.githubusercontent.com/z809-ux/nehemie/main/install.sh)"

set -e

echo "🏛️  Installation de NÉHÉMIE v3.0..."
echo ""

# Vérifier Termux
if [ ! -d "/data/data/com.termux" ]; then
    echo "❌ Ce script doit être exécuté dans Termux sur Android."
    exit 1
fi

# Installer les dépendances
echo "📦 Installation des dépendances..."
pkg update -y > /dev/null 2>&1
pkg install -y curl git nano > /dev/null 2>&1

# Cloner le repo
INSTALL_DIR="$HOME/nehemie"
if [ -d "$INSTALL_DIR" ]; then
    echo "⚠️  Néhémie est déjà installé. Mise à jour..."
    cd "$INSTALL_DIR"
    git pull origin main
else
    echo "📥 Téléchargement de Néhémie..."
    git clone https://github.com/z809-ux/nehemie.git "$INSTALL_DIR"
fi

# Créer les dossiers de données
mkdir -p "$INSTALL_DIR/data"/{briques,calendrier,depenses,journal,cours,opportunites,exports,focus,workspace,drop,clipboard,cheatsheet,habits,logs}

# Rendre exécutable
chmod +x "$INSTALL_DIR/nehemie.sh"
chmod +x "$INSTALL_DIR/modules/"*/module.sh
chmod +x "$INSTALL_DIR/core/"*.sh

# Configurer l'alias
if ! grep -q "alias nehemie=" ~/.bashrc 2>/dev/null; then
    echo "alias nehemie='bash ~/nehemie/nehemie.sh'" >> ~/.bashrc
    echo "✅ Alias 'nehemie' ajouté à .bashrc"
fi

source ~/.bashrc

echo ""
echo "╔═══════════════════════════════════════════════════╗"
echo "║                                                   ║"
echo "║   ✅ NÉHÉMIE v3.0 INSTALLÉ AVEC SUCCÈS !         ║"
echo "║                                                   ║"
echo "╚═══════════════════════════════════════════════════╝"
echo ""
echo "🚀 Pour lancer : tape simplement 'nehemie'"
echo ""
echo "📱 Configuration du Bot Telegram (recommandé) :"
echo "   1. Ouvre Telegram et cherche @BotFather"
echo "   2. Envoie /newbot et suis les instructions"
echo "   3. Copie le token donné"
echo "   4. Lance 'nehemie' → 📱 Configuration Telegram"
echo "   5. Colle ton token et suis les étapes"
echo ""
echo "📖 Documentation : https://github.com/z809-ux/nehemie"
echo ""
echo "💫 Bienvenue dans la communauté des bâtisseurs, mon frère."
