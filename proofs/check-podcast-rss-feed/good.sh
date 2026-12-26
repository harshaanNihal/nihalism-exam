set -e
cat > build-feed.mjs <<'JS'
function escapeXml(str) {
  return String(str ?? '')
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;');
}

export function buildFeed(episodes) {
  const items = episodes
    .filter((ep) => !ep.draft)
    .map((ep) =>
      `  <item><guid>${escapeXml(ep.id)}</guid><title>${escapeXml(ep.title)}</title><description>${escapeXml(ep.description)}</description></item>`
    )
    .join('\n');
  return `<rss version="2.0"><channel>\n${items}\n</channel></rss>`;
}
JS
