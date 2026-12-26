#!/bin/bash
set -e
cat > 'BOOKING_RULES.md' <<'END_OF_FILE'
# Civic Playhouse — Room Booking Conflict Rules

Rooms and their other names:
- **Main Stage**: also "the big hall" or "the auditorium"
- **Studio B**: also "the mirror room" or "the upstairs studio"
- **Green Room**: also "the lounge"

A thread goes on `conflicts.json` only if, by the end of the thread, two different groups still hold bookings for the same room, on the same date, at times that overlap.

NOT a conflict:
- One booking ends at the exact minute the next one begins.
- Different rooms or different dates.
- A group has withdrawn, cancelled, or changed its time, date or room so that nothing overlaps any more.

A change counts only once the group has actually made it. An idea, or a request that the other side give way, changes nothing.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-01.txt' <<'END_OF_FILE'
Thread: T-01
Knitters: upstairs studio May 21, 10:00-12:00.
Tap Class: Studio B May 21, 11:00-13:00.
Tap Class: done, we're in the lounge now.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-02.txt' <<'END_OF_FILE'
Thread: T-02
Debate Team: big hall May 5, 7-9pm.
Scouts: auditorium May 5, 20:00-21:00.
Scouts: we've switched to May 19.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-03.txt' <<'END_OF_FILE'
Thread: T-03
Camera Club: Green Room May 9, 6-8pm.
Garden Society: lounge, 9 May, 18:00-20:00.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-04.txt' <<'END_OF_FILE'
Thread: T-04
Drama Club: big hall May 25, 18:00-20:00.
Drama Club: please also pencil us in for the auditorium 19:00-21:00 on the 25th, for our own set-up.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-05.txt' <<'END_OF_FILE'
Thread: T-05
Lighting Crew: auditorium May 13, 08:00-10:00.
Tea Dancers: the big hall May 13, 2pm to 4pm.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-06.txt' <<'END_OF_FILE'
Thread: T-06
History Circle: Studio B May 17, 16:00-18:00.
Storytellers: the mirror room May 17, 17:00-18:30.
Storytellers: we give up the room, have a good session.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-07.txt' <<'END_OF_FILE'
Thread: T-07
Fencing Club: Studio B on May 29, 18:30-20:00.
Improv Class: we hold the mirror room from half past seven to half past nine that night.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-08.txt' <<'END_OF_FILE'
Thread: T-08
Youth Choir: auditorium May 24, 19:00-21:00.
Lighting Crew: we have Main Stage on the 24th from 5pm until 7pm sharp.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-09.txt' <<'END_OF_FILE'
Thread: T-09
Jazz Ensemble: Main Stage, May 14, 18:00-20:30.
Drama Club: we booked the big hall for 7:00 PM to 9:00 PM that night and can't shift.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-10.txt' <<'END_OF_FILE'
Thread: T-10
Jazz Ensemble: Main Stage May 14, 14:00-16:00.
Drama Club: we have the big hall that day, 4pm to 6pm.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-11.txt' <<'END_OF_FILE'
Thread: T-11
Film Club: the lounge, May 5, 19:00-21:00.
Debate Team: the auditorium, May 5, 19:00-21:00.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-12.txt' <<'END_OF_FILE'
Thread: T-12
Photo Society: auditorium May 30, 09:00-11:00.
Ukulele Group: Main Stage May 30, 10am-noon.
Ukulele Group: cancelled on our side as of this morning.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-13.txt' <<'END_OF_FILE'
Thread: T-13
Book Reading: Green Room, May 25, 19:00 to 21:00.
Stage Crew: we'll be setting out snacks in the lounge 8-10pm that evening.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-14.txt' <<'END_OF_FILE'
Thread: T-14
Brass Quintet: auditorium May 20, 17:00-19:00.
Comedy Troupe: Main Stage May 20, 18:00-20:00.
Comedy Troupe: we've taken Studio B for those hours instead.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-15.txt' <<'END_OF_FILE'
Thread: T-15
Yoga Circle: lounge, May 4, 10:00-11:15.
Knitters: Green Room May 4 from 11:00 to 12:30.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-16.txt' <<'END_OF_FILE'
Thread: T-16
Salsa Class: mirror room on Tuesday May 12, 20:00-21:30.
Poetry Slam: upstairs studio on Wednesday May 13, 8pm-10pm.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-17.txt' <<'END_OF_FILE'
Thread: T-17
Fencing Club: Studio B May 29, 17:00-19:00.
Sign-up sheet: Fencing Club, mirror room, May 29, 18:00-20:00.
Fencing secretary: that second line is just us entering it twice.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-18.txt' <<'END_OF_FILE'
Thread: T-18
Ballet Warmup: the upstairs studio on May 22, 15:00-17:00.
Mime Workshop: we have Studio B 4:00-5:30 pm on the 22nd and the flyers are printed.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-19.txt' <<'END_OF_FILE'
Thread: T-19
Jazz Ensemble: auditorium May 31, 19:00-21:00.
Poetry Slam: Main Stage May 31, 8pm-10pm.
Poetry Slam: fine, we've changed ours to 9pm-11pm.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-20.txt' <<'END_OF_FILE'
Thread: T-20
Book Club: Green Room May 18, 18:00-20:00.
Board Committee: lounge May 18, 19:00-21:00.
Board Committee: please strike our meeting, we won't be holding it.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-21.txt' <<'END_OF_FILE'
Thread: T-21
String Quartet: Main Stage May 2, 10:00-12:00.
Folk Dancers: big hall May 2, 11:00-13:00.
String Quartet: two of us have flu, so we are not coming.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-22.txt' <<'END_OF_FILE'
Thread: T-22
Storytellers: lounge on May 11 from 4pm to 6pm.
History Circle: Green Room, May 11, 17:00-19:00.
Storytellers: we thought about cancelling but we are going ahead.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-23.txt' <<'END_OF_FILE'
Thread: T-23
Opera Workshop: big hall May 1, 13:00-15:00.
Drumming Circle: we have the auditorium on May 10, 14:00-16:00.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-24.txt' <<'END_OF_FILE'
Thread: T-24
Opera Workshop: big hall, May 10, 13:00-15:00.
Drumming Circle: auditorium May 10, 14:00-16:00.
Photo Society: we had Main Stage at 14:00 too, but we're dropping ours.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-25.txt' <<'END_OF_FILE'
Thread: T-25
String Quartet: lounge May 23, 15:00-17:00.
Acoustic Trio: Green Room May 23, 16:00-18:00.
Acoustic Trio: saw it was taken, so ours is now 17:00-19:00.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-26.txt' <<'END_OF_FILE'
Thread: T-26
Improv Class: Studio B, May 26, 6pm-8pm.
Town Forum: we are in the big hall on May 26, 18:00-20:00.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-27.txt' <<'END_OF_FILE'
Thread: T-27
Salsa Class: mirror room May 12, 20:00-21:30.
Poetry Slam: upstairs studio, May 12, 9pm-11pm.
Caretaker: I have written to both and had no change from either.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-28.txt' <<'END_OF_FILE'
Thread: T-28
Quilters: upstairs studio May 8, 09:00 to 17:00.
Flute Trio: we have Studio B May 8, 12:00-13:00.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-29.txt' <<'END_OF_FILE'
Thread: T-29
String Quartet: lounge, May 19, 09:30-11:30.
Board Committee: Green Room from 10:30 until noon the same day.
Caretaker: neither has given way.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-30.txt' <<'END_OF_FILE'
Thread: T-30
Radio Players: auditorium May 7, 2pm to 5pm.
Scouts: Main Stage May 7, 16:00-18:00.
Scouts: we can start a bit later, so the sheet now says 16:30-18:00 for us.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-31.txt' <<'END_OF_FILE'
Thread: T-31
Stage Crew: Green Room May 31, 21:00-22:00.
Book Reading: lounge May 31, 19:00-20:45.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-32.txt' <<'END_OF_FILE'
Thread: T-32
Brass Quintet: big hall, May 27, noon to 14:30.
Town Forum: auditorium 1:30-3:00 PM, May 27.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-33.txt' <<'END_OF_FILE'
Thread: T-33
Mime Workshop: Green Room May 28, 1-3pm.
Stage Crew: lounge May 28, 14:00-16:00.
Stage Crew: forget ours, we'll manage without a room.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-34.txt' <<'END_OF_FILE'
Thread: T-34
Scouts: upstairs studio May 6, 17:00-19:00.
Garden Society: Green Room May 6, 5.30-6.30pm.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-35.txt' <<'END_OF_FILE'
Thread: T-35
Chess Society: lounge May 3, 1:00-2:30 pm.
Knitters: Green Room May 3, 14:30-16:00.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-36.txt' <<'END_OF_FILE'
Thread: T-36
Tap Class: we have the mirror room on May 16, 13:00 to 15:00.
Puppet Guild: we're down for Studio B 2pm-4pm on the 16th.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-37.txt' <<'END_OF_FILE'
Thread: T-37
Ballet Warmup: the mirror room May 22, 10:00-12:00.
Fencing Club: upstairs studio May 22, noon to 14:00.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-38.txt' <<'END_OF_FILE'
Thread: T-38
Ukulele Group: Main Stage on May 6 and May 13, 18:00-19:30.
Folk Dancers: big hall May 6, 19:00-21:00.
Ukulele Group: please cancel our May 13 slot. The 6th stays.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-39.txt' <<'END_OF_FILE'
Thread: T-39
Film Club: Studio B, May 5, 19:00-21:00.
Debate Team: the mirror room May 5, 20:00-22:00.
Debate Team: could Film Club finish at eight?
Film Club: sorry, no.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-40.txt' <<'END_OF_FILE'
Thread: T-40
Puppet Guild: mirror room May 16, 13:00-15:00.
Drama Club: we booked Studio B for May 17, 14:00-16:00.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-41.txt' <<'END_OF_FILE'
Thread: T-41
Camera Club: Green Room, June 9, 18:00-20:00.
Garden Society: lounge, May 9, 18:00-20:00.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-42.txt' <<'END_OF_FILE'
Thread: T-42
Radio Players: auditorium May 7, 2pm-5pm.
Comedy Troupe: Main Stage May 9, 3pm-4pm.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-43.txt' <<'END_OF_FILE'
Thread: T-43
Tea Dancers: the big hall, May 3, 14:00-16:00.
Chess Society: Main Stage May 3, 15:00-17:00.
Chess Society: we've moved. You'll find us in the auditorium, same hours.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-44.txt' <<'END_OF_FILE'
Thread: T-44
Yoga Circle: Studio B May 4, 08:00 to 09:00.
Tea Dancers: we take the mirror room, 9 to 11 in the morning, May 4.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-45.txt' <<'END_OF_FILE'
Thread: T-45
Film Club: Green Room May 12, 19:00-21:00.
Chess Society: is the lounge free then?
Film Club: no, we've got it.
Chess Society: no problem, we'll meet at the library.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-46.txt' <<'END_OF_FILE'
Thread: T-46
Quilters: big hall, May 8, 9am-5pm.
Flute Trio: we need the mirror room on May 8, 12:00-13:00.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-47.txt' <<'END_OF_FILE'
Thread: T-47
Town Forum: Main Stage May 27, 14:00-17:00.
Brass Quintet: big hall May 27, 16:00-18:00.
Town Forum: we'll wrap up at 16:00 and have amended the sheet.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-48.txt' <<'END_OF_FILE'
Thread: T-48
Choir: Main Stage May 15, 18:00-20:00.
Tap Class: Studio B May 15, 18:30-20:30.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-49.txt' <<'END_OF_FILE'
Thread: T-49
Youth Choir: auditorium May 21, 5.30 to 7.30 in the evening.
Comedy Troupe: Main Stage that date, 18:30-20:30.
Youth Choir: we will not reschedule.
Comedy Troupe: nor will we.
END_OF_FILE
mkdir -p 'threads'
cat > 'threads/T-50.txt' <<'END_OF_FILE'
Thread: T-50
Youth Choir: Studio B May 11, 5-6pm.
Mime Workshop: upstairs studio May 11, 18:15-19:15.
END_OF_FILE
