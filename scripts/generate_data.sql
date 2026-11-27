BEGIN;

INSERT INTO port (nom, ville, pays, capacite_max, latitude, longitude)
VALUES
    ('Djen Djen', 'Jijel', 'Algerie', 12000, 36.8210, 5.9000),
    ('Port de Skikda', 'Skikda', 'Algerie', 9000, 36.8840, 6.9120),
    ('Port d''Alger', 'Alger', 'Algerie', 15000, 36.7740, 3.0580),
    ('Port de Bejaia', 'Bejaia', 'Algerie', 8000, 36.7500, 5.0830),
    ('Port d''Oran', 'Oran', 'Algerie', 10000, 35.7130, -0.6500)
ON CONFLICT (nom, ville) DO NOTHING;

INSERT INTO capitaine (nom, prenom, numero_licence, annees_experience)
VALUES
    ('Bensaid', 'Karim', 'CAP-DZ-001', 18),
    ('Mansouri', 'Nadia', 'CAP-DZ-002', 12),
    ('Khelifi', 'Amine', 'CAP-DZ-003', 9)
ON CONFLICT (numero_licence) DO NOTHING;

INSERT INTO proprietaire (nom_compagnie, pays, code_compagnie)
VALUES
    ('Atlas Reefer Logistics', 'Algerie', 'ATL01'),
    ('Mediterranee Fret', 'Algerie', 'MED02'),
    ('North Star Shipping', 'Malte', 'NSS03')
ON CONFLICT (code_compagnie) DO NOTHING;

INSERT INTO vehicule_transport (nom, immatriculation, capacite_transport_kg, id_capitaine)
SELECT v.nom, v.immatriculation, v.capacite_transport_kg, c.id_capitaine
FROM (VALUES
    ('Djazair Express', 'IMO-9000001', 420000.00, 'CAP-DZ-001'),
    ('Skikda Carrier', 'IMO-9000002', 310000.00, 'CAP-DZ-002'),
    ('Bejaia Trader', 'IMO-9000003', 280000.00, 'CAP-DZ-003')
) AS v(nom, immatriculation, capacite_transport_kg, numero_licence)
JOIN capitaine c ON c.numero_licence = v.numero_licence
ON CONFLICT (immatriculation) DO NOTHING;

INSERT INTO conteneur (
    code_iso, id_proprietaire, is_reefer, capacite_kg,
    poids_actuel_kg, temperature_cible_c
)
SELECT c.code_iso, p.id_proprietaire, c.is_reefer, c.capacite_kg,
       c.poids_actuel_kg, c.temperature_cible_c
FROM (VALUES
    ('ABCU0000001', 'ATL01', TRUE, 28000.00, 19400.00, -18.00),
    ('ABCU0000002', 'ATL01', TRUE, 28000.00, 22100.00, -18.00),
    ('MEDU0000003', 'MED02', FALSE, 30000.00, 12600.00, NULL),
    ('MEDU0000004', 'MED02', TRUE, 28000.00, 17800.00, -4.00),
    ('NSSU0000005', 'NSS03', FALSE, 30000.00, 24200.00, NULL),
    ('NSSU0000006', 'NSS03', TRUE, 28000.00, 16000.00, -18.00),
    ('ABCU0000007', 'ATL01', FALSE, 30000.00, 8100.00, NULL),
    ('MEDU0000008', 'MED02', TRUE, 28000.00, 20500.00, -18.00)
) AS c(code_iso, code_compagnie, is_reefer, capacite_kg, poids_actuel_kg, temperature_cible_c)
JOIN proprietaire p ON p.code_compagnie = c.code_compagnie
ON CONFLICT (code_iso) DO NOTHING;

INSERT INTO mission (
    code_mission, id_vehicule, id_port_depart, id_port_arrivee,
    date_depart, date_arrivee, statut
)
SELECT m.code_mission, v.id_vehicule, p_depart.id_port, p_arrivee.id_port,
       m.date_depart, m.date_arrivee, 'terminee'
FROM (VALUES
    ('MIS-2026-001', 'IMO-9000001', 'Djen Djen', 'Jijel', 'Port de Skikda', 'Skikda',
     TIMESTAMPTZ '2026-06-02 08:00:00+01', TIMESTAMPTZ '2026-06-02 15:00:00+01'),
    ('MIS-2026-002', 'IMO-9000002', 'Port de Skikda', 'Skikda', 'Port de Bejaia', 'Bejaia',
     TIMESTAMPTZ '2026-06-05 07:30:00+01', TIMESTAMPTZ '2026-06-05 18:00:00+01'),
    ('MIS-2026-003', 'IMO-9000003', 'Port de Bejaia', 'Bejaia', 'Port d''Alger', 'Alger',
     TIMESTAMPTZ '2026-06-09 06:00:00+01', TIMESTAMPTZ '2026-06-09 17:00:00+01'),
    ('MIS-2026-004', 'IMO-9000001', 'Port d''Alger', 'Alger', 'Port d''Oran', 'Oran',
     TIMESTAMPTZ '2026-06-13 09:00:00+01', TIMESTAMPTZ '2026-06-14 08:00:00+01'),
    ('MIS-2026-005', 'IMO-9000002', 'Port d''Oran', 'Oran', 'Djen Djen', 'Jijel',
     TIMESTAMPTZ '2026-06-17 10:00:00+01', TIMESTAMPTZ '2026-06-18 15:00:00+01')
) AS m(code_mission, immatriculation, port_depart, ville_depart, port_arrivee, ville_arrivee,
       date_depart, date_arrivee)
JOIN vehicule_transport v ON v.immatriculation = m.immatriculation
JOIN port p_depart ON p_depart.nom = m.port_depart AND p_depart.ville = m.ville_depart
JOIN port p_arrivee ON p_arrivee.nom = m.port_arrivee AND p_arrivee.ville = m.ville_arrivee
ON CONFLICT (code_mission) DO NOTHING;

INSERT INTO mission_conteneur (id_mission, id_conteneur)
SELECT m.id_mission, c.id_conteneur
FROM (VALUES
    ('MIS-2026-001', 'ABCU0000001'),
    ('MIS-2026-001', 'MEDU0000003'),
    ('MIS-2026-002', 'ABCU0000001'),
    ('MIS-2026-002', 'MEDU0000004'),
    ('MIS-2026-003', 'MEDU0000004'),
    ('MIS-2026-003', 'NSSU0000005'),
    ('MIS-2026-004', 'ABCU0000002'),
    ('MIS-2026-004', 'NSSU0000006'),
    ('MIS-2026-005', 'ABCU0000001'),
    ('MIS-2026-005', 'MEDU0000008')
) AS links(code_mission, code_iso)
JOIN mission m ON m.code_mission = links.code_mission
JOIN conteneur c ON c.code_iso = links.code_iso
ON CONFLICT (id_mission, id_conteneur) DO NOTHING;

COMMIT;
