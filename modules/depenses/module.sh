#!/bin/bash
source "$HOME/nehemie/modules/telegram/telegram_api.sh" 2>/dev/null

MODULE_ICON="💰"
MODULE_NAME="Gestion Financière"
MODULE_MODE=""

# Fichiers
DEPENSES_FILE="$HOME/nehemie/data/depenses/depenses.csv"
BUDGET_FILE="$HOME/nehemie/data/depenses/budget.conf"
ALERT_LOG="$HOME/nehemie/data/depenses/alert_sent.log"

[ ! -f "$DEPENSES_FILE" ] && touch "$DEPENSES_FILE"

run_depenses() {
    afficher_titre "💰 GESTION FINANCIÈRE"
    
    # Afficher un mini résumé
    local mois_actuel=$(date +%Y-%m)
    local budget=$(cat "$BUDGET_FILE" 2>/dev/null || echo "0")
    local depense_mois=0
    
    if [ -f "$DEPENSES_FILE" ]; then
        depense_mois=$(awk -F',' -v m="$mois_actuel" '$1 ~ m {sum += $2} END {print sum+0}' "$DEPENSES_FILE")
    fi
    
    local restant=$((budget - depense_mois))
    echo "📊 BUDGET DU MOIS : $budget F"
    echo "💸 DÉPENSÉ : $depense_mois F"
    echo "💵 RESTANT : $restant F"
    echo ""
    
    echo "1. ➕ Ajouter une dépense"
    echo "2. 📊 Voir l'état du budget"
    echo "3. ⚙️ Fixer le budget mensuel"
    echo "4. 📜 Historique du mois"
    echo "0. Retour"
    echo ""
    read -p "Choix : " DEP_CHOIX
    
    case $DEP_CHOIX in
        1) depense_ajouter ;;
        2) depense_voir_budget ;;
        3) depense_fixer_budget ;;
        4) depense_historique ;;
        0) return ;;
    esac
}

depense_ajouter() {
    afficher_titre "➕ NOUVELLE DÉPENSE"
    
    read -p "Montant (F) : " MONTANT
    if ! [[ "$MONTANT" =~ ^[0-9]+$ ]]; then
        message_error "Montant invalide."
        pause
        run_depenses
        return
    fi
    
    echo ""
    echo "Catégorie :"
    echo "1. 💧 Eau"
    echo "2. 🚗 Transport"
    echo "3. 🍲 Nourriture"
    echo "4. 📱 Forfait/Internet"
    echo "5. 👨‍👩‍👦 Famille"
    echo "6. 💻 Tech"
    echo "7. 🏠 Maison"
    echo "8. Autre"
    read -p "Choix : " CAT_CHOIX
    
    case $CAT_CHOIX in
        1) CAT="Eau" ;; 2) CAT="Transport" ;; 3) CAT="Nourriture" ;;
        4) CAT="Forfait" ;; 5) CAT="Famille" ;; 6) CAT="Tech" ;;
        7) CAT="Maison" ;; 8) CAT="Autre" ;; *) CAT="Autre" ;;
    esac
    
    read -p "Détail (ex: 3 voyages, taxi, riz...) : " DETAIL
    
    local date=$(date +%Y-%m-%d)
    echo "$date,$MONTANT,$CAT,$DETAIL" >> "$DEPENSES_FILE"
    ajouter_brique "depense" "$MONTANT F - $CAT ($DETAIL)"
    
    message_success "Dépense enregistrée !"
    
    # Vérification du budget
    verifier_budget_alerte
    
    pause
    run_depenses
}

