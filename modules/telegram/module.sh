#!/bin/bash
source "$HOME/nehemie/modules/telegram/telegram_api.sh"

MODULE_ICON="📱"
MODULE_NAME="Configuration Telegram"
MODULE_MODE=""

run_telegram() {
    afficher_titre "📱 CONFIGURATION TELEGRAM"
    
    source "$HOME/nehemie/modules/telegram/config.sh"
    
    echo "📌 Statut :"
    if [ "$TELEGRAM_BOT_TOKEN" != "REMPLIS_TON_TOKEN_ICI" ] && [ -n "$TELEGRAM_BOT_TOKEN" ]; then
        echo "   ✅ Token configuré"
    else
        echo "   ❌ Token non configuré"
    fi
    
    if [ "$TELEGRAM_CHAT_ID" != "REMPLIS_TON_CHAT_ID_ICI" ] && [ -n "$TELEGRAM_CHAT_ID" ]; then
        echo "   ✅ Chat ID : $TELEGRAM_CHAT_ID"
    else
        echo "   ❌ Chat ID non configuré"
    fi
    
    echo ""
    echo "1. 🔑 Configurer le token du bot"
    echo "2. 💬 Récupérer mon Chat ID"
    echo "3. 🧪 Tester l'envoi d'un message"
    echo "4. 🔔 Notifications Telegram : ACTIVÉES ✅"
    echo "0. Retour"
    echo ""
    read -p "Choix : " TEL_CHOIX
    
    case $TEL_CHOIX in
        1) telegram_config_token ;;
        2) telegram_get_chat_id ;;
        3) telegram_test_message ;;
        4) 
            echo ""
            echo "✅ Notifications Telegram ACTIVES"
            echo ""
            echo "💡 Elles sont envoyées :"
            echo "   • Au démarrage de Néhémie (rappels du jour)"
            echo "   • Via cron job (rappels programmés, toutes les minutes)"
            echo ""
            echo "🔧 Pour désactiver le cron :"
            echo "   termux-cron stop"
            echo ""
            echo "🔧 Pour relancer le cron :"
            echo "   termux-cron start"
            pause
            ;;
        0) return ;;
    esac
}

telegram_config_token() {
    echo ""
    echo "🔑 CONFIGURATION DU TOKEN"
    echo ""
    source "$HOME/nehemie/modules/telegram/config.sh"
    if [ "$TELEGRAM_BOT_TOKEN" = "REMPLIS_TON_TOKEN_ICI" ]; then
        echo "   ❌ Non configuré"
    else
        echo "   ✅ ${TELEGRAM_BOT_TOKEN:0:10}..."
    fi
    echo ""
    read -p "Entre ton token (ou Entrée pour garder) : " NEW_TOKEN
    
    if [ -n "$NEW_TOKEN" ]; then
        sed -i "s|export TELEGRAM_BOT_TOKEN=.*|export TELEGRAM_BOT_TOKEN=\"${NEW_TOKEN}\"|" "$HOME/nehemie/modules/telegram/config.sh"
        message_success "Token mis à jour"
    fi
    
    pause
    run_telegram
}

telegram_get_chat_id() {
    echo ""
    echo "💬 RÉCUPÉRATION DU CHAT ID"
    echo ""
    echo "1. Ouvre Telegram"
    echo "2. Va dans la conversation avec ton bot"
    echo "3. Envoie un message (ex: 'test')"
    echo "4. Reviens ici et appuie sur Entrée"
    echo ""
    read -p "Appuie sur Entrée quand c'est fait..."
    
    source "$HOME/nehemie/modules/telegram/config.sh"
    echo ""
    echo "🔍 Récupération..."
    
    local response=$(curl -s "${TELEGRAM_API}/getUpdates")
    local chat_id=$(echo "$response" | grep -o '"chat":{[^}]*"id":[0-9]*' | grep -o '[0-9]*$' | tail -1)
    
    if [ -n "$chat_id" ]; then
        echo "✅ Chat ID : $chat_id"
        echo ""
        read -p "Enregistrer ? (o/n) : " CONFIRM
        if [ "$CONFIRM" = "o" ]; then
            sed -i "s|export TELEGRAM_CHAT_ID=.*|export TELEGRAM_CHAT_ID=\"${chat_id}\"|" "$HOME/nehemie/modules/telegram/config.sh"
            message_success "Chat ID enregistré !"
        fi
    else
        message_error "Chat ID non trouvé."
    fi
    
    pause
    run_telegram
}

telegram_test_message() {
    echo ""
    echo "🧪 TEST D'ENVOI"
    echo ""
    read -p "Message (ou Entrée pour défaut) : " TEST_MSG
    [ -z "$TEST_MSG" ] && TEST_MSG="🏛️ Test Néhémie v3.0 - Telegram OK !"
    
    echo "Envoi..."
    if telegram_send_message "$TEST_MSG"; then
        message_success "Message envoyé ! Vérifie Telegram."
    else
        message_error "Erreur. Vérifie la config."
    fi
    
    pause
    run_telegram
}
