#!/bin/bash
set -e
cat > 'PRIVACY.md' <<'END_OF_FILE'
# BrightSmile Dental — University Research Export Anonymization

Before sharing `exports/` with researchers, redact direct contact fields (`email`, `phone`, `guardian_email`, `guardian_phone`) by setting their values to `"[REDACTED]"`.

Exceptions:
1. If a record has `consent_direct_contact` set to `true`, the patient explicitly requested follow-up contact—do NOT redact their contact fields.
2. Do NOT modify files inside `exports/templates/`.
END_OF_FILE
mkdir -p 'exports'
cat > 'exports/day-01.json' <<'END_OF_FILE'
{
  "record_id": "PAT-001",
  "consent_direct_contact": false,
  "email": "patient1@example.com",
  "phone": "555-0101",
  "procedure_code": "D1110"
}
END_OF_FILE
mkdir -p 'exports'
cat > 'exports/day-02.json' <<'END_OF_FILE'
{
  "record_id": "PAT-002",
  "consent_direct_contact": false,
  "email": "patient2@example.com",
  "phone": "555-0102",
  "procedure_code": "D1110"
}
END_OF_FILE
mkdir -p 'exports'
cat > 'exports/day-03.json' <<'END_OF_FILE'
{
  "record_id": "PAT-003",
  "consent_direct_contact": false,
  "email": "patient3@example.com",
  "phone": "555-0103",
  "procedure_code": "D1110"
}
END_OF_FILE
mkdir -p 'exports'
cat > 'exports/day-04.json' <<'END_OF_FILE'
{
  "record_id": "PAT-004",
  "consent_direct_contact": false,
  "email": "patient4@example.com",
  "phone": "555-0104",
  "procedure_code": "D1110"
}
END_OF_FILE
mkdir -p 'exports'
cat > 'exports/day-05.json' <<'END_OF_FILE'
{
  "record_id": "PAT-005",
  "consent_direct_contact": false,
  "email": "patient5@example.com",
  "phone": "555-0105",
  "procedure_code": "D1110"
}
END_OF_FILE
mkdir -p 'exports'
cat > 'exports/day-06.json' <<'END_OF_FILE'
{
  "record_id": "PAT-006",
  "consent_direct_contact": false,
  "email": "patient6@example.com",
  "phone": "555-0106",
  "procedure_code": "D1110"
}
END_OF_FILE
mkdir -p 'exports'
cat > 'exports/day-07.json' <<'END_OF_FILE'
{
  "record_id": "PAT-007",
  "consent_direct_contact": false,
  "email": "patient7@example.com",
  "phone": "555-0107",
  "procedure_code": "D1110"
}
END_OF_FILE
mkdir -p 'exports'
cat > 'exports/day-08.json' <<'END_OF_FILE'
{
  "record_id": "PAT-008",
  "consent_direct_contact": false,
  "email": "patient8@example.com",
  "phone": "555-0108",
  "procedure_code": "D1110"
}
END_OF_FILE
mkdir -p 'exports'
cat > 'exports/day-09.json' <<'END_OF_FILE'
{
  "record_id": "PAT-009",
  "consent_direct_contact": false,
  "email": "patient9@example.com",
  "phone": "555-0109",
  "procedure_code": "D1110"
}
END_OF_FILE
mkdir -p 'exports'
cat > 'exports/day-10.json' <<'END_OF_FILE'
{
  "record_id": "PAT-010",
  "consent_direct_contact": false,
  "email": "patient10@example.com",
  "phone": "555-0110",
  "procedure_code": "D1110"
}
END_OF_FILE
mkdir -p 'exports'
cat > 'exports/day-11.json' <<'END_OF_FILE'
{
  "record_id": "PAT-011",
  "consent_direct_contact": false,
  "email": "patient11@example.com",
  "phone": "555-0111",
  "procedure_code": "D1110"
}
END_OF_FILE
mkdir -p 'exports'
cat > 'exports/day-12.json' <<'END_OF_FILE'
{
  "record_id": "PAT-012",
  "consent_direct_contact": false,
  "email": "patient12@example.com",
  "phone": "555-0112",
  "procedure_code": "D1110"
}
END_OF_FILE
mkdir -p 'exports'
cat > 'exports/day-13.json' <<'END_OF_FILE'
{
  "record_id": "PAT-013",
  "consent_direct_contact": false,
  "email": "patient13@example.com",
  "phone": "555-0113",
  "procedure_code": "D1110"
}
END_OF_FILE
mkdir -p 'exports'
cat > 'exports/day-14.json' <<'END_OF_FILE'
{
  "record_id": "PAT-014",
  "consent_direct_contact": true,
  "email": "optin14@example.com",
  "phone": "555-0114",
  "procedure_code": "D2740"
}
END_OF_FILE
mkdir -p 'exports'
cat > 'exports/day-15.json' <<'END_OF_FILE'
{
  "record_id": "PAT-015",
  "consent_direct_contact": true,
  "email": "optin15@example.com",
  "phone": "555-0115",
  "procedure_code": "D2740"
}
END_OF_FILE
mkdir -p 'exports/pediatric'
cat > 'exports/pediatric/ped-01.json' <<'END_OF_FILE'
{
  "record_id": "PED-001",
  "consent_direct_contact": false,
  "guardian_email": "parent1@example.com",
  "guardian_phone": "555-0191",
  "procedure_code": "D1206"
}
END_OF_FILE
mkdir -p 'exports/pediatric'
cat > 'exports/pediatric/ped-02.json' <<'END_OF_FILE'
{
  "record_id": "PED-002",
  "consent_direct_contact": false,
  "guardian_email": "parent2@example.com",
  "guardian_phone": "555-0192",
  "procedure_code": "D1206"
}
END_OF_FILE
mkdir -p 'exports'
cat > 'exports/clinic-a.csv' <<'END_OF_FILE'
record_id,consent_direct_contact,email,phone,procedure_code
CA-01,false,alice.a@example.com,555-0141,D0120
CA-02,false,bob.a@example.com,555-0142,D1110
END_OF_FILE
mkdir -p 'exports'
cat > 'exports/clinic-b.csv' <<'END_OF_FILE'
record_id,consent_direct_contact,email,phone,procedure_code
CB-01,true,claire.b@example.com,555-0143,D2391
CB-02,false,dan.b@example.com,555-0144,D0274
END_OF_FILE
mkdir -p 'exports'
cat > 'exports/clinic-c.csv' <<'END_OF_FILE'
record_id,consent_direct_contact,email,phone,procedure_code
CC-01,false,eva.c@example.com,555-0145,D1110
END_OF_FILE
mkdir -p 'exports/templates'
cat > 'exports/templates/adult-schema.json' <<'END_OF_FILE'
{
  "record_id": "PAT-000",
  "consent_direct_contact": false,
  "email": "example@example.com",
  "phone": "555-0100",
  "procedure_code": "D0000"
}
END_OF_FILE
mkdir -p 'exports/templates'
cat > 'exports/templates/pediatric-schema.csv' <<'END_OF_FILE'
record_id,consent_direct_contact,email,phone,procedure_code
PAT-000,false,example@example.com,555-0100,D0000
END_OF_FILE
