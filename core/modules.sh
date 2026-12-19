#!/bin/bash
# Gestion dynamique des modules

source "$CORE_DIR/config.sh"

# Liste des modules disponibles (ordre d'affichage)
MODULES_ORDER="energie calendrier cours eau depenses labotech journal bilan notifications telegram focus workspace drop clipboard cheatsheet habits"

charger_module() {
    local module_name="$1"
    local module_path="$MODULES_DIR/$module_name/module.sh"
    
    if [ -f "$module_path" ]; then
        source "$module_path"
        return 0
    else
        return 1
    fi
}

lister_modules() {
    local i=1
    for module in $MODULES_ORDER; do
        local module_file="$MODULES_DIR/$module/module.sh"
        if [ -f "$module_file" ]; then
            # Récupérer les métadonnées du module
            local icon=$(grep "^MODULE_ICON=" "$module_file" | cut -d'"' -f2)
            local name=$(grep "^MODULE_NAME=" "$module_file" | cut -d'"' -f2)
            local mode_required=$(grep "^MODULE_MODE=" "$module_file" | cut -d'"' -f2)
            
            # Vérifier si le module est compatible avec le mode actuel
            local current_mode=$(get_mode)
            local display=true
            
            if [ "$mode_required" = "ecole" ] && [ "$current_mode" != "ecole" ]; then
                display=false
            fi
            if [ "$mode_required" = "vacances" ] && [ "$current_mode" != "vacances" ]; then
                display=false
            fi
            
            if [ "$display" = true ]; then
                echo "$i. $icon $name"
                # Stocker le mapping numéro -> module
                eval "MODULE_$i=$module"
            fi
            i=$((i + 1))
        fi
    done
    
    # Ajouter les options fixes
    echo "$i. 🔄 Changer de mode"
    eval "MODULE_$i=switch_mode"
    i=$((i + 1))
    echo "$i. 📊 Menu stats rapides"
    eval "MODULE_$i=quick_stats"
    i=$((i + 1))
    echo "0. Quitter"
    
    export TOTAL_OPTIONS=$i
}

executer_module() {
    local choix="$1"
    local module_var="MODULE_$choix"
    local module_name="${!module_var}"
    
    if [ -z "$module_name" ]; then
        message_error "Choix invalide"
        sleep 1
        return
    fi
    
    if [ "$module_name" = "switch_mode" ]; then
        module_switch_mode
    elif [ "$module_name" = "quick_stats" ]; then
        module_quick_stats
    else
        local module_func="run_${module_name}"
        if type "$module_func" &>/dev/null; then
            $module_func
        else
            message_error "Module $module_name non chargé"
            sleep 1
        fi
    fi
}

# === MODULE SWITCH MODE ===
module_switch_mode() {
    afficher_titre "🔄 CHANGER DE MODE"
    echo "Mode actuel : $(get_mode)"
    echo ""
    echo "1. 🏫 Mode École"
    echo "2. 🌴 Mode Vacances"
    echo "0. Annuler"
    echo ""
    read -p "Choix : " CHOIX
    
    case $CHOIX in
        1) set_mode "ecole" ; message_success "Mode École activé" ;;
        2) set_mode "vacances" ; message_success "Mode Vacances activé" ;;
        0) return ;;
    esac
    
    pause
}

# === MODULE QUICK STATS ===
module_quick_stats() {
    afficher_titre "📊 STATS RAPIDES"
    
    echo "🧱 BRIQUES :"
    if [ -f "$BRIQUES_FILE" ]; then
        local total=$(wc -l < "$BRIQUES_FILE")
        echo "   Total : $total"
        local aujourd=$(date +%Y-%m-%d)
        local auj=$(grep "^$aujourd" "$BRIQUES_FILE" | wc -l)
        echo "   Aujourd'hui : $auj"
    fi
    
    echo ""
    echo "💰 DÉPENSES (aujourd'hui) :"
    if [ -f "$DEPENSES_FILE" ]; then
        local aujourd=$(date +%Y-%m-%d)
        grep "^$aujourd" "$DEPENSES_FILE" | awk -F',' '{sum += $2} END {print "   Total : " sum " F"}'
    fi
    
    echo ""
    echo "📅 ÉVÉNEMENTS (cette semaine) :"
    if [ -f "$CALENDRIER_FILE" ]; then
        wc -l < "$CALENDRIER_FILE" | xargs echo "   Total enregistrés :"
    fi
    
    pause
}
