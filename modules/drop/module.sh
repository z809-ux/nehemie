#!/bin/bash
source "$HOME/nehemie/modules/telegram/telegram_api.sh" 2>/dev/null

MODULE_ICON="📥"
MODULE_NAME="Drop (Capture rapide)"
MODULE_MODE=""

DROP_DIR="$HOME/nehemie/data/drop"
DROP_INBOX="$DROP_DIR/inbox"
DROP_ARCHIVE="$DROP_DIR/archive"
mkdir -p "$DROP_INBOX" "$DROP_ARCHIVE"

run_drop() {
    afficher_titre "📥 DROP - CAPTURE RAPIDE"
    
    echo "💡 Capture une idée, un lien, du code, une note..."
    echo "   Tout est stocké localement, prêt à être sync sur GitHub"
    echo ""
    echo "1. ➕ Ajouter une capture"
    echo "2. 📋 Voir l'inbox"
    echo "3. 📦 Archiver une capture"
    echo "4. 🔄 Sync vers GitHub (manuel)"
    echo "0. Retour"
    echo ""
    read -p "Choix : " DROP_CHOIX
    
    case $DROP_CHOIX in
        1) drop_ajouter ;;
        2) drop_voir ;;
        3) drop_archiver ;;
        4) drop_sync ;;
        0) return ;;
    esac
}

drop_ajouter() {
    afficher_titre "➕ NOUVELLE CAPTURE"
    
    echo "Type de capture :"
    echo "1. 📝 Note rapide"
    echo "2. 🔗 Lien URL"
    echo "3. 💻 Snippet de code"
    echo "4. 💡 Idée de projet"
    echo "5. 📸 Autre"
    read -p "Choix : " TYPE_CHOIX
    
    case $TYPE_CHOIX in
        1) TYPE="note" ;; 2) TYPE="lien" ;; 3) TYPE="code" ;;
        4) TYPE="idee" ;; 5) TYPE="autre" ;; *) TYPE="note" ;;
    esac
    
    echo ""
    read -p "Titre (court) : " TITRE
    echo "Contenu (tape FIN sur une ligne seule pour terminer) :"
    CONTENU=""
    while IFS= read -r ligne; do
        [ "$ligne" = "FIN" ] && break
        CONTENU="$CONTENU$ligne\n"
    done
    
    # Créer le fichier
    local timestamp=$(date +%Y%m%d_%H%M%S)
    local fichier="$DROP_INBOX/${timestamp}_${TYPE}_${TITRE// /_}.txt"
    
    cat << CONTENT > "$fichier"
# $TITRE
Type: $TYPE
Date: $(date '+%Y-%m-%d %H:%M')
Tags: 

---

$(printf '%b' "$CONTENU")
CONTENT
    
    ajouter_brique "drop" "Capture $TYPE : $TITRE"
    message_success "Capture enregistrée : $fichier"
    
    # Notification optionnelle
    if type telegram_send_message &>/dev/null; then
        telegram_send_message "📥 <b>Nouvelle capture</b>\n\n📝 $TITRE\n📂 Type : $TYPE"
    fi
    
    pause
    run_drop
}

drop_voir() {
    afficher_titre "📋 INBOX DROP"
    
    local count=$(ls -1 "$DROP_INBOX" 2>/dev/null | wc -l)
    echo "📦 $count capture(s) en attente"
    echo ""
    
    if [ "$count" -gt 0 ]; then
        ls -1 "$DROP_INBOX" | nl
        echo ""
        read -p "Numéro à voir (ou 0 pour retour) : " NUM
        
        if [ "$NUM" != "0" ] && [ -n "$NUM" ]; then
            local fichier=$(ls -1 "$DROP_INBOX" | sed -n "${NUM}p")
            if [ -n "$fichier" ]; then
                echo ""
                echo "--- CONTENU ---"
                cat "$DROP_INBOX/$fichier"
                echo ""
                read -p "Appuie sur Entrée..."
            fi
        fi
    else
        echo "Inbox vide. Ajoute une capture !"
    fi
    
    pause
    run_drop
}

drop_archiver() {
    afficher_titre "📦 ARCHIVER UNE CAPTURE"
    
    local count=$(ls -1 "$DROP_INBOX" 2>/dev/null | wc -l)
    if [ "$count" -eq 0 ]; then
        message_warning "Inbox vide."
        pause
        run_drop
        return
    fi
    
    ls -1 "$DROP_INBOX" | nl
    echo ""
    read -p "Numéro à archiver : " NUM
    
    if [ -n "$NUM" ]; then
        local fichier=$(ls -1 "$DROP_INBOX" | sed -n "${NUM}p")
        if [ -n "$fichier" ]; then
            mv "$DROP_INBOX/$fichier" "$DROP_ARCHIVE/"
            message_success "Archivé : $fichier"
        fi
    fi
    
    pause
    run_drop
}

drop_sync() {
    afficher_titre "🔄 SYNC VERS GITHUB"
    
    echo "💡 Cette fonctionnalité nécessite un repo GitHub configuré."
    echo ""
    echo "📋 Pour configurer la sync automatique :"
    echo "1. Crée un repo GitHub privé (ex: nehemie-data)"
    echo "2. Clone-le dans ~/nehemie/data/drop/github"
    echo "3. Les captures seront pushées automatiquement"
    echo ""
    echo "🔧 Commande manuelle (si repo configuré) :"
    echo "   cd ~/nehemie/data/drop/github"
    echo "   git add ."
    echo "   git commit -m 'Sync drop $(date +%Y-%m-%d)'"
    echo "   git push"
    
    pause
    run_drop
}
