#!/bin/bash
# API Telegram - version corrigée

source "$HOME/nehemie/modules/telegram/config.sh"

# Envoyer un message texte (avec vrais sauts de ligne)
telegram_send_message() {
    local message="$1"
    local parse_mode="${2:-HTML}"

    if [ -z "$TELEGRAM_BOT_TOKEN" ] || [ "$TELEGRAM_BOT_TOKEN" = "REMPLIS_TON_TOKEN_ICI" ]; then
        echo "❌ Token non configuré"; return 1
    fi
    if [ -z "$TELEGRAM_CHAT_ID" ] || [ "$TELEGRAM_CHAT_ID" = "REMPLIS_TON_CHAT_ID_ICI" ]; then
        echo "❌ Chat ID non configuré"; return 1
    fi

    # printf %b convertit les \n en vrais sauts de ligne ; --data-urlencode encode proprement
    curl -s -X POST "${TELEGRAM_API}/sendMessage" \
        --data-urlencode "chat_id=${TELEGRAM_CHAT_ID}" \
        --data-urlencode "text=$(printf '%b' "$message")" \
        --data-urlencode "parse_mode=${parse_mode}" \
        > /dev/null 2>&1
    return $?
}

# Envoyer un FICHIER (document) sur Telegram
telegram_send_document() {
    local file="$1"
    local caption="$2"

    if [ ! -f "$file" ]; then
        echo "❌ Fichier introuvable : $file"; return 1
    fi
    if [ -z "$TELEGRAM_BOT_TOKEN" ] || [ "$TELEGRAM_CHAT_ID" = "REMPLIS_TON_CHAT_ID_ICI" ]; then
        echo "❌ Telegram non configuré"; return 1
    fi

    curl -s -X POST "${TELEGRAM_API}/sendDocument" \
        -F "chat_id=${TELEGRAM_CHAT_ID}" \
        -F "document=@${file}" \
        -F "caption=${caption}" \
        > /dev/null 2>&1
    return $?
}

# Récupérer les updates (pour le chat_id)
telegram_get_updates() {
    curl -s "${TELEGRAM_API}/getUpdates"
}
