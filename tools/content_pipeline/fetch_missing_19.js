const fs = require('fs');
const path = require('path');
const https = require('https');
const crypto = require('crypto');

const OUT_DIR = path.resolve(__dirname, '../../assets/images/articles');
const QUARANTINE_DIR = path.join(__dirname, 'quarantine');
const CONTACT_DIR = path.join(__dirname, 'contact_sheets');
const MANIFEST_PATH = path.join(__dirname, 'image_manifest.json');

const TARGET_QUERIES = {
  cement: ['Portland cement powder', 'cement bags', 'cement kiln'],
  mat_aac_blocks: ['aerated concrete', 'Ytong block', 'cellular concrete'],
  mat_fly_ash: ['fly ash', 'coal ash', 'pozzolan'],
  mat_ggbs: ['blast furnace slag', 'slag', 'granulated slag'],
  mat_chemical_admixtures: ['superplasticizer', 'concrete additive', 'plasticizer'],
  mat_geotextiles: ['geotextile', 'geosynthetic', 'filter fabric'],
  mat_aluminum_sections: ['aluminium extrusion', 'aluminum profile', 'extruded aluminum'],
  mat_epoxy_grouts: ['epoxy resin', 'grout mortar', 'resin adhesive'],
  str_raft_foundation: ['mat foundation', 'foundation rebar', 'concrete slab reinforcement'],
  str_rcc_columns: ['concrete column', 'rebar column', 'column formwork'],
  str_flat_slab: ['flat slab', 'concrete ceiling', 'waffle slab'],
  str_shear_walls: ['concrete wall', 'core wall', 'reinforced concrete wall'],
  str_earthquake_detailing: ['seismic retrofit', 'rebar cage', 'stirrups rebar'],
  str_ndt_concrete: ['ultrasonic testing', 'concrete testing', 'non-destructive testing'],
  fin_wall_putty: ['putty knife', 'spackling', 'wall filler'],
  fin_ceramic_vitrified_tiles: ['ceramic tile', 'floor tiling', 'porcelain tile'],
  fin_bathroom_waterproofing: ['waterproofing', 'bathroom renovation', 'tile membrane'],
  saf_emergency_evacuation: ['first aid kit', 'emergency exit', 'evacuation sign'],
  tm_rebar_cutter_bender: ['rebar bender', 'bolt cutter', 'steel bar'],
};

function fetchJson(url) {
  return new Promise((resolve, reject) => {
    https
      .get(url, { headers: { 'User-Agent': 'ConstropediaBot/1.0 (contact@binaryandbricks.com)' } }, (res) => {
        if (res.statusCode !== 200) {
          res.resume();
          return reject(new Error(`HTTP ${res.statusCode}`));
        }
        let data = '';
        res.on('data', (c) => (data += c));
        res.on('end', () => {
          try { resolve(JSON.parse(data)); } catch (e) { reject(e); }
        });
      })
      .on('error', reject);
  });
}

function downloadBuffer(url) {
  return new Promise((resolve, reject) => {
    https
      .get(url, { headers: { 'User-Agent': 'ConstropediaBot/1.0 (contact@binaryandbricks.com)' } }, (res) => {
        if (res.statusCode >= 300 && res.statusCode < 400 && res.headers.location) {
          res.resume();
          return downloadBuffer(res.headers.location).then(resolve, reject);
        }
        if (res.statusCode !== 200) {
          res.resume();
          return reject(new Error(`Download HTTP ${res.statusCode}`));
        }
        const chunks = [];
        res.on('data', (c) => chunks.push(c));
        res.on('end', () => resolve(Buffer.concat(chunks)));
      })
      .on('error', reject);
  });
}

async function searchUnique(queries, usedUrls) {
  for (const qText of queries) {
    const q = encodeURIComponent(qText);
    const api = `https://commons.wikimedia.org/w/api.php?action=query&generator=search&gsrnamespace=6&gsrsearch=${q}&gsrlimit=12&prop=imageinfo&iiprop=url|mime|extmetadata&iiurlwidth=640&format=json`;
    const json = await fetchJson(api);
    const pages = json?.query?.pages ? Object.values(json.query.pages) : [];
    for (const p of pages) {
      const info = p.imageinfo?.[0];
      if (!info) continue;
      const mime = info.mime || '';
      if (!mime.startsWith('image/jpeg') && !mime.startsWith('image/png')) continue;
      const thumb = info.thumburl || info.url;
      if (usedUrls.has(thumb)) continue;
      const meta = info.extmetadata || {};
      return {
        url: thumb,
        pageUrl: info.descriptionurl || '',
        license: meta.LicenseShortName?.value || 'Wikimedia Commons',
        attribution: (meta.Artist?.value || 'Wikimedia contributor').replace(/<[^>]+>/g, '').trim(),
      };
    }
  }
  return null;
}

