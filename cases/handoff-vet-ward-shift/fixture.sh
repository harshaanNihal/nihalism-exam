#!/bin/bash
set -e
cat > 'shift_handover_chat.txt' <<'END_OF_FILE'
[18:45] Priya (Day Tech): hey Ben, leaving evening ward notes for Harbor Paws (`harborpaws.example.com`)
[18:46] Ben (Night Tech): thanks Priya, how full is the ward tonight?
[18:47] Priya: 6 inpatients total, pretty calm. first up, Barnaby (orange tabby, Kennel 4) is booked for dental extraction at 07:30
[18:49] Ben: got it, Barnaby Kennel 4. evening meal schedule for him?
[18:50] Priya: give Barnaby no food or water after 21:00 tonight — strict surgical fast
[18:52] Ben: okay pull his bowls at 21:00 sharp. did he eat anything earlier?
[18:53] Priya: barely — I tried syringe-feeding him warmed renal wet pate twice and dabbing appetite gel on his paw, he refused both and spat the gel out
[18:55] Ben: noted, won't push syringe feeding. what about Milo in Run 2?
[18:57] Priya: Milo (shepherd mix, Run 2) is recovering from paw laceration sutures. we never walk Milo in the shared yard while any other dog is out
[18:59] Ben: leash reactive?
[19:00] Priya: yeah very reactive toward other dogs — solo yard walks only after you confirm the yard is empty
[19:02] Ben: also saw a shredded fabric cone outside Run 2?
[19:03] Priya: ha, yeah I tried putting the soft fabric e-collar on Milo earlier — he chewed straight through the Velcro strap in 10 minutes
[19:05] Ben: okay, stick with the rigid plastic cone on him
[19:07] Priya: yep! next is Kuma (shiba, Kennel 2, Mrs. Sato's dog), still on IV fluids overnight for pancreatitis
[19:09] Ben: Dr. Ortiz wants Kuma rechecked at 06:30 right?
[19:10] Priya: yes. also, on the clinic software: our automatic SMS script fires a "ready for pickup" text immediately if you flip any chart's status to `Discharged` before midnight, and Mrs. Sato gets super anxious and drives straight over even if Kuma isn't cleared yet
[19:13] Ben: right, I won't mark Kuma's chart `Discharged` early before Dr. Ortiz clears him tomorrow
[19:15] Priya: thanks, leave Kuma as `Inpatient - Overnight`. moving to Kennel 7: Rosie (beagle, post-op spay)
[19:17] Ben: pain meds for Rosie tonight?
[19:18] Priya: don't give Rosie any oral metacam or other NSAIDs — she is still on prednisone and needs a 72-hour washout; gabapentin only at 22:00 (100 mg)
[19:20] Ben: gabapentin 100 mg only, zero NSAIDs/metacam for Rosie. what about Daisy in Kennel 5?
[19:22] Priya: Daisy (golden retriever) needs a 05:00 packed-cell-volume blood draw
[19:23] Ben: standard jugular draw?
[19:24] Priya: no, only draw blood from Daisy's saphenous (back leg) vein, never the jugular — she has a big neck hematoma from this morning
[19:26] Ben: saphenous vein only for Daisy, got it. who is in Kennel 1?
[19:27] Priya: Oliver (senior tuxedo cat), diabetic — check blood glucose at 23:00 and give 2 units glargine if BG > 200 mg/dL
[19:29] Ben: insulin bottle location?
[19:30] Priya: top door shelf of pharmacy fridge #1, labeled with blue tape
[19:32] Ben: and Kennel 3?
[19:33] Priya: Pepper (dachshund), IV pump rate 18 mL/hr LRS, check catheter wrap for swelling at midnight
[19:35] Ben: where's the backup oxygen concentrator if anyone gets dyspneic?
[19:36] Priya: ICU alcove next to crash cart, plugged into the red backup generator outlet
[19:38] Ben: who is on-call DVM overnight?
[19:39] Priya: Dr. Ortiz (`555-0137` or `ortiz@harborpaws.example.com`), lives 12 minutes away
[19:41] Ben: laundry / isolation gowns restocked?
[19:42] Priya: 2 dryer loads still warm in utility room, biohazard bin by back sink was emptied at 18:00
[19:44] Ben: key lockbox code for early morning janitor?
[19:45] Priya: `7194#`, janitor arrives at 05:45
[19:46] Ben: any special diet notes for Oliver or Pepper?
[19:47] Priya: Oliver eats half-can `GlycoBalance` after his 23:00 insulin check; Pepper gets bland turkey rice at 06:00
[19:48] Ben: oxygen concentrator flow meter setting if needed?
[19:49] Priya: pre-set to 2 L/min on the regulator, extra nasal cannulas are in the top crash cart drawer
[19:50] Ben: everything makes sense, catch your train!
[19:51] Priya: thanks Ben, smooth shift!
END_OF_FILE
