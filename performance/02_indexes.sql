-- Q1: Composite B-tree index supporting filtering on port + status and ordering by departure date DESC
CREATE INDEX IF NOT EXISTS idx_mission_depart_statut_date
ON mission (id_port_depart, statut, date_depart DESC);

-- Q2: B-tree index on id_mission so lookups by mission do not depend on id_conteneur first
CREATE INDEX IF NOT EXISTS idx_conteneur_mission_id_mission
ON conteneur_mission (id_mission);

-- Q2/FK support: B-tree index on conteneur.id_proprietaire
CREATE INDEX IF NOT EXISTS idx_conteneur_id_proprietaire
ON conteneur (id_proprietaire);

-- Q3: Partial B-tree index for refrigerated containers currently at port
CREATE INDEX IF NOT EXISTS idx_conteneur_frigo_au_port_poids
ON conteneur (poids_actuel_kg)
WHERE statut = 'au_port' AND is_frigorifique = true;