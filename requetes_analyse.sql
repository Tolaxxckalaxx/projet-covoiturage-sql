-- =====================================================================
-- Requêtes d'analyse – Plateforme de covoiturage (PostgreSQL)
-- À exécuter après schema_et_donnees.sql
-- =====================================================================


-- 1. Note moyenne de chaque conducteur et repérage des profils à risque
--    (moyenne < 2/5 avec au moins 3 avis reçus)
SELECT
    u.id_utilisateur,
    u.prenom || ' ' || u.nom             AS conducteur,
    COUNT(a.id_avis)                     AS nb_avis,
    ROUND(AVG(a.note), 2)                AS note_moyenne,
    CASE
        WHEN AVG(a.note) < 2 AND COUNT(a.id_avis) >= 3 THEN 'À surveiller'
        ELSE 'OK'
    END                                  AS statut
FROM utilisateur u
JOIN avis a ON a.id_recepteur = u.id_utilisateur
WHERE u.type_compte = 'conducteur'
GROUP BY u.id_utilisateur, u.prenom, u.nom
ORDER BY note_moyenne, nb_avis DESC;


-- 2. Chiffre d'affaires encaissé par ville de départ
--    (seuls les paiements effectués sont comptés)
SELECT
    v.nom_ville                          AS ville_depart,
    COUNT(p.id_paiement)                 AS nb_paiements,
    SUM(p.prix)                          AS chiffre_affaires_eur
FROM paiement p
JOIN trajet t ON t.id_trajet = p.id_trajet
JOIN ville  v ON v.id_ville  = t.id_ville_depart
WHERE p.statut_paiement = 'effectue'
GROUP BY v.nom_ville
ORDER BY chiffre_affaires_eur DESC;


-- 3. Taux d'annulation des réservations par conducteur
SELECT
    u.prenom || ' ' || u.nom             AS conducteur,
    COUNT(r.id_reservation)              AS nb_reservations,
    COUNT(*) FILTER (WHERE r.etat_reservation = 'annulee') AS nb_annulees,
    ROUND(100.0 * COUNT(*) FILTER (WHERE r.etat_reservation = 'annulee')
          / COUNT(r.id_reservation), 1)  AS taux_annulation_pct
FROM reservation r
JOIN trajet      t ON t.id_trajet      = r.id_trajet
JOIN utilisateur u ON u.id_utilisateur = t.id_conducteur
GROUP BY u.prenom, u.nom
ORDER BY taux_annulation_pct DESC;


-- 4. Liaisons les plus proposées (ville de départ -> ville d'arrivée)
--    avec prix moyen par place et durée moyenne du trajet
SELECT
    vd.nom_ville || ' -> ' || va.nom_ville AS liaison,
    COUNT(*)                               AS nb_trajets,
    ROUND(AVG(t.prix_par_place), 2)        AS prix_moyen_eur,
    AVG(t.horodatage_arrivee - t.horodatage_depart) AS duree_moyenne
FROM trajet t
JOIN ville vd ON vd.id_ville = t.id_ville_depart
JOIN ville va ON va.id_ville = t.id_ville_arrivee
GROUP BY vd.nom_ville, va.nom_ville
ORDER BY nb_trajets DESC, prix_moyen_eur DESC;


-- 5. Classement des conducteurs par revenus encaissés (fonction de fenêtrage)
SELECT
    u.prenom || ' ' || u.nom             AS conducteur,
    SUM(p.prix)                          AS revenus_eur,
    RANK() OVER (ORDER BY SUM(p.prix) DESC) AS rang,
    ROUND(100.0 * SUM(p.prix) / SUM(SUM(p.prix)) OVER (), 1) AS part_du_total_pct
FROM paiement p
JOIN utilisateur u ON u.id_utilisateur = p.id_recepteur
WHERE p.statut_paiement = 'effectue'
GROUP BY u.prenom, u.nom
ORDER BY rang;


-- 6. Détection de fraude : utilisateurs proposant un paiement hors plateforme
--    (messages contenant « black »), croisés avec leur note moyenne
WITH suspects AS (
    SELECT id_emetteur, COUNT(*) AS nb_messages_suspects
    FROM message
    WHERE contenu ILIKE '%black%'
    GROUP BY id_emetteur
)
SELECT
    u.prenom || ' ' || u.nom             AS utilisateur,
    s.nb_messages_suspects,
    ROUND(AVG(a.note), 2)                AS note_moyenne_recue
FROM suspects s
JOIN utilisateur u ON u.id_utilisateur = s.id_emetteur
LEFT JOIN avis a   ON a.id_recepteur   = s.id_emetteur
GROUP BY u.prenom, u.nom, s.nb_messages_suspects
ORDER BY s.nb_messages_suspects DESC;


-- 7. Comptes inactifs depuis plus d'un an (candidats à une relance ou à l'archivage)
SELECT
    prenom || ' ' || nom                 AS utilisateur,
    email,
    horodatage_derniere_active_compte::date AS derniere_activite,
    DATE_PART('day', NOW() - horodatage_derniere_active_compte)::int AS jours_inactif
FROM utilisateur
WHERE horodatage_derniere_active_compte < NOW() - INTERVAL '1 year'
ORDER BY jours_inactif DESC;


-- 8. Contrôle qualité des données : réservations qui dépassent
--    le nombre de places disponibles sur le trajet
SELECT
    r.id_reservation,
    r.id_trajet,
    r.nbr_de_places                      AS places_reservees,
    t.places_disponible                  AS places_disponibles,
    r.etat_reservation
FROM reservation r
JOIN trajet t ON t.id_trajet = r.id_trajet
WHERE r.nbr_de_places > t.places_disponible
  AND r.etat_reservation <> 'annulee';
