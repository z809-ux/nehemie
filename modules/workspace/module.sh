#!/bin/bash
source "$HOME/nehemie/modules/telegram/telegram_api.sh" 2>/dev/null

MODULE_ICON="💻"
MODULE_NAME="Workspace Dev"
MODULE_MODE=""

WORKSPACE_LOG="$HOME/nehemie/data/workspace/sessions.log"
mkdir -p "$(dirname "$WORKSPACE_LOG")"
[ ! -f "$WORKSPACE_LOG" ] && touch "$WORKSPACE_LOG"

run_workspace() {
    afficher_titre "💻 WORKSPACE DEV"
    
    echo "1. 📋 Checklist de préparation"
    echo "2. ▶️ Démarrer une session"
    echo "3. 📊 Historique des sessions"
    echo "0. Retour"
    echo ""
    read -p "Choix : " WS_CHOIX
    
    case $WS_CHOIX in
        1) workspace_checklist ;;
        2) workspace_session ;;
        3) workspace_historique ;;
        0) return ;;
    esac
}

workspace_checklist() {
    afficher_titre "📋 CHECKLIST DE PRÉPARATION"
    
    echo "Avant d'aller chez ton ami, vérifie :"
    echo ""
    echo "🎒 MATÉRIEL"
    echo "   ☐ Téléphone chargé"
    echo "   ☐ Câble USB/chargeur"
    echo "   ☐ Batterie externe (si disponible)"
    echo "   ☐ Carnet + stylo (pour notes)"
    echo ""
    echo "💻 TRAVAIL"
    echo "   ☐ Objectif clair de la session"
    echo "   ☐ Code/notes préparés sur téléphone"
    echo "   ☐ Liste de bugs/features à traiter"
    echo ""
    echo "💰 BUDGET"
    read -p "   Coût transport aller-retour (F) : " TRANSPORT
    read -p "   Durée prévue de la session (minutes) : " DUREE_PREVUE
    
    local cout_carburant=$((DUREE_PREVUE / 60 * 200))  # Estimation 200F/heure
    local total=$((TRANSPORT + cout_carburant))
    
    echo ""
    echo "💵 COÛT ESTIMÉ DE LA SESSION"
    echo "   Transport : $TRANSPORT F"
    echo "   Carburant (est.) : $cout_carburant F"
    echo "   ─────────────────"
    echo "   TOTAL : $total F"
    echo ""
    echo "💡 Pour rentabiliser : vise au moins $((total / 100)) heures de travail productif"
    
    # Enregistrer la préparation
    local date=$(date +%Y-%m-%d)
    echo "$date,PREP,$TRANSPORT,$DUREE_PREVUE,$total" >> "$WORKSPACE_LOG"
    
    message_success "Checklist complétée. Bonne session !"
    pause
    run_workspace
}

workspace_session() {
    afficher_titre "▶️ SESSION DE TRAVAIL"
    
    echo "📝 Qu'est-ce que tu vas faire aujourd'hui ?"
    echo "1. Coder une nouvelle fonctionnalité"
    echo "2. Corriger des bugs"
    echo "3. Tester/déployer"
    echo "4. Documentation"
    echo "5. Autre"
    read -p "Choix : " TYPE_CHOIX
    
    case $TYPE_CHOIX in
        1) TYPE="Nouvelle fonctionnalité" ;;
        2) TYPE="Correction bugs" ;;
        3) TYPE="Test/Déploiement" ;;
        4) TYPE="Documentation" ;;
        5) read -p "Décris : " TYPE ;;
        *) TYPE="Divers" ;;
    esac
    
    echo ""
    read -p "Objectif spécifique (ex: finir fonction X, corriger bug Y) : " OBJECTIF
    
    echo ""
    echo "⏱️ La session démarre maintenant."
    echo "💡 Concentre-toi, minimise les distractions."
    echo ""
    read -p "Appuie sur Entrée quand tu as terminé..."
    
    read -p "Durée réelle de la session (minutes) : " DUREE_REELLE
    read -p "Objectif atteint ? (oui/non/partiel) : " ATTEINT
    
    # Enregistrer
    local date=$(date +%Y-%m-%d)
    local heure=$(date +%H:%M)
    echo "$date,$heure,$DUREE_REELLE,$TYPE,$OBJECTIF,$ATTEINT" >> "$WORKSPACE_LOG"
    ajouter_brique "workspace" "Session $DUREE_REELLE min : $TYPE"
    
    # Notification
    local message="💻 <b>Session Workspace terminée !</b>\n\n"
    message+="📝 Type : $TYPE\n"
    message+="🎯 Objectif : $OBJECTIF\n"
    message+="⏱️ Durée : $DUREE_REELLE min\n"
    message+="✅ Atteint : $ATTEINT"
    
    if type telegram_send_message &>/dev/null; then
        telegram_send_message "$message"
    fi
    
    message_success "Session enregistrée. Tu avances !"
    pause
    run_workspace
}

workspace_historique() {
    afficher_titre "📊 HISTORIQUE WORKSPACE"
    
    echo "1. Sessions de cette semaine"
    echo "2. Toutes les sessions"
    echo "3. Statistiques"
    echo "0. Retour"
    echo ""
    read -p "Choix : " HIST_CHOIX
    
    case $HIST_CHOIX in
        1)
            echo ""
            echo "--- CETTE SEMAINE ---"
            for i in 6 5 4 3 2 1 0; do
                local jour=$(date -d "-$i days" +%Y-%m-%d 2>/dev/null || date -v-${i}d +%Y-%m-%d 2>/dev/null)
                local jour_label=$(date -d "-$i days" +%a 2>/dev/null || date -v-${i}d +%a 2>/dev/null)
                local sessions=$(grep "^$jour," "$WORKSPACE_LOG" | grep -v "PREP")
                if [ -n "$sessions" ]; then
                    echo "📅 $jour_label ($jour) :"
                    echo "$sessions" | while IFS=',' read -r date heure duree type objectif atteint; do
                        echo "   ⏰ $heure : $type ($duree min) - $objectif [$atteint]"
                    done
                fi
            done
            ;;
        2)
            echo ""
            echo "--- TOUTES LES SESSIONS ---"
            grep -v "PREP" "$WORKSPACE_LOG" | while IFS=',' read -r date heure duree type objectif atteint; do
                echo "📅 $date $heure : $type ($duree min)"
                echo "   🎯 $objectif [$atteint]"
            done
            ;;
        3)
            echo ""
            echo "--- STATISTIQUES ---"
            if [ -f "$WORKSPACE_LOG" ]; then
                local total_sessions=$(grep -v "PREP" "$WORKSPACE_LOG" | wc -l)
                local total_minutes=$(grep -v "PREP" "$WORKSPACE_LOG" | awk -F',' '{sum += $3} END {print sum+0}')
                echo "   Total sessions : $total_sessions"
                echo "   Total minutes : $total_minutes"
                echo "   Moyenne : $((total_minutes / (total_sessions + 1))) min/session"
            fi
            ;;
        0) return ;;
    esac
    
    pause
    run_workspace
}
