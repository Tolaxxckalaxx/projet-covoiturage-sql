-- Suppression d'éventuelles tables pré-existantes

DROP TABLE IF EXISTS avis;
DROP TABLE IF EXISTS paiement; 
DROP TABLE IF EXISTS notification;
DROP TABLE IF EXISTS support_ticket;
DROP TABLE IF EXISTS message;
DROP TABLE IF EXISTS reservation;
DROP TABLE IF EXISTS trajet;
DROP TABLE IF EXISTS vehicule;
DROP TABLE IF EXISTS ville;
DROP TABLE IF EXISTS utilisateur;

--Table des utilisateurs
CREATE TABLE utilisateur (
    id_utilisateur SERIAL PRIMARY KEY,
    nom TEXT NOT NULL,
    prenom TEXT NOT NULL,
    email TEXT NOT NULL UNIQUE,
    mot_de_passe TEXT NOT NULL,
    numero_de_telephone TEXT,
    horodatage_creation TIMESTAMP NOT NULL,
    biographie TEXT,
    type_compte TEXT NOT NULL,
    horodatage_derniere_active_compte TIMESTAMP,
    rib TEXT
);

--Tables des villes
CREATE TABLE ville (
    id_ville SERIAL PRIMARY KEY,
    nom_ville TEXT NOT NULL,
    code_postal TEXT NOT NULL,
    pays TEXT NOT NULL,
    region TEXT,
    latitude DECIMAL(9,6),
    longitude DECIMAL(9,6)
);

--table des véhicules
CREATE TABLE vehicule (
    id_vehicule SERIAL PRIMARY KEY,
    id_proprietaire INTEGER NOT NULL,
    marque TEXT NOT NULL,
    modele TEXT NOT NULL,
    annee INTEGER NOT NULL,
    immatriculation TEXT UNIQUE NOT NULL,
    couleur TEXT,
    nbr_de_places INTEGER NOT NULL,
    surnom TEXT,
    FOREIGN KEY (id_proprietaire) REFERENCES utilisateur(id_utilisateur)
);

--table des trajets
CREATE TABLE trajet (
    id_trajet SERIAL PRIMARY KEY,
    id_conducteur INTEGER NOT NULL,
    id_vehicule INTEGER NOT NULL,
    id_ville_depart INTEGER NOT NULL,
    id_ville_arrivee INTEGER NOT NULL,
    horodatage_depart TIMESTAMP NOT NULL,
    horodatage_arrivee TIMESTAMP NOT NULL,
    prix_par_place DECIMAL(10,2) NOT NULL,
    places_disponible INTEGER NOT NULL,
    condition TEXT,
    etat_trajet TEXT NOT NULL,
    FOREIGN KEY (id_conducteur) REFERENCES utilisateur(id_utilisateur),
    FOREIGN KEY (id_vehicule) REFERENCES vehicule(id_vehicule),
    FOREIGN KEY (id_ville_depart) REFERENCES ville(id_ville),
    FOREIGN KEY (id_ville_arrivee) REFERENCES ville(id_ville)
);

--table des réservations
CREATE TABLE reservation (
    id_reservation SERIAL PRIMARY KEY,
    nbr_de_places INTEGER NOT NULL,
    horaire_reservation TIMESTAMP NOT NULL,
    etat_reservation TEXT NOT NULL,
    id_utilisateur INTEGER NOT NULL,
    id_trajet INTEGER NOT NULL,
    FOREIGN KEY (id_utilisateur) REFERENCES utilisateur(id_utilisateur),
    FOREIGN KEY (id_trajet) REFERENCES trajet(id_trajet)
);

--table des messages 
CREATE TABLE message (
    id_message SERIAL PRIMARY KEY,
    horodatage_message TIMESTAMP NOT NULL,
    contenu TEXT NOT NULL,
    id_emetteur INTEGER NOT NULL,
    id_recepteur INTEGER NOT NULL,
    FOREIGN KEY (id_emetteur) REFERENCES utilisateur(id_utilisateur),
    FOREIGN KEY (id_recepteur) REFERENCES utilisateur(id_utilisateur)
);

