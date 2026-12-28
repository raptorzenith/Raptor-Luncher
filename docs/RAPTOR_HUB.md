# Raptor Luncher et Raptor Hub

## Contrat provisoire 1.0

Identifiant permanent **raptor-luncher**, application desktop, catégorie gaming, Windows x64, interface française. Le profil de découverte expose id, name, type, category, description.fr, description.en et version. La version SemVer vient de raptor.json. Le canal stable est la valeur par défaut des versions sans suffixe. Alpha, beta et nightly nécessitent un choix explicite. Comparer les versions selon SemVer, jamais par tri alphabétique.

Les capacités du manifeste décrivent le logiciel. La copie locale du Hub ne propose qu’une fiche d’information. Son catalogue signé attend une entrée portable, win-x64, un EXE unique, un nombre d’octets, une empreinte SHA-256 majuscule, une page RaptorDev et une URL autorisée. Les téléchargements GitHub de ce dépôt ne sont pas encore admis. Le responsable du catalogue devra valider la source et la page, vérifier le binaire, approuver son URL, puis signer la révision. Ne pas traiter une fiche ou une empreinte seule comme une autorisation d’exécution.

## Installation et lancement

Windows PowerShell 5.1, WPF et .NET Framework 4.8 sont requis. Aucun droit administrateur ni service permanent. Respecter les politiques locales d’exécution. Le réseau est facultatif pour la bibliothèque. Steam peut recevoir un titre ou un identifiant pour les jaquettes. Les jeux peuvent exiger leur propre client, une connexion et une licence.

Depuis la [liste des versions](https://github.com/raptorzenith/Raptor-Luncher/releases), choisir le canal voulu. Vérifier la provenance et comparer Get-FileHash -Algorithm SHA256 avec SHA256SUMS.txt. Aucun certificat de signature fourni. Les versions publient le manifeste, les sommes et CHANGELOG.md avec les trois paquets suivants, où V désigne la version.

- RaptorLuncher-Portable-x64-vV.exe contient les scripts et le manifeste. Le lancer directement. Le processus extrait ses ressources dans un dossier temporaire unique et attend la fermeture de WPF.
- RaptorLuncher-Portable-x64-vV.zip contient ce même binaire sous le nom RaptorLuncher.exe à la racine, le manifeste et les documents.
- RaptorLuncher-Setup-x64-vV.exe installe le binaire par utilisateur dans %LOCALAPPDATA%\Programs\Raptor-Luncher. Double-cliquer pour confirmer ou utiliser les commandes ci-dessous. Aucun raccourci ni enregistrement système. Conserver le Setup pour les opérations de maintenance.

Exemples PowerShell avec $setup et $app contenant les chemins complets des EXE. Utiliser le même dossier dédié à chaque opération. Le dernier argument du Setup est facultatif.

~~~powershell
$dir = Join-Path $env:LOCALAPPDATA 'Programs\Raptor-Luncher'
& $setup --install $dir
$app = Join-Path $dir RaptorLuncher.exe
& $app --version
& $app --raptor-info
& $app --check-health
& $app --help
& $app --open-data-folder
& $app
~~~

La version, le JSON embarqué et le diagnostic WPF hors écran ne lisent pas les comptes de jeux. Vérifier le marqueur .raptor-luncher, la présence du binaire et son identifiant via --raptor-info. Codes de sortie 0 succès, 1 erreur, 2 arguments invalides ou annulation, 3 instance occupée, 4 dossier non géré, conflit ou sauvegarde absente. La commande de développement Demarrer.cmd ouvre l’interface depuis les sources.

## Données et maintenance

Le profil %LOCALAPPDATA%\Raptor\raptor-luncher contient data\library.txt, data\hidden.txt, data\covers.json et cache\covers. Les images choisies manuellement sont référencées par chemin. Conserver aussi leurs originaux. Au premier démarrage normal, les anciens fichiers adjacents au programme sont copiés sans écrasement, le dossier covers alimente le cache. Pour migrer depuis les sources, exécuter d’abord le nouveau Demarrer.cmd dans le dossier historique ou y lancer le portable. Le Setup seul ne recherche pas les anciens dossiers. Conserver les originaux et sauvegarder le profil avant maintenance.

Demander à l’utilisateur de fermer la fenêtre, y compris les sessions sources. Le mutex local protège les EXE pendant l’utilisation. Aucune mise à jour concurrente interne. Pour mettre à jour ou réparer, relancer & $setup --install $dir. Le programme teste le binaire avant et après remplacement, conserve RaptorLuncher.exe.previous et restaure le précédent en cas d’échec après remplacement. Pour revenir en arrière, utiliser & $setup --rollback $dir. Une seule sauvegarde est conservée. Pour désinstaller, utiliser & $setup --uninstall $dir. Seuls le programme géré, son marqueur et sa sauvegarde sont retirés. Aucun effacement de profil.

En portable, garder une copie du binaire précédent, vérifier le nouveau hors du dossier courant, remplacer après fermeture et refaire --check-health. Restaurer la copie si nécessaire. Pour désinstaller, retirer uniquement les fichiers distribués. Ne jamais supprimer les anciens fichiers de données avec le programme.

## Publication

Depuis la racine sous Windows x64 avec Node 22 et le compilateur .NET Framework, utiliser node scripts/version.mjs VERSION, ajouter la section correspondante en tête de CHANGELOG.md, actualiser le statut et les ressources puis lancer node scripts/check-discovery.mjs, build\Build.ps1 et build\Test.ps1. Le tag vVERSION doit correspondre au manifeste. Le workflow publie les résultats vérifiés. Le catalogue peut lire raptor.json et SHA256SUMS.txt dans les pièces jointes de la release exacte, sans accès en écriture. Les préversions ne sont pas sélectionnées par le lien latest.
