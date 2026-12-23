<p align="center"><img src="assets/icon.png" width="128" alt="sKYCRASH"></p>

# sKYCRASH

[![Listed on OpenMacApps](https://openmacapps.com/badge.svg)](https://openmacapps.com/apps/skycrash/) [![Latest release](https://img.shields.io/github/v/release/starbudweiser/sKYCRASH)](https://github.com/starbudweiser/sKYCRASH/releases/latest) [![License: MIT](https://img.shields.io/badge/license-MIT-blue)](LICENSE)

**Crash log analyzer for Skyrim Special Edition on Mac (CrossOver).**

🇬🇧 English · 🇫🇷 [Français](#français)

## About

sKYCRASH analyzes Skyrim SE/AE crash logs (Crash Logger SSE, SKSE, Papyrus), cross-checks them with your installation and your last save, and ranks the suspects with their evidence. By Starbudweiser & Claude Code (Anthropic). MIT License, © 2026 Starbudweiser. Provided as is, without warranty of any kind. See **About sKYCRASH** in the app menu.

🍏 **Native Mac app written in Swift, signed and notarized by Apple.**

sKYCRASH reads your Skyrim crash reports (Crash Logger SSE, .NET Script Framework), SKSE and Papyrus logs, cross-checks them with your actual installation and your last save, and tells you which DLL, plugin, mesh or script is most likely responsible, with the evidence. When a log names a Papyrus script, the Scripts view shows its rebuilt source and why it is named. An optional AI assistant answers your questions about the crash.

## Demo

A real Skyrim crash, analyzed by sKYCRASH (49 s).

https://github.com/user-attachments/assets/faf18839-e348-4458-a44b-94e0e41ca2b5

## Features

- **Analyze logs**: quick scan of all configured log folders (the SKSE folder is always included).
- **Deep audit**: rule engine that ranks suspects (DLLs, plugins, scripts) by category: memory, graphics, meshes, animations, saves…
- **Scripts view**: for every script the logs name (call stacks, scripts that won't bind, wrong base types, unbound natives), sKYCRASH shows why it is named, which mod or archive provides it, its rebuilt source with the named functions highlighted, and the risks found by pex audit. Reading scripts needs pex, an optional tool sKYCRASH downloads on request (see FAQ).
- **Verified installation sheet**: SkyrimSE.exe version, matching Address Library, SKSE DLLs, plugins.txt, Creation Club content, 254 full-plugin limit.
- **Save comparison**: reads your last `.ess` save and lists plugins added or removed since, a classic cause of crashes on load.
- **Crash timeline and history**: DLLs that appeared just before a new kind of crash are flagged as prime suspects.
- **AI assistant** (optional): local and private with Ollama, or Google Gemini with your own key. Answers are checked against your real installation and contradicting tips are removed.
- **Jev advice check** (optional): with a TypeSafe key, Jev judges each assistant tip against the verified facts of your installation and removes the ones that contradict them. Without a key, the built-in filters still apply.
- **Jev usage**: Settings… > AI shows this month's Jev requests and tokens, counted by the app, and a **View balance ↗** button that opens the TypeSafe console.
- **Self-updating knowledge base**: follows Crash Logger, Community Shaders, Steam updates, r/skyrimmods, SKSE and CrossOver release notes.
- **Export diagnostic** (⌘E): one file with the whole crash context, ready to share on a forum or Discord.
- **Purge logs**: archives old crash reports so the next crash is easy to spot.
- Interface in **English, French, Italian and Spanish** (follows your Mac's language; can be changed in the Language menu).

### Screenshots

![Report after a deep audit: logs, ranked suspects and findings, AI assistant](docs/screenshots/01_home.png)
*Report after a deep audit: logs, ranked suspects and findings, AI assistant*

![Scripts view: why a script is named, its rebuilt source and where it comes from](docs/screenshots/02_scripts.png)
*Scripts view: why a script is named, its rebuilt source and where it comes from*

### Privacy

Logs stay on your Mac. Network access is used only for the knowledge base updates (public pages from GitHub, Steam, Reddit, SKSE and CodeWeavers, HTTPS only, no account) and, if you enable them, for the Gemini AI assistant and the Jev check (the assistant's tips and the verified facts are sent to TypeSafe). pex is downloaded from its GitHub release only when you click Download. API keys are stored in the macOS Keychain.

### What's new in 2.3.0

- New Scripts view: for each script the logs name, the reason, the mod or archive that provides it, its rebuilt source with the named functions highlighted, and the risks pex audit finds.
- pex by cecell (GPL-3.0) is an optional tool: sKYCRASH downloads it from GitHub only when you ask, checks its published checksum and runs it as a separate program. Without it, everything works as before.
- New look: a band with a Report / Scripts switch, three panels (logs, report, assistant), the report laid out as verdict, ranked suspects and finding cards, and a Sand / Dark theme that is remembered.
- Papyrus logs: call stacks and "base types do not match" errors are now read.

Earlier versions are described in [CHANGELOG.md](CHANGELOG.md).

## Install

**[Download the latest notarized release](https://github.com/starbudweiser/sKYCRASH/releases/latest)** · requires **macOS 15 Sequoia** or later on Apple Silicon.

### Requirements

A Mac with **Apple Silicon** (M1 or later), **macOS 15 Sequoia** or later. Native Mac app written in Swift and notarized by Apple: no Python, no Wine, no virtual machine needed.

### Installation

1. Download the zip from Nexus Mods (or from the GitHub releases) and unzip it.
2. Move **sKYCRASH.app** to your **Applications** folder.

### How to use

1. Install **Crash Logger SSE** (or .NET Script Framework) in your game so that crash reports are written.
2. Open sKYCRASH → **Settings…**: check the game folder (detected automatically under CrossOver) and the log folders.
3. After a crash, click **Analyze logs** for a quick look, then **Deep audit** for the ranked suspects and evidence.
4. Click a log in the list to read it; ask the **AI assistant** a question, or click **Explain the crash**.
5. If scripts are named, open the **Scripts** tab to see their source and why they are cited.
6. Fix, test, then **Purge logs** before your next session.

### Updates

The app checks once a day whether a newer release exists on GitHub, shows its notes in your language and offers to install it and relaunch (or to remind you later or skip that version). The download is checked (SHA-256, Developer ID signature, notarization) before it replaces the app, and never while an analysis is running. "Check for updates…" in the menu does the same on demand. The full history is in [CHANGELOG.md](CHANGELOG.md).

## Build

Requires macOS 15 and the Swift 6 toolchain (Xcode or Command Line Tools). From the repository folder:

```bash
./Build_App.sh
```

The engine (`macos/Sources/CrashCore`) has its own tests: `swift test --package-path macos`.

## Languages

English, French, Spanish and Italian. The app follows your Mac's preferred language automatically (English if it is none of these four); it can also be changed in the Language menu.

## Support

💬 Help and community: [Skyrim Mac Toolkit Discord](https://discord.gg/jRS4rvynx6) · bug reports: [GitHub Issues](https://github.com/starbudweiser/sKYCRASH/issues).

### FAQ

**No crash log is found.**  
Crash Logger SSE must be installed and SKSE must start. Check the log folders in Settings… > Log folders.

**Do I need an AI?**  
No. The analysis, audit and evidence work offline without any AI. The assistant is an extra.

**Which AI should I choose?**  
Ollama is 100% local and private (`ollama pull llama3.1`). Gemini gives better answers but sends the report and log excerpts to Google.

**What is Jev and do I need it?**  
Jev (TypeSafe) is an optional second check on the assistant's tips. Paste a TypeSafe key in Settings… > AI to turn it on; the monthly usage is shown right below the key.

**What is pex and do I need it?**  
[pex](https://github.com/cecell/skqe-papyrus-tools) by cecell decompiles and audits Papyrus scripts. The Scripts view needs it to show sources and risks; everything else works without it. Click **Download pex** in the Scripts view or in Settings: sKYCRASH fetches it from GitHub, checks it against the published SHA-256 and keeps it in its own folder. You can remove it in Settings at any time.

**The line numbers don't match the log.**  
The log counts lines in the author's original source. The rebuilt source is numbered differently, so sKYCRASH finds the cited functions by name.

## License

Released under the **MIT License**: free to use, modify and share. Part of the **Skyrim Mac Toolkit**, a set of modding tools built for Skyrim players on Mac. See [LICENSE](LICENSE).

pex is not part of sKYCRASH and is not bundled with it: it is a separate program by cecell under the GPL-3.0 licence, downloaded only on request and run as its own process.

---

## Français

### Démo

Un vrai plantage de Skyrim, analysé par sKYCRASH (49 s).

https://github.com/user-attachments/assets/faf18839-e348-4458-a44b-94e0e41ca2b5

**Analyseur de crash logs pour Skyrim Special Edition sur Mac (CrossOver).**

🍏 *Appli Mac native écrite en Swift, signée et notarisée par Apple.*

💬 Aide et communauté : [Discord du Skyrim Mac Toolkit](https://discord.gg/jRS4rvynx6)

### À quoi ça sert

sKYCRASH lit vos rapports de crash Skyrim (Crash Logger SSE, .NET Script Framework), vos logs SKSE et Papyrus, les recoupe avec votre installation réelle et votre dernière sauvegarde, et vous indique quelle DLL, quel plugin, mesh ou script est le plus probablement en cause, preuves à l'appui. Quand un log cite un script Papyrus, la vue Scripts montre sa source reconstruite et pourquoi il est cité. Un assistant IA facultatif répond à vos questions sur le crash.

### Fonctions

- **Analyser les logs** : scan rapide de tous les dossiers de logs configurés (le dossier SKSE est toujours inclus).
- **Audit approfondi** : moteur à règles qui classe les suspects (DLL, plugins, scripts) par catégorie : mémoire, graphismes, meshes, animations, sauvegardes…
- **Vue Scripts** : pour chaque script que les logs citent (piles d'appels, scripts non liés, mauvais types de base, natives non liées), sKYCRASH montre pourquoi il est cité, quel mod ou quelle archive le fournit, sa source reconstruite avec les fonctions citées surlignées, et les risques relevés par pex audit. La lecture des scripts demande pex, un outil facultatif que sKYCRASH télécharge à votre demande (voir les questions fréquentes).
- **Fiche d'installation vérifiée** : version de SkyrimSE.exe, Address Library correspondante, DLL SKSE, plugins.txt, contenu Creation Club, limite de 254 plugins complets.
- **Comparaison avec la sauvegarde** : lit votre dernière sauvegarde `.ess` et liste les plugins ajoutés ou retirés depuis, une cause classique de crash au chargement.
- **Chronologie et historique des crashs** : une DLL apparue juste avant un nouveau type de crash est signalée comme suspect principal.
- **Assistant IA** (facultatif) : local et privé avec Ollama, ou Google Gemini avec votre propre clé. Les réponses sont vérifiées face à votre installation réelle et les conseils contradictoires retirés.
- **Vérification des conseils par Jev** (facultatif) : avec une clé TypeSafe, Jev juge chaque conseil de l'assistant face aux faits vérifiés de votre installation et retire ceux qui les contredisent. Sans clé, les filtres intégrés s'appliquent toujours.
- **Consommation Jev** : Réglages… > IA affiche les requêtes et jetons Jev du mois, comptés par l'appli, et un bouton **Voir le solde ↗** qui ouvre la console TypeSafe.
- **Base de connaissances auto-alimentée** : suit Crash Logger, Community Shaders, les mises à jour Steam, r/skyrimmods, SKSE et les notes de version de CrossOver.
- **Exporter le diagnostic** (⌘E) : un seul fichier avec tout le contexte du crash, prêt à partager sur un forum ou Discord.
- **Purger les logs** : archive les anciens rapports pour repérer facilement le prochain crash.
- Interface en **français, anglais, italien et espagnol** (suit la langue du Mac ; modifiable dans le menu Langue).

### Nouveautés de la 2.3.0

- Nouvelle vue Scripts : pour chaque script que les logs citent, la raison, le mod ou l'archive qui le fournit, sa source reconstruite avec les fonctions citées surlignées, et les risques relevés par pex audit.
- pex, de cecell (GPL-3.0), est un outil facultatif : sKYCRASH le télécharge depuis GitHub seulement à votre demande, vérifie son empreinte publiée et le lance comme un programme séparé. Sans lui, tout marche comme avant.
- Nouvelle apparence : un bandeau avec la bascule Rapport / Scripts, trois panneaux (logs, rapport, assistant), un rapport mis en forme (verdict, suspects classés, constats en cartes) et un thème Sable / Sombre qui est retenu.
- Logs Papyrus : les piles d'appels et les erreurs « base types do not match » sont désormais lues.

Les versions précédentes sont décrites dans [CHANGELOG.md](CHANGELOG.md).

### Mises à jour

L'appli vérifie une fois par jour si une version plus récente existe sur GitHub, affiche ses notes dans votre langue et propose de l'installer et de se relancer (ou de rappeler plus tard, ou d'ignorer cette version). Le téléchargement est vérifié (SHA-256, signature Developer ID, notarisation) avant de remplacer l'appli, et jamais pendant une analyse. « Rechercher les mises à jour… » dans le menu fait la même chose à la demande. L'historique complet est dans [CHANGELOG.md](CHANGELOG.md).

### Captures d'écran

![Rapport après un audit approfondi : logs, suspects classés et constats, assistant IA](docs/screenshots/01_home.png)
*Rapport après un audit approfondi : logs, suspects classés et constats, assistant IA*

![Vue Scripts : pourquoi un script est cité, sa source reconstruite et sa provenance](docs/screenshots/02_scripts.png)
*Vue Scripts : pourquoi un script est cité, sa source reconstruite et sa provenance*

### Configuration requise

Un Mac **Apple Silicon** (M1 ou plus récent), **macOS 15 Sequoia** ou plus récent. Appli Mac native écrite en Swift et notarisée par Apple : ni Python, ni Wine, ni machine virtuelle.

### Installation

1. Téléchargez le zip sur Nexus Mods (ou dans les releases GitHub) et décompressez-le.
2. Placez **sKYCRASH.app** dans votre dossier **Applications**.

### Utilisation

1. Installez **Crash Logger SSE** (ou .NET Script Framework) dans le jeu pour que les rapports de crash soient écrits.
2. Ouvrez sKYCRASH → **Réglages…** : vérifiez le dossier du jeu (détecté automatiquement sous CrossOver) et les dossiers de logs.
3. Après un crash, cliquez sur **Analyser les logs** pour un aperçu, puis **Audit approfondi** pour les suspects classés et les preuves.
4. Cliquez sur un log de la liste pour le lire ; posez une question à l'**assistant IA**, ou cliquez sur **Expliquer le crash**.
5. Si des scripts sont cités, ouvrez l'onglet **Scripts** pour voir leur source et la raison de leur présence.
6. Corrigez, testez, puis **Purgez les logs** avant la session suivante.

### Questions fréquentes

**Aucun crash log n'est trouvé.**  
Crash Logger SSE doit être installé et SKSE doit démarrer. Vérifiez les dossiers de logs dans Réglages… > Dossiers de logs.

**Faut-il une IA ?**  
Non. L'analyse, l'audit et les preuves fonctionnent hors ligne sans IA. L'assistant est un plus.

**Quelle IA choisir ?**  
Ollama est 100 % local et privé (`ollama pull llama3.1`). Gemini répond mieux mais envoie le rapport et des extraits de logs à Google.

**Qu'est-ce que Jev, et faut-il l'activer ?**  
Jev (TypeSafe) est une seconde vérification facultative des conseils de l'assistant. Collez une clé TypeSafe dans Réglages… > IA pour l'activer ; la consommation du mois s'affiche juste sous la clé.

**Qu'est-ce que pex, et faut-il l'installer ?**  
[pex](https://github.com/cecell/skqe-papyrus-tools), de cecell, décompile et audite les scripts Papyrus. La vue Scripts en a besoin pour montrer les sources et les risques ; tout le reste marche sans lui. Cliquez sur **Télécharger pex** dans la vue Scripts ou dans les Réglages : sKYCRASH le récupère sur GitHub, le vérifie avec l'empreinte SHA-256 publiée et le range dans son propre dossier. Il se retire à tout moment dans les Réglages.

**Les numéros de ligne ne correspondent pas au log.**  
Le log compte les lignes de la source d'origine de l'auteur. La source reconstruite est numérotée autrement, donc sKYCRASH retrouve les fonctions citées par leur nom.

### Confidentialité

Les logs restent sur votre Mac. Le réseau ne sert qu'à mettre à jour la base de connaissances (pages publiques de GitHub, Steam, Reddit, SKSE et CodeWeavers, HTTPS uniquement, sans compte) et, si vous les activez, à l'assistant IA Gemini et à la vérification Jev (les conseils de l'assistant et les faits vérifiés sont envoyés à TypeSafe). pex n'est téléchargé depuis sa release GitHub que lorsque vous cliquez sur Télécharger. Les clés API sont rangées dans le Trousseau macOS.

### Compiler depuis les sources

Nécessite macOS 15 et la chaîne d'outils Swift 6 (Xcode ou Command Line Tools). Depuis le dossier du dépôt :

```bash
./Build_App.sh
```

Le moteur (`macos/Sources/CrashCore`) a ses propres tests : `swift test --package-path macos`.

### Licence

Publié sous **licence MIT** : libre d'utilisation, de modification et de partage. Fait partie du **Skyrim Mac Toolkit**, un ensemble d'outils de modding pensés pour les joueurs de Skyrim sur Mac.

pex ne fait pas partie de sKYCRASH et n'est pas fourni avec : c'est un programme séparé de cecell, sous licence GPL-3.0, téléchargé seulement à votre demande et lancé comme un processus à part.
