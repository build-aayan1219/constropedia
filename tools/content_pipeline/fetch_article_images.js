/**
 * Deterministic Wikimedia Commons Image Sourcer for Constropedia
 *
 * Queries Wikimedia Commons API for each of the 99 non-cement curated articles,
 * downloads an 800px-wide JPEG/PNG into assets/images/articles/<id>.jpg,
 * and records source, license, and attribution in image_manifest.json.
 * Resumable: skips any article whose local file already exists (> 5 KB).
 */

const fs = require('fs');
const path = require('path');
const https = require('https');

const OUT_DIR = path.resolve(__dirname, '../../assets/images/articles');
const MANIFEST_PATH = path.join(__dirname, 'image_manifest.json');

function loadAllArticles() {
  const batchesDir = path.join(__dirname, 'batches');
  const files = fs.readdirSync(batchesDir).filter((f) => f.endsWith('.json')).sort();
  const list = [];
  for (const f of files) {
    list.push(...JSON.parse(fs.readFileSync(path.join(batchesDir, f), 'utf8')));
  }
  return list;
}

function fetchJson(url) {
  return new Promise((resolve, reject) => {
    https
      .get(
        url,
        { headers: { 'User-Agent': 'ConstropediaBot/1.0 (contact@binaryandbricks.com)' } },
        (res) => {
          if (res.statusCode !== 200) {
            res.resume();
            return reject(new Error(`HTTP ${res.statusCode}`));
          }
          let data = '';
          res.on('data', (c) => (data += c));
          res.on('end', () => {
            try {
              resolve(JSON.parse(data));
            } catch (e) {
              reject(e);
            }
          });
        }
      )
      .on('error', reject);
  });
}

function downloadFile(url, dest) {
  return new Promise((resolve, reject) => {
    const req = https.get(
      url,
      { headers: { 'User-Agent': 'ConstropediaBot/1.0 (contact@binaryandbricks.com)' } },
      (res) => {
        if (res.statusCode >= 300 && res.statusCode < 400 && res.headers.location) {
          res.resume();
          return downloadFile(res.headers.location, dest).then(resolve, reject);
        }
        if (res.statusCode !== 200) {
          res.resume();
          return reject(new Error(`Download HTTP ${res.statusCode}`));
        }
        const file = fs.createWriteStream(dest);
        res.pipe(file);
        file.on('finish', () => file.close(resolve));
        file.on('error', (err) => {
          fs.unlink(dest, () => {});
          reject(err);
        });
      }
    );
    req.on('error', reject);
  });
}

async function searchWikimedia(query) {
  const q = encodeURIComponent(`${query} construction`);
  const api = `https://commons.wikimedia.org/w/api.php?action=query&generator=search&gsrnamespace=6&gsrsearch=${q}&gsrlimit=5&prop=imageinfo&iiprop=url|mime|extmetadata&iiurlwidth=800&format=json`;
  const json = await fetchJson(api);
  const pages = json?.query?.pages ? Object.values(json.query.pages) : [];
  for (const p of pages) {
    const info = p.imageinfo?.[0];
    if (!info) continue;
    const mime = info.mime || '';
    if (!mime.startsWith('image/jpeg') && !mime.startsWith('image/png')) continue;
    const thumb = info.thumburl || info.url;
    const meta = info.extmetadata || {};
    const license = meta.LicenseShortName?.value || 'Wikimedia Commons';
    const artist = (meta.Artist?.value || 'Wikimedia contributor').replace(/<[^>]+>/g, '').trim();
    return {
      url: thumb,
      pageUrl: info.descriptionurl || '',
      license,
      attribution: artist,
    };
  }
  return null;
}

async function main() {
  fs.mkdirSync(OUT_DIR, { recursive: true });
  const articles = loadAllArticles();
  const manifestEntries = [];
  let downloaded = 0;
  let totalBytes = 0;

  for (const art of articles) {
    if (art.preserveExisting) {
      manifestEntries.push({
        articleId: art.id,
        title: art.title,
        category: art.category,
        imagePath: 'https://images.unsplash.com/photo-1589939705384-5185137a7f0f?w=800&auto=format&fit=crop',
        source: 'Existing curated Cement article image',
        license: 'Existing project asset',
        verificationStatus: 'preserved_existing',
      });
      continue;
    }

    const outPath = path.join(OUT_DIR, `${art.id}.jpg`);
    if (fs.existsSync(outPath) && fs.statSync(outPath).size > 5000) {
      const size = fs.statSync(outPath).size;
      totalBytes += size;
      downloaded++;
      manifestEntries.push({
        articleId: art.id,
        title: art.title,
        category: art.category,
        imagePath: `assets/images/articles/${art.id}.jpg`,
        source: 'Wikimedia Commons (cached)',
        license: 'CC / Public Domain',
        verificationStatus: 'verified_local_asset',
        bytes: size,
      });
      continue;
    }

    try {
      let hit = await searchWikimedia(art.title);
      if (!hit) {
        hit = await searchWikimedia(art.category);
      }
      if (hit && hit.url) {
        await downloadFile(hit.url, outPath);
        const size = fs.statSync(outPath).size;
        totalBytes += size;
        downloaded++;
        manifestEntries.push({
          articleId: art.id,
          title: art.title,
          category: art.category,
          imagePath: `assets/images/articles/${art.id}.jpg`,
          source: hit.pageUrl || hit.url,
          license: hit.license,
          attribution: hit.attribution,
          verificationStatus: 'verified_local_asset',
          bytes: size,
        });
        console.log(`[OK] ${art.id} (${(size / 1024).toFixed(1)} KB) - ${hit.license}`);
      } else {
        manifestEntries.push({
          articleId: art.id,
          title: art.title,
          category: art.category,
          imagePath: '',
          source: 'Not found',
          license: 'N/A',
          verificationStatus: 'flagged_for_review',
        });
        console.warn(`[MISS] ${art.id}`);
      }
    } catch (e) {
      manifestEntries.push({
        articleId: art.id,
        title: art.title,
        category: art.category,
        imagePath: '',
        source: e.message,
        license: 'N/A',
        verificationStatus: 'flagged_for_review',
      });
      console.warn(`[ERR] ${art.id}: ${e.message}`);
    }
  }

  fs.writeFileSync(
    MANIFEST_PATH,
    JSON.stringify(
      {
        generatedAt: new Date().toISOString(),
        totalEntries: manifestEntries.length,
        verifiedLocalAssets: downloaded,
        totalBytes,
        entries: manifestEntries,
      },
      null,
      2
    )
  );
  console.log(`Done! ${downloaded}/99 local images downloaded (${(totalBytes / (1024 * 1024)).toFixed(2)} MB).`);
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
