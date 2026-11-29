-- La requete Cypher n. 3 ecrite en PostgreSQL, pour la justification.
-- 1 niveau = conteneur -> mission commune -> autre conteneur (= 2 sauts dans Neo4j).
WITH RECURSIVE chaine (id_conteneur, profondeur, chemin) AS (
  SELECT c.id_conteneur, 0, ARRAY[c.id_conteneur]
  FROM conteneur c WHERE c.code_iso = 'MARU0000001'
  UNION ALL
  SELECT cm2.id_conteneur, ch.profondeur + 1, ch.chemin || cm2.id_conteneur
  FROM chaine ch
  JOIN conteneur_mission cm1 ON cm1.id_conteneur = ch.id_conteneur
  JOIN conteneur_mission cm2 ON cm2.id_mission = cm1.id_mission
  WHERE cm2.id_conteneur <> ALL (ch.chemin)   -- cycles geres a la main
    AND ch.profondeur < 3                      -- profondeur fixee a la main
)
SELECT ch.profondeur, ch.chemin
FROM chaine ch JOIN conteneur x USING (id_conteneur)
WHERE x.code_iso = 'DZCU0000039'
ORDER BY ch.profondeur LIMIT 1;