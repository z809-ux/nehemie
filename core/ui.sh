#!/bin/bash
# Fonctions d'interface utilisateur

source "$CORE_DIR/config.sh"

# Charger Telegram si disponible
TELEGRAM_API_SH="$HOME/nehemie/modules/telegram/telegram_api.sh"
[ -f "$TELEGRAM_API_SH" ] && source "$TELEGRAM_API_SH"

afficher_titre() {
    local titre="$1"
    clear
    echo "========================================="
    echo "$titre"
    echo "========================================="
    echo ""
}

afficher_header() {
    local mode=$(get_mode)
    local mode_display="🌴 VACANCES"
    [ "$mode" = "ecole" ] && mode_display="🏫 ÉCOLE"
    
    echo "========================================="
    echo "🏛️  NÉHÉMIE v$NEHEMIE_VERSION [$mode_display]"
    echo "========================================="
    echo "📅 $(date "+%A %d %B %Y")"
    
    # Afficher rappels du jour
    afficher_rappels_du_jour
    
    local energie=$(get_energie)
    [ "$energie" != "?" ] && echo "🔋 Énergie : $energie"
    echo ""
}

afficher_rappels_du_jour() {
    local aujourdhui=$(date +%d/%m/%Y)
    local evenements=$(grep "^$aujourdhui" "$CALENDRIER_FILE" 2>/dev/null)
    
    if [ -n "$evenements" ]; then
        echo ""
        echo "╔═════════════════════════════════════════╗"
        echo "║  🔔 RAPPELS POUR AUJOURD'HUI            ║"
        echo "╚═════════════════════════════════════════╝"
        echo "$evenements" | while IFS='|' read -r date heure desc rappel delai; do
            echo "  ⏰ $heure : $desc"
            if [ "$rappel" = "oui" ]; then
                # Envoyer via Telegram si disponible, sinon termux-notification
                if type telegram_send_message &>/dev/null; then
                    local message="🔔 <b>Rappel Néhémie</b>\n\n⏰ <b>${heure}</b> : ${desc}"
                    telegram_send_message "$message"
                else
                    termux-notification --title "🔔 Rappel Néhémie" --content "$heure : $desc" --priority high 2>/dev/null
                fi
            fi
        done
        echo ""
    fi
}

pause() {
    echo ""
    read -p "Appuie sur Entrée pour continuer..."
}

message_success() {
    echo ""
    echo -e "${COLOR_GREEN}✅ $1${COLOR_RESET}"
}

message_warning() {
    echo ""
    echo -e "${COLOR_YELLOW}⚠️ $1${COLOR_RESET}"
}

message_error() {
    echo ""
    echo -e "${COLOR_RED}❌ $1${COLOR_RESET}"
}
