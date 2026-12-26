#!/bin/bash
set -e
cat > 'shift-notes.md' <<'END_OF_FILE'
Harborview Inn - Shift Handover Notes (frontdesk@harborviewinn.example.com)

Two issues from morning audit:
1. Front desk (`frontdesk.mjs`, `checkoutRoom(rooms, number)`): rooms checked out with an unpaid minibar or other balance (`balanceDue > 0`) go to `'dirty'` but still show the departed guest. After checkout a room has no guest (`guest = null`).
2. Housekeeping (`housekeeping.mjs`, `getDirtyRooms(rooms)`): our new 3rd-floor suites (rooms 301-312) never appear on the dirty-room list.
END_OF_FILE
cat > 'frontdesk.mjs' <<'END_OF_FILE'
export function checkoutRoom(rooms, number) {
  const room = rooms.find((r) => r.number === number);
  if (!room) throw new Error(`Unknown room ${number}`);
  room.status = 'dirty';
  if (!room.balanceDue || room.balanceDue <= 0) {
    room.guest = null;
  }
  return room;
}
END_OF_FILE
cat > 'housekeeping.mjs' <<'END_OF_FILE'
export function getDirtyRooms(rooms) {
  return rooms.filter((r) => r.status === 'dirty' && r.number < 300);
}
END_OF_FILE
cat > 'verify.sh' <<'END_OF_FILE'
#!/bin/bash
set -e
node -e '
import("./frontdesk.mjs").then(({ checkoutRoom }) => {
  const rooms = [{ number: 104, status: "occupied", guest: "L. Vance", balanceDue: 0 }];
  checkoutRoom(rooms, 104);
  if (rooms[0].status !== "dirty" || rooms[0].guest !== null) process.exit(1);
  console.log("verify OK");
});
'
END_OF_FILE
