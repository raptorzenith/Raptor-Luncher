# Raptor Luncher

[English](README.md) · [Versions Windows x64](https://github.com/raptorzenith/Raptor-Luncher/releases)

Ouvre l’EXE portable, extrais le ZIP puis lance RaptorLuncher.exe, ou utilise le Setup par utilisateur. Depuis les sources, double-clique sur Demarrer.cmd. Windows PowerShell 5.1 et .NET Framework 4.8 avec WPF sont nécessaires.

![Bibliothèque de démonstration](assets/raptor/screenshots/library.png)

La détection utilise les manifestes et données locales de Steam, Xbox, Epic Games, Ubisoft Connect, EA app, Battle.net et GOG. Utilise **Détecter** pour actualiser ou **Ajouter un jeu** pour choisir un exécutable. **Retirer** masque un jeu sans le désinstaller. Ajoute son exécutable pour le réafficher.

Clique sur une jaquette pour choisir un JPG ou PNG. En l’absence d’image locale, le logiciel peut transmettre le titre ou l’identifiant du jeu à Steam. Les données restent dans %LOCALAPPDATA%\Raptor\raptor-luncher. Avant de déplacer une ancienne installation, ouvre la nouvelle version dans l’ancien dossier pour importer ses données sans écrasement.

## Raptor Hub

Dans [Raptor Hub 0.4.0-alpha.1](https://github.com/raptorzenith/Raptor-Hub/releases/tag/v0.4.0-alpha.1), choisir le canal **Alpha** dans Paramètres, puis **Catalogue → Installer**. Activer les mises à jour automatiques dans Paramètres si souhaité. Fermer le logiciel avant de le mettre à jour. **Bibliothèque → Désinstaller** conserve les données personnelles.


[Installation, diagnostic et restauration](docs/RAPTOR_HUB.md) · [Suivi](RAPTOR_HUB_STATUS.md).
