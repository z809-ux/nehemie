#!/bin/bash
# Configuration globale de Néhémie

export NEHEMIE_VERSION="3.0"
export NEHEMIE_DIR="$HOME/nehemie"
export CORE_DIR="$NEHEMIE_DIR/core"
export MODULES_DIR="$NEHEMIE_DIR/modules"
export DATA_DIR="$NEHEMIE_DIR/data"
export LOGS_DIR="$NEHEMIE_DIR/logs"

# Fichiers de données
export MODE_FILE="$DATA_DIR/mode.txt"
export ENERGIE_FILE="$DATA_DIR/energie_du_jour.txt"
export OBJECTIFS_FILE="$DATA_DIR/objectifs.txt"
export CALENDRIER_FILE="$DATA_DIR/calendrier/calendrier.txt"
export DEPENSES_FILE="$DATA_DIR/depenses/depenses.csv"
export JOURNAL_FILE="$DATA_DIR/journal/journal.txt"
export BRIQUES_FILE="$DATA_DIR/briques/briques.log"

# Couleurs
export COLOR_RESET="\033[0m"
export COLOR_GREEN="\033[0;32m"
export COLOR_BLUE="\033[0;34m"
export COLOR_YELLOW="\033[1;33m"
export COLOR_RED="\033[0;31m"
