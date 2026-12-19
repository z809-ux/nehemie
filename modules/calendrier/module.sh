#!/bin/bash
source "$HOME/nehemie/modules/telegram/telegram_api.sh" 2>/dev/null

MODULE_ICON="📅"
MODULE_NAME="Calendrier"
MODULE_MODE=""

CALENDRIER_FILE="$HOME/nehemie/data/calendrier/calendrier.txt"
RECURRENCE_FILE="$HOME/nehemie/data/calendrier/recurrence.txt"
[ ! -f "$CALENDRIER_FILE" ] && touch "$CALENDRIER_FILE"

run_calendrier() {
    afficher_titre "📅 CALENDRIER"
    
    echo "1. ➕ Ajouter un événement"
    echo "2. 📋 Voir les événements"
    echo "3. 🗓️ Vue semaine"
    echo "4. 🔁 Gérer les récurrences"
    echo "5. 🗑️ Supprimer un événement"
    echo "0. Retour"
    echo ""
    read -p "Choix : " CAL_CHOIX
    
    case $CAL_CHOIX in
        1) calendrier_ajouter ;;
        2) calendrier_voir ;;
        3) calendrier_vue_semaine ;;
        4) calendrier_recurrence ;;
        5) calendrier_supprimer ;;
        0) return ;;
    esac
}

calendrier_ajouter() {
    afficher_titre "➕ NOUVEL ÉVÉNEMENT"
    
    read -p "Date (JJ/MM/AAAA) : " DATE_EVT
    read -p "Heure (HH:MM) : " HEURE_EVT
    read -p "Description : " DESC_EVT
    
    echo ""
    echo "Catégorie :"
    echo "1. 💼 Travail"
    echo "2. 👨‍👩‍👦 Famille"
    echo "3. ⛪ Foi"
    echo "4. 💻 Tech"
    echo "5. 🏥 Santé"
    echo "6. 🎯 Autre"
    read -p "Choix : " CAT_CHOIX
    
    case $CAT_CHOIX in
        1) CAT="Travail" ;; 2) CAT="Famille" ;; 3) CAT="Foi" ;;
        4) CAT="Tech" ;; 5) CAT="Santé" ;; 6) CAT="Autre" ;;
        *) CAT="Autre" ;;
    esac
    
    read -p "Rappel ? (oui/non) : " RAPPEL_EVT
    
    DELAI=0
    if [ "$RAPPEL_EVT" = "oui" ]; then
        echo ""
        echo "Quand recevoir le rappel ?"
        echo "1. 1h avant"
        echo "2. 45 min avant"
        echo "3. 30 min avant"
        echo "4. 15 min avant"
        echo "5. Pile à l'heure"
        read -p "Choix : " DELAI_CHOIX
        
        case $DELAI_CHOIX in
            1) DELAI=60 ;; 2) DELAI=45 ;; 3) DELAI=30 ;; 4) DELAI=15 ;; *) DELAI=0 ;;
        esac
    fi
    
    echo "$DATE_EVT|$HEURE_EVT|$DESC_EVT|$CAT|$RAPPEL_EVT|$DELAI" >> "$CALENDRIER_FILE"
    ajouter_brique "calendrier" "$DESC_EVT le $DATE_EVT"
    
    message_success "Événement ajouté ($CAT)."
    pause
    run_calendrier
}

