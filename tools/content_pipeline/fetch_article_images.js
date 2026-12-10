/**
 * Topic-Specific, Deduplicated Wikimedia Commons Image Sourcer
 *
 * - Removes broad category fallback searches.
 * - Enforces unique source URLs and unique SHA-256 file hashes across all articles.
 * - Records source URL, license, attribution, and SHA-256 hash in image_manifest.json.
 */

const fs = require('fs');
const path = require('path');
const https = require('https');
const crypto = require('crypto');

const OUT_DIR = path.resolve(__dirname, '../../assets/images/articles');
const MANIFEST_PATH = path.join(__dirname, 'image_manifest.json');

// Topic-specific search overrides for clean, accurate Wikimedia Commons hits
const QUERY_OVERRIDES = {
  mat_concrete_aggregates: 'crushed stone aggregate gravel construction',
  mat_reinforcing_steel: 'rebar steel reinforcement concrete',
  mat_structural_steel: 'structural steel I-beam construction',
  mat_clay_bricks: 'red clay bricks masonry',
  mat_aac_blocks: 'autoclaved aerated concrete block',
  mat_fly_ash: 'fly ash powder concrete',
  mat_ggbs: 'blast furnace slag cement',
  mat_silica_fume: 'silica fume concrete',
  mat_chemical_admixtures: 'concrete admixture liquid',
  mat_construction_water: 'concrete mixing water',
  mat_lime_mortar: 'lime mortar masonry',
  mat_timber_plywood: 'plywood timber sheets',
  mat_bitumen_asphalt: 'asphalt paving bitumen road',
  mat_waterproofing_membranes: 'roof waterproofing membrane',
  mat_geotextiles: 'geotextile fabric road construction',
  mat_architectural_glass: 'glass facade curtain wall',
  mat_aluminum_sections: 'aluminium extrusion profile',
  mat_pvc_cpvc_pipes: 'PVC plumbing pipes',
  mat_epoxy_grouts: 'epoxy resin grout',
  str_shallow_foundations: 'concrete footing foundation',
  str_raft_foundation: 'concrete mat raft foundation rebar',
  str_pile_foundation: 'pile driving foundation rig',
  str_rcc_columns: 'reinforced concrete column formwork',
  str_rcc_beams: 'reinforced concrete beam',
  str_one_way_two_way_slabs: 'concrete slab rebar',
  str_flat_slab: 'concrete flat slab ceiling',
  str_shear_walls: 'concrete shear wall construction',
  str_retaining_walls: 'concrete retaining wall',
  str_staircase_design: 'concrete staircase construction',
  str_prestressed_concrete: 'prestressed concrete bridge girder',
  str_steel_trusses: 'steel roof truss',
  str_lintels_chajjas: 'concrete lintel window',
  str_expansion_joints: 'bridge expansion joint',
  str_load_bearing_masonry: 'brick masonry wall',
  str_earthquake_detailing: 'seismic rebar stirrups',
  str_bar_bending_schedule: 'rebar bending steel',
  str_formwork_shoring: 'concrete formwork shoring',
  str_concrete_curing: 'concrete curing slab',
  str_ndt_concrete: 'rebound hammer concrete test',
  fin_cement_plastering: 'wall plastering trowel',
  fin_gypsum_plaster: 'gypsum plaster wall',
  fin_wall_putty: 'wall putty scraper',
  fin_interior_exterior_paints: 'house painting roller wall',
  fin_ceramic_vitrified_tiles: 'ceramic floor tile installation',
  fin_natural_stone_flooring: 'marble granite floor',
  fin_terrazzo_epoxy_flooring: 'terrazzo floor polished',
  fin_false_ceilings: 'suspended ceiling grid',
  fin_wooden_doors_frames: 'wooden door frame',
  fin_upvc_aluminum_windows: 'aluminum window frame',
  fin_bathroom_waterproofing: 'bathroom tile waterproofing',
  fin_terrace_heat_insulation: 'flat roof waterproofing',
  fin_external_cladding: 'facade cladding building',
  fin_wood_polishing: 'wood varnish brush',
  fin_skirting_dado: 'floor skirting baseboard',
  fin_acoustic_treatment: 'acoustic wall panels',
  fin_sanitaryware_fixtures: 'bathroom sink faucet',
  fin_modular_electrical_trim: 'electrical conduit wiring',
  fin_tile_adhesives_grouts: 'tile adhesive notched trowel',
  fin_anti_skid_paving: 'interlocking concrete pavers',
  saf_ppe_standards: 'construction hard hat safety vest',
  saf_working_at_height: 'safety harness fall arrest',
  saf_scaffolding_safety: 'construction scaffolding',
  saf_excavation_trenching: 'trench shoring excavation',
  saf_confined_space: 'manhole confined space',
  saf_electrical_safety: 'electrical distribution panel',
  saf_crane_rigging: 'crane rigging hook',
  saf_fire_prevention: 'fire extinguisher red',
  saf_hot_work_permit: 'arc welding sparks',
  saf_lockout_tagout: 'lockout tagout padlock',
  saf_hazardous_materials: 'chemical drum storage',
  saf_silica_dust_control: 'dust mask respirator',
  saf_noise_vibration: 'earmuffs hearing protection',
  saf_housekeeping_5s: 'construction site material',
  saf_emergency_evacuation: 'first aid kit emergency',
  saf_demolition_safety: 'building demolition excavator',
  saf_traffic_management: 'traffic cone road safety',
  saf_permit_to_work: 'safety inspection clipboard',
  saf_heat_stress: 'construction worker water',
  saf_safety_signage: 'construction warning sign',
  tm_concrete_mixer: 'concrete mixer truck',
  tm_needle_vibrator: 'concrete vibrator',
  tm_tower_crane: 'tower crane construction',
  tm_excavator: 'hydraulic excavator',
  tm_backhoe_loader: 'backhoe loader',
  tm_total_station: 'total station surveying',
  tm_auto_level: 'surveying level tripod',
  tm_rebar_cutter_bender: 'rebar cutter machine',
  tm_plate_compactor: 'plate compactor',
  tm_concrete_pump: 'concrete boom pump',
  tm_power_trowel: 'power trowel concrete',
  tm_angle_grinder: 'angle grinder sparks',
  tm_rotary_hammer: 'rotary hammer drill',
  tm_arc_welding_machine: 'welding machine',
  tm_slump_cone: 'concrete slump test',
  tm_ctm_machine: 'concrete compression test',
  tm_rebound_hammer: 'schmidt hammer',
  tm_laser_distance_meter: 'laser distance meter',
  tm_scaffolding_couplers: 'scaffolding coupler clamp',
  tm_dewatering_pump: 'submersible water pump',
};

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

