# Kraya — base de données de location de voitures

> Brief 12 · Sprint 4 · Walid Marzak · 2026/12/17

## 1. Présentation

Kraya est une base de données MySQL conçue pour gérer une agence de location de voitures située à Nador.

Ce projet permet de gérer les clients, les véhicules, les réservations, les paiements et les entretiens.

L'objectif est d'assurer une gestion organisée des données et de garantir leur cohérence grâce aux contraintes SQL.

## 2. Installation

### Prérequis
- MySQL Server 8.0 ou supérieur.
- MySQL Workbench ou le terminal MySQL.

### Création de la base de données

1. Ouvrir le terminal MySQL.
2. Exécuter le fichier `schema.sql` pour créer la base de données et les tables.
3. Exécuter le fichier `seed.sql` pour insérer les données de test.

> **Attention :** `schema.sql` contient des instructions `DROP TABLE IF EXISTS`. Son exécution recrée les tables et supprime les données déjà présentes. À utiliser sur une base de test ou lors d'une réinitialisation volontaire.

### Fichiers SQL
- `schema.sql` : structure de la base de données.
- `seed.sql` : données de test.
- `queries.sql` : les 10 requêtes métier.

## 3. Modélisation

La base de données contient cinq tables principales :

| Table | Rôle |
|---|---|
| clients | Stocker les informations des clients. |
| vehicules | Stocker les informations des voitures. |
| reservations | Gérer les locations des véhicules. |
| paiements | Enregistrer les paiements des réservations. |
| entretiens | Suivre les opérations de maintenance. |

### Relations

- Un client peut effectuer plusieurs réservations (1:N).
- Un véhicule peut être associé à plusieurs réservations (1:N).
- Une réservation peut avoir plusieurs paiements (1:N).
- Un véhicule peut avoir plusieurs entretiens (1:N).

La table `reservations` relie les clients et les véhicules.

### Diagramme ERD

Le diagramme est disponible dans le dossier `ERD` :

- `ERD/erd.pdf`

## 4. Choix de modélisation

1. **Identifiants numériques :** chaque table possède une clé primaire auto-incrémentée pour identifier chaque enregistrement.

2. **Prix en centimes :** les prix et les montants sont stockés en centimes pour éviter les problèmes de précision des nombres décimaux.

3. **Table reservations :** cette table relie les clients et les véhicules et permet de conserver l'historique des locations.

4. **Statut ENUM :** le statut d'une réservation utilise ENUM pour limiter les valeurs possibles.

5. **Téléphone unique :** le numéro de téléphone d'un client est unique pour éviter les doublons.

## 5. Contraintes d'intégrité

Plusieurs contraintes SQL garantissent la cohérence des données :

- **PRIMARY KEY :** chaque table possède une clé primaire.
- **FOREIGN KEY :** assure les relations entre les tables.
- **NOT NULL :** empêche les champs obligatoires d'être vides.
- **UNIQUE :** empêche les doublons de numéros de téléphone et d'immatriculations.
- **DEFAULT :** le statut d'une réservation est `en_attente` par défaut.
- **CHECK :** vérifie les dates, les montants et les prix.

### Règles de suppression

- La suppression d'un véhicule référencé est refusée afin de préserver son historique.
- La suppression d'une réservation entraîne la suppression de ses paiements grâce à `ON DELETE CASCADE`.

### Contrôle des chevauchements (RG-12)

Les réservations actives d'un même véhicule ne doivent pas avoir de périodes qui se chevauchent.

Une requête de contrôle permet de détecter les chevauchements entre réservations actives d'un même véhicule. Les réservations annulées sont exclues. Cette vérification est effectuée par une requête SQL et ne bloque pas automatiquement les insertions.

## 6. Nettoyage des données

Les données sources ont été vérifiées et nettoyées avant leur insertion.
Les fichiers CSV sources contenaient initialement :
- 11 clients
- 6 véhicules
- 25 réservations
- 18 paiements
- 10 entretiens

**Total initial : 70 enregistrements.**

| Données | Problème | Décision |
|---|---|---|
| Clients | C03b était un doublon de C03. | Doublon exclu. |
| Clients | Colonnes `source` et `remarque`. | Non retenues. |
| Réservations | R023 était un doublon de R014. | Doublon exclu. |
| Réservations | R024 chevauchait R016 pour le même véhicule. | Réservation exclue. |
| Réservations | R025 avait une date de début au format `12/11/2026` et une date de fin (`2026-11-09`) antérieure à la date de début. | Enregistrement exclu. |
| Paiements | P018 était indiqué en DH au lieu des centimes. | 400 DH convertis en 40 000 centimes. |
| Entretiens | E10 concernait une assurance et non un entretien. | Enregistrement exclu. |

Les colonnes supplémentaires `note` et `detail` ont également été écartées lorsqu'elles n'étaient pas nécessaires au modèle.

### Résultat final

- 10 clients
- 6 véhicules
- 22 réservations
- 18 paiements
- 9 entretiens

**Total : 65 enregistrements.**

## 7. Jeu de données et tests

Le jeu de données contient :

- 10 clients
- 6 véhicules
- 22 réservations
- 18 paiements
- 9 entretiens

### Test d'unicité

Une tentative d'insertion d'un véhicule avec une immatriculation déjà existante est refusée grâce à la contrainte UNIQUE.

### Test de suppression

Une tentative de suppression d'un véhicule référencé par des entretiens a été refusée par MySQL.

Erreur obtenue : `ERROR 1451 (23000)`.

Ce test confirme la protection de l'historique des véhicules.

### Résultats des tests

- Les 10 requêtes métier ont été exécutées avec succès.
- Le contrôle RG-12 n'a détecté aucun chevauchement (`Empty set`).
- Le test d'immatriculation en doublon a été rejeté par MySQL (`ERROR 1062`).
- Le test de suppression d'un véhicule référencé a été rejeté (`ERROR 1451`).

## 8. Requêtes métier

Le fichier `queries.sql` contient 10 requêtes pour répondre aux besoins de l'agence :

1. Afficher les véhicules disponibles aujourd'hui.
2. Afficher les réservations d'un client avec le modèle et l'immatriculation.
3. Calculer le chiffre d'affaires mensuel.
4. Afficher les clients qui n'ont jamais effectué de réservation.
5. Afficher les véhicules dont le prix est supérieur à la moyenne.
6. Compter les réservations par statut.
7. Afficher les clients ayant effectué plus de deux réservations.
8. Calculer le montant total collecté pour chaque véhicule.
9. Afficher les entretiens prévus dans les 30 prochains jours.
10. Afficher les trois véhicules les plus loués.

Les requêtes utilisent notamment `JOIN`, `LEFT JOIN`, `GROUP BY`, `HAVING`, `AVG`, `SUM` et `LIMIT`.

## 9. Difficultés rencontrées

Les principales difficultés rencontrées pendant le projet étaient :

- Comprendre les relations entre les différentes tables.
- Identifier et supprimer les doublons dans les données sources.
- Corriger les dates et les montants incohérents.
- Mettre en place les contraintes de clés étrangères.
- Vérifier les règles d'intégrité et les suppressions.
- Écrire des requêtes SQL avec plusieurs jointures et fonctions d'agrégation.

Ces difficultés ont permis de mieux comprendre la modélisation relationnelle et la gestion des données avec MySQL.

## 10. Captures d'écran

Les captures d'écran suivantes illustrent le travail réalisé :

- Diagramme ERD : `ERD/erd.pdf`
- Structure des tables MySQL.
- Résultats des requêtes SQL.
- Tests des contraintes d'intégrité.