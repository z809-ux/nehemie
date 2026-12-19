# 🏛️ NÉHÉMIE v3.0 - Système de Résilience Personnel

> *"Celui qui bâtit sa maison sur le roc..."*

Néhémie est un tableau de bord CLI conçu pour les bâtisseurs, enseignants, développeurs et pères de famille qui veulent reprendre le contrôle de leur temps, finances et énergie. **100% hors-ligne, respectueux de la vie privée, propulsé par Termux + Telegram.**

## ⚡ Installation en 1 commande

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/z809-ux/nehemie/main/install.sh)"
```

Puis tape simplement `nehemie` dans ton terminal.

## ✨ 15 Modules Actifs

### 🟢 Gestion Quotidienne
- 🔋 **Énergie & Objectifs** — Définir son intention du jour
- 📅 **Calendrier** — Événements, récurrences, vue semaine, rappels Telegram
- 💧 **Gestion de l'Eau** — Suivi des tâches ménagères

### 💰 Finance & Budget
- 💰 **Gestion Financière** — Dépenses par catégorie, budget mensuel, alertes
- 📊 **Bilan & Évolution** — Stats 7/30j, export CSV, rapports Telegram

### 💻 Développement & Productivité
- 💻 **Labo Tech** — Veille & prototypage (mode vacances)
- 🎯 **Mode Focus** — Sessions Pomodoro avec stats
- 💻 **Workspace Dev** — Checklist + suivi sessions chez l'ami
- 📥 **Drop** — Capture rapide vers GitHub
- 📋 **Presse-papiers** — Push/Pull via Telegram
- 💡 **Cheatsheet** — Base de snippets hors-ligne

### 🕊️ Bien-être & Suivi
- 🕊️ **Journal du soir** — Victoires, gratitude, lâcher-prise
- 🎮 **Habitudes RPG** — Gamification avec XP, niveaux, séries
- 📱 **Configuration Telegram** — Bot personnel + notifications
- 📝 **Préparation de cours** — Fiches pédagogiques (mode école)

## 🛠️ Prérequis
- Android + [Termux](https://termux.dev/)
- [Termux:API](https://f-droid.org/packages/com.termux.api/) (notifications Android)
- Compte Telegram (pour le bot)

## 🤖 Configuration du Bot Telegram
1. Crée un bot via [@BotFather](https://t.me/BotFather)
2. Lance `nehemie` → **📱 Configuration Telegram**
3. Suis les instructions à l'écran

## 🏗️ Architecture
nehemie/
├── core/           # Moteur (config, db, ui, modules)
├── modules/        # 15 modules indépendants
├── data/           # Base locale (ignorée par Git)
├── install.sh      # Script d'installation one-liner
└── nehemie.sh      # Lanceur

## 🔒 Confidentialité
- Aucune donnée personnelle n'est envoyée sur GitHub
- Les backups sont chiffrés avec GPG
- Le bot Telegram est personnel et privé

## 📜 Licence
MIT - Fais-en ce que tu veux, bâtis avec.

---
*Construit avec ❤️ sur un téléphone Android, sans courant stable, par un enseignant-développeur qui n'abandonne jamais.*
