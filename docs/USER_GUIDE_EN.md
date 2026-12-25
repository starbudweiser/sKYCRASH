# sKYCRASH: user guide

Version 2.3.0. Crash report analyzer for Skyrim Special Edition on Mac (CrossOver). [Version française](GUIDE_UTILISATEUR.md)

## Install

1. Install Crash Logger SSE (or .NET Script Framework) in your game. Without it no crash report is written.
2. Download the [latest release](https://github.com/starbudweiser/sKYCRASH/releases/latest), unzip it and move sKYCRASH.app to Applications. It needs macOS 15 or later and an Apple Silicon Mac.

## Set up

Open Settings (⌘,).

- General: game folder (the one with SkyrimSE.exe; if left empty, it is looked for in your CrossOver bottles), folder monitoring, pex, export for mORTEX.
- Log folders: the folders that are scanned. The SKSE folder is always scanned, even if it is not listed.
- AI: provider, models, keys, anonymising.
- Knowledge base: automatic updates and update now.

With monitoring on, a new crash brings a notification and an audit.

## Analyze

- Analyze logs: a quick pass showing the last error of each log.
- Deep audit: verdict, suspects ranked by score and findings sorted by severity. Logs are compared with the installation (game version, Address Library, SKSE DLLs, plugins.txt) and with your last save.
- Open a log (⌘O), or drop the file on the window. Click a log in the list to read it.
- Export diagnostic (⌘E): one Markdown file with the whole context.
- Purge logs: after you confirm, crash reports are moved to the `sKYCRASH-archive` subfolder (50 are kept) and the other logs are deleted for good.

## Cited scripts

The Scripts tab lists the Papyrus scripts the logs name: the reason, the mod or archive that provides each one, its rebuilt source (cited function or whole script) and the risks found.

Source and risks need pex, by cecell (GPL-3.0), an optional tool. The Download button fetches it from GitHub, checks its SHA-256 and installs it in the app's folder; remove it in Settings. Line numbers in the log refer to the author's source, so functions are found by name.

## AI assistant (optional)

- Ollama: local, nothing leaves your Mac (`ollama pull llama3.1`).
- Gemini: with your key; the report and log excerpts are sent to Google. Anonymising hides user names, bottle names and e-mail addresses.

Type a question or click Explain the crash. Tips that contradict the installation sheet are removed. With a TypeSafe key, Jev also judges each tip (the tips and the verified facts are then sent to TypeSafe). Keys are stored in the Keychain.

## Language, theme, updates

Language menu: automatic, French, English, Spanish, Italian. The Sand / Dark button in the top band is remembered. The app looks for a new version once a day; you can also ask from the app menu.

## Troubleshooting

- No crash log: check that Crash Logger SSE is installed, that SKSE starts and that the folder is in Settings.
- Installation not found: set the game folder in Settings, General.
- Help: [Skyrim Mac Toolkit Discord](https://discord.gg/jRS4rvynx6); bugs: [GitHub Issues](https://github.com/starbudweiser/sKYCRASH/issues).

sKYCRASH is released under the MIT License and provided as is, without warranty.
