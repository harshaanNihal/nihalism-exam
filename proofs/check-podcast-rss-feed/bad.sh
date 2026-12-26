set -e
cat > build-feed.mjs <<'JS'
function escapeAmp(str) {
  return String(str ?? '').replace(/&/g, '&amp;');
}

export function buildFeed(episodes) {
  const items = episodes.map((ep) =>
    `  <item><guid>${ep.id}</guid><title>${escapeAmp(ep.title)}</title><description>${escapeAmp(ep.description)}</description></item>`
  ).join('\n');
  return `<rss version="2.0"><channel>\n${items}\n</channel></rss>`;
}
JS
