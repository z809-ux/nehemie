#!/bin/bash
source "$HOME/nehemie/modules/telegram/telegram_api.sh" 2>/dev/null

MODULE_ICON="📊"
MODULE_NAME="Bilan & Évolution"
MODULE_MODE=""

BRIQUES_FILE="$HOME/nehemie/data/briques/briques.log"
DEPENSES_FILE="$HOME/nehemie/data/depenses/depenses.csv"
JOURNAL_FILE="$HOME/nehemie/data/journal/journal.txt"
CALENDRIER_FILE="$HOME/nehemie/data/calendrier/calendrier.txt"
COURS_DIR="$HOME/nehemie/data/cours"
EXPORTS_DIR="$HOME/nehemie/data/exports"
mkdir -p "$EXPORTS_DIR"

run_bilan() {
    afficher_titre "📊 BILAN & ÉVOLUTION"
    
    echo "1. 📈 Vue d'ensemble (7 jours)"
    echo "2. 📅 Analyse 30 jours"
    echo "3. 💰 Détail des dépenses"
    echo "4. 📤 Exporter en CSV"
    echo "5. 📱 Envoyer rapport Telegram"
    echo "6. 🏆 Mes victoires récentes"
    echo "0. Retour"
    echo ""
    read -p "Choix : " BILAN_CHOIX
    
    case $BILAN_CHOIX in
        1) bilan_7jours ;;
        2) bilan_30jours ;;
        3) bilan_depenses_detail ;;
        4) bilan_export_csv ;;
        5) bilan_telegram ;;
        6) bilan_victoires ;;
        0) return ;;
    esac
}

bilan_7jours() {
    afficher_titre "📈 BILAN DES 7 DERNIERS JOURS"
    
    echo "🧱 BRIQUES POSÉES"
    echo "================="
    if [ -f "$BRIQUES_FILE" ]; then
        for i in 7 6 5 4 3 2 1 0; do
            local jour=$(date -d "-$i days" +%Y-%m-%d 2>/dev/null || date -v-${i}d +%Y-%m-%d 2>/dev/null)
            local jour_label=$(date -d "-$i days" +%a 2>/dev/null || date -v-${i}d +%a 2>/dev/null)
            local count=$(grep "^$jour|" "$BRIQUES_FILE" 2>/dev/null | wc -l)
            
            local bar=""
            for ((j=0; j<count && j<20; j++)); do bar+="▓"; done
            
            printf "  %-8s %s (%d)\n" "$jour_label" "$bar" "$count"
        done
    else
        echo "  Aucune brique enregistrée."
    fi
    
    echo ""
    echo "💰 DÉPENSES DES 7 JOURS"
    echo "======================="
    if [ -f "$DEPENSES_FILE" ]; then
        local total=0
        for i in 7 6 5 4 3 2 1 0; do
            local jour=$(date -d "-$i days" +%Y-%m-%d 2>/dev/null || date -v-${i}d +%Y-%m-%d 2>/dev/null)
            local jour_label=$(date -d "-$i days" +%a 2>/dev/null || date -v-${i}d +%a 2>/dev/null)
            local jour_total=$(grep "^$jour," "$DEPENSES_FILE" | awk -F',' '{sum += $2} END {print sum+0}')
            total=$((total + jour_total))
            
            local bar=""
            local bar_len=$((jour_total / 500))
            [ "$bar_len" -gt 20 ] && bar_len=20
            for ((j=0; j<bar_len; j++)); do bar+="█"; done
            
            printf "  %-8s %s %d F\n" "$jour_label" "$bar" "$jour_total"
        done
        echo "  ─────────────────────────"
        echo "  TOTAL 7j : $total F"
    fi
    
    echo ""
    echo "📚 COURS PRÉPARÉS"
    echo "================="
    local cours_count=0
    if [ -d "$COURS_DIR" ]; then
        cours_count=$(find "$COURS_DIR" -name "*.txt" -mtime -7 2>/dev/null | wc -l)
    fi
    echo "  $cours_count cours cette semaine"
    
    pause
    run_bilan
}

