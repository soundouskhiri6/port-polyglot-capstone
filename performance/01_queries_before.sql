-- Q1: Missions departing port 1 with status 'terminee' ordered by departure date
EXPLAIN (ANALYZE, BUFFERS)
SELECT id_mission, id_vehicule, id_port_arrivee, date_depart, statut
FROM mission
WHERE id_port_depart = 1
  AND statut = 'terminee'
  AND date_depart >= TIMESTAMPTZ '2025-01-01 00:00:00+00'
ORDER BY date_depart DESC;

-- Q2: Containers assigned to mission 10 with owner details
EXPLAIN (ANALYZE, BUFFERS)
SELECT cm.id_mission, cm.position_bord, cm.poids_verifie_kg, c.code_iso, c.statut, p.id_proprietaire
FROM conteneur_mission cm
JOIN conteneur c ON c.id_conteneur = cm.id_conteneur
JOIN proprietaire p ON p.id_proprietaire = c.id_proprietaire
WHERE cm.id_mission = 10;

-- Q3: Refrigerated containers currently 'au_port' above a weight threshold
EXPLAIN (ANALYZE, BUFFERS)
SELECT id_conteneur, code_iso, temp_cible, poids_actuel_kg, poids_max_kg
FROM conteneur
WHERE statut = 'au_port'
  AND is_frigorifique = true
  AND poids_actuel_kg >= 500;