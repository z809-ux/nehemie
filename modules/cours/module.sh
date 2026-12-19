#!/bin/bash
MODULE_ICON="📝"
MODULE_NAME="Préparer un cours"
MODULE_MODE="ecole"

run_cours() {
    afficher_titre "📝 PRÉPARER UN COURS"
    read -p "Niveau (6e/5e) : " NIVEAU
    read -p "Sujet : " SUJET
    read -p "Durée (min) : " DUREE
    mkdir -p "$DATA_DIR/cours"
    FICHIER="$DATA_DIR/cours/$(date +%Y-%m-%d)_${NIVEAU}_${SUJET}.txt"
    cat << FICHE > "$FICHIER"
COURS : $SUJET ($NIVEAU)
Date : $(date +%Y-%m-%d)
Durée : $DUREE min

OBJECTIF :

DÉROULEMENT :
1. Introduction :
2. Activité :
3. Synthèse :

MATÉRIEL :
FICHE
    ajouter_brique "cours" "$SUJET ($NIVEAU)"
    message_success "Fiche créée."
    pause
}
