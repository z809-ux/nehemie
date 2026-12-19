#!/bin/bash
source "$HOME/nehemie/modules/telegram/telegram_api.sh" 2>/dev/null

MODULE_ICON="🎯"
MODULE_NAME="Mode Focus"
MODULE_MODE=""

FOCUS_LOG="$HOME/nehemie/data/focus/sessions.log"
mkdir -p "$(dirname "$FOCUS_LOG")"
[ ! -f "$FOCUS_LOG" ] && touch "$FOCUS_LOG"

run_focus() {
    afficher_titre "🎯 MODE FOCUS"
    
    echo "1. ▶️ Démarrer une session Pomodoro"
    echo "2. 📊 Mes statistiques"
    echo "3. ⚙️ Configuration"
    echo "0. Retour"
    echo ""
    read -p "Choix : " FOCUS_CHOIX
    
    case $FOCUS_CHOIX in
        1) focus_start ;;
        2) focus_stats ;;
        3) focus_config ;;
        0) return ;;
    esac
}

focus_start() {
    afficher_titre "▶️ SESSION POMODORO"
    
    echo "Durée de travail :"
    echo "1. 25 minutes (classique)"
    echo "2. 30 minutes"
    echo "3. 45 minutes"
    echo "4. 60 minutes"
    echo "5. Personnalisé"
    read -p "Choix : " DUREE_CHOIX
    
    case $DUREE_CHOIX in
        1) DUREE=25 ;; 2) DUREE=30 ;; 3) DUREE=45 ;; 4) DUREE=60 ;;
        5) read -p "Durée (minutes) : " DUREE ;;
        *) DUREE=25 ;;
    esac
    
    echo ""
    read -p "Objectif de cette session (ex: coder fonction X, préparer cours Y) : " OBJECTIF
    
    echo ""
    echo "🎯 Session démarrée : $DUREE minutes"
    echo "📝 Objectif : $OBJECTIF"
    echo ""
    echo "⏰ Fin prévue : $(date -d "+$DUREE minutes" +%H:%M 2>/dev/null || date -v+${DUREE}M +%H:%M 2>/dev/null)"
    echo ""
    echo "💡 Conseils :"
    echo "   • Coupe les notifications"
    echo "   • Concentre-toi sur UNE seule tâche"
    echo "   • Si tu finis avant, note-le"
    echo ""
    read -p "Appuie sur Entrée quand la session est terminée..."
    
    # Enregistrer la session
    local date=$(date +%Y-%m-%d)
    local heure=$(date +%H:%M)
    echo "$date,$heure,$DUREE,$OBJECTIF" >> "$FOCUS_LOG"
    ajouter_brique "focus" "Session $DUREE min : $OBJECTIF"
    
    # Notification Telegram
    local message="🎯 <b>Session Focus terminée !</b>\n\n"
    message+="⏱️ Durée : $DUREE minutes\n"
    message+="📝 Objectif : $OBJECTIF\n"
    message+="🕐 Heure : $heure"
    
    if type telegram_send_message &>/dev/null; then
        telegram_send_message "$message"
    fi
    
    message_success "Session enregistrée ! Bravo pour ta concentration."
    pause
    run_focus
}

focus_stats() {
    afficher_titre "📊 STATISTIQUES FOCUS"
    
    echo "🎯 CETTE SEMAINE"
    echo "================"
    if [ -f "$FOCUS_LOG" ]; then
        local total_sessions=0
        local total_minutes=0
        
        for i in 6 5 4 3 2 1 0; do
            local jour=$(date -d "-$i days" +%Y-%m-%d 2>/dev/null || date -v-${i}d +%Y-%m-%d 2>/dev/null)
            local jour_label=$(date -d "-$i days" +%a 2>/dev/null || date -v-${i}d +%a 2>/dev/null)
            local sessions_jour=$(grep "^$jour," "$FOCUS_LOG" | wc -l)
            local minutes_jour=$(grep "^$jour," "$FOCUS_LOG" | awk -F',' '{sum += $3} END {print sum+0}')
            
            total_sessions=$((total_sessions + sessions_jour))
            total_minutes=$((total_minutes + minutes_jour))
            
            local bar=""
            local bar_len=$((minutes_jour / 10))
            [ "$bar_len" -gt 20 ] && bar_len=20
            for ((j=0; j<bar_len; j++)); do bar+="▓"; done
            
            printf "  %-8s %s %d min (%d sessions)\n" "$jour_label" "$bar" "$minutes_jour" "$sessions_jour"
        done
        
        echo "  ─────────────────────────"
        echo "  TOTAL : $total_minutes min ($total_sessions sessions)"
        echo "  MOYENNE : $((total_minutes / 7)) min/jour"
    else
        echo "  Aucune session enregistrée."
    fi
    
    echo ""
    echo "🏆 RECORDS"
    echo "=========="
    if [ -f "$FOCUS_LOG" ]; then
        local plus_longue=$(sort -t',' -k3 -rn "$FOCUS_LOG" | head -1)
        local record_duree=$(echo "$plus_longue" | cut -d',' -f3)
        local record_objectif=$(echo "$plus_longue" | cut -d',' -f4)
        echo "  Plus longue session : $record_duree min"
        echo "  Objectif : $record_objectif"
    fi
    
    pause
    run_focus
}

focus_config() {
    afficher_titre "⚙️ CONFIGURATION FOCUS"
    
    echo "💡 Mode Focus activé, il :"
    echo "   • Enregistre chaque session de travail"
    echo "   • Envoie un récap sur Telegram"
    echo "   • Calcule tes stats hebdomadaires"
    echo ""
    echo "🎯 Conseils pour maximiser ta concentration :"
    echo "   1. Choisis UN seul objectif par session"
    echo "   2. Coupe toutes les distractions"
    echo "   3. Si tu décroches, note-le et reprends"
    echo "   4. Célèbre chaque session terminée"
    
    pause
    run_focus
}
