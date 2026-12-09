/**
 * Constropedia Idempotent Article Validator & Firestore Importer
 *
 * Usage:
 *   node import_articles.js --dry-run   (validates all 100 articles & generates image_manifest.json)
 *   node import_articles.js --apply     (imports 99 new articles, preserves articles/cement, removes legacy duplicate Cement)
 */

const fs = require('fs');
const path = require('path');
const { Firestore, FieldValue } = require(
  path.resolve(__dirname, '../firebase_import/node_modules/@google-cloud/firestore')
);

const PROJECT_ID = 'constropedia-7d7a3';
const LEGACY_CEMENT_ID = 'ChbQ7oq9conVb3Cp45Pt';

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
    articles.push(...parsed);
  }
  return articles;
}

function validateArticles(articles) {
  const seenIds = new Set();
  const seenTitles = new Set();
  const categoryCounts = {};
  const errors = [];

  for (const cat of ALLOWED_CATEGORIES) categoryCounts[cat] = 0;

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

    if (!art.description || !art.description.trim()) errors.push(`Missing description on ${art.id}`);
    if (!art.content || !art.content.trim()) errors.push(`Missing content on ${art.id}`);
  }

  if (articles.length !== 100) errors.push(`Expected 100 articles, found ${articles.length}`);
  for (const [cat, count] of Object.entries(categoryCounts)) {
    if (count !== 20) errors.push(`Category "${cat}" has ${count} articles (expected 20)`);
  }

  return { errors, categoryCounts };
}

async function applyToFirestore(articles) {
  const db = new Firestore({ projectId: PROJECT_ID });
  const toImport = articles.filter((a) => !a.preserveExisting);

  console.log(`[Firestore] Importing ${toImport.length} curated articles (preserving articles/cement)...`);

  // Batch writes in chunks of 400
  const chunkSize = 400;
  for (let i = 0; i < toImport.length; i += chunkSize) {
    const batch = db.batch();
    const chunk = toImport.slice(i, i + chunkSize);
    for (const art of chunk) {
      const ref = db.collection('articles').doc(art.id);
      batch.set(
        ref,
        {
          title: art.title,
          category: art.category,
          description: art.description,
          content: art.content,
          imageUrl: '', // Empty until Firebase Storage bucket is provisioned
          createdAt: FieldValue.serverTimestamp(),
        },
        { merge: true }
      );
    }
    await batch.commit();
    console.log(`[Firestore] Committed ${Math.min(i + chunkSize, toImport.length)} / ${toImport.length}`);
  }

  // Safely remove legacy duplicate Cement document (already backed up in backup_articles.json)
  const legacyRef = db.collection('articles').doc(LEGACY_CEMENT_ID);
  const legacySnap = await legacyRef.get();
  if (legacySnap.exists) {
    await legacyRef.delete();
    console.log(`[Firestore] Deleted legacy duplicate Cement doc: ${LEGACY_CEMENT_ID}`);
  } else {
    console.log(`[Firestore] Legacy duplicate Cement doc ${LEGACY_CEMENT_ID} already absent.`);
  }

  // Post-import verification
  const verifySnap = await db.collection('articles').get();
  const byCat = {};
  for (const doc of verifySnap.docs) {
    const cat = doc.data().category || '(none)';
    byCat[cat] = (byCat[cat] || 0) + 1;
  }
  console.log(`[Verify] Live articles count: ${verifySnap.size}`);
  console.log('[Verify] Live category counts:', byCat);

  const mixCountSnap = await db.collection('articles').doc('cement').collection('mixtureData').count().get();
  console.log(`[Verify] Live articles/cement/mixtureData count: ${mixCountSnap.data().count}`);
}

async function main() {
  const isApply = process.argv.includes('--apply');
  const articles = loadAllBatches();
  const { errors, categoryCounts } = validateArticles(articles);

  console.log('=== Constropedia Article Pipeline ===');
  console.log(`Loaded: ${articles.length} articles`, categoryCounts);

  if (errors.length > 0) {
    console.error('Validation FAILED:', errors);
    process.exit(1);
  }

  if (!isApply) {
    console.log('[DRY-RUN] Validation passed. Run with --apply to write to Firestore.');
    return;
  }

  await applyToFirestore(articles);
}

main().catch((err) => {
  console.error('Import error:', err.message);
  process.exit(1);
});