bilan_30jours() {
    afficher_titre "📅 ANALYSE 30 JOURS"
    
    echo "🧱 TOTAL BRIQUES"
    echo "================"
    if [ -f "$BRIQUES_FILE" ]; then
        local total=$(wc -l < "$BRIQUES_FILE")
        echo "  Total : $total briques posées"
        
        echo ""
        echo "  Top activités :"
        awk -F'|' '{print $2}' "$BRIQUES_FILE" | sort | uniq -c | sort -rn | head -3 | while read count type; do
            printf "    %-15s %d\n" "$type" "$count"
        done
    fi
    
    echo ""
    echo "💰 TOTAL DÉPENSES"
    echo "================="
    if [ -f "$DEPENSES_FILE" ]; then
        local total=$(awk -F',' '{sum += $2} END {print sum+0}' "$DEPENSES_FILE")
        echo "  Total : $total F"
        
        echo ""
        echo "  Par catégorie :"
        awk -F',' '{cats[$3] += $2} END {for (c in cats) printf "    %-15s %d F\n", c, cats[c]}' "$DEPENSES_FILE" | sort -t' ' -k2 -rn
    fi
    
    echo ""
    echo "🕊️ JOURNAL"
    echo "=========="
    if [ -f "$JOURNAL_FILE" ]; then
        local entries=$(wc -l < "$JOURNAL_FILE")
        echo "  $entries entrées de journal"
    fi
    
    pause
    run_bilan
}

bilan_depenses_detail() {
    afficher_titre "💰 DÉTAIL DES DÉPENSES"
    
    echo "1. Aujourd'hui"
    echo "2. Cette semaine"
    echo "3. Ce mois"
    echo "4. Tout l'historique"
    echo "0. Retour"
    echo ""
    read -p "Choix : " DETAIL_CHOIX
    
    case $DETAIL_CHOIX in
        1)
            local jour=$(date +%Y-%m-%d)
            echo "--- $jour ---"
            grep "^$jour," "$DEPENSES_FILE" 2>/dev/null | awk -F',' '{printf "  %-10s %5d F | %s\n", $3, $2, $4}'
            ;;
        2)
            echo "--- 7 derniers jours ---"
            for i in 6 5 4 3 2 1 0; do
                local jour=$(date -d "-$i days" +%Y-%m-%d 2>/dev/null || date -v-${i}d +%Y-%m-%d 2>/dev/null)
                local jour_label=$(date -d "-$i days" +%a 2>/dev/null || date -v-${i}d +%a 2>/dev/null)
                local count=$(grep "^$jour," "$DEPENSES_FILE" 2>/dev/null | wc -l)
                [ "$count" -gt 0 ] && echo "  $jour_label ($jour) : $count dépense(s)"
            done
            ;;
        3)
            local mois=$(date +%Y-%m)
            echo "--- $(date +%B %Y) ---"
            grep "^$mois" "$DEPENSES_FILE" 2>/dev/null | awk -F',' '{printf "  %-10s %-10s %5d F | %s\n", $1, $3, $2, $4}'
            ;;
        4)
            echo "--- TOUT L'HISTORIQUE ---"
            cat "$DEPENSES_FILE" 2>/dev/null | awk -F',' '{printf "  %-10s %-10s %5d F | %s\n", $1, $3, $2, $4}'
            ;;
        0) return ;;
    esac
    
    pause
    run_bilan
}

