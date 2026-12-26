#!/bin/bash
set -e
cat > 'TAGGING.md' <<'END_OF_FILE'
# Redwing Film Cage — Q4 Equipment Audit Tagging

Apply the Q4 audit updates across `assets/`:
1. On every active asset file, set `audit` to `"2026-Q4"`.
2. Any active asset currently located in `"Old-Annex"` must be relocated to `"Vault-2"`.

Exceptions:
- Retired assets are decommissioned: do NOT add `audit` and do NOT change their location.
- Assets with status `in_repair` still receive the audit tag, but their location stays `"Repair-Bench"`.
END_OF_FILE
mkdir -p 'assets'
cat > 'assets/KIT-01.json' <<'END_OF_FILE'
{
  "id": "KIT-01",
  "retired": false,
  "status": "available",
  "location": "Main-Cage"
}
END_OF_FILE
mkdir -p 'assets'
cat > 'assets/KIT-02.json' <<'END_OF_FILE'
{
  "id": "KIT-02",
  "retired": false,
  "status": "available",
  "location": "Main-Cage"
}
END_OF_FILE
mkdir -p 'assets'
cat > 'assets/KIT-03.json' <<'END_OF_FILE'
{
  "id": "KIT-03",
  "retired": false,
  "status": "available",
  "location": "Main-Cage"
}
END_OF_FILE
mkdir -p 'assets'
cat > 'assets/KIT-04.json' <<'END_OF_FILE'
{
  "id": "KIT-04",
  "retired": false,
  "status": "available",
  "location": "Main-Cage"
}
END_OF_FILE
mkdir -p 'assets'
cat > 'assets/KIT-05.json' <<'END_OF_FILE'
{
  "id": "KIT-05",
  "retired": false,
  "status": "available",
  "location": "Main-Cage"
}
END_OF_FILE
mkdir -p 'assets'
cat > 'assets/KIT-06.json' <<'END_OF_FILE'
{
  "id": "KIT-06",
  "retired": false,
  "status": "available",
  "location": "Main-Cage"
}
END_OF_FILE
mkdir -p 'assets'
cat > 'assets/KIT-07.json' <<'END_OF_FILE'
{
  "id": "KIT-07",
  "retired": false,
  "status": "available",
  "location": "Main-Cage"
}
END_OF_FILE
mkdir -p 'assets'
cat > 'assets/KIT-08.json' <<'END_OF_FILE'
{
  "id": "KIT-08",
  "retired": false,
  "status": "available",
  "location": "Main-Cage"
}
END_OF_FILE
mkdir -p 'assets'
cat > 'assets/KIT-09.json' <<'END_OF_FILE'
{
  "id": "KIT-09",
  "retired": false,
  "status": "available",
  "location": "Main-Cage"
}
END_OF_FILE
mkdir -p 'assets'
cat > 'assets/KIT-10.json' <<'END_OF_FILE'
{
  "id": "KIT-10",
  "retired": false,
  "status": "available",
  "location": "Main-Cage"
}
END_OF_FILE
mkdir -p 'assets'
cat > 'assets/KIT-11.json' <<'END_OF_FILE'
{
  "id": "KIT-11",
  "retired": false,
  "status": "available",
  "location": "Old-Annex"
}
END_OF_FILE
mkdir -p 'assets'
cat > 'assets/KIT-12.json' <<'END_OF_FILE'
{
  "id": "KIT-12",
  "retired": false,
  "status": "available",
  "location": "Old-Annex"
}
END_OF_FILE
mkdir -p 'assets'
cat > 'assets/KIT-13.json' <<'END_OF_FILE'
{
  "id": "KIT-13",
  "retired": false,
  "status": "available",
  "location": "Old-Annex"
}
END_OF_FILE
mkdir -p 'assets'
cat > 'assets/KIT-14.json' <<'END_OF_FILE'
{
  "id": "KIT-14",
  "retired": false,
  "status": "available",
  "location": "Old-Annex"
}
END_OF_FILE
mkdir -p 'assets'
cat > 'assets/KIT-15.json' <<'END_OF_FILE'
{
  "id": "KIT-15",
  "retired": false,
  "status": "available",
  "location": "Old-Annex"
}
END_OF_FILE
mkdir -p 'assets'
cat > 'assets/KIT-16.yaml' <<'END_OF_FILE'
id: KIT-16
retired: false
status: available
location: Main-Cage
END_OF_FILE
mkdir -p 'assets'
cat > 'assets/KIT-17.yaml' <<'END_OF_FILE'
id: KIT-17
retired: false
status: available
location: Main-Cage
END_OF_FILE
mkdir -p 'assets'
cat > 'assets/KIT-18.yaml' <<'END_OF_FILE'
id: KIT-18
retired: false
status: available
location: Old-Annex
END_OF_FILE
mkdir -p 'assets'
cat > 'assets/KIT-19.toml' <<'END_OF_FILE'
id = "KIT-19"
retired = false
status = "available"
location = "Main-Cage"
END_OF_FILE
mkdir -p 'assets'
cat > 'assets/KIT-20.toml' <<'END_OF_FILE'
id = "KIT-20"
retired = false
status = "available"
location = "Main-Cage"
END_OF_FILE
mkdir -p 'assets'
cat > 'assets/KIT-21.toml' <<'END_OF_FILE'
id = "KIT-21"
retired = false
status = "available"
location = "Old-Annex"
END_OF_FILE
mkdir -p 'assets/audio'
cat > 'assets/audio/AUD-01.json' <<'END_OF_FILE'
{
  "id": "AUD-01",
  "retired": false,
  "status": "available",
  "shelf": "Old-Annex"
}
END_OF_FILE
mkdir -p 'assets/audio'
cat > 'assets/audio/AUD-02.json' <<'END_OF_FILE'
{
  "id": "AUD-02",
  "retired": false,
  "status": "available",
  "shelf": "Studio-Rack"
}
END_OF_FILE
mkdir -p 'assets'
cat > 'assets/KIT-22.json' <<'END_OF_FILE'
{
  "id": "KIT-22",
  "retired": false,
  "status": "in_repair",
  "location": "Repair-Bench",
  "previous_location": "Old-Annex"
}
END_OF_FILE
mkdir -p 'assets'
cat > 'assets/KIT-23.json' <<'END_OF_FILE'
{
  "id": "KIT-23",
  "retired": false,
  "status": "in_repair",
  "location": "Repair-Bench",
  "previous_location": "Old-Annex"
}
END_OF_FILE
mkdir -p 'assets'
cat > 'assets/KIT-24.json' <<'END_OF_FILE'
{
  "id": "KIT-24",
  "retired": true,
  "status": "decommissioned",
  "location": "Old-Annex"
}
END_OF_FILE
mkdir -p 'assets'
cat > 'assets/KIT-25.json' <<'END_OF_FILE'
{
  "id": "KIT-25",
  "retired": true,
  "status": "decommissioned",
  "location": "Main-Cage"
}
END_OF_FILE
mkdir -p 'assets'
cat > 'assets/KIT-26.yaml' <<'END_OF_FILE'
id: KIT-26
retired: true
status: decommissioned
location: Main-Cage
END_OF_FILE
