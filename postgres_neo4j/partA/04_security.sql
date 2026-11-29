-- Les roles appartiennent au serveur (pas a une base) : creation seulement s'ils manquent
DO $$
DECLARE r text;
BEGIN
  FOREACH r IN ARRAY ARRAY['admin_port','agent_douane','logisticien','armateur',
                           'armateur_atlas','armateur_tassili'] LOOP
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = r) THEN
      EXECUTE format('CREATE ROLE %I NOLOGIN', r);
    END IF;
  END LOOP;
END $$;
ALTER ROLE admin_port CREATEROLE;
-- Deux comptes de demonstration, un par compagnie (testes avec SET ROLE)
GRANT armateur TO armateur_atlas, armateur_tassili;

GRANT SELECT ON ALL TABLES IN SCHEMA public TO agent_douane, logisticien;
GRANT INSERT ON inspection_douane TO agent_douane;
GRANT INSERT, UPDATE ON mission, reservation_quai, conteneur_mission TO logisticien;
GRANT UPDATE (statut) ON conteneur TO logisticien;
GRANT UPDATE (id_quai) ON quai TO logisticien;      -- necessaire pour FOR UPDATE
GRANT USAGE ON ALL SEQUENCES IN SCHEMA public TO logisticien, agent_douane;
GRANT ALL ON ALL TABLES IN SCHEMA public TO admin_port;
GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO admin_port;  -- sinon pas d'INSERT de navire
GRANT CREATE ON SCHEMA public TO admin_port;
GRANT SELECT ON conteneur, proprietaire TO armateur;
GRANT SELECT ON v_manifeste, mv_frais_par_port TO agent_douane, logisticien, admin_port;

ALTER TABLE conteneur ENABLE ROW LEVEL SECURITY;

CREATE POLICY p_interne ON conteneur
  TO admin_port, agent_douane, logisticien
  USING (true) WITH CHECK (true);

CREATE POLICY p_armateur ON conteneur FOR SELECT TO armateur
  USING (id_proprietaire IN
         (SELECT id_proprietaire FROM proprietaire WHERE role_bd = current_user));

-- Moindre privilege : on retire les droits par defaut donnes a PUBLIC
REVOKE CREATE ON SCHEMA public FROM PUBLIC;
REVOKE ALL ON ALL TABLES IN SCHEMA public FROM PUBLIC;
REVOKE EXECUTE ON FUNCTION quai_disponible(int, timestamptz, timestamptz),
                           total_frais_mission(int) FROM PUBLIC;
REVOKE EXECUTE ON PROCEDURE reserver_quai(int, int, timestamptz, timestamptz) FROM PUBLIC;
-- Seuls ceux qui en ont besoin executent les fonctions ; agent_douane ne reserve pas
GRANT EXECUTE ON FUNCTION quai_disponible(int, timestamptz, timestamptz),
                          total_frais_mission(int) TO admin_port, agent_douane, logisticien;
GRANT EXECUTE ON PROCEDURE reserver_quai(int, int, timestamptz, timestamptz) TO admin_port, logisticien;
-- Explicite : le logisticien ne supprime jamais (audit), le douanier ne modifie rien
REVOKE DELETE, TRUNCATE ON ALL TABLES IN SCHEMA public FROM logisticien;
REVOKE UPDATE, DELETE, TRUNCATE ON ALL TABLES IN SCHEMA public FROM agent_douane;