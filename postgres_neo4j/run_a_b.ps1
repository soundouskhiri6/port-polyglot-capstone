# Builds component A (PostgreSQL) then component B (Neo4j).
# Run from the folder that contains docker-compose.yml:
#   powershell -ExecutionPolicy Bypass -File .\postgres_neo4j\run_a_b.ps1
$ErrorActionPreference = 'Stop'
Set-Location (Split-Path $PSScriptRoot -Parent)

function dc {
    docker compose --profile sql --profile graph @args
    if ($LASTEXITCODE -ne 0) { throw "Failed: docker compose $args" }
}
function Wait-Service($name, $cmd) {
    Write-Host "Waiting for $name..."
    foreach ($i in 1..60) {
        $ErrorActionPreference = 'Continue'
        docker compose --profile sql --profile graph exec -T $name sh -c $cmd *> $null
        $ok = ($LASTEXITCODE -eq 0)
        $ErrorActionPreference = 'Stop'
        if ($ok) { return }
        Start-Sleep -Seconds 3
    }
    throw "$name is not ready. Check: docker compose logs $name"
}

$psql = 'psql -q -v ON_ERROR_STOP=1 -U ${POSTGRES_USER:-postgres}'
$cy   = 'cypher-shell -u neo4j -p ${NEO4J_AUTH#*/} --fail-fast'

dc up -d
Wait-Service 'postgres' 'pg_isready -h localhost'
Wait-Service 'neo4j' "echo 'RETURN 1;' | $cy"

Write-Host '--- A: PostgreSQL'
dc exec -T postgres rm -rf /tmp/postgres_neo4j /tmp/neo4j_export
dc cp postgres_neo4j postgres:/tmp/postgres_neo4j
dc exec -T postgres sh -c "$psql -d postgres -f /tmp/postgres_neo4j/partA/00_database.sql"
foreach ($f in '01_schema','02_logic','03_views','04_security','05_seed') {
    Write-Host "    $f"
    dc exec -T postgres sh -c "$psql -d port_capstone -f /tmp/postgres_neo4j/partA/$f.sql"
}

Write-Host '--- B: export CSV'
dc exec -T postgres mkdir -p /tmp/neo4j_export
dc exec -T postgres sh -c "$psql -d port_capstone -f /tmp/postgres_neo4j/partB/01_export.sql"
if (Test-Path postgres_neo4j\csv) { Remove-Item -Recurse -Force postgres_neo4j\csv }
dc cp postgres:/tmp/neo4j_export postgres_neo4j/csv

Write-Host '--- B: load Neo4j'
dc exec -T neo4j rm -rf /tmp/partB /tmp/csv
dc cp postgres_neo4j/partB neo4j:/tmp/partB
dc cp postgres_neo4j/csv neo4j:/tmp/csv
dc exec -T neo4j sh -c 'd=/var/lib/neo4j/import; if [ -d /import ]; then d=/import; fi; cp /tmp/csv/*.csv $d/'
dc exec -T neo4j sh -c "$cy -f /tmp/partB/02_constraints.cypher"
dc exec -T neo4j sh -c "$cy -f /tmp/partB/03_load.cypher"

Write-Host '--- B: the five queries'
dc exec -T neo4j sh -c "$cy -f /tmp/partB/04_queries.cypher"
Write-Host 'DONE'
