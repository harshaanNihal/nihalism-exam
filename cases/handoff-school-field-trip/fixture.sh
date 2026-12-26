#!/bin/bash
set -e
cat > 'trip_messages.txt' <<'END_OF_FILE'
[16:05] Ms. Lin: hey Mr. Rivera, super sorry for the last-minute handoff for tomorrow's 5th-grade museum trip (`maplewood.example.com`)
[16:06] Mr. Rivera: no problem at all, hope she feels better! give me the full rundown for Room 14
[16:08] Ms. Lin: 26 students total plus 4 parent chaperones, leaving Maplewood Elementary at 08:30 sharp
[16:10] Mr. Rivera: got it. any medical or allergy alerts I need front and center?
[16:12] Ms. Lin: yes — Maya Patel (Room 14) has a severe peanut and tree-nut allergy. please never seat Maya in a bus row or lunch table near anyone with nut snacks
[16:14] Mr. Rivera: okay, nut-free lunch table and bus row for Maya. where is her EpiPen?
[16:15] Ms. Lin: in the red zippered pouch — keep Maya's EpiPen with the adult leading her group at all times, don't lock it in the bus luggage bay
[16:17] Mr. Rivera: red pouch stays with her group adult, never under the bus. anything else on lunch or museum stops?
[16:19] Ms. Lin: yes, don't let students go into the Fossil Prep Lab gift shop — Principal Gomez banned gift-shop stops after last fall's bus delay
[16:21] Mr. Rivera: skip the gift shop completely, got it. can chaperones take group photos for the school newsletter?
[16:23] Ms. Lin: hm, Owen Brooks doesn't have a signed photo or media release form on file with the office
[16:25] Mr. Rivera: so no photos of Owen and keep him out of any newsletter or group pictures
[16:27] Ms. Lin: right, double-check the frame before anyone snaps! speaking of the museum, earlier I tried emailing `groups@museum.example.com` to move our planetarium slot from 11:30 to 13:00
[16:29] Mr. Rivera: did they move it?
[16:30] Ms. Lin: no, the address bounced/never replied for two days — don't try to reschedule; we are locked into the 11:30 planetarium show
[16:32] Mr. Rivera: 11:30 planetarium it is. how are the student name badges looking?
[16:34] Ms. Lin: I tried printing extra clip-on badges on the Room 14 printer before I left, and it jammed and ran out of toner
[16:36] Mr. Rivera: okay ignore Room 14 printer — where are spares?
[16:37] Ms. Lin: blank peel-and-stick badges and Sharpies are in the main office supply closet on shelf 2
[16:39] Mr. Rivera: easy. how many buses are we taking?
[16:40] Ms. Lin: two buses (Bus #1 and Bus #2). wait, don't board Bus #2 until driver Mr. Alvarez finishes the wheelchair lift safety check and gives you the thumbs-up
[16:42] Mr. Rivera: no boarding Bus #2 until Mr. Alvarez clears the lift. what time do we get back?
[16:44] Ms. Lin: back at school curb by 15:10 for 15:15 dismissal
[16:46] Mr. Rivera: any pickup rules at 15:15?
[16:47] Ms. Lin: only release students at 15:15 to adults listed on the blue clipboard sheet — never let a parent take a neighbor's child without a signed note from the front office
[16:49] Mr. Rivera: strict blue-sheet pickup only. what are our chaperone names and groups?
[16:51] Ms. Lin: Group A: Mrs. Kim (`555-0131`, 7 kids including Maya); Group B: Mr. Brooks (`555-0148`, 7 kids); Group C: Ms. Ortiz (`555-0155`, 6 kids); Group D: Mr. Cho (`555-0163`, 6 kids)
[16:53] Mr. Rivera: museum check-in voucher code?
[16:54] Ms. Lin: confirmation `#NHM-5509` in the yellow folder on my desk, already paid in full by PTA
[16:56] Mr. Rivera: where are the sack lunches stored during the morning galleries?
[16:57] Ms. Lin: Museum Coat Check B (`east entrance`) holds the four rolling coolers for free
[16:59] Mr. Rivera: emergency nurse/office number back at school?
[17:00] Ms. Lin: `555-0101` (Principal Gomez) or `nurse@maplewood.example.com`
[17:01] Mr. Rivera: any students needing midday medication from the nurse kit?
[17:02] Ms. Lin: yes, Sam Park takes his inhaler before walking the outdoor Dinosaur Trail; nurse packed it in Group C's medical zip bag
[17:03] Mr. Rivera: got it, Ms. Ortiz has Sam's inhaler in Group C. rain backup for lunch?
[17:04] Ms. Lin: Museum Atrium benches on Level 1 are reserved for school groups if it drizzles
[17:05] Mr. Rivera: bus driver contact for Bus #1?
[17:06] Ms. Lin: Ms. Jenkins (`555-0122`), parked in loading zone B by 08:15
[17:07] Mr. Rivera: any extra permission slips missing?
[17:08] Ms. Lin: all 26 are signed and clipped inside the yellow folder (`#NHM-5509`)
[17:09] Mr. Rivera: any clipboards or pencils left on your desk?
[17:10] Ms. Lin: two clipboards with attendance rosters and 30 golf pencils in the top tray
[17:11] Mr. Rivera: awesome, thanks for pulling this together while taking care of your daughter!
[17:12] Ms. Lin: thank you Mr. Rivera, text me at `555-0184` only if something gets stuck!
END_OF_FILE
