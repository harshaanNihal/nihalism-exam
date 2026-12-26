#!/bin/bash
set -e
cat > 'archive_notes.txt' <<'END_OF_FILE'
[09:00] Arthur (Archivist): welcome to Township Historical Society (`townshiparchive.example.com`), Dr. Patel! leaving intake notes for the Hollis 1920s loan
[09:02] Dr. Patel: thank you Arthur! excited to inspect the glass-plate negatives and letters
[09:04] Arthur: before anything, please never touch the 1920s glass-plate negatives with bare hands or powdered nitrile gloves
[09:06] Dr. Patel: what gloves are stocked in Archival Bay 2?
[09:07] Arthur: clean white cotton gloves and powder-free purple nitrile gloves in bin 1 — handle glass plates strictly by the edges
[09:09] Dr. Patel: powder-free nitrile or cotton, edges only. how are the 1923 telegraph letters stored?
[09:11] Arthur: folded inside Box 2. don't flatten or iron the folded 1923 telegraph letters dry — the paper creases are brittle and will snap
[09:13] Dr. Patel: leave them folded for the humidification chamber later?
[09:14] Arthur: yes, catalog folder counts as-is and leave flattening for conservation Tuesday
[09:16] Dr. Patel: what about Box 4 (`Personal Diaries 1926-1929`)?
[09:18] Arthur: that one's a bit different. Clara Hollis loaned Box 4 strictly for internal transcription and explicitly requested that no scans or excerpts go on our public web portal
[09:20] Dr. Patel: understood — keep Box 4 diary scans and transcripts completely off the public web portal / public catalog
[09:22] Arthur: thanks, tag Box 4 records `ACCESS: INTERNAL-ONLY` in the local ledger
[09:24] Dr. Patel: got it. what about digitizing the fading cyanotype prints in Box 3?
[09:26] Arthur: never put the cyanotype prints under the flatbed scanner's high-intensity UV/lamp lid — UV fades Prussian blue fast; use the cold LED overhead copy stand only
[09:28] Dr. Patel: cold LED overhead stand only for cyanotypes. anything I already shouldn't waste time trying on the catalog import?
[09:30] Arthur: yes! I tried importing the donor's Excel list (`hollis_list.csv`) into our legacy catalog tool yesterday
[09:32] Arthur: it mangled all the UTF-8 diacritics and truncated the accession IDs to 8 chars — don't use the CSV importer; enter shelf IDs manually (`THS-1920-001` upward)
[09:35] Dr. Patel: manual entry from `THS-1920-001` then. how are the pencil margin notes on Ledger B?
[09:37] Arthur: super faint — I tried reading Ledger B's pencil margins under our standard overhead fluorescent bench lights and couldn't make out half the numbers
[09:39] Dr. Patel: raking light instead?
[09:40] Arthur: yep, use the raking/oblique LED lamp on Cart 3 or flag them for next week's infrared rig
[09:42] Dr. Patel: what about the old rusted tobacco tins and brittle manila envelopes inside `housing_misc`? toss after rehousing?
[09:44] Arthur: don't discard the original rusted tobacco tins or brittle manila envelopes — bag and retain them separately for provenance notes until Dr. Meyer inspects them
[09:46] Dr. Patel: keep all original housings separately for Dr. Meyer. what's the vault climate target?
[09:48] Arthur: Vault B stays at 62 F and 40% RH; check the hygrometer log by the door at 16:00
[09:50] Dr. Patel: archival sleeves location?
[09:51] Arthur: buffered acid-free folders in Cabinet C, unbuffered four-flap enclosures in Cabinet D (for cyanotypes and negatives)
[09:53] Dr. Patel: camera settings on the overhead copy stand?
[09:54] Arthur: tethered RAW + 600 DPI uncompressed TIFF saved to `/Volumes/Archive_Work/Hollis_2026/`
[09:56] Dr. Patel: donor contact if a date needs verification?
[09:57] Arthur: `chollis@donor-mail.example.com` (prefers email over phone)
[09:59] Dr. Patel: curator / security desk extension if an alarm trips?
[10:00] Arthur: desk `ext 112` or `security@townshiparchive.example.com`; alarm pin for Vault B is in the red binder
[10:02] Dr. Patel: any lunch break restrictions in the reading room?
[10:03] Arthur: coffee/food stays strictly in the breakroom upstairs, never near Box 1–4
[10:04] Dr. Patel: where is the loan agreement PDF stored?
[10:05] Arthur: `/Volumes/Archive_Work/Hollis_2026/Loan_Agreement_2026-14.pdf` and a signed paper copy in Binder 1
[10:06] Dr. Patel: barcode printer working for new box labels?
[10:07] Arthur: yes, thermal labeler on Desk 2 prints `2x1` archival foil-backed tags
[10:08] Dr. Patel: what's the building Wi-Fi network for the catalog laptop?
[10:09] Arthur: `THS-Staff`, credentials taped inside Desk 2's center drawer
[10:10] Dr. Patel: and Dr. Meyer's schedule if she stops by tomorrow?
[10:11] Arthur: she's in 13:00-15:00 Wednesday to check `housing_misc` and Box 2 creases
[10:12] Dr. Patel: of course! enjoy the conservation workshop, Arthur
[10:13] Arthur: thanks Dr. Patel, back Thursday morning!
END_OF_FILE
