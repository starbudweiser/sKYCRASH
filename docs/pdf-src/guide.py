"""sKYCRASH, document « Guide d'utilisation » (FR | EN)."""
from socle_pdf import *

d = Doc("guide", ("Guide d'utilisation", "User guide"), "cover.jpg")
d.cover(("Préparer le jeu, lancer un audit, lire le rapport, les scripts et l'assistant.",
         "Set up the game, run an audit, read the report, the scripts and the assistant."))
d.toc(art="toc.jpg")

d.opener("1", ("Premiers pas", "Getting started"),
         ("Installer l'appli et lui montrer où sont les logs.", "Install the app and show it where the logs are."),
         "start.jpg", ("Démarrer", "Start"))
d.add(title(("Démarrer", "Start"), ("Avant le premier audit", "Before the first audit")) +
      steps([("Installez Crash Logger SSE (ou .NET Script Framework) dans le jeu : sans lui, aucun rapport de crash n'est écrit.",
              "Install Crash Logger SSE (or .NET Script Framework) in your game: without it no crash report is written."),
             ("Placez sKYCRASH.app dans Applications (macOS 15 ou plus récent, Apple Silicon) et ouvrez-la.",
              "Move sKYCRASH.app to Applications (macOS 15 or later, Apple Silicon) and open it."),
             ("Ouvrez Réglages (⌘,) et vérifiez le dossier du jeu. Laissé vide, il est cherché dans les bouteilles CrossOver.",
              "Open Settings (⌘,) and check the game folder. If left empty, it is looked for in your CrossOver bottles."),
             ("Dans l'onglet Dossiers de logs, ajoutez ceux d'une autre bouteille. Le dossier SKSE est toujours analysé.",
              "In the Log folders tab, add the folders of another bottle. The SKSE folder is always scanned.")]) +
      note(("Avec la surveillance activée, un nouveau crash déclenche une notification et un audit.",
            "With monitoring on, a new crash brings a notification and an audit.")),
      ("Démarrer", "Start"))
d.add(title(("Réglages", "Settings"), ("La feuille des réglages", "The settings sheet")) +
      shot("reglages", ("Onglet Général, avec un dossier de jeu fictif.", "General tab, with a made-up game folder.")) +
      table((["Onglet", "Contenu"], ["Tab", "What it holds"]),
            [(["Général", "Dossier du jeu, surveillance, pex, export pour mORTEX."], ["General", "Game folder, monitoring, pex, export for mORTEX."]),
             (["Dossiers de logs", "La liste des dossiers analysés."], ["Log folders", "The list of scanned folders."]),
             (["IA", "Gemini ou Ollama, modèles, clés, anonymisation."], ["AI", "Gemini or Ollama, models, keys, anonymising."]),
             (["Base de connaissances", "Veille automatique et mise à jour immédiate."], ["Knowledge base", "Automatic updates and update now."])]),
      ("Démarrer", "Start"))

d.opener("2", ("Le rapport", "The report"),
         ("Analyser, auditer, lire les suspects.", "Analyze, audit, read the suspects."),
         "report.jpg", ("Rapport", "Report"), right=True)
d.add(title(("Rapport", "Report"), ("La fenêtre après un audit", "The window after an audit")) +
      shot_marked("rapport", [(5, 13), (41, 14.5), (41, 25), (83, 8.5), (7, 92), (84, 94)],
                  [("Les logs trouvés ; un clic ouvre le fichier.", "The logs found; click one to read it."),
                   ("Le verdict de l'audit.", "The audit verdict."),
                   ("Les suspects, classés par score.", "Suspects, ranked by score."),
                   ("Fichier…, Analyser les logs, Audit approfondi.", "File…, Analyze logs, Deep audit."),
                   ("Exporter le diagnostic, Purger les logs.", "Export diagnostic, Purge logs."),
                   ("Expliquer le crash, avec l'assistant.", "Explain the crash, with the assistant.")]),
      ("Rapport", "Report"))
d.add(title(("Rapport", "Report"), ("Deux niveaux d'analyse", "Two levels of analysis")) +
      cards([("Analyser les logs", "Un survol : la fin de chaque log est lue et la dernière erreur affichée.", "Analyze logs", "A quick pass: the end of each log is read and the last error is shown."),
             ("Audit approfondi", "Le moteur à règles croise les logs, l'installation et la sauvegarde.", "Deep audit", "The rule engine cross-checks logs, installation and save."),
             ("Ouvrir un log (⌘O)", "Ou glissez le fichier sur la fenêtre.", "Open a log (⌘O)", "Or drop the file on the window."),
             ("Exporter (⌘E)", "Un fichier Markdown avec tout le contexte, à partager.", "Export (⌘E)", "One Markdown file with the whole context, ready to share.")]) +
      h3(("Purger les logs", "Purging logs")) +
      text("Les autres logs sont supprimés pour de bon après confirmation. Les rapports de crash sont déplacés dans le sous-dossier sKYCRASH-archive (50 conservés), et l'historique continue de les lire.",
           "Other logs are deleted for good after you confirm. Crash reports are moved to the sKYCRASH-archive subfolder (50 are kept), and the history still reads them.") +
      shot("log", ("Lecture d'un rapport de crash fictif.", "Reading a made-up crash report."), width="62%"),
      ("Rapport", "Report"))

d.opener("3", ("Les scripts", "The scripts"),
         ("Voir les scripts Papyrus que les logs citent.", "See the Papyrus scripts the logs name."),
         "scripts.jpg", ("Scripts", "Scripts"))
