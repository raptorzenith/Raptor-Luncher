# raptor-luncher — 2026-12-28

Version 0.1.0-alpha.1 · découverte provisoire 1.0 · **compatibilité partielle**.

Les copies locales du Hub et du catalogue décrivent une fiche informative. Les deux dépôts distants renvoient 404 avec le compte disponible. Aucun schéma officiel de raptor.json trouvé. [Contrat testé](docs/RAPTOR_HUB.md#contrat-provisoire-10).

- Fonctionnel hors Hub — EXE portable, ZIP et Setup par utilisateur, commandes de diagnostic, réparation, sauvegarde et restauration, migration du profil.
- Tests Windows isolés — validation du manifeste, ressources, archives et SHA-256, fenêtre WPF de démonstration, cinq sources de jeux simulées, migration non destructive, installation, remplacement, retour arrière, désinstallation et erreurs. Aucune version publiée antérieure disponible.
- Non applicable — serveur, base de données, télémétrie, gestionnaire de mises à jour interne.
- À vérifier — environnement Windows vierge, jeux réels de chaque plateforme, signature numérique, migration depuis une release historique, parcours graphique et cycle complet par le Hub.
- Suite — actualiser la fiche intégrée dont la version locale est nulle, approuver la source EXE, fournir une page produit autorisée et une entrée de catalogue signée. Réévaluer le schéma à sa publication.

## Vérification du 28 décembre 2026

Manifeste conforme au [schéma 1.0](https://github.com/raptorzenith/Raptor-Catalog/blob/fa47584d04c9ca09965f6d0bf7e791e64b98ffaf/schemas/raptor.schema.json). Les tests du Hub couvrent la lecture du répertoire local et sa séparation des paquets signés. La conformité du manifeste ne valide pas les opérations d’installation et de mise à jour depuis le Hub.

## Intégration vérifiée avec le Hub 0.4.0-alpha.1

Canal Alpha, catalogue signé de révision 2. Téléchargement public, contrôle SHA-256, installation en dossier isolé, lancement --version et désinstallation réussis. Mise à jour automatique vérifiée avec une ancienne version simulée et téléchargement réel. Une migration entre deux releases distinctes reste à tester. Ce résultat remplace les limites de découverte antérieures.
