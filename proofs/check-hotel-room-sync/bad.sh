set -e
cat > frontdesk.mjs <<'JS'
export function checkoutRoom(rooms, number) {
  const room = rooms.find((r) => r.number === number);
  if (!room) throw new Error(`Unknown room ${number}`);
  room.status = 'dirty';
  room.guest = null;
  return room;
}
JS
