"""sKYCRASH, document « Présentation » (FR | EN)."""
from socle_pdf import *

d = Doc("presentation", ("Présentation", "Overview"), "cover.jpg")
d.cover(("Lire les rapports de crash de Skyrim sur Mac et classer les suspects, preuves à l'appui.",
         "Read Skyrim crash reports on a Mac and rank the suspects, with the evidence."))

d.add(title(("En bref", "In short"), ("Après un plantage", "After a crash")) +
      text("sKYCRASH est une appli Mac pour les joueurs de Skyrim Special Edition sous CrossOver. Elle lit les rapports de Crash Logger SSE et de .NET Script Framework, les journaux SKSE et Papyrus, puis les compare à votre installation et à votre dernière sauvegarde.",
           "sKYCRASH is a Mac app for Skyrim Special Edition players on CrossOver. It reads Crash Logger SSE and .NET Script Framework reports and the SKSE and Papyrus logs, then compares them with your installation and your last save.", lead=True, tags=True) +
      text("Le résultat est une liste de suspects classés (DLL, plugins, scripts), avec pour chacun les lignes qui le désignent et une piste à essayer.",
           "You get a ranked list of suspects (DLLs, plugins, scripts), each with the lines that point to it and something to try.") +
      cards([("Audit", "Un verdict, des suspects classés et des constats triés par gravité.", "Audit", "A verdict, ranked suspects and findings sorted by severity."),
             ("Installation", "Version du jeu, Address Library, DLL SKSE, plugins.txt.", "Installation", "Game version, Address Library, SKSE DLLs, plugins.txt."),
             ("Scripts", "La source reconstruite des scripts cités, avec pex.", "Scripts", "The rebuilt source of cited scripts, with pex."),
             ("Assistant", "Facultatif : Ollama sur votre Mac, ou Gemini avec votre clé.", "Assistant", "Optional: Ollama on your Mac, or Gemini with your key.")]),
      ("En bref", "In short"))

d.add(title(("Rapport", "Report"), ("Les suspects d'abord", "Suspects first")) +
      shot("rapport", ("Audit d'un plantage fictif, avec l'assistant à droite.", "Audit of a made-up crash, with the assistant on the right.")),
      ("Rapport", "Report"))

d.add(title(("Scripts", "Scripts"), ("Pourquoi ce script est cité", "Why this script is cited")) +
      shot("scripts", ("Script et source fictifs, affichés par la vue Scripts.", "A made-up script and source, shown in the Scripts view.")),
      ("Scripts", "Scripts"))

d.add(title(("Confidentialité", "Privacy"), ("Ce qui sort du Mac", "What leaves your Mac")) +
      table((["Quand", "Ce qui est échangé"], ["When", "What is exchanged"]),
            [(["Veille de la base (désactivable)", "Lecture de pages publiques (GitHub, Steam, Reddit, SKSE, CodeWeavers), sans compte."], ["Knowledge updates (can be turned off)", "Public pages are read (GitHub, Steam, Reddit, SKSE, CodeWeavers), no account."]),
             (["Assistant Gemini", "Le rapport d'audit et des extraits de logs vont à Google."], ["Gemini assistant", "The audit report and log excerpts go to Google."]),
             (["Vérification Jev", "Les conseils de l'assistant et les faits vérifiés vont à TypeSafe."], ["Jev check", "The assistant's tips and the verified facts go to TypeSafe."]),
             (["Bouton Télécharger de pex", "Le fichier vient de sa release GitHub."], ["pex Download button", "The file comes from its GitHub release."]),
             (["Mises à jour", "La dernière version est demandée à GitHub."], ["Updates", "GitHub is asked for the latest version."])]) +
      note(("Sans clé et avec la veille désactivée, l'analyse se fait entièrement sur le Mac.", "With no key and updates turned off, the analysis runs entirely on your Mac.")),
      ("Confidentialité", "Privacy"))

d.add(title(("Installer", "Install"), ("Ce qu'il faut", "What you need")) +
      stats([("15<small> +</small>", ("macOS Sequoia ou plus récent", "macOS Sequoia or later")),
             ("4", ("langues : français, anglais, italien, espagnol", "languages: French, English, Italian, Spanish")),
             ("0<small> €</small>", ("libre, licence MIT", "free, MIT licence"))]) +
      steps([("Installez Crash Logger SSE dans le jeu.", "Install Crash Logger SSE in the game."),
             ("Téléchargez la dernière release sur GitHub et décompressez-la.", "Download the latest release from GitHub and unzip it."),
             ("Glissez sKYCRASH.app dans Applications. Un Mac Apple Silicon est nécessaire.", "Move sKYCRASH.app to Applications. An Apple Silicon Mac is required.")]) +
      identity("sKYCRASH fait partie du Skyrim Mac Toolkit. Aide : discord.gg/jRS4rvynx6", "sKYCRASH is part of the Skyrim Mac Toolkit. Help: discord.gg/jRS4rvynx6"),
      ("Installer", "Install"))
