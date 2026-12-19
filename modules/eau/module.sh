#!/bin/bash
MODULE_ICON="💧"
MODULE_NAME="Gérer l'eau"
MODULE_MODE=""

run_eau() {
    afficher_titre "💧 GESTION DE L'EAU"
    echo "1. Deux voyages (100f)"
    echo "2. Trois voyages (150f)"
    echo "3. Autre"
    read -p "Choix : " EAU_CHOIX
    case $EAU_CHOIX in
        1) MONTANT=100 ; VOYAGES=2 ;;
        2) MONTANT=150 ; VOYAGES=3 ;;
        3) read -p "Voyages : " VOYAGES ; read -p "Montant : " MONTANT ;;
        *) return ;;
    esac
    ajouter_depense "$MONTANT" "eau ($VOYAGES voyages)"
    message_success "$VOYAGES voyages pour $MONTANT F"
    pause
}