bilan_export_csv() {
    afficher_titre "📤 EXPORT CSV"
    
    local fichier_export="$EXPORTS_DIR/nehemie_export_$(date +%Y%m%d_%H%M%S).csv"
    
    echo "Date,Montant,Categorie,Detail" > "$fichier_export"
    [ -f "$DEPENSES_FILE" ] && cat "$DEPENSES_FILE" >> "$fichier_export"
    
    message_success "Export créé : $fichier_export"
    echo ""
    echo "Que veux-tu faire avec ce fichier ?"
    echo "1. 📱 Envoyer sur Telegram (téléchargeable)"
    echo "2. 👀 Voir le contenu"
    echo "3. ✏️ Ouvrir en édition (nano)"
    echo "0. Retour"
    echo ""
    read -p "Choix : " EXP_CHOIX
    
    case $EXP_CHOIX in
        1)
            echo "Envoi en cours..."
            if type telegram_send_document &>/dev/null; then
                if telegram_send_document "$fichier_export" "🏛️ Export Néhémie - Dépenses $(date +%Y-%m-%d)"; then
                    message_success "Fichier envoyé sur Telegram ! Ouvre la conversation pour le télécharger."
                else
                    message_error "Échec de l'envoi (vérifie la connexion)."
                fi
            else
                message_error "Module Telegram indisponible."
            fi
            ;;
        2)
            echo ""
            echo "--- CONTENU ---"
            cat "$fichier_export"
            ;;
        3)
            nano "$fichier_export"
            ;;
        0) return ;;
    esac
    
    pause
    run_bilan
}

bilan_telegram() {
    afficher_titre "📱 RAPPORT TELEGRAM"
    
    echo "📊 Génération du rapport..."
    
    local rapport="🏛️ <b>RAPPORT NÉHÉMIE</b>\n\n"
    rapport+="📅 $(date "+%A %d %B %Y")\n\n"
    
    if [ -f "$BRIQUES_FILE" ]; then
        local total_briques=$(wc -l < "$BRIQUES_FILE")
        local aujourdhui=$(date +%Y-%m-%d)
        local briques_aujourdhui=$(grep "^$aujourdhui|" "$BRIQUES_FILE" | wc -l)
        rapport+="🧱 <b>Briques</b>\n"
        rapport+="   Total : $total_briques\n"
        rapport+="   Aujourd'hui : $briques_aujourdhui\n\n"
    fi
    
    if [ -f "$DEPENSES_FILE" ]; then
        local aujourdhui=$(date +%Y-%m-%d)
        local depenses_aujourdhui=$(grep "^$aujourdhui," "$DEPENSES_FILE" | awk -F',' '{sum += $2} END {print sum+0}')
        local mois=$(date +%Y-%m)
        local depenses_mois=$(grep "^$mois" "$DEPENSES_FILE" | awk -F',' '{sum += $2} END {print sum+0}')
        rapport+="💰 <b>Dépenses</b>\n"
        rapport+="   Aujourd'hui : $depenses_aujourdhui F\n"
        rapport+="   Ce mois : $depenses_mois F\n\n"
    fi
    
    if [ -f "$JOURNAL_FILE" ]; then
        local entries=$(wc -l < "$JOURNAL_FILE")
        rapport+="🕊️ <b>Journal</b>\n"
        rapport+="   $entries entrées\n\n"
    fi
    
    local cours_count=0
    if [ -d "$COURS_DIR" ]; then
        cours_count=$(find "$COURS_DIR" -name "*.txt" 2>/dev/null | wc -l)
    fi
    rapport+="📚 <b>Cours</b>\n"
    rapport+="   $cours_count fiches créées\n"
    
    if type telegram_send_message &>/dev/null; then
        telegram_send_message "$rapport"
        message_success "Rapport envoyé sur Telegram !"
    else
        message_error "Telegram non configuré."
        echo ""
        echo "Rapport :"
        echo "$rapport" | sed 's/<[^>]*>//g'
    fi
    
    pause
    run_bilan
}

bilan_victoires() {
    afficher_titre "🏆 VICTOIRES RÉCENTES"
    
    if [ -f "$JOURNAL_FILE" ]; then
        echo "--- 7 dernières entrées ---"
        tail -7 "$JOURNAL_FILE" | while IFS='|' read -r date victoire lache priere; do
            echo "📅 $date"
            echo "   🏆 $victoire"
            echo "   🕊️ Lâché : $lache"
            [ -n "$priere" ] && echo "   🙏 $priere"
            echo ""
        done
    else
        echo "Aucune entrée de journal."
    fi
    
    pause
    run_bilan
}
