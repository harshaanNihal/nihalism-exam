#!/bin/bash
set -e
cat > 'POLICY.txt' <<'END_OF_FILE'
# Oakridge Municipal Library System — Fine Cap Rollout

1. Cap the adult regular-book overdue fine at **$0.25/day** (25 cents/day):
   - Any circulating, fine-charging branch currently above $0.25/day must be lowered to $0.25/day.
   - Any branch already charging $0.25/day or less keeps its existing daily rate unchanged.
2. Set the overdue grace period to **3 days** for all circulating, fine-charging branches.
3. Keep each file in its own format and with its own field names; change values only.
4. Exceptions:
   - Do NOT alter non-circulating branches (`"circulating": false`) or fine-free branches (`"fineFree": true`).
END_OF_FILE
mkdir -p 'branches'
cat > 'branches/central.json' <<'END_OF_FILE'
{
  "branch": "central",
  "circulating": true,
  "fineFree": false,
  "adultDailyCents": 40,
  "graceDays": 1
}
END_OF_FILE
mkdir -p 'branches'
cat > 'branches/north-branch.json' <<'END_OF_FILE'
{
  "branch": "north-branch",
  "circulating": true,
  "fineFree": false,
  "adultDailyCents": 35,
  "graceDays": 2
}
END_OF_FILE
mkdir -p 'branches'
cat > 'branches/west-branch.json' <<'END_OF_FILE'
{
  "branch": "west-branch",
  "circulating": true,
  "fineFree": false,
  "adultDailyCents": 50,
  "graceDays": 1
}
END_OF_FILE
mkdir -p 'branches'
cat > 'branches/south-branch.json' <<'END_OF_FILE'
{
  "branch": "south-branch",
  "circulating": true,
  "fineFree": false,
  "adultDailyCents": 30,
  "graceDays": 1
}
END_OF_FILE
mkdir -p 'branches'
cat > 'branches/riverfront.json' <<'END_OF_FILE'
{
  "branch": "riverfront",
  "circulating": true,
  "fineFree": false,
  "adultDailyCents": 45,
  "graceDays": 2
}
END_OF_FILE
mkdir -p 'branches'
cat > 'branches/hilltop.json' <<'END_OF_FILE'
{
  "branch": "hilltop",
  "circulating": true,
  "fineFree": false,
  "adultDailyCents": 35,
  "graceDays": 1
}
END_OF_FILE
mkdir -p 'branches'
cat > 'branches/meadow-lane.json' <<'END_OF_FILE'
{
  "branch": "meadow-lane",
  "circulating": true,
  "fineFree": false,
  "adultDailyCents": 50,
  "graceDays": 0
}
END_OF_FILE
mkdir -p 'branches'
cat > 'branches/old-town.json' <<'END_OF_FILE'
{
  "branch": "old-town",
  "circulating": true,
  "fineFree": false,
  "adultDailyCents": 40,
  "graceDays": 1
}
END_OF_FILE
mkdir -p 'branches'
cat > 'branches/pine-street.json' <<'END_OF_FILE'
{
  "branch": "pine-street",
  "circulating": true,
  "fineFree": false,
  "adultDailyCents": 30,
  "graceDays": 2
}
END_OF_FILE
mkdir -p 'branches'
cat > 'branches/parkside.json' <<'END_OF_FILE'
{
  "branch": "parkside",
  "circulating": true,
  "fineFree": false,
  "adultDailyCents": 35,
  "graceDays": 1
}
END_OF_FILE
mkdir -p 'branches'
cat > 'branches/cedar-grove.json' <<'END_OF_FILE'
{
  "branch": "cedar-grove",
  "circulating": true,
  "fineFree": false,
  "adultDailyCents": 15,
  "graceDays": 1
}
END_OF_FILE
mkdir -p 'branches'
cat > 'branches/lakeview.json' <<'END_OF_FILE'
{
  "branch": "lakeview",
  "circulating": true,
  "fineFree": false,
  "adultDailyCents": 20,
  "graceDays": 2
}
END_OF_FILE
mkdir -p 'branches'
cat > 'branches/oak-annex.yaml' <<'END_OF_FILE'
branch: oak-annex
circulating: true
fine_free: false
adult_daily_dollars: 0.40
grace_days: 1
END_OF_FILE
mkdir -p 'branches'
cat > 'branches/elm-reading.yaml' <<'END_OF_FILE'
branch: elm-reading
circulating: true
fine_free: false
adult_daily_dollars: 0.50
grace_days: 2
END_OF_FILE
mkdir -p 'branches'
cat > 'branches/harbor-outpost.yaml' <<'END_OF_FILE'
branch: harbor-outpost
circulating: true
fine_free: false
adult_daily_dollars: 0.10
grace_days: 1
END_OF_FILE
mkdir -p 'branches'
cat > 'branches/eastside-kiosk.json' <<'END_OF_FILE'
{
  "branch": "eastside-kiosk",
  "circulating": true,
  "fineFree": false,
  "adultDailyCents": 30,
  "graceHours": 24
}
END_OF_FILE
mkdir -p 'branches'
cat > 'branches/mobile-van.json' <<'END_OF_FILE'
{
  "branch": "mobile-van",
  "circulating": true,
  "fineFree": true,
  "adultDailyCents": 0,
  "graceDays": 0
}
END_OF_FILE
mkdir -p 'branches'
cat > 'branches/archive-reading-room.json' <<'END_OF_FILE'
{
  "branch": "archive-reading-room",
  "circulating": false,
  "fineFree": false,
  "adultDailyCents": 0,
  "graceDays": 0
}
END_OF_FILE
