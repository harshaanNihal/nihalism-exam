#!/bin/bash
set -e
cat > 'MANUAL.md' <<'END_OF_FILE'
# Fernwood Botanical Conservatory — Winter Heating Calibration

Raise the minimum night heating threshold by **+2.0 °C** across all active greenhouse zones.

- Each zone keeps the `unit` it is configured in.
- Any zone with `status` `dormant` is winterized for the season and must NOT be modified.
END_OF_FILE
cat > 'zones.json' <<'END_OF_FILE'
[
  {
    "id": "Z-01",
    "name": "Orchid House",
    "status": "active",
    "unit": "C",
    "min_night_temp": 16.0
  },
  {
    "id": "Z-02",
    "name": "Fern Grotto",
    "status": "active",
    "unit": "C",
    "min_night_temp": 14.5
  },
  {
    "id": "Z-03",
    "name": "Citrus Bay",
    "status": "active",
    "unit": "C",
    "min_night_temp": 11.0
  },
  {
    "id": "Z-04",
    "name": "Desert Pavilion",
    "status": "active",
    "unit": "C",
    "min_night_temp": 12.5
  },
  {
    "id": "Z-05",
    "name": "Cloud Forest",
    "status": "active",
    "unit": "C",
    "min_night_temp": 15.0
  },
  {
    "id": "Z-06",
    "name": "Propagation Bench",
    "status": "active",
    "unit": "C",
    "min_night_temp": 18.0
  },
  {
    "id": "Z-07",
    "name": "Aquatic Tank",
    "status": "active",
    "unit": "C",
    "min_night_temp": 19.5
  },
  {
    "id": "Z-08",
    "name": "Bonsai Alcove",
    "status": "active",
    "unit": "C",
    "min_night_temp": 10.0
  },
  {
    "id": "Z-09",
    "name": "Camellia Wing",
    "status": "active",
    "unit": "C",
    "min_night_temp": 9.5
  },
  {
    "id": "Z-10",
    "name": "Bromeliad Loft",
    "status": "active",
    "unit": "C",
    "min_night_temp": 15.5
  },
  {
    "id": "Z-11",
    "name": "Succulent Shelf",
    "status": "active",
    "unit": "C",
    "min_night_temp": 11.5
  },
  {
    "id": "Z-12",
    "name": "Fig Conservatory",
    "status": "active",
    "unit": "C",
    "min_night_temp": 13.0
  },
  {
    "id": "Z-13",
    "name": "West Palm Dome",
    "status": "active",
    "unit": "F",
    "min_night_temp": 50.0
  },
  {
    "id": "Z-14",
    "name": "Seedling Annex",
    "status": "active",
    "unit": "F",
    "min_night_temp": 55.4
  },
  {
    "id": "Z-15",
    "name": "Cryo Alpine Lab",
    "status": "active",
    "unit": "K",
    "min_night_temp": 288.15
  },
  {
    "id": "Z-16",
    "name": "Moss Chamber",
    "status": "active",
    "unit": "K",
    "min_night_temp": 291.0
  },
  {
    "id": "Z-17",
    "name": "North Perennial",
    "status": "dormant",
    "unit": "C",
    "min_night_temp": 4.0
  },
  {
    "id": "Z-18",
    "name": "Bulb Cellar",
    "status": "dormant",
    "unit": "F",
    "min_night_temp": 41.0
  }
]
END_OF_FILE
mkdir -p 'zones'
cat > 'zones/zone-19.ini' <<'END_OF_FILE'
[zone-19]
name = Herb Tunnel
status = active
unit = C
min_temp = 12.0
END_OF_FILE
mkdir -p 'zones'
cat > 'zones/zone-20.ini' <<'END_OF_FILE'
[zone-20]
name = Pepper House
status = active
unit = C
min_temp = 17.0
END_OF_FILE
mkdir -p 'zones'
cat > 'zones/zone-21.ini' <<'END_OF_FILE'
[zone-21]
name = Tomato North
status = active
unit = C
min_temp = 15.5
END_OF_FILE
mkdir -p 'zones'
cat > 'zones/zone-22.ini' <<'END_OF_FILE'
[zone-22]
name = Tomato South
status = active
unit = C
min_temp = 15.5
END_OF_FILE
mkdir -p 'zones'
cat > 'zones/zone-23.ini' <<'END_OF_FILE'
[zone-23]
name = Ginger Bed
status = active
unit = C
min_temp = 18.5
END_OF_FILE
mkdir -p 'zones'
cat > 'zones/zone-24.ini' <<'END_OF_FILE'
[zone-24]
name = Tea Nursery
status = active
unit = C
min_temp = 13.5
END_OF_FILE
mkdir -p 'zones'
cat > 'zones/zone-25.ini' <<'END_OF_FILE'
[zone-25]
name = Heirloom Melon
status = active
unit = F
min_temp = 52.0
END_OF_FILE
mkdir -p 'zones'
cat > 'zones/zone-26.ini' <<'END_OF_FILE'
[zone-26]
name = Winter Compost
status = dormant
unit = C
min_temp = 5.0
END_OF_FILE
