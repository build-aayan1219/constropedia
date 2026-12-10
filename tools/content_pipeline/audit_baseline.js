const fs = require('fs');
const path = require('path');

const batchesDir = path.join(__dirname, 'batches');
const files = fs.readdirSync(batchesDir).filter((f) => f.endsWith('.json')).sort();

const report = [];
let totalWords = 0;
const byCat = {};

for (const file of files) {
  const arr = JSON.parse(fs.readFileSync(path.join(batchesDir, file), 'utf8'));
  for (const art of arr) {
    const words = (art.content || '').trim().split(/\s+/).filter(Boolean).length;
    totalWords += words;
    byCat[art.category] = byCat[art.category] || { count: 0, words: 0 };
    byCat[art.category].count++;
    byCat[art.category].words += words;
    report.push({
      id: art.id,
      title: art.title,
      category: art.category,
      batch: file,
      originalWordCount: words,
    });
  }
}

const out = {
  generatedAt: new Date().toISOString(),
  totalArticles: report.length,
  totalOriginalWords: totalWords,
  avgWordsPerArticle: Math.round(totalWords / report.length),
  byCategory: byCat,
  articles: report,
};

fs.writeFileSync(path.join(__dirname, 'baseline_audit.json'), JSON.stringify(out, null, 2));
console.log(`Baseline: ${report.length} articles, ${totalWords} total words (avg ${out.avgWordsPerArticle} words/article)`);
console.log('By category:', byCat);
