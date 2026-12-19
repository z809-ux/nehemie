#!/bin/bash
# Gestion de la base de données

source "$CORE_DIR/config.sh"

ajouter_brique() {
    local type="$1"
    local description="$2"
    local date=$(date +%Y-%m-%d)
    echo "$date|$type|$description" >> "$BRIQUES_FILE"
}

ajouter_depense() {
    local montant="$1"
    local motif="$2"
    local date=$(date +%Y-%m-%d)
    echo "$date,$montant,$motif" >> "$DEPENSES_FILE"
    ajouter_brique "depense" "$motif ($montant F)"
}

get_mode() {
    cat "$MODE_FILE" 2>/dev/null || echo "vacances"
}

set_mode() {
    echo "$1" > "$MODE_FILE"
}

get_energie() {
    cat "$ENERGIE_FILE" 2>/dev/null || echo "?"
}

set_energie() {
    echo "$1" > "$ENERGIE_FILE"
}
