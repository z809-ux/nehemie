#!/bin/bash
MODULE_ICON="🔋"
MODULE_NAME="Énergie & objectifs"
MODULE_MODE=""

run_energie() {
    afficher_titre "🔋 DÉFINIR MON ÉNERGIE & OBJECTIFS"
    echo "Quelle est ton énergie aujourd'hui ?"
    echo "1. Haute"
    echo "2. Moyenne"
    echo "3. Faible"
    read -p "Choix : " ENERGIE_CHOIX
    case $ENERGIE_CHOIX in
        1) ENERGIE="Haute" ;;
        2) ENERGIE="Moyenne" ;;
        3) ENERGIE="Faible" ;;
        *) ENERGIE="Moyenne" ;;
    esac
    set_energie "$ENERGIE"
    message_success "Énergie : $ENERGIE"
    read -p "🎯 Objectif du jour : " OBJECTIF
    echo "$(date +%Y-%m-%d)|$OBJECTIF" >> "$OBJECTIFS_FILE"
    ajouter_brique "objectif" "$OBJECTIF"
    message_success "Objectif enregistré."
    pause
}
