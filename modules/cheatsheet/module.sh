#!/bin/bash

MODULE_ICON="💡"
MODULE_NAME="Cheatsheet (Snippets)"
MODULE_MODE=""

CHEAT_DB="$HOME/nehemie/data/cheatsheet/snippets.txt"
[ ! -f "$CHEAT_DB" ] && touch "$CHEAT_DB"

run_cheatsheet() {
    afficher_titre "💡 CHEATSHEET & SNIPPETS"
    
    echo "1. ➕ Ajouter un snippet"
    echo "2. 🔍 Rechercher"
    echo "3. 📚 Lister par catégorie"
    echo "0. Retour"
    echo ""
    read -p "Choix : " CHEAT_CHOIX
    
    case $CHEAT_CHOIX in
        1) cheat_add ;;
        2) cheat_search ;;
        3) cheat_list ;;
        0) return ;;
    esac
}

cheat_add() {
    afficher_titre "➕ NOUVEAU SNIPPET"
    
    echo "Catégories : bash, python, git, html, css, js, autre"
    read -p "Catégorie : " CAT
    read -p "Titre (ex: Reset hard git) : " TITRE
    read -p "Commande / Code : " CMD
    read -p "Description (optionnelle) : " DESC
    
    # Format: Catégorie | Titre | Commande | Description
    echo "$CAT|$TITRE|$CMD|$DESC" >> "$CHEAT_DB"
    ajouter_brique "cheatsheet" "Snippet ajouté : $TITRE"
    
    message_success "Snippet sauvegardé !"
    pause; run_cheatsheet
}

cheat_search() {
    afficher_titre "🔍 RECHERCHER"
    read -p "Mot-clé : " MOT
    
    echo ""
    echo "--- Résultats pour '$MOT' ---"
    grep -i "$MOT" "$CHEAT_DB" | while IFS='|' read -r cat titre cmd desc; do
        echo "📂 [$cat] $titre"
        echo "   💻 $cmd"
        [ -n "$desc" ] && echo "   📝 $desc"
        echo ""
    done
    
    pause; run_cheatsheet
}

cheat_list() {
    afficher_titre "📚 LISTE PAR CATÉGORIE"
    
    if [ ! -s "$CHEAT_DB" ]; then
        echo "Aucun snippet."
        pause; run_cheatsheet; return
    fi
    
    echo "Catégories disponibles :"
    awk -F'|' '{print $1}' "$CHEAT_DB" | sort -u | nl
    
    echo ""
    read -p "Numéro de catégorie (ou 'all') : " CHOIX_CAT
    
    if [ "$CHOIX_CAT" = "all" ]; then
        cat "$CHEAT_DB" | while IFS='|' read -r cat titre cmd desc; do
            echo "📂 [$cat] $titre | 💻 $cmd"
        done
    else
        local cat_name=$(awk -F'|' '{print $1}' "$CHEAT_DB" | sort -u | sed -n "${CHOIX_CAT}p")
        if [ -n "$cat_name" ]; then
            grep "^$cat_name|" "$CHEAT_DB" | while IFS='|' read -r cat titre cmd desc; do
                echo "💻 $cmd ($titre)"
            done
        fi
    fi
    
    pause; run_cheatsheet
}
