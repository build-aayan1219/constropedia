const path = require('path');
const fs = require('fs');
const { Firestore } = require(path.resolve(__dirname, '../firebase_import/node_modules/@google-cloud/firestore'));

const PROJECT_ID = 'constropedia-7d7a3';

async function main() {
  const db = new Firestore({ projectId: PROJECT_ID });

  // 1. Audit articles
  const articlesSnap = await db.collection('articles').get();
  console.log(`Live articles count: ${articlesSnap.size}`);

  const byCat = {};
  const cementDocs = [];
  for (const doc of articlesSnap.docs) {
    const d = doc.data();
    const cat = d.category || '(none)';
    byCat[cat] = (byCat[cat] || 0) + 1;
    if ((d.title || '').toLowerCase().includes('cement') || doc.id.toLowerCase().includes('cement')) {
      cementDocs.push({ id: doc.id, title: d.title, category: d.category, imageUrl: d.imageUrl || '' });
    }
  }
  console.log('Category counts:', byCat);
  console.log('Cement-related docs:', JSON.stringify(cementDocs, null, 2));

  // Backup existing articles to tools/content_pipeline/backup_articles.json
  const backup = articlesSnap.docs.map(d => ({ id: d.id, data: d.data() }));
  fs.writeFileSync(path.join(__dirname, 'backup_articles.json'), JSON.stringify(backup, null, 2));
  console.log(`Backed up ${backup.length} articles to backup_articles.json`);

  // 2. Audit mixtureData count
  const mixCountSnap = await db.collection('articles').doc('cement').collection('mixtureData').count().get();
  console.log(`Live articles/cement/mixtureData count: ${mixCountSnap.data().count}`);
}

main().catch(err => {
  console.error('Audit error:', err.message);
  process.exit(1);
});
