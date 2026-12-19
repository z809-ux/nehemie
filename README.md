# 🏛️ NÉHÉMIE v3.0 - Système de Résilience Personnel

> *"Celui qui bâtit sa maison sur le roc..."*

Néhémie est un tableau de bord en ligne de commande (CLI) conçu pour les bâtisseurs, les enseignants, les développeurs et les pères de famille qui veulent reprendre le contrôle de leur temps, de leurs finances et de leur énergie, **100% hors-ligne et respectueux de la vie privée**.

## ✨ Fonctionnalités

### 🟢 Gestion Quotidienne
- **Énergie & Objectifs** : Définir son intention du jour.
- **Calendrier Intelligent** : Événements, rappels Telegram, récurrences (hebdo/mensuel).
- **Gestion de l'Eau & Ressources** : Suivi précis des tâches ménagères.

### 💰 Finance & Budget
- **Suivi des dépenses** par catégorie.
- **Budget mensuel** avec barre de progression ASCII.
- **Alertes Telegram** automatiques en cas de dépassement.
- **Export CSV** téléchargeable via le bot.

### 💻 Développement & Productivité
- **Mode Focus (Pomodoro)** : Sessions de travail concentré avec stats.
- **Workspace Dev** : Checklist et suivi des sessions de code (optimisé pour les environnements précaires).
- **Drop** : Capture rapide de notes, liens et snippets, prêts à être synchronisés.

### 🕊️ Bien-être & Suivi
- **Journal du soir** : Victoires, gratitude et lâcher-prise.
- **Bilan & Évolution** : Statistiques sur 7 et 30 jours, rapports Telegram.

## 🛠️ Installation

### Prérequis
- Un téléphone Android avec **Termux** installé.
- L'application **Termux:API** (pour les notifications Android).
- Un compte **Telegram** (pour le bot).

### Setup rapide
```bash
# Cloner le projet (exemple)
git clone https://github.com/TON_USERNAME/nehemie.git
cd nehemie

# Rendre le lanceur exécutable
chmod +x nehemie.sh

# Ajouter l'alias
echo "alias nehemie='bash ~/nehemie/nehemie.sh'" >> ~/.bashrc
source ~/.bashrc
```

## 🤖 Configuration du Bot Telegram
1. Crée un bot via [@BotFather](https://t.me/BotFather).
2. Lance \`nehemie\` et va dans **📱 Configuration Telegram**.
3. Suis les instructions pour lier ton token et ton Chat ID.

## 🏗️ Architecture
Le projet est modulaire. Chaque fonctionnalité est un module indépendant dans \`modules/\`, communiquant via un core centralisé (\`core/\`).
\`\`\`
nehemie/
├── core/          (Moteur, DB, UI)
├── modules/       (Fonctionnalités)
├── data/          (Base de données locale - ignorée par Git)
└── nehemie.sh     (Lanceur)
\`\`\`

## 🤝 Contribution
Les pull requests sont les bienvenues ! N'hésite pas à ouvrir une issue pour suggérer une amélioration.

---
*Fait avec ❤️ et beaucoup de café (ou de thé) par un bâtisseur qui n'abandonne jamais.*
