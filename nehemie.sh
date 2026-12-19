#!/bin/bash
# Néhémie v3.0 - Point d'entrée principal

# Charger le core
source "$HOME/nehemie/core/config.sh"
source "$HOME/nehemie/core/db.sh"
source "$HOME/nehemie/core/ui.sh"
source "$HOME/nehemie/core/modules.sh"

# Charger tous les modules
for module_dir in "$MODULES_DIR"/*/; do
    if [ -f "$module_dir/module.sh" ]; then
        source "$module_dir/module.sh"
    fi
done

# Boucle principale
while true; do
    afficher_header
    lister_modules
    echo ""
    echo "========================================="
    read -p "Ton choix : " CHOIX
    
    if [ "$CHOIX" = "0" ]; then
        echo ""
        echo "🏛️ Repose-toi bien, bâtisseur."
        echo "💫 Tu as posé tes briques aujourd'hui."
        exit 0
    fi
    
    executer_module "$CHOIX"
done