calendrier_voir() {
    afficher_titre "📋 ÉVÉNEMENTS"
    
    echo "1. Tous les événements"
    echo "2. Par catégorie"
    echo "0. Retour"
    echo ""
    read -p "Choix : " VIEW_CHOIX
    
    case $VIEW_CHOIX in
        1)
            echo ""
            echo "--- TOUS LES ÉVÉNEMENTS ---"
            if [ -s "$CALENDRIER_FILE" ]; then
                sort "$CALENDRIER_FILE" | while IFS='|' read -r date heure desc cat rappel delai; do
                    echo "📌 $date à $heure : $desc [$cat]"
                    [ "$rappel" = "oui" ] && echo "   🔔 Rappel $delai min avant"
                done
            else
                echo "Aucun événement."
            fi
            ;;
        2)
            echo ""
            echo "Catégorie :"
            echo "1. 💼 Travail | 2. 👨‍👩‍👦 Famille | 3. ⛪ Foi | 4. 💻 Tech | 5. 🏥 Santé"
            read -p "Choix : " CAT_FILTER
            
            case $CAT_FILTER in
                1) CAT="Travail" ;; 2) CAT="Famille" ;; 3) CAT="Foi" ;;
                4) CAT="Tech" ;; 5) CAT="Santé" ;; *) CAT="" ;;
            esac
            
            echo ""
            echo "--- Événements : $CAT ---"
            if [ -s "$CALENDRIER_FILE" ]; then
                grep "|$CAT|" "$CALENDRIER_FILE" | sort | while IFS='|' read -r date heure desc cat rappel delai; do
                    echo "📌 $date à $heure : $desc"
                    [ "$rappel" = "oui" ] && echo "   🔔 Rappel $delai min avant"
                done
            else
                echo "Aucun événement."
            fi
            ;;
        0) return ;;
    esac
    
    pause
    run_calendrier
}

calendrier_vue_semaine() {
    afficher_titre "📋 VUE SEMAINE"
    
    echo "📅 Semaine du $(date +%d/%m/%Y)"
    echo ""
    
    # Jours de la semaine (lundi à dimanche)
    local jours=("Lundi" "Mardi" "Mercredi" "Jeudi" "Vendredi" "Samedi" "Dimanche")
    local jours_num=(1 2 3 4 5 6 0)
    
    for i in {0..6}; do
        local jour_num=${jours_num[$i]}
        local jour_nom=${jours[$i]}
        
        # Calculer la date du jour
        local offset=$(( (jour_num - $(date +%u) + 7) % 7 ))
        local date_jour=$(date -d "+$offset days" +%d/%m/%Y 2>/dev/null || date -v+${offset}d +%d/%m/%Y 2>/dev/null)
        
        echo "📌 $jour_nom ($date_jour) :"
        
        # Chercher les événements de ce jour
        local events=$(grep "^$date_jour|" "$CALENDRIER_FILE" 2>/dev/null)
        if [ -n "$events" ]; then
            echo "$events" | while IFS='|' read -r date heure desc cat rappel delai; do
                echo "   ⏰ $heure : $desc [$cat]"
            done
        else
            echo "   (libre)"
        fi
        echo ""
    done
    
    pause
    run_calendrier
}

calendrier_recurrence() {
    afficher_titre "🔁 RÉCURRENCES"
    
    echo "1. ➕ Ajouter une récurrence"
    echo "2. 📋 Voir les récurrences"
    echo "3. 🗑️ Supprimer une récurrence"
    echo "4. 🔄 Générer les événements du mois"
    echo "0. Retour"
    echo ""
    read -p "Choix : " REC_CHOIX
    
    case $REC_CHOIX in
        1) recurrence_ajouter ;;
        2) recurrence_voir ;;
        3) recurrence_supprimer ;;
        4) recurrence_generer ;;
        0) return ;;
    esac
}

recurrence_ajouter() {
    echo ""
    read -p "Description : " DESC_REC
    read -p "Heure (HH:MM) : " HEURE_REC
    
    echo ""
    echo "Catégorie :"
    echo "1. 💼 Travail | 2. 👨‍👩‍👦 Famille | 3. ⛪ Foi | 4. 💻 Tech | 5. 🏥 Santé"
    read -p "Choix : " CAT_CHOIX
    
    case $CAT_CHOIX in
        1) CAT="Travail" ;; 2) CAT="Famille" ;; 3) CAT="Foi" ;;
        4) CAT="Tech" ;; 5) CAT="Santé" ;; *) CAT="Autre" ;;
    esac
    
    echo ""
    echo "Fréquence :"
    echo "1. Hebdomadaire (chaque semaine)"
    echo "2. Mensuel (chaque mois)"
    read -p "Choix : " FREQ_CHOIX
    
    case $FREQ_CHOIX in
        1) FREQ="hebdo" ;; 2) FREQ="mensuel" ;; *) FREQ="hebdo" ;;
    esac
    
    if [ "$FREQ" = "hebdo" ]; then
        echo ""
        echo "Jour(s) de la semaine :"
        echo "1. Lundi | 2. Mardi | 3. Mercredi | 4. Jeudi | 5. Vendredi | 6. Samedi | 7. Dimanche"
        echo "8. Plusieurs (ex: 1,4 pour lundi et jeudi)"
        read -p "Choix : " JOURS_REC
    else
        read -p "Jour du mois (1-31) : " JOUR_REC
        JOURS_REC="$JOUR_REC"
    fi
    
    echo "$DESC_REC|$HEURE_REC|$CAT|$FREQ|$JOURS_REC" >> "$RECURRENCE_FILE"
    message_success "Récurrence ajoutée."
    
    pause
    run_calendrier
}