--table des tickets de support
CREATE TABLE support_ticket (
    id_ticket SERIAL PRIMARY KEY,
    sujet TEXT NOT NULL,
    description TEXT,
    date_creation TIMESTAMP NOT NULL,
    statut_ticket TEXT NOT NULL,
    id_demandeur INTEGER NOT NULL,
    FOREIGN KEY (id_demandeur) REFERENCES utilisateur(id_utilisateur)
);

--table des notifications
CREATE TABLE notification (
    id_notification SERIAL PRIMARY KEY,
    type_notification TEXT NOT NULL,
    contenu TEXT NOT NULL,
    statut TEXT,
    horodatage_notification TIMESTAMP NOT NULL,
    id_utilisateur INTEGER NOT NULL,
    FOREIGN KEY (id_utilisateur) REFERENCES utilisateur(id_utilisateur)
);

--table des paiements
CREATE TABLE paiement (
    id_paiement SERIAL PRIMARY KEY,
    prix DECIMAL(10,2) NOT NULL,
    date_paiement TIMESTAMP NOT NULL,
    statut_paiement TEXT NOT NULL,
    id_emetteur INTEGER NOT NULL,
    id_recepteur INTEGER NOT NULL,
    id_trajet INTEGER NOT NULL,
    moyen_paiement TEXT,
    FOREIGN KEY (id_emetteur) REFERENCES utilisateur(id_utilisateur),
    FOREIGN KEY (id_recepteur) REFERENCES utilisateur(id_utilisateur),
    FOREIGN KEY (id_trajet) REFERENCES trajet(id_trajet)
);

--table des avis 
CREATE TABLE avis (
    id_avis SERIAL PRIMARY KEY,
    note INTEGER NOT NULL,
    commentaire TEXT,
    heure_avis TIMESTAMP NOT NULL,
    id_emetteur INTEGER NOT NULL,
    id_recepteur INTEGER,
    id_trajet INTEGER,
    FOREIGN KEY (id_emetteur) REFERENCES utilisateur(id_utilisateur),
    FOREIGN KEY (id_recepteur) REFERENCES utilisateur(id_utilisateur),
    FOREIGN KEY (id_trajet) REFERENCES trajet(id_trajet)
);

--Insertion des données initiales
INSERT INTO utilisateur (
  nom, prenom, email, mot_de_passe, numero_de_telephone,
  horodatage_creation, biographie, type_compte,
  horodatage_derniere_active_compte, rib
) VALUES
('Tuleu', 'Pierre', 'pierre.tuleu@mail.com', 'mdp1', '0601010101', NOW(), 'Passager enthousiaste', 'passager', NOW(), NULL),              
('Chiquet', 'Virgile', 'virgile.chiquet@mail.com', 'mdp3', '0603030303', NOW(), 'Membre discret de la plateforme', 'passager', NOW(), NULL), 
('Romeur', 'Heloise', 'heloise.romeur@mail.com', 'mdp4', '0604040404', NOW(), 'Conductrice sympathique', 'conducteur', NOW(), NULL),       
('Le Galo', 'Raphael', 'raphael.legalo@mail.com', 'mdp5', '0605050505', NOW(), 'Passionné de drones', 'passager', NOW(), NULL),            
('Bosch', 'Thomas', 'thomas.bosch@mail.com', 'mdp6', '0606060606', NOW(), 'Organisateur de voyages', 'passager', NOW(), NULL),              
('Martin', 'Claire', 'claire.martin@mail.com', 'mdp7', '0607070707', NOW(), 'Participante au voyage organisé', 'passager', NOW(), NULL),    
('Durand', 'Louis', 'louis.durand@mail.com', 'mdp14', '0614141414', NOW(), 'Participant au voyage organisé', 'passager', NOW(), NULL),      
('Morel', 'Antoine', 'antoine.morel@mail.com', 'mdp8', '0608080808', NOW(), 'Conducteur passionné par les drones', 'conducteur', NOW(), NULL),
('Bernard', 'Hugo', 'hugo.bernard@mail.com', 'mdp9', '0609090909', NOW(), 'Conducteur régulier', 'conducteur', NOW(), NULL),               
('Garcia', 'Paul', 'paul.garcia@mail.com', 'mdp10', '0610101010', NOW(), 'Conducteur régulier', 'conducteur', NOW(), NULL),                
('Petit', 'Nicolas', 'nicolas.petit@mail.com', 'mdp11', '0611111111', NOW(), 'Conducteur régulier', 'conducteur', NOW(), NULL),             
('Lambert', 'Julien', 'julien.lambert@mail.com', 'mdp12', '0612121212', NOW() - INTERVAL '2 years', 'Utilisateur inactif', 'passager', NOW() - INTERVAL '2 years', NULL), 
('Admin', 'Systeme', 'admin@mail.com', 'admin', '0600000000', NOW(), 'Administrateur de la plateforme', 'admin', NOW(), NULL),             
('Dupont', 'Julie', 'julie.dupont@mail.com', 'mdp13', '0613131313', NOW(), 'Utilisateur classique', 'passager', NOW(), NULL),               
('Durieux', 'Alex', 'alex.durieux@mail.com', 'mdp15', '0615151515', NOW(), 'Utilisateur ajouté automatiquement', 'passager', NOW(), NULL);   


