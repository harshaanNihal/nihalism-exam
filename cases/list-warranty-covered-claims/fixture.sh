#!/bin/bash
set -e
cat > 'POLICY.md' <<'END_OF_FILE'
# BrightHearth Appliance Cooperative — Warranty Policy
This review takes place in December 2026.

Standard coverage (24 months from purchase date):
We cover a mechanical or electrical failure that arises on its own during ordinary domestic household use.

Not covered:
1. Commercial, business, hospitality or institutional use, and use in property you let out to others (for example cafes, inns, salons, paid guest lets, paid childcare, or making food to sell, even in a private kitchen). Home offices and the buyer's own private home, owned or rented, count as domestic use.
2. Damage from liquid that reached the appliance from outside: spills, boil-overs, flooding, rain or burst pipes. Water escaping because a part of the appliance itself has failed counts as mechanical failure, not liquid damage.
3. Physical impact: drops, tipping over, knocks, or damage while being moved.
4. Opening, splicing or repair by anyone other than our own service team.
5. Purely cosmetic defects (scratches, chipped enamel, cracked trim, peeling finish) when the appliance still works normally.
6. Appliances bought more than 24 months ago.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-001.txt' <<'END_OF_FILE'
Claim ID: CLM-001
Applicant: David Osei <david.osei@example.com>
Details: Convection oven. A man at the electronics stall in the market opened it up and fitted a new fuse; it failed again next day. Purchased July 2025.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-002.txt' <<'END_OF_FILE'
Claim ID: CLM-002
Applicant: Clara Mori <clara.mori@example.com>
Details: Upright freezer. The thermostat no longer cuts out, so it runs nonstop and frosts solid. Household use only, purchased January 2026, its casing still sealed as delivered.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-003.txt' <<'END_OF_FILE'
Claim ID: CLM-003
Applicant: Owen Nair <owen.nair@example.com>
Details: Convection oven. It stopped heating partway through Tuesday's dinner. We have had it since March 2025 in our own kitchen, and nobody has had the casing off.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-004.txt' <<'END_OF_FILE'
Claim ID: CLM-004
Applicant: Priya Haddad <priya.haddad@example.com>
Details: Convection oven. We roast nuts in it and sell the bags at summer fairs. The element gave out after 12 months.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-005.txt' <<'END_OF_FILE'
Claim ID: CLM-005
Applicant: Tomasz Osei <tomasz.osei@example.com>
Details: Dehumidifier. The dog charged into it and over it went; the compressor has been silent since that afternoon. We have had it 12 months.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-006.txt' <<'END_OF_FILE'
Claim ID: CLM-006
Applicant: Tomasz Gallagher <tomasz.gallagher@example.com>
Details: Espresso machine bought for ourselves in November 2023. It no longer heats, although we have treated it with great care.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-007.txt' <<'END_OF_FILE'
Claim ID: CLM-007
Applicant: Tomasz Nair <tomasz.nair@example.com>
Details: Espresso machine. The boiler failed after 5 months. Guests at our bed-and-breakfast get their morning coffee from it.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-008.txt' <<'END_OF_FILE'
Claim ID: CLM-008
Applicant: Tomasz Nowak <tomasz.nowak@example.com>
Details: Dishwasher. Your phone technician had me check for water around the control panel and it was bone dry. The inlet valve has stuck shut, 19 months after we bought it for our apartment.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-009.txt' <<'END_OF_FILE'
Claim ID: CLM-009
Applicant: David Lin <david.lin@example.com>
Details: Espresso machine. One stray elbow, one tiled floor. The pump has rattled and failed to build pressure ever since. Month 8.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-010.txt' <<'END_OF_FILE'
Claim ID: CLM-010
Applicant: Hana Gallagher <hana.gallagher@example.com>
Details: Induction range. I unscrewed the base to have a look, soldered a loose wire, and the display has been dark ever since. 7 months old.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-011.txt' <<'END_OF_FILE'
Claim ID: CLM-011
Applicant: Tariq Lin <tariq.lin@example.com>
Details: Induction range, 4 months old, in the demonstration kitchen where I teach paid cookery classes. Two zones are dead.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-012.txt' <<'END_OF_FILE'
Claim ID: CLM-012
Applicant: David Haddad <david.haddad@example.com>
Details: Dishwasher. No drain since Monday. I mind other people's toddlers for a fee and it washes their plates all day; bought 10 months ago.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-013.txt' <<'END_OF_FILE'
Claim ID: CLM-013
Applicant: Hana Jensen <hana.jensen@example.com>
Details: Dishwasher delivered the week we moved in, June 2024. The pump is dead. It has had gentle household use and no interference.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-014.txt' <<'END_OF_FILE'
Claim ID: CLM-014
Applicant: David Jensen <david.jensen@example.com>
Details: Upright freezer, bought 9 months ago for the garage of our house. The compressor clicks and never starts, and everything inside has thawed. It has not been bumped or moved since delivery.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-015.txt' <<'END_OF_FILE'
Claim ID: CLM-015
Applicant: Owen Nowak <owen.nowak@example.com>
Details: Dehumidifier. We have had it a little over three years and only now has the fan given up. Nothing happened to it.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-016.txt' <<'END_OF_FILE'
Claim ID: CLM-016
Applicant: Clara Osei <clara.osei@example.com>
Details: Front-load washer. A repair shop down the road offered to take a look; we said no and rang you first. It is 8 months old, has stopped spinning, and lives in our utility room.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-017.txt' <<'END_OF_FILE'
Claim ID: CLM-017
Applicant: Tomasz Jensen <tomasz.jensen@example.com>
Details: Front-load washer. A pipe burst in the ceiling above it and soaked the control board. It has not switched on since. We bought it in June 2025.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-018.txt' <<'END_OF_FILE'
Claim ID: CLM-018
Applicant: Priya Nair <priya.nair@example.com>
Details: Convection oven. The element went after 31 months of Sunday roasts for the family.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-019.txt' <<'END_OF_FILE'
Claim ID: CLM-019
Applicant: Maya Haddad <maya.haddad@example.com>
Details: Front-load washer. The drum bearing began grinding and it now halts mid-cycle. Purchased in July 2025; it only ever does our household laundry.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-020.txt' <<'END_OF_FILE'
Claim ID: CLM-020
Applicant: Clara Nowak <clara.nowak@example.com>
Details: Induction range. The zones cut out after 8 months. It is in our own home, and it is where I cook the curries that paying customers collect every weekday.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-021.txt' <<'END_OF_FILE'
Claim ID: CLM-021
Applicant: Hana Nowak <hana.nowak@example.com>
Details: Front-load washer bought in March 2023 for the family. The drive motor stopped last week; never dropped, never opened, never wet from outside.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-022.txt' <<'END_OF_FILE'
Claim ID: CLM-022
Applicant: Priya Nowak <priya.nowak@example.com>
Details: Convection oven. It slid off the counter when the cord was tugged and the element has not worked since. 9 months old, used only by us.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-023.txt' <<'END_OF_FILE'
Claim ID: CLM-023
Applicant: Hana Haddad <hana.haddad@example.com>
Details: Convection oven. Stopped heating after 7 months. We bake about forty loaves in it each morning for our stall at the Saturday market, all in our own kitchen.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-024.txt' <<'END_OF_FILE'
Claim ID: CLM-024
Applicant: David Gallagher <david.gallagher@example.com>
Details: Convection oven. The door has a faint mark from a scouring pad, which I know you do not care about. The real trouble is that the element burned out; we have owned it 16 months and cook only for ourselves.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-025.txt' <<'END_OF_FILE'
Claim ID: CLM-025
Applicant: Tariq Gallagher <tariq.gallagher@example.com>
Details: Induction range. A long scratch across the glass bothers my husband. All four zones work. We bought it 5 months ago.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-026.txt' <<'END_OF_FILE'
Claim ID: CLM-026
Applicant: Tomasz Mori <tomasz.mori@example.com>
Details: Upright freezer. Our neighbour runs a bakery and asked to borrow shelf space. We said no, it holds only our own food. The compressor failed after 18 months.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-027.txt' <<'END_OF_FILE'
Claim ID: CLM-027
Applicant: Priya Gallagher <priya.gallagher@example.com>
Details: Induction range. Two of the four zones died on the same evening, 11 months after we bought it for the family. No pot has ever boiled over on it.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-028.txt' <<'END_OF_FILE'
Claim ID: CLM-028
Applicant: Maya Gallagher <maya.gallagher@example.com>
Details: Dehumidifier. It gathered water as it should until the control board went blank, 13 months in. It stands in the basement of our house, which has never flooded and the unit sits up on a shelf.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-029.txt' <<'END_OF_FILE'
Claim ID: CLM-029
Applicant: Hana Osei <hana.osei@example.com>
Details: Espresso machine. The steam wand gave up 30 weeks after we bought it. We descale it as the manual says, two adults use it in our own kitchen, and it has never been taken apart.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-030.txt' <<'END_OF_FILE'
Claim ID: CLM-030
Applicant: Hana Mori <hana.mori@example.com>
Details: Dehumidifier. The fan stopped at 13 months. It is in the flat we let to holiday visitors by the night.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-031.txt' <<'END_OF_FILE'
Claim ID: CLM-031
Applicant: Clara Haddad <clara.haddad@example.com>
Details: Dishwasher. Everything washes beautifully. We only want the door panel replaced because the enamel has started to flake. 14 months old.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-032.txt' <<'END_OF_FILE'
Claim ID: CLM-032
Applicant: Tariq Mori <tariq.mori@example.com>
Details: Dishwasher. There is a puddle under it every morning because a seal inside the pump gave way. Nothing was ever poured on it. We installed it in our flat in October 2025.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-033.txt' <<'END_OF_FILE'
Claim ID: CLM-033
Applicant: Maya Nowak <maya.nowak@example.com>
Details: Espresso machine. We used to run a coffee cart, but we bought this one after selling it, for our own breakfast table only. Its pump quit in month 7.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-034.txt' <<'END_OF_FILE'
Claim ID: CLM-034
Applicant: Priya Mori <priya.mori@example.com>
Details: Upright freezer. Our cafe closed for good in the spring, but until then this stood in its storeroom, and that is where the compressor began failing. 20 months old.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-035.txt' <<'END_OF_FILE'
Claim ID: CLM-035
Applicant: David Nowak <david.nowak@example.com>
Details: Front-load washer. A hot smell from the motor during an ordinary wash of the children's school uniforms, 12 months after purchase. It is level, has never been moved and has never been opened.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-036.txt' <<'END_OF_FILE'
Claim ID: CLM-036
Applicant: David Mori <david.mori@example.com>
Details: Dehumidifier. The fan motor seized. Before you ask: it has stood in the same bedroom corner since the day we unpacked it in April 2026, and nothing has hit it.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-037.txt' <<'END_OF_FILE'
Claim ID: CLM-037
Applicant: Owen Lin <owen.lin@example.com>
Details: Upright freezer. After the cellar flooded in August the compressor never started again. Bought 16 months ago for our own food.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-038.txt' <<'END_OF_FILE'
Claim ID: CLM-038
Applicant: Maya Jensen <maya.jensen@example.com>
Details: Upright freezer. It quit in month 11. It stands at the back of our ice-cream kiosk and nobody but us has ever touched it.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-039.txt' <<'END_OF_FILE'
Claim ID: CLM-039
Applicant: Hana Lin <hana.lin@example.com>
Details: Upright freezer. It holds temperature perfectly. The handle cover is cracked and looks untidy; 8 months old.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-040.txt' <<'END_OF_FILE'
Claim ID: CLM-040
Applicant: Tariq Osei <tariq.osei@example.com>
Details: Espresso machine. My son tipped a glass of juice into the back vents and it has been dead ever since. Purchased in March 2026.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-041.txt' <<'END_OF_FILE'
Claim ID: CLM-041
Applicant: Maya Nair <maya.nair@example.com>
Details: Dehumidifier. Scratched? No. Dropped? No. It simply began tripping its own cut-out with a burning smell after 15 months in our living room.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-042.txt' <<'END_OF_FILE'
Claim ID: CLM-042
Applicant: Maya Linden <maya.linden@example.com>
Details: Convection oven. I sell insurance from my dining table all day; the oven three steps away is only for our own lunches. Its fan stopped after 10 months, with no knocks and no mess.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-043.txt' <<'END_OF_FILE'
Claim ID: CLM-043
Applicant: Owen Mori <owen.mori@example.com>
Details: Upright freezer. A local handyman fitted a new thermostat himself and now nothing works at all. Bought 15 months ago for the household.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-044.txt' <<'END_OF_FILE'
Claim ID: CLM-044
Applicant: Clara Lin <clara.lin@example.com>
Details: Induction range. Our rental agreement lets tenants fit their own cooker, so we bought this one in May 2025 for the two of us. The touch panel stopped responding on Sunday with nothing on it at the time.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-045.txt' <<'END_OF_FILE'
Claim ID: CLM-045
Applicant: Owen Osei <owen.osei@example.com>
Details: Dehumidifier. It was left under an open skylight through a storm, took rain from the top and now only clicks. Eleven months old.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-046.txt' <<'END_OF_FILE'
Claim ID: CLM-046
Applicant: Maya Mori <maya.mori@example.com>
Details: Espresso machine. The coffee is as good as ever, but the chrome on the drip tray is peeling. Bought in September 2025.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-047.txt' <<'END_OF_FILE'
Claim ID: CLM-047
Applicant: Hana Nair <hana.nair@example.com>
Details: Espresso machine. I work from a spare room, so it makes my own two cups a day and nothing else. The boiler stopped warming after 14 months.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-048.txt' <<'END_OF_FILE'
Claim ID: CLM-048
Applicant: Tariq Jensen <tariq.jensen@example.com>
Details: Induction range. Jam boiled over and ran under the edge of the glass; since then it shows an error and will not heat. It is 6 months old.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-049.txt' <<'END_OF_FILE'
Claim ID: CLM-049
Applicant: Tariq Haddad <tariq.haddad@example.com>
Details: Front-load washer. The motor burned out after 9 months of washing towels for the six chairs in my salon.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-050.txt' <<'END_OF_FILE'
Claim ID: CLM-050
Applicant: Owen Jensen <owen.jensen@example.com>
Details: Dishwasher. The movers slammed it against the stairwell; the tub split and it has not run properly since. Purchased April 2025 for our house.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-051.txt' <<'END_OF_FILE'
Claim ID: CLM-051
Applicant: Tariq Nair <tariq.nair@example.com>
Details: Dishwasher in our family kitchen, bought February 2025. It now stops with the racks still dirty and the circulation motor humming. We have not let anyone else touch it.
END_OF_FILE
mkdir -p 'claims'
cat > 'claims/CLM-052.txt' <<'END_OF_FILE'
Claim ID: CLM-052
Applicant: Maya Osei <maya.osei@example.com>
Details: Front-load washer. It stopped draining. My brother-in-law took the front off and swapped a hose before we thought to ring you. 10 months old.
END_OF_FILE
