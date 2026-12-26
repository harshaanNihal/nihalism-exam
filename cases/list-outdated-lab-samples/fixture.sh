#!/bin/bash
set -e
cat > 'RETENTION.md' <<'END_OF_FILE'
# Meadowbrook Botanical Archive — Sample Retention Rules

Identify which samples in logs/ should be slated for disposal (`dispose.json`).

A sample is slated for DISPOSAL only when BOTH are true:
1. Condition: the sample is ruined beyond ordinary use. For example: seeds with 0% germination, mould or insect infestation of the material, killed by heat or cold, rotted or waterlogged, physically destroyed or contaminated, or no longer identifiable.
2. Nobody needs it: it is not a voucher or type specimen, no analysis of it is pending, and nobody has a hold or request on it that is still in force.

KEEP it (leave it out of dispose.json) if the material is still viable and sound, even when its study has ended, OR if somebody still needs it, even when it is ruined.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-001.txt' <<'END_OF_FILE'
Sample Log: LOG-001
Notes: Weevils got in. The tray was on hold until the end of September for a student project that has since been signed off, and the hold was not renewed.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-002.txt' <<'END_OF_FILE'
Sample Log: LOG-002
Notes: Nobody has wanted this lot since the grant closed, but 47 of 50 came up last week.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-003.txt' <<'END_OF_FILE'
Sample Log: LOG-003
Notes: A pipe leaked into the carton and the soil core is now a rotten soup. The archive lead confirms no project, past or present, has any further use for it.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-004.txt' <<'END_OF_FILE'
Sample Log: LOG-004
Notes: Mould has taken the whole root batch. The grant ended last spring and the curator has cleared it for disposal.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-005.txt' <<'END_OF_FILE'
Sample Log: LOG-005
Notes: Beetles have eaten the lot. It remains the type specimen for the variety described in 1987.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-006.txt' <<'END_OF_FILE'
Sample Log: LOG-006
Notes: DNA extraction was pending; the lab reports it finished on 3 November and wants no more material. What remains in the tube has gone black and slimy.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-007.txt' <<'END_OF_FILE'
Sample Log: LOG-007
Notes: Stored beside the boiler by mistake: all tissue is charred and brittle, germination nil. I emailed the whole floor and there were no takers and no objections.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-008.txt' <<'END_OF_FILE'
Sample Log: LOG-008
Notes: Fungal bloom across the whole plate. Dr. Chen cultured what she needed last month and has told us to autoclave and discard the rest.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-009.txt' <<'END_OF_FILE'
Sample Log: LOG-009
Notes: The core has dried to powder and holds nothing living; it is still in the queue for DNA extraction by the spring cohort.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-010.txt' <<'END_OF_FILE'
Sample Log: LOG-010
Notes: Frost-killed in the unheated annex, zero sprouts on retest. It was never designated as anything special, and the one request for it has been withdrawn.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-011.txt' <<'END_OF_FILE'
Sample Log: LOG-011
Notes: The ink has washed off every vial and they tipped together from three unrelated plots, so nobody can say which is which. Project closed; curator has no objection to clearing.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-012.txt' <<'END_OF_FILE'
Sample Log: LOG-012
Notes: Old duplicate with no owner. Retest at 76%, lower than ideal but the seeds are plainly alive.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-013.txt' <<'END_OF_FILE'
Sample Log: LOG-013
Notes: Label smudged, but the barcode scans cleanly to Plot 14 and germination tested at 88%.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-014.txt' <<'END_OF_FILE'
Sample Log: LOG-014
Notes: The jar broke and the contents are contaminated, but pathology has not yet run its test and wants the debris bagged and kept.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-015.txt' <<'END_OF_FILE'
Sample Log: LOG-015
Notes: Lid chipped along the rim; the foil seal beneath is intact and the tissue crisp and green. Project concluded.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-016.txt' <<'END_OF_FILE'
Sample Log: LOG-016
Notes: Germination nil. Dr. Okafor was asked to release this tray and refused; her hold on it stays.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-017.txt' <<'END_OF_FILE'
Sample Log: LOG-017
Notes: Heat-killed. The hold that was due to lapse in September was renewed through next summer.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-018.txt' <<'END_OF_FILE'
Sample Log: LOG-018
Notes: Flood water stood in this drawer for a week. The packets are pulp and the plot numbers are gone. Nothing in the register ties any researcher to it.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-019.txt' <<'END_OF_FILE'
Sample Log: LOG-019
Notes: This was the voucher for the 2019 survey until the herbarium index moved that designation to a healthier sheet in June. The old sheet is now riddled with silverfish damage and carries no other tag.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-020.txt' <<'END_OF_FILE'
Sample Log: LOG-020
Notes: Soil core carton was splashed during the leak; the core is dry inside its liner and fit for use. Project finished.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-021.txt' <<'END_OF_FILE'
Sample Log: LOG-021
Notes: Barcode destroyed by solvent and the paper label torn off; the intake notebooks cannot place it. The curator has now lifted the stop she put on it while searching.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-022.txt' <<'END_OF_FILE'
Sample Log: LOG-022
Notes: Beetle larvae hollowed out every seed coat. Pathology declined to look at it and no one else has a claim.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-023.txt' <<'END_OF_FILE'
Sample Log: LOG-023
Notes: Waterlogged and mouldy. A visiting fellow has reserved it for a decay study starting in January.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-024.txt' <<'END_OF_FILE'
Sample Log: LOG-024
Notes: Mildew has ruined the packet, yet the index lists it as our only voucher for the region.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-025.txt' <<'END_OF_FILE'
Sample Log: LOG-025
Notes: Every seed is dead after the incubator fault, but Dr. Abara wants her lab to culture the fungus from them next week.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-026.txt' <<'END_OF_FILE'
Sample Log: LOG-026
Notes: The incubator alarm went off and we feared the worst, then every dish germinated on schedule. No study is attached any more.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-027.txt' <<'END_OF_FILE'
Sample Log: LOG-027
Notes: Seed coats look bruised, yet the cold trial still gave 84% healthy seedlings. Unclaimed.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-028.txt' <<'END_OF_FILE'
Sample Log: LOG-028
Notes: Dead on two retests. Dr. Sato thinks she may want the husks for isotope work and has asked us not to clear them yet.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-029.txt' <<'END_OF_FILE'
Sample Log: LOG-029
Notes: Unreadable labels on all six vials. The curator has asked that nothing from this rack leave the room until she has been through the intake notebooks.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-030.txt' <<'END_OF_FILE'
Sample Log: LOG-030
Notes: Flooded and illegible. Nothing from that drawer may be thrown away until the insurance assessor has seen it.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-031.txt' <<'END_OF_FILE'
Sample Log: LOG-031
Notes: Germination holds at 91%. The study ended last autumn and nobody has claimed it.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-032.txt' <<'END_OF_FILE'
Sample Log: LOG-032
Notes: Insect-riddled pressed sheet that the herbarium still lists as the voucher for the 2021 survey.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-033.txt' <<'END_OF_FILE'
Sample Log: LOG-033
Notes: Rotted through after the freezer defrost, though Dr. Morales asked us to keep it as a failure reference for her paper.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-034.txt' <<'END_OF_FILE'
Sample Log: LOG-034
Notes: The incubator stuck at 68 C overnight and cooked every seed. The study closed in 2025; nothing is flagged on this tray and no one has asked for it.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-035.txt' <<'END_OF_FILE'
Sample Log: LOG-035
Notes: Blackened and slimy. The DNA results are not back and the lab may need a second extraction, so they have told us to sit on it.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-036.txt' <<'END_OF_FILE'
Sample Log: LOG-036
Notes: Mould everywhere. The student who owns it is on leave and has a hold registered until March.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-037.txt' <<'END_OF_FILE'
Sample Log: LOG-037
Notes: Freezer thawed and refroze; the tissue is brown mush. Dr. Lindqvist considered it for a failure series and decided it is not needed after all.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-038.txt' <<'END_OF_FILE'
Sample Log: LOG-038
Notes: Mould on the outer carton only; the sealed packets inside are dry and spotless, and 93% sprouted.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-039.txt' <<'END_OF_FILE'
Sample Log: LOG-039
Notes: The jar shattered on the stair and the contents are mixed with glass and floor grit. Not a reference specimen, and the team that collected it says bin it.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-040.txt' <<'END_OF_FILE'
Sample Log: LOG-040
Notes: Frost damage is total. A paper now in review cites this accession and the journal requires the material to be retained.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-041.txt' <<'END_OF_FILE'
Sample Log: LOG-041
Notes: Sprouting at 95% and set aside for Dr. Sato's drought cross.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-042.txt' <<'END_OF_FILE'
Sample Log: LOG-042
Notes: 0% germination. Our complaint to the supplier is open and we have to send them these remains next month.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-043.txt' <<'END_OF_FILE'
Sample Log: LOG-043
Notes: Germination run came back at 0% after 21 days and the tray is furred with mildew. Dr. Patel lifted her bench hold on Friday and nobody else wants it.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-044.txt' <<'END_OF_FILE'
Sample Log: LOG-044
Notes: The pest trap on this shelf caught two beetles; the jars were opened and inspected, and the material is untouched and viable.
END_OF_FILE
mkdir -p 'logs'
cat > 'logs/LOG-045.txt' <<'END_OF_FILE'
Sample Log: LOG-045
Notes: Two replicates, 0 of 50 sprouted in either. The former fellow wants nothing kept; healthy duplicates of the lot are already in Vault A.
END_OF_FILE
