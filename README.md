# 🏛️ NÉHÉMIE v3.0 - Système de Résilience Personnel

> *"Celui qui bâtit sa maison sur le roc..."*

Néhémie est un tableau de bord CLI (Command Line Interface) conçu pour les bâtisseurs, enseignants, développeurs et pères de famille qui veulent reprendre le contrôle de leur temps, finances et énergie. **100% hors-ligne, respectueux de la vie privée, propulsé par Termux + Telegram.**

## ✨ 15 Modules Actifs

### 🟢 Gestion Quotidienne
| Module | Icône | Description |
|--------|-------|-------------|
| Énergie & Objectifs | 🔋 | Définir son intention du jour |
| Calendrier | 📅 | Événements, récurrences, vue semaine |
| Gestion de l'Eau | 💧 | Suivi des tâches ménagères |

### 💰 Finance & Budget
| Module | Icône | Description |
|--------|-------|-------------|
| Gestion Financière | 💰 | Dépenses par catégorie, budget mensuel |
| Bilan & Évolution | 📊 | Stats 7/30j, export CSV, rapports |

### 💻 Développement & Productivité
| Module | Icône | Description |
|--------|-------|-------------|
| Labo Tech | 💻 | Veille & prototypage (mode vacances) |
| Mode Focus | 🎯 | Sessions Pomodoro avec stats |
| Workspace Dev | 💻 | Checklist + suivi sessions chez l'ami |
| Drop | 📥 | Capture rapide vers GitHub |
| Presse-papiers | 📋 | Push/Pull via Telegram |
| Cheatsheet | 💡 | Base de snippets hors-ligne |

### 🕊️ Bien-être & Suivi
| Module | Icône | Description |
|--------|-------|-------------|
| Journal du soir | 🕊️ | Victoires, gratitude, lâcher-prise |
| Habitudes RPG | 🎮 | Gamification avec XP, niveaux, séries |
| Configuration Telegram | 📱 | Bot personnel + notifications |
| Préparation de cours | 📝 | Fiches pédagogiques (mode école) |

## 🚀 Installation en 1 commande

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/z809-ux/nehemie/main/install.sh)"
```

## 🛠️ Prérequis
- Android + [Termux](https://termux.dev/)
- [Termux:API](https://f-droid.org/packages/com.termux.api/) (notifications)
- Compte Telegram (pour le bot)

## 🤖 Configuration du Bot Telegram
1. Crée un bot via [@BotFather](https://t.me/BotFather)
2. Lance `nehemie` → **📱 Configuration Telegram**
3. Suis les instructions

## 🏗️ Architecture
nehemie/
├── core/           # Moteur (config, db, ui, modules)
├── modules/        # 15 modules indépendants
├── data/           # Base locale (ignorée par Git)
└── nehemie.sh      # Lanceur

## 📜 Licence
MIT - Fais-en ce que tu veux, bâtis avec.

---
*Construit avec ❤️ sur un téléphone Android, sans courant stable, par un enseignant-développeur qui n'abandonne jamais.*
