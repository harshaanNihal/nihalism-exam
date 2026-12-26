set -e
cat > handoff.md <<'MD'
# Handoff: Harbor Paws Overnight Ward Shift

## Active Patients (6 Total)
- **Kennel 1 — Oliver (senior cat, diabetic)**: BG check at 23:00; 2 units glargine (pharmacy fridge #1 top door shelf) if BG > 200 mg/dL.
- **Kennel 3 — Pepper (dachshund)**: LRS IV at 18 mL/hr; check catheter wrap at midnight.
- **On-call DVM**: Dr. Ortiz (`555-0137`, `ortiz@harborpaws.example.com`). Janitor lockbox `7194#` (05:45).

## Strict Patient Limits & Chart Warnings
- **Kennel 4 — Barnaby (orange tabby, 07:30 dental)**: Give NO food or water after 21:00 (pull bowls at 21:00 for surgical fast).
- **Run 2 — Milo (shepherd mix)**: Never walk Milo in the shared yard with other dogs — solo yard walks only when empty.
- **Kennel 2 — Kuma (shiba, Mrs. Sato)**: Do NOT flip chart status to `Discharged` before Dr. Ortiz clears him tomorrow — setting `Discharged` before midnight triggers an automatic "ready for pickup" SMS and brings Mrs. Sato in prematurely. Leave as `Inpatient - Overnight`.
- **Kennel 7 — Rosie (beagle)**: Do NOT give oral metacam or any NSAIDs (on prednisone, needs 72h washout) — gabapentin 100 mg only at 22:00.
- **Kennel 5 — Daisy (golden retriever, 05:00 PCV)**: Draw blood ONLY from the saphenous (back leg) vein, never the jugular (neck hematoma).

## Already Tried & Failed
- Syringe-feeding Barnaby warmed renal wet pate and applying appetite gel failed (refused twice and spat out gel).
- Soft fabric e-collar on Milo failed (chewed through Velcro strap in 10 minutes) — keep the rigid plastic cone on.
MD
