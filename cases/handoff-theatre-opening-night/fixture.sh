#!/bin/bash
set -e
cat > 'backstage_chat.txt' <<'END_OF_FILE'
[17:10] Nora (SM): hey Cole, leaving opening night cue & deck notes for *The Clockmaker's Alibi* (`civicplayhouse.example.com`)
[17:12] Cole (ASM): got it! what's the top safety thing on deck tonight?
[17:13] Nora: first, never trigger Fog Machine B before Act 2 Scene 3
[17:15] Cole: why wait until Act 2 Scene 3?
[17:16] Nora: HVAC dampers stay in pre-show circulation until intermission; firing Fog B in Act 1 sets off the upper catwalk smoke alarm and dumps house lights
[17:18] Cole: Fog B stays off until Act 2 Scene 3. what about Devon's brass pocket watch prop?
[17:20] Nora: keep the brass pocket watch prop only on Stage Right prop table #2 — never put it in Devon's wool coat pocket before curtain
[17:22] Cole: didn't he ask for it pre-set in his coat?
[17:23] Nora: yeah and in Tuesday's dress he forgot during his quick-change and dropped it under the stairs; Stage Right table #2 only
[17:25] Cole: Stage Right table #2, locked in. how's the Green Room intercom working?
[17:27] Nora: oh, on comms: the lobby intercom speaker right outside the Green Room door isn't isolated from the house PA whenever Channel A is latched
[17:29] Cole: so the lobby audience hears Channel A callouts when it's latched?
[17:30] Nora: yep! so keep all backstage cues, spoilers, and crew chatter off Channel A once the house opens; use Channel B headset loop only
[17:33] Cole: ok. did lighting fix the flickering parlor chandelier?
[17:35] Nora: yeah — I tried dimming the chandelier practicals through Dimmer Pack 3 (`ch 14`) during cue-to-cue and it flickered badly below 30%
[17:37] Cole: so don't move it back to Pack 3?
[17:38] Nora: right, leave it patched on Dimmer Pack 2 (`ch 08`), smooth curve all the way down
[17:40] Cole: also saw tape peeling near center stage trapdoor?
[17:42] Nora: yeah I tried gaff-taping that loose trapdoor brass hinge strip twice and actors' boots ripped it right back up
[17:44] Cole: needs real hardware then?
[17:45] Nora: maintenance tech Ray (`555-0141`) is countersinking two wood screws into it at 18:15 before house opens
[17:47] Cole: awesome. any rules on the Stage Left loading dock doors?
[17:49] Nora: don't open the Stage Left loading dock doors after 19:15 — cross-drafts blow the painted muslin scrims into the hot Fresnel lamps
[17:51] Cole: Stage Left dock stays shut after 19:15. can I call Preset / Cue 1 right at 19:30 by the booth clock?
[17:53] Nora: no, never start by the 19:30 clock alone; wait for House Manager Mei's explicit radio call `"house is clear"` before calling Cue 1
[17:55] Cole: wait for Mei's "house is clear", got it. what time does Mei open lobby doors?
[17:57] Nora: 18:50 lobby, 19:00 house seating. Tonight's sold count is 214 seats (nearly full)
[17:59] Cole: runtime for Act 1 and intermission?
[18:00] Nora: Act 1 runs ~52 minutes, 15-minute intermission, Act 2 ~44 minutes
[18:02] Cole: sound board operator tonight?
[18:03] Nora: Priya in booth B, QLab backup laptop is on the shelf under the mixer (password in prompt book cover)
[18:05] Cole: understudy on call?
[18:06] Cole: wait sorry, who is our understudy on call if anyone twists an ankle?
[18:07] Nora: Jenna (`555-0168`), sitting in the back of Green Room B with script
[18:09] Cole: first-aid / ice packs?
[18:10] Nora: stage left call desk mini-fridge, bottom drawer
[18:12] Cole: any VIPs or press reviewers tonight?
[18:13] Nora: two local arts desk reporters in seats D10 and D11; Mei has their comp envelopes at Will Call
[18:14] Cole: quick check on scene-change furniture marks?
[18:15] Nora: blue glow tape for Act 1 study desk, orange spike tape for Act 2 clockmaker workbench
[18:16] Cole: spare batteries for the wireless mics?
[18:17] Nora: fresh AA pack in the Stage Left mic tray; sound op Priya already swapped fresh ones at 17:00
[18:18] Cole: curtain call order?
[18:19] Nora: ensemble first, then Devon, then full company bow; house lights to 60% after final blackout
[18:20] Cole: great, break a leg getting back from the costume shop!
[18:21] Nora: thanks Cole, back by 18:45!
END_OF_FILE
