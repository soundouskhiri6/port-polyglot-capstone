// Conteneurs reefer et température cible.
MATCH (c:Conteneur {is_reefer: true})-[:APPARTIENT_A]->(p:Proprietaire)
RETURN c.code_iso AS conteneur, c.temperature_cible_c AS temperature_cible, p.nom_compagnie AS proprietaire
ORDER BY conteneur;

// Historique des ports visités par un conteneur.
MATCH (c:Conteneur {code_iso: 'ABCU0000001'})-[:TRANSPORTE]->(m:Mission)-[:A_PART_DE|A_ARRIVEE_A]->(p:Port)
RETURN DISTINCT c.code_iso AS conteneur, p.nom AS port
ORDER BY port;

// Conteneurs ayant visité au moins un même port.
MATCH (a:Conteneur)-[:A_VISITE]->(p:Port)<-[:A_VISITE]-(b:Conteneur)
WHERE a.id_conteneur < b.id_conteneur
RETURN a.code_iso AS conteneur_1, b.code_iso AS conteneur_2, p.nom AS port
ORDER BY port, conteneur_1;

// Itinéraire, navire et capitaine d'une mission.
MATCH (m:Mission)-[:A_PART_DE]->(depart:Port),
      (m)-[:A_ARRIVEE_A]->(arrivee:Port),
      (m)-[:A_UTILISE]->(n:Navire)-[:COMMANDE_PAR]->(c:Capitaine)
RETURN m.code_mission AS mission, depart.nom AS depart, arrivee.nom AS arrivee,
       n.nom AS navire, c.prenom + ' ' + c.nom AS capitaine
ORDER BY mission;

// Nombre de missions par navire.
MATCH (m:Mission)-[:A_UTILISE]->(n:Navire)
RETURN n.nom AS navire, count(m) AS nombre_missions
ORDER BY nombre_missions DESC, navire;
