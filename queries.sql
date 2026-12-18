-- 1. Quels véhicules sont disponibles aujourd'hui ?
SELECT *
FROM vehicules
WHERE vehicule_id NOT IN (
    SELECT vehicule_id
    FROM reservations
    WHERE statut <> 'annulee'
    AND date_debut <= CURRENT_DATE()
    AND date_fin > CURRENT_DATE()
);

-- 2. Quelles sont les réservations d'un client avec le modèle et l'immatriculation ?
SELECT
    c.nom,
    c.prenom,
    v.modele,
    v.immatriculation,
    r.date_debut,
    r.date_fin,
    r.statut
FROM reservations r
JOIN clients c
    ON r.client_id = c.client_id
JOIN vehicules v
    ON r.vehicule_id = v.vehicule_id
WHERE c.nom = 'El Amrani'
AND c.prenom = 'Karim';

-- 3. Quel est le chiffre d'affaires mensuel ?
SELECT
    DATE_FORMAT(date_paiement, '%Y-%m') AS mois,
    SUM(montant_centimes) AS revenu_centimes
FROM paiements
GROUP BY DATE_FORMAT(date_paiement, '%Y-%m')
ORDER BY mois;

-- 4. Quels clients n'ont jamais effectué de réservations ?
SELECT
    c.client_id,
    c.nom,
    c.prenom,
    c.telephone
FROM clients c
LEFT JOIN reservations r
    ON c.client_id = r.client_id
WHERE r.reservation_id IS NULL;

-- 5. Quels véhicules ont un prix journalier supérieur à la moyenne ?
SELECT *
FROM vehicules
WHERE prix_jour_centimes > (
    SELECT AVG(prix_jour_centimes)
    FROM vehicules
);

-- 6. Combien de réservations existe-t-il pour chaque statut ?
SELECT
    statut,
    COUNT(*) AS total
FROM reservations
GROUP BY statut;

-- 7. Quels clients ont effectué plus de deux réservations ?
SELECT
    c.client_id,
    c.nom,
    c.prenom,
    COUNT(*) AS total_reservations
FROM clients c
JOIN reservations r
    ON c.client_id = r.client_id
GROUP BY c.client_id, c.nom, c.prenom
HAVING COUNT(*) > 2;

-- 8. Quel est le montant total collecté pour chaque véhicule ?
SELECT
    v.modele,
    v.immatriculation,
    SUM(p.montant_centimes) AS total_collecte_centimes
FROM vehicules v
JOIN reservations r
    ON v.vehicule_id = r.vehicule_id
JOIN paiements p
    ON r.reservation_id = p.reservation_id
GROUP BY v.vehicule_id, v.modele, v.immatriculation;

-- 9. Quels entretiens sont prévus dans les 30 prochains jours ?
SELECT
    v.modele,
    v.immatriculation,
    e.type_entretien,
    e.date_prevue,
    e.cout_centimes
FROM entretiens e
JOIN vehicules v
    ON e.vehicule_id = v.vehicule_id
WHERE e.date_prevue BETWEEN CURRENT_DATE()
AND DATE_ADD(CURRENT_DATE(), INTERVAL 30 DAY);

-- 10. Quels sont les trois véhicules les plus loués ?
SELECT
    v.modele,
    v.immatriculation,
    COUNT(r.reservation_id) AS total_locations
FROM vehicules v
JOIN reservations r
    ON v.vehicule_id = r.vehicule_id
WHERE r.statut <> 'annulee'
GROUP BY v.vehicule_id, v.modele, v.immatriculation
ORDER BY total_locations DESC
LIMIT 3;

-- RG-12. Détecter les réservations qui se chevauchent pour un même véhicule.
SELECT
    r1.vehicule_id,
    r1.reservation_id AS reservation_1,
    r2.reservation_id AS reservation_2
FROM reservations r1
JOIN reservations r2
    ON r1.vehicule_id = r2.vehicule_id
    AND r1.reservation_id < r2.reservation_id
WHERE r1.statut <> 'annulee'
AND r2.statut <> 'annulee'
AND r1.date_debut < r2.date_fin
AND r2.date_debut < r1.date_fin;