function downloadBuffer(url) {
  return new Promise((resolve, reject) => {
    https
      .get(
        url,
        { headers: { 'User-Agent': 'ConstropediaBot/1.0 (contact@binaryandbricks.com)' } },
        (res) => {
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
        }
      )
      .on('error', reject);
  });
}

async function searchUniqueWikimedia(query, usedUrls) {
  const q = encodeURIComponent(query);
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
  const usedUrls = new Set();
  const usedHashes = new Set();
  const manifestEntries = [];
  let approved = 0;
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

    const query = QUERY_OVERRIDES[art.id] || art.title.replace(/\([^)]*\)/g, '').trim();
    const outPath = path.join(OUT_DIR, `${art.id}.jpg`);

    try {
      const hit = await searchUniqueWikimedia(query, usedUrls);
      if (!hit) {
        manifestEntries.push({
          articleId: art.id,
          title: art.title,
          category: art.category,
          imagePath: '',
          source: `No unique match for "${query}"`,
          license: 'N/A',
          verificationStatus: 'flagged_for_review',
        });
        console.warn(`[MISS] ${art.id} (${query})`);
        continue;
      }

      const buf = await downloadBuffer(hit.url);
      const hash = crypto.createHash('sha256').update(buf).digest('hex');
      if (usedHashes.has(hash)) {
        manifestEntries.push({
          articleId: art.id,
          title: art.title,
          category: art.category,
          imagePath: '',
          source: hit.pageUrl || hit.url,
          license: hit.license,
          verificationStatus: 'flagged_duplicate_hash',
        });
        console.warn(`[DUP-HASH] ${art.id}`);
        continue;
      }

      fs.writeFileSync(outPath, buf);
      usedUrls.add(hit.url);
      usedHashes.add(hash);
      totalBytes += buf.length;
      approved++;

      manifestEntries.push({
        articleId: art.id,
        title: art.title,
        category: art.category,
        imagePath: `assets/images/articles/${art.id}.jpg`,
        source: hit.pageUrl || hit.url,
        license: hit.license,
        attribution: hit.attribution,
        sha256: hash,
        bytes: buf.length,
        verificationStatus: 'verified_unique_asset',
      });
      console.log(`[OK] ${art.id} (${(buf.length / 1024).toFixed(1)} KB) - ${hit.license}`);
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
        verifiedUniqueLocalAssets: approved,
        uniqueSourceUrls: usedUrls.size,
        uniqueSha256Hashes: usedHashes.size,
        totalBytes,
        entries: manifestEntries,
      },
      null,
      2
    )
  );
  console.log(
    `Done! ${approved}/99 unique local images (${(totalBytes / (1024 * 1024)).toFixed(2)} MB), ${usedUrls.size} unique URLs, ${usedHashes.size} unique SHA-256 hashes.`
  );
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
