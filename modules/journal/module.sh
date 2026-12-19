#!/bin/bash
MODULE_ICON="🕊️"
MODULE_NAME="Journal du soir"
MODULE_MODE=""

run_journal() {
    afficher_titre "🕊️ JOURNAL DU SOIR"
    local mode=$(get_mode)
    if [ "$mode" = "ecole" ]; then
        echo "🏆 Victoire du jour :"
    else
        echo "✨ Moment de grâce :"
    fi
    read -p "→ " VICTOIRE
    echo ""
    echo "🕊️ Ce que je lâche :"
    read -p "→ " LACHE
    echo ""
    echo "🙏 Prière / gratitude :"
    read -p "→ " PRIERE
    echo "$(date +%Y-%m-%d)|$VICTOIRE|$LACHE|$PRIERE" >> "$JOURNAL_FILE"
    ajouter_brique "journal" "Victoire : $VICTOIRE"
    message_success "Journal enregistré. 💫 Tu avances."
    pause
}
