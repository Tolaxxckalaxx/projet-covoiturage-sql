# Base de données d'une plateforme de covoiturage (PostgreSQL)

Projet scolaire réalisé à IMT Mines Albi : conception de la base de données relationnelle d'une plateforme de covoiturage, puis analyse des données avec SQL.

## Contenu du dépôt

| Fichier | Rôle |
| --- | --- |
| `schema_et_donnees.sql` | Création des 10 tables et insertion d'un jeu de données de test |
| `requetes_analyse.sql` | 8 requêtes d'analyse métier et de contrôle qualité |

## Modèle de données

10 tables reliées par des clés étrangères :

- **utilisateur** : passagers, conducteurs et administrateurs
- **vehicule** : véhicules rattachés à leur propriétaire
- **ville** : villes de départ et d'arrivée, avec coordonnées GPS
- **trajet** : conducteur, véhicule, villes, horaires, prix par place
- **reservation** : places réservées par un passager sur un trajet
- **paiement** : montant, statut et moyen de paiement
- **avis** : note de 1 à 5 laissée sur un conducteur ou un trajet
- **message**, **notification**, **support_ticket** : échanges et suivi

Le jeu de données simule des cas réels : comptes inactifs, conducteurs mal notés, propositions de paiement hors plateforme, réservations incohérentes.

## Analyses réalisées

| # | Question métier | Notions SQL |
| --- | --- | --- |
| 1 | Quels conducteurs ont une note moyenne trop basse ? | `JOIN`, `GROUP BY`, `AVG`, `CASE` |
| 2 | Quel chiffre d'affaires par ville de départ ? | Jointures multiples, `SUM`, filtre |
| 3 | Quel taux d'annulation par conducteur ? | `COUNT(*) FILTER`, calcul de ratio |
| 4 | Quelles liaisons sont les plus proposées, à quel prix et en combien de temps ? | Double jointure sur la même table, calcul de durée |
| 5 | Quels conducteurs génèrent le plus de revenus ? | Fonctions de fenêtrage `RANK()`, `SUM() OVER ()` |
| 6 | Qui propose des paiements hors plateforme ? | CTE (`WITH`), `ILIKE`, `LEFT JOIN` |
| 7 | Quels comptes sont inactifs depuis plus d'un an ? | `INTERVAL`, calcul de dates |
| 8 | Des réservations dépassent-elles les places disponibles ? | Contrôle qualité des données |

## Principaux résultats sur le jeu de test

- Deux conducteurs cumulent une note moyenne de 1/5 (11 et 8 avis) et sont signalés « à surveiller ».
- Ces mêmes profils ont les taux d'annulation les plus élevés (jusqu'à 75 %) et apparaissent dans les messages proposant un paiement « au black » : les trois signaux se recoupent.
- Albi → Paris est la liaison la plus proposée (3 trajets, 20,33 € en moyenne par place).
- Une réservation de 20 places porte sur un trajet qui n'en propose que 3 : une contrainte de cohérence manque dans le modèle.

## Lancer le projet

```bash
createdb covoiturage
psql -d covoiturage -f schema_et_donnees.sql
psql -d covoiturage -f requetes_analyse.sql
```

## Pistes d'amélioration

- Ajouter une contrainte ou un trigger empêchant de réserver plus de places que disponible.
- Stocker les mots de passe sous forme hachée plutôt qu'en clair.
- Construire un tableau de bord (Power BI ou Python) à partir de ces requêtes.
