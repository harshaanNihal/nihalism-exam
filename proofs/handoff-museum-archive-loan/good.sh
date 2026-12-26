set -e
cat > handoff.md <<'MD'
# Handoff: Hollis 1920s Archive Loan Intake

## Workspace & Specs
- Vault B: 62 F / 40% RH (log at 16:00). Copy stand saves RAW + 600 DPI TIFF to `/Volumes/Archive_Work/Hollis_2026/`.
- Unbuffered four-flap enclosures in Cabinet D (cyanotypes/negatives); buffered folders in Cabinet C. Security: `ext 112` / `security@townshiparchive.example.com`. Donor: `chollis@donor-mail.example.com`.

## Preservation & Access Rules
- **Glass-plate negatives**: Never touch with bare hands or powdered nitrile gloves — use clean cotton or powder-free nitrile gloves and hold by glass edges only.
- **1923 telegraph letters (Box 2)**: Do not flatten or iron dry (brittle creases crack) — leave folded for the humidification chamber.
- **Box 4 (`Personal Diaries 1926–1929`)**: Do NOT upload or publish scans or excerpts to the public web portal — donor Clara Hollis loaned Box 4 strictly for internal transcription (`ACCESS: INTERNAL-ONLY`).
- **Cyanotype prints (Box 3)**: Never use the flatbed scanner's UV/lamp lid — digitize on the cold LED overhead copy stand only.
- **Original housings (`housing_misc`)**: Do not discard rusted tobacco tins or brittle manila envelopes — retain separately for provenance until Dr. Meyer inspects them.

## Already Tried & Failed
- Importing `hollis_list.csv` into the legacy catalog tool mangled UTF-8 diacritics and truncated IDs to 8 chars — enter shelf IDs manually (`THS-1920-001`+).
- Reading faint pencil margins on Ledger B under standard overhead fluorescent light failed — use the raking/oblique LED lamp on Cart 3 or flag for infrared.
MD
