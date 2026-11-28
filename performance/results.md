# Part C — Performance Tuning & Index Analysis (`port_capstone`)

## 1. Dataset Context

Measured on PostgreSQL (`port_capstone`) with approximate live row counts:

- `conteneur_mission`: ~7,998 rows
- `conteneur`: ~2,000 rows
- `frais_portuaire`: ~2,000 rows
- `mission`: ~1,000 rows
- `reservation_quai`: ~1,000 rows

## 2. Indexes Created (`performance/02_indexes.sql`)

- `idx_mission_depart_statut_date` on `mission (id_port_depart, statut, date_depart DESC)`
- `idx_conteneur_mission_id_mission` on `conteneur_mission (id_mission)`
- `idx_conteneur_id_proprietaire` on `conteneur (id_proprietaire)`
- `idx_conteneur_frigo_au_port_poids` on `conteneur (poids_actuel_kg) WHERE statut = 'au_port' AND is_frigorifique = true`

## 3. Before vs. After Comparison (`EXPLAIN (ANALYZE, BUFFERS)`)

| Query                               | Before Plan & Cost                                                                | Before Exec Time | After Plan & Cost                                                                                          | After Exec Time | Buffer / Plan Notes                                                                                                                                                           |
| :---------------------------------- | :-------------------------------------------------------------------------------- | :--------------- | :--------------------------------------------------------------------------------------------------------- | :-------------- | :---------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Q1** (`mission` filter + sort)    | `Seq Scan` + `Sort` (cost `31.87..32.06`)                                         | `2.713 ms`       | `Bitmap Index Scan` (`idx_mission_depart_statut_date`) + `Bitmap Heap Scan` + `Sort` (cost `20.95..21.14`) | `8.765 ms`      | Lower cost (`32.06` -> `21.14`), 924 non-matching rows skipped via index bitmap; slight cold-cache `read=2` overhead on small table.                                          |
| **Q2** (`conteneur_mission` join)   | `Nested Loop` with `Index Scan` on `conteneur_mission_pkey` (cost `0.70..232.25`) | `4.013 ms`       | `Nested Loop` with `Bitmap Index Scan` (`idx_conteneur_mission_id_mission`) (cost `4.76..88.26`)           | `1.647 ms`      | Estimated cost dropped ~62% (`232.25` -> `88.26`), execution time improved (~2.4x faster), and `conteneur_mission` buffer hits dropped from `27` to `3` (`hit=1, read=2`).    |
| **Q3** (`conteneur` frigo + weight) | `Seq Scan` on `conteneur` (cost `0.00..65.00`)                                    | `3.413 ms`       | `Bitmap Index Scan` (`idx_conteneur_frigo_au_port_poids`) + `Bitmap Heap Scan` (cost `19.38..60.40`)       | `13.866 ms`     | Uses partial index on matching rows (401 rows); on ~2,000 rows with cold buffer reads (`read=3`), sequential scan can still be faster in wall time than bitmap heap overhead. |

## 4. Trade-offs & Takeaways

- **Read vs. Write Trade-off:** Indexes speed up selective lookups and joins (`Q2` cost and time improved), while adding overhead on `INSERT`, `UPDATE`, and `DELETE` statements because PostgreSQL must maintain every affected index entry.
- **Storage Trade-off:** Each B-tree or partial index consumes additional disk space and shared buffer cache pages.
- **Table Size & Cache Effect:** On small tables (a few thousand rows), PostgreSQL's planner may favor or barely beat a `Seq Scan`—especially right after creating new indexes when index pages are not yet warm in `shared_buffers` (`shared read` > 0). Benefits become much more pronounced as row counts grow into hundreds of thousands or millions.