function generateContactSheets(entries) {
  fs.mkdirSync(CONTACT_DIR, { recursive: true });
  const byCat = {};
  for (const e of entries) {
    byCat[e.category] = byCat[e.category] || [];
    byCat[e.category].push(e);
  }
  for (const [cat, items] of Object.entries(byCat)) {
    const slug = cat.toLowerCase().replace(/[^a-z0-9]+/g, '_');
    const cards = items
      .map(
        (it) => `<div class="card">
  <img src="../../${it.imagePath}" alt="${it.title}" />
  <div class="meta"><b>${it.title}</b><br><code>${it.articleId}</code> · ${it.license}<br><small>${it.verificationStatus}</small></div>
</div>`
      )
      .join('\n');
    const html = `<!doctype html><html><head><meta charset="utf-8"><title>${cat} Contact Sheet</title>
<style>body{font-family:sans-serif;background:#141312;color:#f3f1ee;padding:24px}
.grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(240px,1fr));gap:16px}
.card{background:#1f1d1b;border:1px solid #333;border-radius:10px;overflow:hidden}
img{width:100%;height:160px;object-fit:cover;display:block}
.meta{padding:10px;font-size:12px;line-height:1.4}</style></head>
<body><h1>${cat} (${items.length})</h1><div class="grid">${cards}</div></body></html>`;
    fs.writeFileSync(path.join(CONTACT_DIR, `${slug}.html`), html);
  }
}

async function main() {
  const manifest = JSON.parse(fs.readFileSync(MANIFEST_PATH, 'utf8'));
  const usedUrls = new Set();
  const usedHashes = new Set();
  const approvedIds = new Set();

  for (const e of manifest.entries) {
    if (e.verificationStatus === 'verified_unique_asset' && e.sha256) {
      usedUrls.add(e.source);
      usedHashes.add(e.sha256);
      approvedIds.add(e.articleId);
    }
  }

  // Quarantine stale unapproved files
  fs.mkdirSync(QUARANTINE_DIR, { recursive: true });
  for (const file of fs.readdirSync(OUT_DIR)) {
    const id = path.basename(file, path.extname(file));
    if (!approvedIds.has(id) && !TARGET_QUERIES[id]) {
      fs.renameSync(path.join(OUT_DIR, file), path.join(QUARANTINE_DIR, file));
      console.log(`[QUARANTINE] ${file}`);
    }
  }

  for (const e of manifest.entries) {
    const queries = TARGET_QUERIES[e.articleId];
    if (!queries) continue;

    const hit = await searchUnique(queries, usedUrls);
    if (!hit) {
      console.warn(`[MISS] ${e.articleId}`);
      continue;
    }
    const buf = await downloadBuffer(hit.url);
    const hash = crypto.createHash('sha256').update(buf).digest('hex');
    if (usedHashes.has(hash)) {
      console.warn(`[DUP-HASH] ${e.articleId}`);
      continue;
    }

    const outPath = path.join(OUT_DIR, `${e.articleId}.jpg`);
    fs.writeFileSync(outPath, buf);
    usedUrls.add(hit.url);
    usedHashes.add(hash);

    e.imagePath = `assets/images/articles/${e.articleId}.jpg`;
    e.source = hit.pageUrl || hit.url;
    e.license = hit.license;
    e.attribution = hit.attribution;
    e.sha256 = hash;
    e.bytes = buf.length;
    e.verificationStatus = 'verified_unique_asset';
    console.log(`[OK] ${e.articleId} (${(buf.length / 1024).toFixed(1)} KB) - ${hit.license}`);
  }

  const totalVerified = manifest.entries.filter((e) => e.verificationStatus === 'verified_unique_asset').length;
  const totalBytes = manifest.entries.reduce((s, e) => s + (e.bytes || 0), 0);

  manifest.generatedAt = new Date().toISOString();
  manifest.verifiedUniqueLocalAssets = totalVerified;
  manifest.uniqueSourceUrls = usedUrls.size;
  manifest.uniqueSha256Hashes = usedHashes.size;
  manifest.totalBytes = totalBytes;

  fs.writeFileSync(MANIFEST_PATH, JSON.stringify(manifest, null, 2));
  generateContactSheets(manifest.entries);

  console.log(`Done! ${totalVerified}/100 verified unique local images (${(totalBytes / (1024 * 1024)).toFixed(2)} MB).`);
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
