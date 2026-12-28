# Raptor Luncher

[Français](README.fr.md) · [Windows x64 releases](https://github.com/raptorzenith/Raptor-Luncher/releases)

Run the portable EXE, extract the ZIP and open RaptorLuncher.exe, or run the per-user installer. From source, open Demarrer.cmd. Requires Windows PowerShell 5.1 and .NET Framework 4.8 with WPF. The interface is in French.

![Demo library](assets/raptor/screenshots/library.png)

The launcher looks for local Steam, Xbox, Epic Games, Ubisoft Connect, EA app, Battle.net and GOG installations. Use **Détecter** to refresh, **Ajouter un jeu** to add an executable and **Retirer** to hide a game without uninstalling it. Add it again to restore it.

Click a cover to pick a JPG or PNG. Missing covers may trigger Steam requests containing game names or IDs. Data lives in %LOCALAPPDATA%\Raptor\raptor-luncher. Run the new portable build in the old folder once to import legacy data without overwriting existing files.

## Raptor Hub

Select **Alpha** under Settings in [Raptor Hub 0.4.0-alpha.1](https://github.com/raptorzenith/Raptor-Hub/releases/tag/v0.4.0-alpha.1), then **Catalog → Install**. Enable automatic updates in Settings if desired. Close the app before updating. **Library → Uninstall** keeps user data.


[Technical guide in French](docs/RAPTOR_HUB.md) · [Status](RAPTOR_HUB_STATUS.md).
