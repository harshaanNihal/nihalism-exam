#!/bin/bash
set -e
cat > 'TRIAGE.md' <<'END_OF_FILE'
# Harborview Marina — Logbook Triage Instructions

Review the entries in entries/ and write to `actionable.json` the IDs that still need the dockmaster to act on a safety or environmental matter.

Include active hazards: broken or missing safety gear, electrical faults or sparking, structural dock damage, unlit navigation beacons, fuel, oil or sewage leaks that are still going on or still in the water, and vessels sinking or taking on water.

Exclude: drills and training; false alarms; problems fully repaired, replaced or cleaned up during the shift; weather with no damage or danger; administrative and nuisance complaints (noise, parking, billing).

A temporary safeguard or work-around is not a repair.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-001.txt' <<'END_OF_FILE'
Log Entry: E-001
Report: Tenant smelled petrol on Ramp 1. It was an empty, capped can in a pickup bed; water clear.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-002.txt' <<'END_OF_FILE'
Log Entry: E-002
Report: Dock fuel hose is split near the nozzle and drips into the water at every fill. No spare on site.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-003.txt' <<'END_OF_FILE'
Log Entry: E-003
Report: Rainbow sheen spreading between the finger piers by B-09. No boom out yet.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-004.txt' <<'END_OF_FILE'
Log Entry: E-004
Report: Gull mess on the fuel-dock sign again; tenant wants it wiped more often.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-005.txt' <<'END_OF_FILE'
Log Entry: E-005
Report: Caller saw a slick off F dock; on inspection it was pollen, with no smell and no oil.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-006.txt' <<'END_OF_FILE'
Log Entry: E-006
Report: Forklift dripped oil into its workshop tray; seal changed and tray emptied the same afternoon.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-007.txt' <<'END_OF_FILE'
Log Entry: E-007
Report: Beacon reported out by a kayaker; it had been hidden behind a moored barge and was lit when seen from the channel.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-008.txt' <<'END_OF_FILE'
Log Entry: E-008
Report: Small yacht at E-03 has a hull fitting weeping steadily; owner cannot be reached and water is over the cabin floor.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-009.txt' <<'END_OF_FILE'
Log Entry: E-009
Report: Containment boom at the haul-out ramp has parted and the oil film it held is drifting toward the reeds.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-010.txt' <<'END_OF_FILE'
Log Entry: E-010
Report: Extinguisher on Pier 1 found emptied by vandals. A replacement is on order for next week.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-011.txt' <<'END_OF_FILE'
Log Entry: E-011
Report: Slip G-1 asks why the late-payment fee applied.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-012.txt' <<'END_OF_FILE'
Log Entry: E-012
Report: Siren at 11:00 was the county's monthly warning test.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-013.txt' <<'END_OF_FILE'
Log Entry: E-013
Report: Coast Guard auxiliary ran a simulated engine-room fire on Pier 2; flares burned out and the exercise was signed off.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-014.txt' <<'END_OF_FILE'
Log Entry: E-014
Report: After the fire drill we found that the standpipe valve on Pier 2 is seized and will not open at all. Not fixed.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-015.txt' <<'END_OF_FILE'
Log Entry: E-015
Report: Worn rope ladder on the workboat swapped for the new one as scheduled.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-016.txt' <<'END_OF_FILE'
Log Entry: E-016
Report: Wind warning is out for tomorrow evening; nothing to report on the docks today.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-017.txt' <<'END_OF_FILE'
Log Entry: E-017
Report: A piling near C-18 has come loose below the waterline and is gouging hulls.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-018.txt' <<'END_OF_FILE'
Log Entry: E-018
Report: The cover of the junction box by the crane is gone and live terminals are exposed. Cone placed beside it.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-019.txt' <<'END_OF_FILE'
Log Entry: E-019
Report: Changed the lamp in the east entrance beacon, but it still does not come on. Wiring suspected.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-020.txt' <<'END_OF_FILE'
Log Entry: E-020
Report: There is an argument between two contractors over who may park in the loading bay.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-021.txt' <<'END_OF_FILE'
Log Entry: E-021
Report: C-05 came to query an invoice and, while at the desk, mentioned that the pedestal by his slip makes his hand tingle. Nobody has been out to look.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-022.txt' <<'END_OF_FILE'
Log Entry: E-022
Report: Valve on the portable pump-out cart was dripping this morning; new washer fitted and the planks hosed and disinfected by 11:00.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-023.txt' <<'END_OF_FILE'
Log Entry: E-023
Report: Red buoy light flickering at 06:30; bulb swapped at 08:15, steady since.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-024.txt' <<'END_OF_FILE'
Log Entry: E-024
Report: Electrician attended pedestal 6, found a breaker tripped by an overloaded heater, reset it and tested every outlet as sound.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-025.txt' <<'END_OF_FILE'
Log Entry: E-025
Report: Wiped up diesel under pump 2 twice today and it keeps weeping from the union.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-026.txt' <<'END_OF_FILE'
Log Entry: E-026
Report: Station 3 ring cabinet is empty: no buoy, no throw line, and the regatta is on Saturday.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-027.txt' <<'END_OF_FILE'
Log Entry: E-027
Report: Liveaboard on D-07 complains of a noise at night. It is her own bilge pump running nonstop, and the boat sits inches lower than yesterday.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-028.txt' <<'END_OF_FILE'
Log Entry: E-028
Report: Visitor requests a second key fob for the shower block.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-029.txt' <<'END_OF_FILE'
Log Entry: E-029
Report: The bottom two rungs of the west seawall ladder have snapped; there is no way to climb out from the water there.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-030.txt' <<'END_OF_FILE'
Log Entry: E-030
Report: Broken deck board on Pier 3 lifted out and a new one screwed down before opening.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-031.txt' <<'END_OF_FILE'
Log Entry: E-031
Report: The fuel-shed detector was chirping. No smoke: the unit itself has failed and we hold no spare.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-032.txt' <<'END_OF_FILE'
Log Entry: E-032
Report: Galley smoke detector on A-11 went off; the cause is burnt toast, nothing more.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-033.txt' <<'END_OF_FILE'
Log Entry: E-033
Report: Overnight gusts tore the end float of Pier 5 off one of its anchor chains; it is swinging into the fairway.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-034.txt' <<'END_OF_FILE'
Log Entry: E-034
Report: Report of sparks behind the boathouse was a neighbour using an angle grinder on his own lawn, well clear of our property.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-035.txt' <<'END_OF_FILE'
Log Entry: E-035
Report: Rain squall passed through at 15:00; everything is where it was and the gutters coped.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-036.txt' <<'END_OF_FILE'
Log Entry: E-036
Report: Ring buoy missing from Station 5 at 09:00; spare hung in its place by 09:20.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-037.txt' <<'END_OF_FILE'
Log Entry: E-037
Report: Sedan without a permit tag in the members' lot; flyer left on the windscreen.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-038.txt' <<'END_OF_FILE'
Log Entry: E-038
Report: Boat at E-09 looked low in the water; owner had just filled her fresh-water tanks for a cruise, bilge dry.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-039.txt' <<'END_OF_FILE'
Log Entry: E-039
Report: Charter skipper is annoyed that his usual berth went to a visitor.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-040.txt' <<'END_OF_FILE'
Log Entry: E-040
Report: Pump-out nozzle on the fuel dock will not close and is dribbling waste across the planks and over the edge.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-041.txt' <<'END_OF_FILE'
Log Entry: E-041
Report: Complaint about loud guitar from the boat next to D-04 after 22:00.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-042.txt' <<'END_OF_FILE'
Log Entry: E-042
Report: A board on the main walkway has rotted through and a visitor's foot went in. Plywood laid over for now.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-043.txt' <<'END_OF_FILE'
Log Entry: E-043
Report: Two hinge bolts on the north gangway have sheared; the plate shifts four inches under foot.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-044.txt' <<'END_OF_FILE'
Log Entry: E-044
Report: Drain smell by the showers traced to a dry floor trap; topped up with water, smell gone.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-045.txt' <<'END_OF_FILE'
Log Entry: E-045
Report: Bent cleat on D-12 unbolted and a new one fitted before the boat came back.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-046.txt' <<'END_OF_FILE'
Log Entry: E-046
Report: Hire skiff swamped by a wake off the slipway was bailed dry and hauled out within the hour; no fuel aboard.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-047.txt' <<'END_OF_FILE'
Log Entry: E-047
Report: Frayed spring line on B-02 replaced on the spot with new line from the locker.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-048.txt' <<'END_OF_FILE'
Log Entry: E-048
Report: Dinghy at G-2 is down to its gunwales, with oily bilge water washing out into the basin.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-049.txt' <<'END_OF_FILE'
Log Entry: E-049
Report: Swim-platform ladder has come away from two of its four fixings and wobbles badly.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-050.txt' <<'END_OF_FILE'
Log Entry: E-050
Report: A heron has taken to the end float and a tenant is keen to have it moved because of the mess.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-051.txt' <<'END_OF_FILE'
Log Entry: E-051
Report: Man-overboard practice off the east float; dummy recovered in four minutes.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-052.txt' <<'END_OF_FILE'
Log Entry: E-052
Report: C-03 is disputing last month's electricity surcharge; passed to accounts.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-053.txt' <<'END_OF_FILE'
Log Entry: E-053
Report: Tenant says the Wi-Fi is dropping out on C dock.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-054.txt' <<'END_OF_FILE'
Log Entry: E-054
Report: Shore-power pedestal 14 crackled and threw blue sparks when a boat plugged in. Breaker off and taped; electrician not yet booked.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-055.txt' <<'END_OF_FILE'
Log Entry: E-055
Report: Annual extinguisher training for seasonal staff held on the hard standing.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-056.txt' <<'END_OF_FILE'
Log Entry: E-056
Report: Brisk 24-knot chop in the outer basin. Walked the cleats and fenders: all snug.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-057.txt' <<'END_OF_FILE'
Log Entry: E-057
Report: Loose paddleboard drifted into Reed Cove, tied up, and the owner has collected it.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-058.txt' <<'END_OF_FILE'
Log Entry: E-058
Report: Night watch heard a bang by the crane: a skip lid had slammed. No damage.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-059.txt' <<'END_OF_FILE'
Log Entry: E-059
Report: Cup of diesel spilled on the concrete apron, padded and swept at once; none reached the water.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-060.txt' <<'END_OF_FILE'
Log Entry: E-060
Report: Handrail on the ramp to C dock broke off at the top post and is now lying in the water.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-061.txt' <<'END_OF_FILE'
Log Entry: E-061
Report: Evacuation walk-through with the cafe staff; everyone mustered at the flagpole.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-062.txt' <<'END_OF_FILE'
Log Entry: E-062
Report: Fog is clearing after ten; all beacons seen working and no movements affected.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-063.txt' <<'END_OF_FILE'
Log Entry: E-063
Report: Loose bolt on the little gangway at D dock found at noon, tightened and checked by two of us before 13:00.
END_OF_FILE
mkdir -p 'entries'
cat > 'entries/E-064.txt' <<'END_OF_FILE'
Log Entry: E-064
Report: Green channel beacon stayed dark through dusk and a trawler nearly clipped the breakwater.
END_OF_FILE
