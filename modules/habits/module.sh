#!/bin/bash
source "$HOME/nehemie/modules/telegram/telegram_api.sh" 2>/dev/null

MODULE_ICON="🎮"
MODULE_NAME="Habitudes (RPG)"
MODULE_MODE=""

HABITS_CONF="$HOME/nehemie/data/habits/habits.conf"
HABITS_LOG="$HOME/nehemie/data/habits/progress.log"
[ ! -f "$HABITS_CONF" ] && touch "$HABITS_CONF"
[ ! -f "$HABITS_LOG" ] && touch "$HABITS_LOG"

run_habits() {
    afficher_titre "🎮 SUIVI DES HABITUDES (RPG)"
    
    # Calculer le niveau
    local xp_total=$(awk -F'|' '{sum += $3} END {print sum+0}' "$HABITS_LOG")
    local niveau=$((xp_total / 50 + 1))
    local xp_actuel=$((xp_total % 50))
    
    echo "👤 NIVEAU $niveau | ✨ $xp_actuel/50 XP"
    echo "🔥 Série en cours : $(calculer_streak) jours"
    echo ""
    
    echo "1. ✅ Valider les habitudes du jour"
    echo "2. ⚙️ Gérer mes habitudes"
    echo "3. 📊 Voir ma progression"
    echo "0. Retour"
    echo ""
    read -p "Choix : " HABIT_CHOIX
    
    case $HABIT_CHOIX in
        1) habit_check ;;
        2) habit_manage ;;
        3) habit_stats ;;
        0) return ;;
    esac
}

calculer_streak() {
    if [ ! -s "$HABITS_LOG" ]; then echo 0; return; fi
    local dernier_jour=$(tail -1 "$HABITS_LOG" | cut -d'|' -f1)
    local aujourdhui=$(date +%Y-%m-%d)
    
    if [ "$dernier_jour" = "$aujourdhui" ]; then
        # Compter les jours consécutifs (simplifié)
        local count=1
        local d=1
        while true; do
            local jour_prev=$(date -d "-$d days" +%Y-%m-%d 2>/dev/null || date -v-${d}d +%Y-%m-%d 2>/dev/null)
            if grep -q "^$jour_prev|" "$HABITS_LOG"; then
                count=$((count + 1))
                d=$((d + 1))
            else
                break
            fi
        done
        echo $count
    else
        echo 0
    fi
}

habit_check() {
    afficher_titre "✅ VALIDATION DU JOUR"
    
    if [ ! -s "$HABITS_CONF" ]; then
        message_warning "Aucune habitude configurée. Va dans 'Gérer mes habitudes'."
        pause; run_habits; return
    fi
    
    local aujourdhui=$(date +%Y-%m-%d)
    local xp_gagne=0
    
    echo "Habitudes à valider aujourd'hui :"
    nl "$HABITS_CONF"
    echo ""
    read -p "Numéros à valider (ex: 1,3 ou 'all') : " CHOIX
    
    if [ "$CHOIX" = "all" ]; then
        while IFS='|' read -r nom xp; do
            echo "$aujourdhui|$nom|$xp" >> "$HABITS_LOG"
            xp_gagne=$((xp_gagne + xp))
        done < "$HABITS_CONF"
    else
        IFS=',' read -ra NUMS <<< "$CHOIX"
        for num in "${NUMS[@]}"; do
            local ligne=$(sed -n "${num}p" "$HABITS_CONF")
            if [ -n "$ligne" ]; then
                local nom=$(echo "$ligne" | cut -d'|' -f1)
                local xp=$(echo "$ligne" | cut -d'|' -f2)
                echo "$aujourdhui|$nom|$xp" >> "$HABITS_LOG"
                xp_gagne=$((xp_gagne + xp))
            fi
        done
    fi
    
    message_success "✨ +$xp_gagne XP gagnés !"
    
    # Notification Telegram
    if type telegram_send_message &>/dev/null; then
        telegram_send_message "🎮 <b>Habitudes validées !</b>\n✨ +$xp_gagne XP\n🔥 Série : $(calculer_streak) jours"
    fi
    
    pause; run_habits
}

habit_manage() {
    afficher_titre "⚙️ GÉRER LES HABITUDES"
    echo "1. ➕ Ajouter une habitude"
    echo "2. 🗑️ Supprimer"
    echo "0. Retour"
    read -p "Choix : " M_CHOIX
    
    case $M_CHOIX in
        1)
            read -p "Nom de l'habitude (ex: Coder 30min) : " NOM
            read -p "XP gagnés (ex: 10) : " XP
            echo "$NOM|$XP" >> "$HABITS_CONF"
            message_success "Habitude ajoutée."
            ;;
        2)
            if [ -s "$HABITS_CONF" ]; then
                nl "$HABITS_CONF"
                read -p "Numéro à supprimer : " NUM
                sed -i "${NUM}d" "$HABITS_CONF"
                message_success "Supprimée."
            fi
            ;;
        0) return ;;
    esac
    pause; run_habits
}

habit_stats() {
    afficher_titre "📊 PROGRESSION RPG"
    
    local xp_total=$(awk -F'|' '{sum += $3} END {print sum+0}' "$HABITS_LOG")
    local niveau=$((xp_total / 50 + 1))
    
    echo "👤 Niveau actuel : $niveau"
    echo "✨ XP Total : $xp_total"
    echo "🔥 Série max : $(calculer_streak) jours"
    echo ""
    echo "--- Dernières validations ---"
    tail -5 "$HABITS_LOG" | while IFS='|' read -r date nom xp; do
        echo "   📅 $date : $nom (+$xp XP)"
    done
    
    pause; run_habits
}
