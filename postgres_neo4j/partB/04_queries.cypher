:param code => 'MARU0000001'
:param a => 'MARU0000001'
:param b => 'DZCU0000039'

// 1. Itineraire chronologique d'un conteneur
MATCH (c:Conteneur {code_iso: $code})-[v:A_VISITE]->(p:Port)
RETURN p.nom, v.date_visite ORDER BY v.date_visite;

// 2. Conteneurs ayant visite les memes ports qu'un suspect
MATCH (s:Conteneur {code_iso: $code})-[:A_VISITE]->(p:Port)<-[:A_VISITE]-(c:Conteneur)
WHERE c <> s
RETURN c.code_iso, count(DISTINCT p) AS ports_communs
ORDER BY ports_communs DESC, c.code_iso LIMIT 20;

// 3. Traversee : chaine de contacts entre deux conteneurs ($a different de $b)
MATCH (a:Conteneur {code_iso: $a}), (b:Conteneur {code_iso: $b})
MATCH chemin = shortestPath((a)-[:A_TRANSPORTE*..8]-(b))
RETURN [n IN nodes(chemin) | coalesce(n.code_iso, 'Mission ' + toString(n.id_mission))] AS chaine,
       length(chemin) AS sauts;

// 4. Agregation : ports les plus frequentes par les reefers
MATCH (c:Conteneur {is_frigorifique: true})-[:A_VISITE]->(p:Port)
RETURN p.nom, count(*) AS visites, count(DISTINCT c) AS conteneurs
ORDER BY visites DESC;

// 5. Qui a transporte le conteneur, et sur quel navire ?
MATCH (c:Conteneur {code_iso: $code})<-[:A_TRANSPORTE]-(m:Mission)-[:A_UTILISE]->(n:Navire),
      (c)-[:APPARTIENT_A]->(o:Proprietaire)
RETURN m.id_mission, n.nom, o.nom_compagnie ORDER BY m.id_mission;
