// Les codes sont donnes par WITH : le fichier marche dans cypher-shell ET dans Neo4j Browser.

// 1. Itineraire chronologique d'un conteneur
WITH 'MARU0000001' AS code
MATCH (c:Conteneur {code_iso: code})-[v:A_VISITE]->(p:Port)
RETURN p.nom, v.date_visite ORDER BY v.date_visite;

// 2. Conteneurs ayant visite les memes ports qu'un suspect
WITH 'MARU0000001' AS code
MATCH (s:Conteneur {code_iso: code})-[:A_VISITE]->(p:Port)<-[:A_VISITE]-(c:Conteneur)
WHERE c <> s
RETURN c.code_iso, count(DISTINCT p) AS ports_communs
ORDER BY ports_communs DESC, c.code_iso LIMIT 20;

// 3. Traversee : chaine de contacts entre deux conteneurs
WITH 'MARU0000001' AS code_a, 'DZCU0000039' AS code_b
MATCH (a:Conteneur {code_iso: code_a}), (b:Conteneur {code_iso: code_b})
MATCH chemin = shortestPath((a)-[:A_TRANSPORTE*..8]-(b))
RETURN [n IN nodes(chemin) | coalesce(n.code_iso, 'Mission ' + toString(n.id_mission))] AS chaine,
       length(chemin) AS sauts;

// 4. Agregation : ports les plus frequentes par les reefers
MATCH (c:Conteneur {is_frigorifique: true})-[:A_VISITE]->(p:Port)
RETURN p.nom, count(*) AS visites, count(DISTINCT c) AS conteneurs
ORDER BY visites DESC;

// 5. Qui a transporte le conteneur, et sur quel navire ?
WITH 'MARU0000001' AS code
MATCH (c:Conteneur {code_iso: code})<-[:A_TRANSPORTE]-(m:Mission)-[:A_UTILISE]->(n:Navire),
      (c)-[:APPARTIENT_A]->(o:Proprietaire)
RETURN m.id_mission, n.nom, o.nom_compagnie ORDER BY m.id_mission;

// 6. Douane : conteneurs passes par un port sous surveillance, et leurs contacts directs
MATCH (c:Conteneur)-[:A_VISITE]->(p:Port {sous_surveillance: true})
WITH c, collect(DISTINCT p.nom) AS ports_surveilles
OPTIONAL MATCH (c)<-[:A_TRANSPORTE]-(:Mission)-[:A_TRANSPORTE]->(autre:Conteneur)
WHERE autre <> c
RETURN c.code_iso, ports_surveilles, count(DISTINCT autre) AS contacts_directs
ORDER BY contacts_directs DESC, c.code_iso LIMIT 20;

// 7. Meme itineraire (meme suite de ports, dans le meme ordre) qu'un conteneur
WITH 'MARU0000001' AS code
MATCH (s:Conteneur {code_iso: code})-[v:A_VISITE]->(p:Port)
WITH s, p ORDER BY v.date_visite
WITH s, reduce(t = '', id IN collect(p.id_port) | t + '>' + toString(id)) + '>' AS itin_s
MATCH (c:Conteneur)-[v:A_VISITE]->(p:Port)
WHERE c <> s
WITH itin_s, c, p ORDER BY v.date_visite
WITH itin_s, c, collect(p.nom) AS ports,
     reduce(t = '', id IN collect(p.id_port) | t + '>' + toString(id)) + '>' AS itin_c
WHERE itin_c CONTAINS itin_s
RETURN c.code_iso, ports ORDER BY c.code_iso LIMIT 20;