INSERT INTO ville (nom_ville, code_postal, pays, region, latitude, longitude) VALUES
('Pau', '64000', 'France', 'Nouvelle-Aquitaine', 43.2951, -0.3708),
('Albi', '81000', 'France', 'Occitanie', 43.9280, 2.1430),
('Paris', '75000', 'France', 'Île-de-France', 48.8566, 2.3522),
('Rennes', '35000', 'France', 'Bretagne', 48.1173, -1.6778),
('Rodez', '12000', 'France', 'Occitanie', 44.3516, 2.5750),
('Toulouse', '31000', 'France', 'Occitanie', 43.6045, 1.4440),
('Bordeaux', '33000', 'France', 'Nouvelle-Aquitaine', 44.8378, -0.5792),
('Lyon', '69000', 'France', 'Auvergne-Rhône-Alpes', 45.7640, 4.8357),
('Marseille', '13000', 'France', 'Provence-Alpes-Côte d''Azur', 43.2965, 5.3698),
('Lille', '59000', 'France', 'Hauts-de-France', 50.6292, 3.0573),
('Nantes', '44000', 'France', 'Pays de la Loire', 47.2184, -1.5536),
('Nice', '06000', 'France', 'PACA', 43.7102, 7.2620),
('Montpellier', '34000', 'France', 'Occitanie', 43.6108, 3.8767);


INSERT INTO vehicule (id_proprietaire, marque, modele, annee, immatriculation, couleur, nbr_de_places, surnom) VALUES
(8, 'DJI', 'DroneVan', 2020, 'DR-001-FR', 'Gris', 3, 'Drone Mobile'),
(9, 'Renault', 'Scenic', 2018, 'BB-234-BB', 'Bleu', 5, NULL),
(10, 'Peugeot', '308', 2019, 'CC-345-CC', 'Rouge', 5, NULL),
(11, 'Citroen', 'C4', 2017, 'DD-456-DD', 'Blanc', 5, NULL),
(3, 'Toyota', 'Yaris', 2020, 'EE-567-EE', 'Gris', 4, NULL),
(8, 'Mercedes', 'Sprinter', 2022, 'FF-678-FF', 'Noir', 20, 'Bus Premium'),
(9, 'Fiat', '500', 2016, 'GG-789-GG', 'Jaune', 4, NULL),
(10, 'Opel', 'Astra', 2021, 'HH-890-HH', 'Noir', 5, NULL),
(11, 'Ford', 'Focus', 2018, 'II-901-II', 'Bleu', 5, NULL);


