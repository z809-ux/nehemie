#!/bin/bash
# Script de vérification des rappels (tourne en arrière-plan via cron)

source "$HOME/nehemie/core/config.sh"
source "$HOME/nehemie/core/db.sh"
source "$HOME/nehemie/modules/telegram/telegram_api.sh"

ENVOYES="$HOME/nehemie/data/logs/rappels_envoyes.log"
mkdir -p "$HOME/nehemie/data/logs"
[ ! -f "$ENVOYES" ] && touch "$ENVOYES"

# Heure actuelle en minutes depuis minuit
heure_actuelle=$(date +%H:%M)
h_act=$(echo $heure_actuelle | cut -d: -f1 | sed 's/^0//')
m_act=$(echo $heure_actuelle | cut -d: -f2 | sed 's/^0//')
minutes_actuelles=$((h_act * 60 + m_act))

# Date actuelle
aujourdhui=$(date +%d/%m/%Y)

# Lire chaque événement
while IFS='|' read -r date heure desc rappel delai; do
    # Vérifier si c'est aujourd'hui et avec rappel
    if [ "$date" = "$aujourdhui" ] && [ "$rappel" = "oui" ]; then
        # Extraire heure et minutes de l'événement
        h_evt=$(echo $heure | cut -d: -f1 | sed 's/^0//')
        m_evt=$(echo $heure | cut -d: -f2 | sed 's/^0//')
        minutes_event=$((h_evt * 60 + m_evt))
        
        # Calculer l'heure de notification
        minutes_notif=$((minutes_event - delai))
        
        # Vérifier si c'est le moment
        if [ "$minutes_actuelles" -eq "$minutes_notif" ]; then
            # Vérifier si pas déjà envoyé
            id_event="${date}_${heure}_${desc}"
            if ! grep -q "$id_event" "$ENVOYES" 2>/dev/null; then
                # Envoyer via Telegram
                local message="🔔 <b>Rappel Néhémie</b>\n\n"
                message+="⏰ <b>${heure}</b> : ${desc}\n"
                if [ "$delai" != "0" ]; then
                    message+="\n<i>Dans ${delai} minutes</i>"
                fi
                telegram_send_message "$message"
                
                # Marquer comme envoyé
                echo "$id_event" >> "$ENVOYES"
            fi
        fi
    fi
done < "$CALENDRIER_FILE"
