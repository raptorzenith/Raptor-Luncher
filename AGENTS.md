# RAPTOR

Maintenir raptor.json, docs/RAPTOR_HUB.md et RAPTOR_HUB_STATUS.md. Tester avec node scripts/check-discovery.mjs. Respecter le contrat provisoire 1.0 puis la [spécification officielle](https://github.com/raptorzenith/Raptor-Catalog) dès sa publication. Préserver le fonctionnement autonome et les données utilisateur.

Conserver raptor-luncher et le [contrat 1.0](docs/RAPTOR_HUB.md#contrat-provisoire-10). Synchroniser via node scripts/version.mjs, vérifier build/Build.ps1 et build/Test.ps1 en isolation avant chaque tag, préserver la distinction entre découverte et distribution signée.

Valider raptor.json contre le [schéma RAPTOR 1.0 vérifié](https://github.com/raptorzenith/Raptor-Catalog/blob/fa47584d04c9ca09965f6d0bf7e791e64b98ffaf/schemas/raptor.schema.json). Lors d’une migration, vérifier le schéma publié et mettre à jour cette référence et les tests.
