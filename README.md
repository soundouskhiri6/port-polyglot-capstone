# port-polyglot-capstone
Advanced Databases capstone: port logistics and reefer containers (PostgreSQL + Neo4j)

# Port Logistics & Reefer Containers — Polyglot Persistence Capstone

**Course:** Advanced Databases (UEF11) · Université Constantine 2 · 2026/2027
**Team:** 3 members · **Stack:** PostgreSQL (object-relational core) + Neo4j (traceability graph) + EXPLAIN ANALYZE tuning · 

---

## 1. The idea in one paragraph

A seaport (think **Djen Djen**, **Skikda**, **Alger**) handles thousands of containers a day. **Reefer** containers carry frozen meat, medicines and fruit and must stay at their target temperature (e.g. −18 °C). Two very different workloads live in this system:

| Workload | Nature | Best engine |
|---|---|---|
| Ports, ships, captains, owners, containers, berth bookings, fees, customs inspections | Strong constraints, transactions, concurrency, security | **PostgreSQL** |
| "Where has this container been? Who carried it? Which other containers visited the same ports?" | Multi-hop relationship traversal | **Neo4j** |

PostgreSQL is the **backbone** (component A). Neo4j takes **one slice of the same domain** — the transit history (component B). We then **tune PostgreSQL** with indexes and measure it (component C).

> **One system, one domain.** The Neo4j graph is *derived from* the PostgreSQL data (export → CSV → `LOAD CSV`). We never invent a second dataset.

### Deliverables
- [ ] Code rebuilds cleanly from `docker compose down -v` → `up`, with a README
- Slides (10–15) · Oral defense with live demo
- [ ] Bonus: Citus distribution
### Final table list (11 tables + 3 child tables)

---

## 2. Tools to install (each member)

| Tool | Why | Notes |
|---|---|---|
| **Git** | version control | https://git-scm.com |
| **GitHub account** | shared repo | all 3 members |
| **Docker Desktop** | the standard course lab | Needs virtualization ON + WSL2 on Windows |
| **VS Code** | editor | extensions: *SQL*, *Docker*, *GitLens*, *Markdown Preview* |
| **DBeaver** or **pgAdmin** *(optional)* | visual SQL client | psql inside the container is enough |
| **Neo4j Browser** | runs inside the Neo4j container, nothing to install | usually http://localhost:7474 |
| **Python 3.11+** *(optional)* | only if you generate data with scripts / Faker | `pip install faker pandas` |
| **dbdiagram.io** or **draw.io** | ER diagram for the report | free, in the browser |
| **Word / Google Docs + PowerPoint / Canva** | report and slides | |


### 3 Everyone clones
```bash
git config --global user.name  "Your Name"
git config --global user.email "you@example.com"

git clone https://github.com/<owner>/port-polyglot-capstone.git
cd port-polyglot-capstone
```

### 3.2 Folder structure 
```
port-polyglot-capstone/
├── README.md
├── docker-compose.yml          # copy of the standard course lab (do NOT change versions)
├── .env.example                # passwords/ports (real .env is git-ignored)
├── .gitignore
├── postgres/
│   └── initdb/                 # runs ONLY on an empty volume, in filename order
│       ├── 01_schema.sql           # schemas, types, tables, constraints, inheritance
│       ├── 02_reference_seed.sql   # hand-written ports, owners, captains, ships
│       ├── 03_functions_triggers.sql
│       ├── 04_procedures.sql       # reserver_quai, etc.
│       ├── 05_views.sql            # views + materialized views
│       ├── 06_security.sql         # roles, GRANT/REVOKE, RLS
│       └── 07_volume_seed.sql      # generate_series data (component C data)
├── performance/
│   ├── 01_queries_before.sql
│   ├── 02_indexes.sql
│   ├── 03_queries_after.sql
│   └── results.md              # before/after table + trade-off
├── neo4j/
│   ├── export_from_postgres.sql    # \copy ... TO CSV
│   ├── 01_constraints.cypher
│   ├── 02_load.cypher              # LOAD CSV
│   ├── 03_queries.cypher           # the 5+ queries
│   └── JUSTIFICATION.md            # half-page
├── citus/                      # bonus
├── tests/
│   └── concurrency_demo.md     # the two-terminal booking demo, step by step
├── docs/
│   ├── er-diagram.png
│   ├── report/                 # report draft
│   └── slides/
└── scripts/
    ├── rebuild.sh              # down -v, up, wait, load graph
    └── rebuild.ps1             # same for Windows PowerShell
```


### 3.4 Daily Git workflow (everyone)
```bash
git checkout main && git pull                 # start fresh
git checkout -b feat/a-schema                 # one branch per task
# ... work ...
git add postgres/initdb/01_schema.sql
git commit -m "A: add port, quai, conteneur tables with constraints"
git push -u origin feat/a-schema
```:Mission)-[:A_UTILISE]->(n:Navire)
