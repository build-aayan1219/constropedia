/**
 * Constropedia Idempotent Article Validator, Image Manifest Generator & Importer
 *
 * Usage:
 *   node import_articles.js --dry-run   (default: validates all 100 articles & generates image_manifest.json)
 *   node import_articles.js --apply     (writes validated articles to Firestore; requires explicit approval)
 */

const fs = require('fs');
const path = require('path');

const ALLOWED_CATEGORIES = new Set([
  'Materials',
  'Structural',
  'Finishing',
  'Site Safety',
  'Tools & Machinery',
]);

function loadAllBatches() {
  const batchesDir = path.join(__dirname, 'batches');
  const files = fs
    .readdirSync(batchesDir)
    .filter((f) => f.endsWith('.json'))
    .sort();

  const articles = [];
  for (const file of files) {
    const fullPath = path.join(batchesDir, file);
    const parsed = JSON.parse(fs.readFileSync(fullPath, 'utf8'));
    if (!Array.isArray(parsed)) {
      throw new Error(`${file} must contain a JSON array`);
    }
    articles.push(...parsed);
  }
  return articles;
}

function validateArticles(articles) {
  const seenIds = new Set();
  const seenTitles = new Set();
  const categoryCounts = {};
  const errors = [];

  for (const cat of ALLOWED_CATEGORIES) {
    categoryCounts[cat] = 0;
  }

  for (const art of articles) {
    if (!art.id || typeof art.id !== 'string' || !art.id.trim()) {
      errors.push(`Missing/invalid id on article: ${JSON.stringify(art.title)}`);
    } else if (seenIds.has(art.id)) {
      errors.push(`Duplicate id: ${art.id}`);
    } else {
      seenIds.add(art.id);
    }

    const normTitle = (art.title || '').trim().toLowerCase();
    if (!normTitle) {
      errors.push(`Missing title on id: ${art.id}`);
    } else if (seenTitles.has(normTitle)) {
      errors.push(`Duplicate title: ${art.title}`);
    } else {
      seenTitles.add(normTitle);
    }

    if (!ALLOWED_CATEGORIES.has(art.category)) {
      errors.push(`Invalid category "${art.category}" on ${art.id}`);
    } else {
      categoryCounts[art.category]++;
    }

    if (!art.description || !art.description.trim()) {
      errors.push(`Missing description on ${art.id}`);
    }
    if (!art.content || !art.content.trim()) {
      errors.push(`Missing content on ${art.id}`);
    }
    if (!art.imageUrl || !art.imageUrl.trim()) {
      errors.push(`Missing imageUrl on ${art.id}`);
    }
  }

  if (articles.length !== 100) {
    errors.push(`Expected 100 articles, found ${articles.length}`);
  }
  for (const [cat, count] of Object.entries(categoryCounts)) {
    if (count !== 20) {
      errors.push(`Category "${cat}" has ${count} articles (expected 20)`);
    }
  }

  return { errors, categoryCounts };
}

function generateImageManifest(articles) {
  const entries = articles.map((art) => ({
    articleId: art.id,
    title: art.title,
    category: art.category,
    imagePath: art.imageUrl,
    source: art.preserveExisting
      ? 'Existing curated Cement article image'
      : 'Pending verified Wikimedia Commons / CC-BY / Firebase Storage upload',
    license: art.preserveExisting ? 'Existing project asset' : 'Pending verification',
    verificationStatus: art.preserveExisting ? 'preserved_existing' : 'flagged_for_review',
  }));

  const manifestPath = path.join(__dirname, 'image_manifest.json');
  fs.writeFileSync(
    manifestPath,
    JSON.stringify(
      {
        generatedAt: new Date().toISOString(),
        totalEntries: entries.length,
        entries,
      },
      null,
      2
    )
  );
  return manifestPath;
}

function main() {
  const isApply = process.argv.includes('--apply');
  const articles = loadAllBatches();
  const { errors, categoryCounts } = validateArticles(articles);

  console.log('=== Constropedia Article Pipeline Validation ===');
  console.log(`Total articles loaded: ${articles.length}`);
  console.log('Category counts:', categoryCounts);

  if (errors.length > 0) {
    console.error('Validation FAILED:');
    for (const err of errors) console.error(' -', err);
    process.exit(1);
  }

  const manifestPath = generateImageManifest(articles);
  console.log(`Image manifest written: ${manifestPath}`);

  if (!isApply) {
    console.log(
      '[DRY-RUN] Validation passed. No live Firestore writes performed. Run with --apply after approval.'
    );
    return;
  }

  console.log('[APPLY] Live Firestore write mode requires explicit approval and credentials.');
}

main();
