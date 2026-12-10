const fs = require('fs');
const path = require('path');

const BATCHES_DIR = path.join(__dirname, 'batches');
const REVIEW_DIR = path.join(__dirname, 'content_review');

function moveReferencesToEnd(content) {
  const refRegex = /\n*## References\n([\s\S]*?)(?=\n## |$)/g;
  const refBlocks = [];
  const cleaned = content.replace(refRegex, (_, body) => {
    const lines = body
      .split('\n')
      .map((l) => l.trim())
      .filter(Boolean);
    refBlocks.push(...lines);
    return '';
  });

  const uniqueRefs = [...new Set(refBlocks)];
  if (uniqueRefs.length === 0) return content.trim();

  return `${cleaned.trim()}\n\n## References\n${uniqueRefs.join('\n')}`;
}

function generateHtmlReviewFiles(allArticles) {
  fs.mkdirSync(REVIEW_DIR, { recursive: true });
  const byCat = {};
  for (const art of allArticles) {
    byCat[art.category] = byCat[art.category] || [];
    byCat[art.category].push(art);
  }
  for (const [cat, items] of Object.entries(byCat)) {
    const slug = cat.toLowerCase().replace(/[^a-z0-9]+/g, '_');
    const outPath = path.join(REVIEW_DIR, `${slug}.html`);
    const body = items
      .map((art) => {
        const wc = art.content.trim().split(/\s+/).filter(Boolean).length;
        const escaped = art.content
          .replace(/&/g, '&amp;')
          .replace(/</g, '&lt;')
          .replace(/>/g, '&gt;')
          .replace(/\n/g, '<br>');
        return `<article class="card">
  <h2>${art.title}</h2>
  <div class="meta">ID: <code>${art.id}</code> · Words: <b>${wc}</b> · Status: <span>expanded_pending_expert_review</span></div>
  <p class="desc"><b>Definition:</b> ${art.description}</p>
  <div class="content">${escaped}</div>
</article>`;
      })
      .join('\n');

    const html = `<!doctype html><html><head><meta charset="utf-8"><title>${cat} — Content Review</title>
<style>body{font-family:system-ui,sans-serif;background:#141312;color:#f3f1ee;max-width:960px;margin:0 auto;padding:24px}
.card{background:#1f1d1b;border:1px solid #333;border-radius:12px;padding:20px;margin-bottom:20px}
h2{margin:0 0 6px;color:#e6a65d}.meta{font-size:12px;color:#b5aea6;margin-bottom:10px}
.desc{background:#292623;padding:10px;border-radius:8px}.content{font-size:14px;line-height:1.6}</style></head>
<body><h1>${cat} (${items.length} Articles)</h1>${body}</body></html>`;
    fs.writeFileSync(outPath, html);
  }
}

function main() {
  const files = fs.readdirSync(BATCHES_DIR).filter((f) => f.endsWith('.json')).sort();
  const all = [];
  let endsWithRef = 0;

  for (const f of files) {
    const p = path.join(BATCHES_DIR, f);
    const arr = JSON.parse(fs.readFileSync(p, 'utf8'));
    for (const art of arr) {
      art.content = moveReferencesToEnd(art.content);
      const lastHeadingIdx = art.content.lastIndexOf('\n## ');
      if (lastHeadingIdx !== -1 && art.content.slice(lastHeadingIdx).startsWith('\n## References')) {
        endsWithRef++;
      }
      all.push(art);
    }
    fs.writeFileSync(p, JSON.stringify(arr, null, 2));
  }

  generateHtmlReviewFiles(all);
  console.log(`Reordered References to end on ${endsWithRef}/${all.length} articles and regenerated 5 HTML review files.`);
}

main();