recurrence_voir() {
    echo ""
    echo "--- RÉCURRENCES ---"
    if [ -s "$RECURRENCE_FILE" ]; then
        while IFS='|' read -r desc heure cat freq jours; do
            echo "🔁 $desc ($heure) [$cat]"
            echo "   Fréquence : $freq | Jours : $jours"
        done < "$RECURRENCE_FILE"
    else
        echo "Aucune récurrence."
    fi
    
    pause
    run_calendrier
}

recurrence_supprimer() {
    echo ""
    if [ -s "$RECURRENCE_FILE" ]; then
        nl "$RECURRENCE_FILE"
        echo ""
        read -p "Numéro à supprimer : " NUM_SUP
        sed -i "${NUM_SUP}d" "$RECURRENCE_FILE"
        message_success "Récurrence supprimée."
    else
        message_warning "Aucune récurrence."
    fi
    
    pause
    run_calendrier
}

recurrence_generer() {
    echo ""
    echo "🔄 Génération des événements du mois en cours..."
    
    local mois_actuel=$(date +%m)
    local annee_actuelle=$(date +%Y)
    local dernier_jour=$(date -d "$annee_actuel-$mois_actuel-01 +1 month -1 day" +%d 2>/dev/null || date -v1d -v+1m -v-1d +%d 2>/dev/null)
    
    local count=0
    
    if [ -s "$RECURRENCE_FILE" ]; then
        while IFS='|' read -r desc heure cat freq jours; do
            if [ "$freq" = "hebdo" ]; then
                # Jours de la semaine (1=lundi, 7=dimanche)
                IFS=',' read -ra JOURS_ARRAY <<< "$jours"
                for jour_num in "${JOURS_ARRAY[@]}"; do
                    # Parcourir chaque jour du mois
                    for jour in $(seq 1 $dernier_jour); do
                        local date_jour=$(date -d "$annee_actuel-$mois_actuel-$jour" +%u 2>/dev/null || date -d "$annee_actuel-$mois_actuel-$jour" +%u 2>/dev/null)
                        if [ "$date_jour" = "$jour_num" ]; then
                            local date_fmt=$(printf "%02d/%02d/%04d" "$jour" "$mois_actuel" "$annee_actuelle")
                            # Vérifier si l'événement existe déjà
                            if ! grep -q "^$date_fmt|$heure|$desc|" "$CALENDRIER_FILE" 2>/dev/null; then
                                echo "$date_fmt|$heure|$desc|$CAT|non|0" >> "$CALENDRIER_FILE"
                                count=$((count + 1))
                            fi
                        fi
                    done
                done
            elif [ "$freq" = "mensuel" ]; then
                local date_fmt=$(printf "%02d/%02d/%04d" "$jours" "$mois_actuel" "$annee_actuelle")
                if ! grep -q "^$date_fmt|$heure|$desc|" "$CALENDRIER_FILE" 2>/dev/null; then
                    echo "$date_fmt|$heure|$desc|$CAT|non|0" >> "$CALENDRIER_FILE"
                    count=$((count + 1))
                fi
            fi
        done < "$RECURRENCE_FILE"
    fi
    
    message_success "$count événement(s) généré(s) pour ce mois."
    pause
    run_calendrier
}

calendrier_supprimer() {
    echo ""
    if [ -s "$CALENDRIER_FILE" ]; then
        nl "$CALENDRIER_FILE"
        echo ""
        read -p "Numéro à supprimer : " NUM_SUP
        sed -i "${NUM_SUP}d" "$CALENDRIER_FILE"
        message_success "Événement supprimé."
    else
        message_warning "Aucun événement."
    fi
    
    pause
    run_calendrier
}
