#!/bin/bash
source "$HOME/nehemie/modules/telegram/telegram_api.sh" 2>/dev/null

MODULE_ICON="📋"
MODULE_NAME="Presse-papiers (Clipboard)"
MODULE_MODE=""

CLIP_LOG="$HOME/nehemie/data/clipboard/clipboard.log"
[ ! -f "$CLIP_LOG" ] && touch "$CLIP_LOG"

run_clipboard() {
    afficher_titre "📋 PRESSE-PAPIERS UNIVERSEL"
    
    echo "1. ⬆️ Push (Envoyer vers Telegram/PC)"
    echo "2. ⬇️ Pull (Voir les derniers éléments)"
    echo "3. 🗑️ Vider l'historique"
    echo "0. Retour"
    echo ""
    read -p "Choix : " CLIP_CHOIX
    
    case $CLIP_CHOIX in
        1) clipboard_push ;;
        2) clipboard_pull ;;
        3) clipboard_clear ;;
        0) return ;;
    esac
}

clipboard_push() {
    afficher_titre "⬆️ ENVOYER UN CONTENU"
    
    echo "💡 Colle ton texte, code ou lien ci-dessous."
    echo "   (Tape FIN sur une ligne seule pour terminer)"
    echo ""
    
    CONTENU=""
    while IFS= read -r ligne; do
        [ "$ligne" = "FIN" ] && break
        CONTENU="$CONTENU$ligne\n"
    done
    
    if [ -z "$CONTENU" ]; then
        message_warning "Contenu vide."
        pause; run_clipboard; return
    fi
    
    # Sauvegarder localement
    local timestamp=$(date '+%Y-%m-%d %H:%M')
    echo "[$timestamp] $(printf '%b' "$CONTENU")" >> "$CLIP_LOG"
    
    # Envoyer sur Telegram
    if type telegram_send_message &>/dev/null; then
        local msg="<b>📋 Clipboard Push</b>\n<pre>$(printf '%b' "$CONTENU")</pre>"
        telegram_send_message "$msg" "HTML"
        message_success "Envoyé sur Telegram et sauvegardé localement !"
    else
        message_success "Sauvegardé localement !"
    fi
    
    pause; run_clipboard
}

clipboard_pull() {
    afficher_titre "⬇️ DERNIERS ÉLÉMENTS"
    
    if [ ! -s "$CLIP_LOG" ]; then
        echo "Presse-papiers vide."
        pause; run_clipboard; return
    fi
    
    echo "--- 5 derniers éléments ---"
    tail -n 20 "$CLIP_LOG" # Affiche les dernières lignes (un peu de contexte)
    
    pause; run_clipboard
}

clipboard_clear() {
    echo ""
    read -p "Vider tout l'historique ? (o/n) : " CONFIRM
    if [ "$CONFIRM" = "o" ]; then
        > "$CLIP_LOG"
        message_success "Historique vidé."
    fi
    pause; run_clipboard
}