d.add(title(("Scripts", "Scripts"), ("La vue Scripts", "The Scripts view")) +
      shot_marked("scripts", [(9, 16), (30, 13.8), (83, 13), (83, 25), (83, 38)],
                  [("Les scripts cités.", "Cited scripts."),
                   ("La source reconstruite : fonction citée ou script entier.", "Rebuilt source: cited function or whole script."),
                   ("Pourquoi il est cité.", "Why it is cited."),
                   ("Les risques relevés par pex.", "Risks found by pex."),
                   ("Le mod ou l'archive qui le fournit.", "The mod or archive that provides it.")]),
      ("Scripts", "Scripts"))
d.add(title(("Scripts", "Scripts"), ("pex, un outil facultatif", "pex, an optional tool")) +
      text("pex, de cecell (licence GPL-3.0), décompile et audite les scripts. Il n'est pas fourni avec sKYCRASH : le bouton Télécharger de la vue Scripts ou des Réglages le prend sur GitHub, vérifie son empreinte SHA-256 et l'installe dans le dossier de l'appli.",
           "pex, by cecell (GPL-3.0 licence), decompiles and audits scripts. It does not ship with sKYCRASH: the Download button in the Scripts view or in Settings fetches it from GitHub, checks its SHA-256 and installs it in the app's folder.", lead=True, tags=True) +
      text("Sans pex, la vue indique toujours pourquoi un script est cité et d'où il vient. Il se retire à tout moment dans les Réglages.",
           "Without pex, the view still says why a script is cited and where it comes from. You can remove it in Settings at any time.") +
      note(("Les numéros de ligne du log renvoient à la source de l'auteur. La source reconstruite est numérotée autrement ; les fonctions sont retrouvées par leur nom.",
            "Line numbers in the log refer to the author's source. The rebuilt source is numbered differently, so functions are found by name.")),
      ("Scripts", "Scripts"))

d.opener("4", ("L'assistant", "The assistant"),
         ("Poser des questions sur le crash, si vous le souhaitez.", "Ask questions about the crash, if you want to."),
         "assistant.jpg", ("Assistant", "Assistant"), right=True)
d.add(title(("Assistant", "Assistant"), ("Choisir un fournisseur", "Pick a provider")) +
      table((["Fournisseur", "Fonctionnement"], ["Provider", "How it works"]),
            [(["Ollama", "Sur votre Mac, rien ne sort. Exemple : ollama pull llama3.1."], ["Ollama", "On your Mac, nothing leaves it. For example: ollama pull llama3.1."]),
             (["Gemini", "Chez Google, avec votre clé API. L'anonymisation masque les noms d'utilisateur, de bouteille et les e-mails."], ["Gemini", "At Google, with your API key. Anonymising hides user names, bottle names and e-mail addresses."])]) +
      text("Posez une question ou cliquez sur Expliquer le crash. L'assistant reçoit le rapport et les fiches de modding. Les conseils qui contredisent la fiche d'installation vérifiée sont retirés.",
           "Type a question or click Explain the crash. The assistant gets the report and the modding notes. Tips that contradict the verified installation sheet are removed.") +
      h3(("Vérification par Jev", "Checking with Jev")) +
      text("Avec une clé TypeSafe, Jev juge en plus chaque conseil. L'onglet IA compte les requêtes et jetons du mois ; le solde se consulte sur la console TypeSafe.",
           "With a TypeSafe key, Jev also judges each tip. The AI tab counts this month's requests and tokens; the balance is on the TypeSafe console.") +
      note(("Les clés sont rangées dans le Trousseau macOS.", "Keys are stored in the macOS Keychain.")),
      ("Assistant", "Assistant"))

d.chapter("5", ("En cas de souci", "Troubleshooting"))
d.add(title(("Aide", "Help"), ("Questions fréquentes", "Frequent questions")) +
      table((["Question", "Réponse"], ["Question", "Answer"]),
            [(["Aucun crash log trouvé", "Vérifiez que Crash Logger SSE est installé, que SKSE démarre et que le dossier est dans la liste."], ["No crash log found", "Check that Crash Logger SSE is installed, that SKSE starts and that the folder is listed."]),
             (["Installation non localisée", "Indiquez dans Réglages, Général, le dossier qui contient SkyrimSE.exe."], ["Installation not found", "In Settings, General, set the folder that contains SkyrimSE.exe."]),
             (["Script marqué « absent »", "Aucun fichier ni archive lus ne le contient."], ["Script marked “missing”", "No file or archive that was read contains it."]),
             (["Changer de langue", "Menu Langue : automatique, français, anglais, espagnol ou italien."], ["Changing language", "Language menu: automatic, French, English, Spanish or Italian."]),
             (["Thème", "Le bouton Sable ou Sombre du bandeau ; le choix est retenu."], ["Theme", "The Sand or Dark button in the top band; the choice is remembered."]),
             (["Mises à jour", "Vérification une fois par jour, ou par le menu de l'appli."], ["Updates", "Checked once a day, or from the app menu."])]) +
      identity("sKYCRASH est libre (licence MIT) et fourni en l'état, sans garantie. Aide : discord.gg/jRS4rvynx6", "sKYCRASH is free (MIT licence) and provided as is, without warranty. Help: discord.gg/jRS4rvynx6"),
      ("Aide", "Help"))