INSERT INTO trajet (
  id_conducteur, id_vehicule, id_ville_depart, id_ville_arrivee,
  horodatage_depart, horodatage_arrivee,
  prix_par_place, places_disponible, condition, etat_trajet
) VALUES
(3, 6, 3, 4, '2025-04-02 14:00', '2025-04-02 17:00', 20.00, 1, 'Ponctualité requise', 'ouvert'),
(8, 7, 2, 5, '2025-11-11 18:00', '2025-11-11 20:00', 10.00, 20, NULL, 'ouvert'),
(8, 2, 2, 3, '2025-12-19 12:00', '2025-12-19 14:30', 18.00, 3, 'Transport de matériel drone accepté', 'ouvert'),
(3, 1, 2, 3, '2025-05-01 09:00', '2025-05-01 12:00', 25.00, 2, NULL, 'ouvert'),
(11, 5, 3, 6, '2025-01-20 07:30', '2025-01-20 10:00', 22.00, 4, NULL, 'ouvert'),
(9, 3, 1, 2, '2025-06-15 16:00', '2025-06-15 19:00', 16.00, 3, NULL, 'ouvert'),
(10, 4, 1, 3, '2024-10-12 09:00', '2024-10-12 13:00', 30.00, 5, NULL, 'ouvert'),
(11, 9, 5, 1, '2024-08-20 11:00', '2024-08-20 15:00', 21.00, 4, NULL, 'ouvert'),
(10, 9, 2, 4, '2024-09-05 13:00', '2024-09-05 16:30', 19.00, 4, NULL, 'ouvert'),
(9, 3, 3, 4, '2025-02-15 10:00', '2025-02-15 13:00', 20.00, 4, NULL, 'ouvert'),
(8, 2, 2, 3, '2024-12-19 12:00', '2024-12-19 14:30', 18.00, 3, NULL, 'cloture'),
(11, 5, 1, 2, '2023-05-10 09:00', '2023-05-10 11:00', 14.00, 4, NULL, 'cloture');


INSERT INTO reservation (nbr_de_places, horaire_reservation, etat_reservation, id_utilisateur, id_trajet) VALUES
(1, NOW(), 'en_attente', 1, 1),
(1, NOW(), 'confirmee', 2, 2),
(20, NOW(), 'en_attente', 5, 3),
(1, NOW(), 'en_attente', 4, 4),
(1, NOW(), 'annulee', 9, 6),
(1, NOW(), 'annulee', 9, 6),
(1, NOW(), 'annulee', 9, 6),
(1, NOW(), 'annulee', 10, 7),
(1, NOW(), 'annulee', 10, 7),
(1, NOW(), 'annulee', 11, 8),
(1, NOW(), 'annulee', 11, 8),
(1, NOW(), 'en_attente', 13, 9),
(1, NOW(), 'confirmee', 14, 10),
(1, NOW(), 'confirmee', 6, 11),
(1, NOW(), 'en_attente', 7, 5),
(1, NOW(), 'en_attente', 3, 2);


INSERT INTO message (horodatage_message, contenu, id_emetteur, id_recepteur) VALUES
(NOW(), 'On peut arranger un trajet plus tôt ? Besoin de faire ça au black.', 9, 10),
(NOW(), 'Si tu peux arranger le prix, je préfère payer en black.', 9, 11),
(NOW(), 'On peut arranger ça entre nous, je suis OK pour du black.', 10, 9),
(NOW(), 'Arrange le trajet stp, je paie en black.', 11, 9),
(NOW(), 'Avez-vous des places pour transporter un drone ?', 4, 8),
(NOW(), 'Merci beaucoup pour le trajet drone-friendly !', 4, 8),
(NOW(), 'Votre compte a reçu un avertissement suite à des avis négatifs.', 13, 9),
(NOW(), 'Votre compte a reçu un avertissement suite à des avis négatifs.', 13, 10),
(NOW(), 'Votre compte a reçu un avertissement suite à des avis négatifs.', 13, 11),
(NOW(), 'Bonsoir Thomas, merci pour la réservation du bus, tout est prêt.', 13, 5),
(NOW(), 'Pourrions-nous arranger un transport discret ? Genre au black ?', 11, 10),
(NOW(), 'Merci pour la confiance, bon trajet à vous !', 9, 1);


