LOAD CSV WITH HEADERS FROM 'file:///ports.csv' AS row
MERGE (p:Port {id_port: toInteger(row.id_port)})
SET p.nom = row.nom,
    p.ville = row.ville,
    p.pays = row.pays,
    p.capacite_max = toInteger(row.capacite_max),
    p.latitude = CASE WHEN row.latitude = '' THEN null ELSE toFloat(row.latitude) END,
    p.longitude = CASE WHEN row.longitude = '' THEN null ELSE toFloat(row.longitude) END;

LOAD CSV WITH HEADERS FROM 'file:///capitaines.csv' AS row
MERGE (c:Capitaine {id_capitaine: toInteger(row.id_capitaine)})
SET c.nom = row.nom,
    c.prenom = row.prenom,
    c.numero_licence = row.numero_licence,
    c.annees_experience = toInteger(row.annees_experience);

LOAD CSV WITH HEADERS FROM 'file:///proprietaires.csv' AS row
MERGE (p:Proprietaire {id_proprietaire: toInteger(row.id_proprietaire)})
SET p.nom_compagnie = row.nom_compagnie,
    p.pays = row.pays,
    p.code_compagnie = row.code_compagnie;

LOAD CSV WITH HEADERS FROM 'file:///navires.csv' AS row
MERGE (n:Navire {id_vehicule: toInteger(row.id_vehicule)})
SET n.nom = row.nom,
    n.immatriculation = row.immatriculation,
    n.capacite_transport_kg = toFloat(row.capacite_transport_kg)
WITH n, toInteger(row.id_capitaine) AS id_capitaine
MATCH (c:Capitaine {id_capitaine: id_capitaine})
MERGE (n)-[:COMMANDE_PAR]->(c);

LOAD CSV WITH HEADERS FROM 'file:///conteneurs.csv' AS row
MERGE (c:Conteneur {id_conteneur: toInteger(row.id_conteneur)})
SET c.code_iso = row.code_iso,
    c.is_reefer = toBoolean(row.is_reefer),
    c.capacite_kg = toFloat(row.capacite_kg),
    c.poids_actuel_kg = toFloat(row.poids_actuel_kg),
    c.temperature_cible_c = CASE WHEN row.temperature_cible_c = '' THEN null ELSE toFloat(row.temperature_cible_c) END
WITH c, toInteger(row.id_proprietaire) AS id_proprietaire
MATCH (p:Proprietaire {id_proprietaire: id_proprietaire})
MERGE (c)-[:APPARTIENT_A]->(p);

LOAD CSV WITH HEADERS FROM 'file:///missions.csv' AS row
MERGE (m:Mission {id_mission: toInteger(row.id_mission)})
SET m.code_mission = row.code_mission,
    m.date_depart = datetime(row.date_depart_utc),
    m.date_arrivee = CASE WHEN row.date_arrivee_utc = '' THEN null ELSE datetime(row.date_arrivee_utc) END,
    m.statut = row.statut
WITH m, toInteger(row.id_vehicule) AS id_vehicule,
     toInteger(row.id_port_depart) AS id_port_depart,
     toInteger(row.id_port_arrivee) AS id_port_arrivee
MATCH (n:Navire {id_vehicule: id_vehicule})
MATCH (depart:Port {id_port: id_port_depart})
MATCH (arrivee:Port {id_port: id_port_arrivee})
MERGE (m)-[:A_UTILISE]->(n)
MERGE (m)-[:A_PART_DE]->(depart)
MERGE (m)-[:A_ARRIVEE_A]->(arrivee);

LOAD CSV WITH HEADERS FROM 'file:///mission_conteneurs.csv' AS row
MATCH (m:Mission {id_mission: toInteger(row.id_mission)})
MATCH (c:Conteneur {id_conteneur: toInteger(row.id_conteneur)})
MERGE (c)-[:TRANSPORTE]->(m);

MATCH (c:Conteneur)-[:TRANSPORTE]->(m:Mission)-[:A_PART_DE|A_ARRIVEE_A]->(p:Port)
MERGE (c)-[:A_VISITE]->(p);
