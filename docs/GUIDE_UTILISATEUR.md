# sKYCRASH : guide de l'utilisateur

Version 2.3.0. Analyseur de rapports de crash pour Skyrim Special Edition sur Mac (CrossOver). [English version](USER_GUIDE_EN.md)

## Installer

1. Installez Crash Logger SSE (ou .NET Script Framework) dans le jeu. Sans lui, aucun rapport de crash n'est écrit.
2. Téléchargez la [dernière release](https://github.com/starbudweiser/sKYCRASH/releases/latest), décompressez-la et placez sKYCRASH.app dans Applications. Il faut macOS 15 ou plus récent et un Mac Apple Silicon.

## Préparer

Ouvrez Réglages (⌘,).

- Général : dossier du jeu (celui qui contient SkyrimSE.exe ; laissé vide, il est cherché dans les bouteilles CrossOver), surveillance des dossiers, pex, export pour mORTEX.
- Dossiers de logs : les dossiers analysés. Le dossier SKSE est toujours analysé, même absent de la liste.
- IA : fournisseur, modèles, clés, anonymisation.
- Base de connaissances : veille automatique et mise à jour immédiate.

Avec la surveillance activée, un nouveau crash déclenche une notification et un audit.

## Analyser

- Analyser les logs : survol rapide, la dernière erreur de chaque log.
- Audit approfondi : verdict, suspects classés par score et constats triés par gravité. Les logs sont comparés à l'installation (version du jeu, Address Library, DLL SKSE, plugins.txt) et à la dernière sauvegarde.
- Ouvrir un log (⌘O), ou glissez le fichier sur la fenêtre. Un clic sur un log de la liste l'affiche.
- Exporter le diagnostic (⌘E) : un fichier Markdown avec tout le contexte.
- Purger les logs : après confirmation, les rapports de crash sont déplacés dans le sous-dossier `sKYCRASH-archive` (50 conservés) et les autres logs sont supprimés définitivement.

## Scripts cités

L'onglet Scripts liste les scripts Papyrus que les logs nomment : la raison, le mod ou l'archive qui les fournit, la source reconstruite (fonction citée ou script entier) et les risques relevés.

La source et les risques demandent pex, de cecell (GPL-3.0), un outil facultatif. Le bouton Télécharger le prend sur GitHub, vérifie son empreinte SHA-256 et l'installe dans le dossier de l'appli ; il se retire dans les Réglages. Les numéros de ligne du log renvoient à la source de l'auteur, les fonctions sont donc retrouvées par leur nom.

## Assistant IA (facultatif)

- Ollama : local, rien ne sort du Mac (`ollama pull llama3.1`).
- Gemini : avec votre clé ; le rapport et des extraits de logs sont envoyés à Google. L'anonymisation masque noms d'utilisateur, noms de bouteille et e-mails.

Posez une question ou cliquez sur Expliquer le crash. Les conseils qui contredisent la fiche d'installation sont retirés. Avec une clé TypeSafe, Jev juge aussi chaque conseil (les conseils et les faits vérifiés sont alors envoyés à TypeSafe). Les clés sont rangées dans le Trousseau.

## Langue, thème, mises à jour

Menu Langue : automatique, français, anglais, espagnol, italien. Le bouton Sable / Sombre du bandeau est retenu. L'appli cherche une nouvelle version une fois par jour ; vous pouvez aussi le demander dans le menu de l'appli.

## En cas de souci

- Aucun crash log : vérifiez que Crash Logger SSE est installé, que SKSE démarre et que le dossier figure dans les réglages.
- Installation non localisée : indiquez le dossier du jeu dans Réglages, Général.
- Aide : [Discord du Skyrim Mac Toolkit](https://discord.gg/jRS4rvynx6) ; bogues : [GitHub Issues](https://github.com/starbudweiser/sKYCRASH/issues).

sKYCRASH est sous licence MIT, fourni en l'état, sans garantie.
