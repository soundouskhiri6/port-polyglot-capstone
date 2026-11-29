-- Demonstration du composant A. Les ERROR annoncees sont VOULUES.
-- Chaque bloc est annule (ROLLBACK) : les donnees ne changent pas.
\set VERBOSITY terse
\echo '== Volumes =='
SELECT (SELECT count(*) FROM conteneur) AS conteneurs, (SELECT count(*) FROM mission) AS missions,
       (SELECT count(*) FROM conteneur_mission) AS chargements,
       (SELECT count(*) FROM reservation_quai) AS reservations;

\echo '== CHECK : reefer sans temperature (ERROR attendue) =='
INSERT INTO conteneur (code_iso,id_proprietaire,is_frigorifique,dimensions,poids_max_kg)
VALUES ('TEST0000001',1,true,ROW(6,2,2),1000);

\echo '== Trigger : navire inexistant (ERROR attendue) =='
INSERT INTO mission (id_vehicule,id_capitaine,id_port_depart,id_port_arrivee,date_depart,date_arrivee_prevue)
VALUES (9999,1,1,2,'2027-02-01','2027-02-02');

\echo '== Heritage =='
SELECT tableoid::regclass AS type_navire, count(*) FROM vehicule_transport GROUP BY 1 ORDER BY 1;

\echo '== Fonctions =='
SELECT quai_disponible(1,'2027-01-01','2027-01-02') AS libre, total_frais_mission(1) AS frais_mission_1;

\echo '== Procedure : la 2e reservation echoue (ERROR attendue) =='
BEGIN;
CALL reserver_quai(1,1,'2027-01-01','2027-01-02');
CALL reserver_quai(1,2,'2027-01-01','2027-01-02');
ROLLBACK;

\echo '== Vue et vue materialisee =='
SELECT * FROM v_manifeste WHERE id_mission = 1 ORDER BY code_iso LIMIT 5;
SELECT * FROM mv_frais_par_port ORDER BY total_dzd DESC LIMIT 5;

\echo '== RLS : chaque armateur ne voit que ses conteneurs =='
SET ROLE armateur_atlas;
SELECT current_user, count(*), min(id_proprietaire), max(id_proprietaire) FROM conteneur;
SET ROLE armateur_tassili;
SELECT current_user, count(*), min(id_proprietaire), max(id_proprietaire) FROM conteneur;
RESET ROLE;

\echo '== agent_douane : INSERT permis, UPDATE refuse (ERROR attendue) =='
BEGIN;
SET LOCAL ROLE agent_douane;
INSERT INTO inspection_douane (id_conteneur,id_port,resultat) VALUES (1,3,'conforme')
RETURNING agent, resultat;
UPDATE conteneur SET poids_actuel_kg = 1 WHERE id_conteneur = 1;
ROLLBACK;

\echo '== logisticien : peut reserver, ne peut pas supprimer (ERROR attendue) =='
BEGIN;
SET LOCAL ROLE logisticien;
CALL reserver_quai(1,1,'2027-03-01','2027-03-02');
DELETE FROM reservation_quai;
ROLLBACK;

\echo '== REVOKE puis GRANT (ERROR attendue) =='
BEGIN;
REVOKE INSERT ON inspection_douane FROM agent_douane;
SET LOCAL ROLE agent_douane;
INSERT INTO inspection_douane (id_conteneur,id_port,resultat) VALUES (1,3,'conforme');
ROLLBACK;
SELECT has_table_privilege('agent_douane','inspection_douane','INSERT') AS droit_rendu;

\echo '== admin_port peut ajouter un navire =='
BEGIN;
SET LOCAL ROLE admin_port;
INSERT INTO petrolier (nom,immatriculation,capacite_tonnes,annee_construction,pavillon,double_coque)
VALUES ('Test','TEST-1',100,2000,'DZ',true) RETURNING id_vehicule;
ROLLBACK;

\echo '== agent_douane ne peut pas reserver un quai (ERROR attendue : EXECUTE retire) =='
BEGIN;
SET LOCAL ROLE agent_douane;
CALL reserver_quai(1,1,'2027-04-01','2027-04-02');
ROLLBACK;

\echo '== Statuts des missions et des conteneurs =='
SELECT statut, count(*) FROM mission GROUP BY 1 ORDER BY 1;
SELECT statut, count(*) FROM conteneur GROUP BY 1 ORDER BY 1;