depense_voir_budget() {
    afficher_titre "📊 ÉTAT DU BUDGET"
    
    local mois_actuel=$(date +%Y-%m)
    local budget=$(cat "$BUDGET_FILE")
    local depense_mois=0
    
    if [ -f "$DEPENSES_FILE" ]; then
        depense_mois=$(awk -F',' -v m="$mois_actuel" '$1 ~ m {sum += $2} END {print sum+0}' "$DEPENSES_FILE")
    fi
    
    local restant=$((budget - depense_mois))
    local pourcentage=0
    if [ "$budget" -gt 0 ]; then
        pourcentage=$((depense_mois * 100 / budget))
    fi
    
    echo "📅 Mois : $(date +%B %Y)"
    echo "🎯 Budget total : $budget F"
    echo ""
    
    # Barre de progression ASCII
    echo "Progression :"
    local bar_length=20
    local filled=$((pourcentage * bar_length / 100))
    [ "$filled" -gt "$bar_length" ] && filled=$bar_length
    local empty=$((bar_length - filled))
    
    printf "   ["
    for ((i=0; i<filled; i++)); do printf "█"; done
    for ((i=0; i<empty; i++)); do printf "░"; done
    printf "] %d%%\n" "$pourcentage"
    
    echo ""
    echo "💸 Dépensé : $depense_mois F"
    echo "💵 Restant : $restant F"
    
    if [ "$restant" -lt 0 ]; then
        message_error "⚠️ DÉPASSEMENT DE BUDGET !"
    elif [ "$pourcentage" -ge 80 ]; then
        message_warning "⚠️ Attention, tu approches de la limite !"
    else
        message_success "✅ Budget maîtrisé."
    fi
    
    pause
    run_depenses
}

depense_fixer_budget() {
    afficher_titre "⚙️ FIXER LE BUDGET MENSUEL"
    
    local budget_actuel=$(cat "$BUDGET_FILE")
    echo "Budget actuel : $budget_actuel F"
    echo ""
    read -p "Nouveau budget mensuel (F) : " NOUVEAU_BUDGET
    
    if [[ "$NOUVEAU_BUDGET" =~ ^[0-9]+$ ]]; then
        echo "$NOUVEAU_BUDGET" > "$BUDGET_FILE"
        # Réinitialiser l'alerte du mois
        rm -f "$ALERT_LOG"
        message_success "Budget mis à jour : $NOUVEAU_BUDGET F"
    else
        message_error "Montant invalide."
    fi
    
    pause
    run_depenses
}

depense_historique() {
    afficher_titre "📜 HISTORIQUE DU MOIS"
    
    local mois_actuel=$(date +%Y-%m)
    
    if [ -f "$DEPENSES_FILE" ]; then
        echo "--- $mois_actuel ---"
        grep "$mois_actuel" "$DEPENSES_FILE" | awk -F',' '{printf "📅 %s | %-10s | %5d F | %s\n", $1, $3, $2, $4}'
    else
        echo "Aucune dépense."
    fi
    
    pause
    run_depenses
}

verifier_budget_alerte() {
    local mois_actuel=$(date +%Y-%m)
    local budget=$(cat "$BUDGET_FILE")
    local depense_mois=0
    
    if [ -f "$DEPENSES_FILE" ]; then
        depense_mois=$(awk -F',' -v m="$mois_actuel" '$1 ~ m {sum += $2} END {print sum+0}' "$DEPENSES_FILE")
    fi
    
    if [ "$budget" -gt 0 ]; then
        local pourcentage=$((depense_mois * 100 / budget))
        
        # Alerte à 80% et 100%, une seule fois par mois
        if ([ "$pourcentage" -ge 80 ] && ! grep -q "80" "$ALERT_LOG" 2>/dev/null) || \
           ([ "$pourcentage" -ge 100 ] && ! grep -q "100" "$ALERT_LOG" 2>/dev/null); then
            
            local seuil=80
            [ "$pourcentage" -ge 100 ] && seuil=100
            
            local message="⚠️ <b>ALERTE BUDGET NÉHÉMIE</b>\n\n"
            message+="Tu as atteint <b>${pourcentage}%</b> de ton budget mensuel !\n\n"
            message+="💸 Dépensé : ${depense_mois} F\n"
            message+="🎯 Budget : ${budget} F\n"
            message+="💵 Restant : $((budget - depense_mois)) F"
            
            if type telegram_send_message &>/dev/null; then
                telegram_send_message "$message"
            fi
            
            echo "$seuil" >> "$ALERT_LOG"
        fi
    fi
}