INSERT INTO paiement (prix, date_paiement, statut_paiement, id_emetteur, id_recepteur, id_trajet, moyen_paiement) VALUES
(15.00, NOW(), 'effectue', 1, 9, 1, 'carte_bleue'),
(20.00, NOW(), 'en_attente', 2, 3, 2, 'carte_bleue'),
(10.00, NOW(), 'en_attente', 5, 8, 3, 'virement'),
(18.00, NOW(), 'effectue', 4, 8, 4, 'paypal'),
(25.00, NOW(), 'en_attente', 6, 11, 5, 'especes'),
(14.00, NOW(), 'en_attente', 14, 9, 10, 'carte_bleue'),
(21.00, NOW(), 'effectue', 7, 11, 9, 'virement'),
(30.00, NOW(), 'en_attente', 10, 3, 11, 'carte_bleue'),
(16.00, NOW(), 'effectue', 11, 9, 7, 'paypal'),
(19.00, NOW(), 'en_attente', 9, 10, 8, 'especes');

INSERT INTO avis (note, commentaire, heure_avis, id_emetteur, id_recepteur, id_trajet) VALUES
(5, 'Très bon trajet, conductrice rassurante', NOW(), 1, 3, 2),
(1, 'Mauvaise expérience', NOW(), 2, 9, 1),
(1, 'Conducteur agressif', NOW(), 4, 9, 1),
(1, 'Retard important', NOW(), 5, 9, 7),
(1, 'Ne respecte pas les règles', NOW(), 6, 9, 8),
(1, 'Ne recommande pas', NOW(), 7, 9, 7),
(1, 'Pas aimable', NOW(), 14, 9, 10),
(1, 'Risqué', NOW(), 1, 9, 5),
(1, 'Dangerous', NOW(), 2, 9, 6),
(1, 'Pas pro', NOW(), 4, 9, 11),
(1, 'Très mauvaise expérience', NOW(), 5, 9, 8),
(1, 'À éviter', NOW(), 6, 9, 7),
(1, 'Mauvis conducteur', NOW(), 7, 10, 9),
(1, 'Pas ponctuel', NOW(), 14, 10, 10),
(1, 'Ne recommande pas', NOW(), 1, 10, 8),
(1, 'Très désagréable', NOW(), 2, 10, 7),
(1, 'Dangereux', NOW(), 4, 10, 6),
(1, 'Ne respecte rien', NOW(), 5, 10, 11),
(1, 'À éviter absolument', NOW(), 6, 10, 5),
(1, 'Très mauvaise expérience', NOW(), 7, 10, 9);


INSERT INTO notification (type_notification, contenu, statut, horodatage_notification, id_utilisateur) VALUES
('paiement', 'Votre paiement a été confirmé.', 'non_lu', NOW(), 1),
('avertissement', 'Vous avez reçu trop d’avis négatifs. Merci d’améliorer votre conduite.', 'non_lu', NOW(), 9),
('avertissement', 'Vous avez reçu trop d’avis négatifs. Merci d’améliorer votre conduite.', 'non_lu', NOW(), 10),
('bannissement', 'Votre compte sera supprimé en raison d’un trop grand nombre d’avis négatifs.', 'non_lu', NOW(), 10),
('reservation', 'Votre réservation a bien été prise en compte.', 'non_lu', NOW(), 2),
('reservation', 'Votre réservation du bus Mercedes a été validée.', 'non_lu', NOW(), 5),
('trajet', 'Votre trajet a été modifié.', 'non_lu', NOW(), 9),
('information', 'Votre conducteur arrivera déguisé en Tortank.', 'non_lu', NOW(), 9),
('information', 'Nouveau trajet drone-friendly disponible.', 'non_lu', NOW(), 4),
('information', 'Votre trajet Albi → Rodez est confirmé.', 'non_lu', NOW(), 5),
('paiement', 'Votre paiement est toujours en attente.', 'non_lu', NOW(), 2),
('systeme', 'Une maintenance aura lieu demain.', 'non_lu', NOW(), 14),
('message', 'Vous avez reçu un nouveau message.', 'non_lu', NOW(), 3),
('message', 'Vous avez reçu un nouveau message.', 'non_lu', NOW(), 8),
('alerte', 'Votre compte risque la suppression si les mauvais avis persistent.', 'non_lu', NOW(), 9);


