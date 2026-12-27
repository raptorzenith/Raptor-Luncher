# Raptor Luncher

Bibliothèque de jeux pour Windows. Extrais le dossier complet puis ouvre **Demarrer.cmd** avec Windows PowerShell 5.1 disponible.

Au démarrage, le programme recherche les installations Steam, Xbox, Epic Games, Ubisoft Connect, EA app, Battle.net et GOG. La détection dépend des manifestes et des informations enregistrées par chaque lanceur. Utilise **Détecter** pour actualiser la liste ou **Ajouter un jeu** pour sélectionner un exécutable.

Clique sur une jaquette pour choisir un JPG ou PNG. En l’absence d’image locale, le programme peut envoyer le nom du jeu ou son identifiant à Steam pour télécharger une image. La bibliothèque, les jeux masqués et les jaquettes restent sur le PC et sont exclus de Git.

**Retirer** masque un jeu sans le désinstaller. Pour le réafficher, ajoute son exécutable.
