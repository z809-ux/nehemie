#!/bin/bash
MODULE_ICON="💻"
MODULE_NAME="Labo Tech"
MODULE_MODE="vacances"

run_labotech() {
    afficher_titre "💻 LABO TECH"
    echo "1. Veille tech"
    echo "2. Améliorer prototype"
    echo "3. Explorer techno"
    echo "4. Mettre à jour portfolio"
    echo "5. Autre"
    read -p "Choix : " LABO_CHOIX
    case $LABO_CHOIX in
        1) TACHE="Veille tech" ;;
        2) TACHE="Amélioration prototype" ;;
        3) TACHE="Exploration techno" ;;
        4) TACHE="Mise à jour portfolio" ;;
        5) read -p "Décris : " TACHE ;;
        *) return ;;
    esac
    read -p "Durée (min) : " DUREE
    ajouter_brique "labotech" "$TACHE ($DUREE min)"
    message_success "Session enregistrée."
    pause
}
