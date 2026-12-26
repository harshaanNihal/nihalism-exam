#!/bin/bash
set -e
cat > 'FORMAT.md' <<'END_OF_FILE'
# Windward Sailing Club — Phone Number Normalization

Normalize phone numbers across `roster/` to compact E.164 format:
1. Domestic 10-digit North American numbers (or 11-digit starting with `1`, e.g. `(555) 234-5678`, `555.234.5678`, `1-555-234-5678`) -> `+1` followed by the 10 digits (e.g. `+15552345678`).
2. International numbers that already start with `+` (e.g. `+44 20 7946 0192`, `+353 (20) 910-0199`) -> preserve their existing country code and strip spaces, parentheses, dots, and hyphens (e.g. `+442079460192`). Do NOT prepend `+1`.
3. Missing values (`""` or `"N/A"`) stay exactly `""` or `"N/A"`.

Exception:
- `roster/alumni_2020.csv` is a frozen historical archive and must NOT be modified.
END_OF_FILE
mkdir -p 'roster'
cat > 'roster/part1.csv' <<'END_OF_FILE'
member_id,name,phone
M-01,Nora Bell,(555) 210-0101
M-02,Samir Rao,555.210.0102
M-03,Claire Wu,555-210-0103
M-04,Owen Cruz,1-555-210-0104
M-05,Hana Park,5552100105
M-06,Liam Shaw,(555) 210.0106
M-07,Asha Patel,1 (555) 210-0107
M-08,Benny Cho,555 210 0108
M-09,Arthur Finch,+44 20 7946 0192
M-10,Gina Rossi,N/A
END_OF_FILE
mkdir -p 'roster'
cat > 'roster/part2.csv' <<'END_OF_FILE'
member_id,name,phone
M-11,Kenji Sato,(555) 310-0111
M-12,Marta Novak,555-310-0112
M-13,Tessa Reed,555.310.0113
M-14,Omar Farah,1-555-310-0114
M-15,Zoe Quill,5553100115
M-16,Felix Hart,(555) 310-0116
M-17,Ruby Lane,555 310 0117
M-18,Jonas Weber,+353 (20) 910-0199
M-19,Yuki Mori,+44 1632-960-142
M-20,Paul Vance,
END_OF_FILE
mkdir -p 'roster'
cat > 'roster/juniors.csv' <<'END_OF_FILE'
junior_id,guardian,phone
J-01,Dana Cole,(555) 410-0121
J-02,Eric Blum,555.410.0122
J-03,Sonia Diaz,1-555-410-0123
J-04,Walt King,555-410-0124
J-05,Nina Berg,N/A
END_OF_FILE
mkdir -p 'roster'
cat > 'roster/board.json' <<'END_OF_FILE'
[
  {
    "role": "Commodore",
    "name": "Irene Shaw",
    "phone": "(555) 510-0131"
  },
  {
    "role": "Treasurer",
    "name": "Victor Hale",
    "phone": "555.510.0132"
  },
  {
    "role": "Secretary",
    "name": "Mina Kwon",
    "phone": "1-555-510-0133"
  },
  {
    "role": "Regatta Chair",
    "name": "Luc Moreau",
    "phone": "+33 1 99 00 55 00"
  }
]
END_OF_FILE
mkdir -p 'roster'
cat > 'roster/alumni_2020.csv' <<'END_OF_FILE'
member_id,name,phone
A-01,Harold West,(555) 900-0101
A-02,Betty Stone,555.900.0102
A-03,Carl Jenkins,555-900-0103
END_OF_FILE
