/**
 * SK ÇEKİRDEK REFERANS ÜRETİCİSİ — prototipin KENDİ kodundan sayı çıkarır
 * ══════════════════════════════════════════════════════════════════════════
 *
 * Swift'e taşınan saf çekirdeğin (klavye düzeni · ses sentezi · uyanış
 * vuruşları · kural vektörleri) doğru olup olmadığını söyleyebilmek için bir
 * REFERANSA ihtiyaç var. Referans elle yazılamaz: elle yazılan sayı,
 * kaynağın değiştiğini göremez ve sessizce çürür (bu deponun kayıtlı dersi —
 * `Color.swift`in "149 çağrı" yorumu tam olarak böyle öldü).
 *
 * ⇒ Bu betik prototipin **kendi kaynağını çalıştırır** ve çıktısını JSON'a
 *   döker. Node 24 `.ts` dosyalarını tip-soyarak doğrudan içe aktarır;
 *   hiçbir derleme adımı, hiçbir kopyalanmış tablo yok.
 *
 * ⚠ KAYNAK SALT OKUNUR. Kilitli klasör (`~/Desktop/sk-prototype`) ve repo
 *   içindeki dondurulmuş klon (`SatoshisKeyboardApp/`) YAZILMAZ. Bu betik
 *   iki yerden birini okur (klonu tercih eder — repo içinde ve aynı
 *   commit'te durur), ikisi de yoksa ÖLÇÜLEMEDİ der ve 2 döner.
 *
 * ⚠ `KeyboardArt.tsx` bir REACT bileşeni: içinde CSS ve parçacık katmanı
 *   ithalleri var, node onu olduğu gibi çalıştıramaz. Düzen verisi dosyanın
 *   JSX'ten ÖNCEKİ bölgesinde yaşıyor; bu betik o bölgeyi kaynaktan KESER ve
 *   değerlendirir. Kopyalamaz — keser. Kesimin doğru yeri çıpalarla
 *   doğrulanır (`const ROWS`, `const PLACED`, `const BY_CODE`); çıpa
 *   kayarsa betik durur, sessizce yanlış sayı üretmez.
 *
 * Kullanım:
 *   node tools/sk-cekirdek/referans-uret.mjs > tools/sk-cekirdek/referans.json
 *   node tools/sk-cekirdek/referans-uret.mjs --bolum duzen
 */
import { register } from 'node:module';
import { existsSync, readFileSync } from 'node:fs';
import { homedir } from 'node:os';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const BURASI = dirname(fileURLToPath(import.meta.url));
// Prototip Vite'ın uzantısız ithal yazımını kullanıyor; node onu tek başına
// çözmez. Kanca yalnız `.ts`/`.tsx`/`/index.ts` dener (bkz. ts-cozucu.mjs).
register('./ts-cozucu.mjs', import.meta.url);
const IOS_KOK = resolve(BURASI, '../..');

/** Klon önce: repo içinde, dondurulmuş (`v1.0-prototype-frozen`) ve taşınabilir. */
const ADAYLAR = [
  resolve(IOS_KOK, '../SatoshisKeyboardApp'),
  resolve(IOS_KOK, '../CryptoHighwayApp'),
  join(homedir(), 'Desktop/sk-prototype'),
];

export function prototipKoku() {
  for (const k of ADAYLAR) {
    if (existsSync(join(k, 'src/sim/keyboard.ts'))) return k;
  }
  return null;
}

const KOK = prototipKoku();
if (!KOK) {
  console.error('🔴 ÖLÇÜLEMEDİ: prototip kaynağı bulunamadı. Bakılan yerler:\n  ' + ADAYLAR.join('\n  '));
  process.exit(2);
}

const ice = async (yol) => import(pathToFileURL(join(KOK, yol)).href);

// ── (a) KLAVYE DÜZENİ ─────────────────────────────────────────────────────
// `KeyboardArt.tsx`in JSX ÖNCESİ bölgesi kesilir ve değerlendirilir.
async function duzen() {
  const yol = join(KOK, 'src/components/keyboard/KeyboardArt.tsx');
  const ham = readFileSync(yol, 'utf8');

  const bas = ham.indexOf('const letters = ');
  const son = ham.indexOf('const BY_CODE = new Map');
  if (bas < 0 || son < 0 || son <= bas) {
    throw new Error('ÇIPA KAYDI: KeyboardArt.tsx düzen bölgesi bulunamadı (letters … BY_CODE)');
  }
  const bolge = ham.slice(bas, son);
  for (const cipa of ['const ROWS', 'const PLACED', 'const U =', 'const ENGRAVED', 'const CRACKS']) {
    if (!bolge.includes(cipa)) throw new Error(`ÇIPA KAYDI: "${cipa}" kesilen bölgede yok`);
  }

  // Tip söz dizimi (`: KeyDef[]`, `as const`…) node'un değerlendiricisine
  // girmez; bölge önce tiplerden arındırılır. Yalnız bu bölge için, yalnız
  // bilinen desenler.
  const kod = bolge
    .replace(/:\s*KeyDef\[\]\[\]/g, '')
    .replace(/:\s*KeyDef\[\]/g, '')
    .replace(/:\s*PlacedKey\[\]/g, '')
    .replace(/\(chars:\s*string\)/g, '(chars)')
    .replace(/type PlacedKey[^\n]*\n/g, '');

  const fabrika = new Function(`${kod}\nreturn { ROWS, PLACED, U, GAP, PAD, COLS, CHIN, WIDTH, HEIGHT, KEYS_BOTTOM, ENGRAVED, CRACKS };`);
  const d = fabrika();

  // Dalga gecikmesi: `delays` useMemo'nun içinde yaşıyor (bileşen gövdesi).
  // Formülü ORADAN okunur ve burada aynen uygulanır; kopyalanan şey bir sayı
  // değil, kaynakta görünen tek satırlık ifadedir.
  const formul = ham.match(/Math\.round\(\(Math\.hypot\(k\.cx - from\.cx, k\.cy - from\.cy\) \/ U\) \* (\d+)\)/);
  if (!formul) throw new Error('ÇIPA KAYDI: dalga gecikmesi formülü bulunamadı');
  const katsayi = Number(formul[1]);

  const byCode = new Map(d.PLACED.map((k) => [k.code, k]));
  const gecikme = (origin) => {
    const from = byCode.get(origin) ?? byCode.get('Space');
    return Object.fromEntries(
      d.PLACED.map((k) => [k.code, Math.round((Math.hypot(k.cx - from.cx, k.cy - from.cy) / d.U) * katsayi)]),
    );
  };

  const flash = ham.match(/el\.classList\.remove\('flash'\), (\d+)\)/);

  return {
    olcu: {
      U: d.U, GAP: d.GAP, PAD: d.PAD, COLS: d.COLS, CHIN: d.CHIN,
      WIDTH: d.WIDTH, HEIGHT: d.HEIGHT, KEYS_BOTTOM: d.KEYS_BOTTOM,
      dalgaKatsayisi: katsayi,
      flashMs: flash ? Number(flash[1]) : null,
    },
    satirSayisi: d.ROWS.length,
    tusSayisi: d.PLACED.length,
    satirlar: d.ROWS.map((r) => r.map((k) => ({ code: k.code, label: k.label, w: k.w }))),
    yerlesim: d.PLACED.map((k) => ({
      code: k.code, x: k.x, y: k.y, width: k.width, height: k.height, cx: k.cx, cy: k.cy,
    })),
    gecikmeler: { Space: gecikme('Space'), KeyQ: gecikme('KeyQ'), Escape: gecikme('Escape') },
    engraved: d.ENGRAVED,
    cracks: d.CRACKS,
  };
}

// ── (c) UYANIŞ VURUŞLARI ──────────────────────────────────────────────────
// İki kaynak: vuruş TABLOSU `onboarding-beats.ts`te (sunum paneli oradan
// okur), SIRA ve ADLANDIRILMIŞ ZAMANLAMALAR `Landing.tsx`te. `Landing.tsx`
// bir React ekranı — node çalıştıramaz; sabitler çıpayla KESİLİR, çıpa
// kayarsa üretici durur.
async function vuruslar() {
  const m = await ice('src/config/onboarding-beats.ts');
  const ham = readFileSync(join(KOK, 'src/screens/Landing.tsx'), 'utf8');

  const sira = ham.match(/const ORDER: BeatId\[\] = \[([\s\S]*?)\]/);
  if (!sira) throw new Error('ÇIPA KAYDI: Landing.tsx ORDER bulunamadı');
  const order = [...sira[1].matchAll(/'([a-z-]+)'/g)].map((x) => x[1]);
  if (order.length === 0) throw new Error('ÇIPA KAYDI: ORDER boş');

  const sabit = (ad) => {
    const m2 = ham.match(new RegExp(`const ${ad} = (\\d+)\\b`));
    if (!m2) throw new Error(`ÇIPA KAYDI: Landing.tsx sabiti yok: ${ad}`);
    return Number(m2[1]);
  };
  const zamanlar = Object.fromEntries(
    ['T_LINE1', 'T_LINE1_END', 'T_LINE2_END', 'T_PROMPT', 'WAKE_MS', 'AI_DELAY_MS',
     'OFFER_AFTER_AI_MS', 'RESULT_TO_BOARD_MS', 'BOARD_TO_CONNECT_MS'].map((a) => [a, sabit(a)]),
  );
  // TRANSFORM_MS `Landing.tsx`te değil `StrikeStage.tsx`te yaşar (strike-live'ın
  // "TRANSFORMING" anı: basıştan pozisyonun açılmasına). Aynı çıpa kuralı.
  const strike = readFileSync(join(KOK, 'src/screens/onboarding/StrikeStage.tsx'), 'utf8');
  const tm = strike.match(/const TRANSFORM_MS = (\d+)\b/);
  if (!tm) throw new Error('ÇIPA KAYDI: StrikeStage.tsx sabiti yok: TRANSFORM_MS');
  zamanlar.TRANSFORM_MS = Number(tm[1]);
  // IDENTITY_MS `ConnectStage.tsx`te yaşar (identity → arcade-call): kimlik
  // sahnesinin süresi. Prototip `8_000` yazar — alt çizgi sayıya çevrilir.
  const connect = readFileSync(join(KOK, 'src/screens/onboarding/ConnectStage.tsx'), 'utf8');
  const im = connect.match(/const IDENTITY_MS = ([\d_]+)\b/);
  if (!im) throw new Error('ÇIPA KAYDI: ConnectStage.tsx sabiti yok: IDENTITY_MS');
  zamanlar.IDENTITY_MS = Number(im[1].replace(/_/g, ''));

  // Tablo etiketindeki saniye ("9 s …", "1:55 · …") sayıya çevrilir: Swift
  // tarafı da aynı sayıyı taşır ve kayarsa nöbet görür.
  const saniye = (label) => {
    const dk = label.match(/^(\d+):(\d{2})/);
    if (dk) return Number(dk[1]) * 60 + Number(dk[2]);
    const sn = label.match(/^([\d.]+)\s*s/);
    return sn ? Number(sn[1]) : null;
  };

  return {
    sayi: m.BEATS.length,
    siraSayisi: order.length,
    sira: order,
    // ⚠ ETİKET METNİ REFERANSA GİRMEZ. Cümlenin kendisi sunum panelinin
    //   metnidir ve Swift'e taşınmadı (gerekçe `SKUyanisVuruslari.swift`te:
    //   dil katmanından geçmemiş literal, `strings_doctor` C12 mandalını
    //   5 → 17 yapıyordu). Ölçülen şey cümle değil, cümlenin söylediği AN.
    beats: m.BEATS.map((b) => ({ id: b.id, saniye: saniye(b.label) })),
    zamanlar,
  };
}



// ── (B) PARÇACIKLAR — sabitler + doğuş; ÇİZİM YOK ─────────────────────────
// `particles.tsx` bir React bileşeni: node çalıştıramaz. `emit` JSX'ten ÖNCE
// yaşıyor ve kesilip değerlendirilebiliyor (KeyboardArt'takiyle aynı yöntem,
// aynı çıpa disiplini). Kare döngüsünün FİZİK satırları bileşenin içinde;
// oradan yalnız SABİTLER çıpayla okunur — hareketin kendisi Swift'te ölçülür.
function parcaciklar({ seed = 7 } = {}) {
  const yol = join(KOK, 'src/fx/particles.tsx');
  const ham = readFileSync(yol, 'utf8');

  const bas = ham.indexOf('const particles: Particle[] = []');
  const son = ham.indexOf('export function emitAt');
  if (bas < 0 || son < 0 || son <= bas) throw new Error('ÇIPA KAYDI: particles.tsx emit bölgesi yok');
  const bolge = ham.slice(bas, son);
  for (const cipa of ['MAX_PARTICLES', 'KEYCAP_CHARS', 'function emit']) {
    if (!bolge.includes(cipa)) throw new Error(`ÇIPA KAYDI: "${cipa}" kesilen bölgede yok`);
  }
  // ⚠ `export` anahtar sözcüğü `new Function` gövdesinde geçersizdir —
  //   kesilen bölge bir MODÜL parçası, biz onu bir FONKSİYON gövdesi gibi
  //   çalıştırıyoruz. Sökülür; dışa açılma zaten `return` ile yapılıyor.
  const kod = bolge
    .replace(/^export /gm, '')
    .replace(/const particles: Particle\[\] = \[\]/, 'const particles = []')
    .replace(/let wakeLoop[^\n]*\n/, 'let wakeLoop = null\n')
    .replace(/: ParticleKind/g, '').replace(/: Particle\b/g, '')
    .replace(/kind: ParticleKind, x: number, y: number, count = 24, power = 1/,
             'kind, x, y, count = 24, power = 1')
    .replace(/const p: Particle = \{/, 'const p = {')
    .replace(/function reducedMotion\(\): boolean \{[\s\S]*?\n\}/,
             'function reducedMotion() { return false }');

  // Kalan tip ekleri (`: number`, `: string` …) sökülür. Dar ve ölçülebilir:
  // yalnız parametre listelerindeki ve `let x: T` bildirimlerindeki tipler.
  const kodSade = kod
    .replace(/\(([^)]*)\)/g, (t) => t.replace(/:\s*(number|string|boolean|Particle|ParticleKind)\b/g, ''))
    .replace(/let (\w+):\s*[\w<>|[\]]+\s*=/g, 'let $1 =')
    .replace(/const (\w+):\s*[\w<>|[\]]+\s*=/g, 'const $1 =');
  let fabrika;
  try {
    fabrika = new Function(`${kodSade}\nreturn { emit, particles, MAX_PARTICLES, KEYCAP_CHARS };`);
  } catch (e) {
    throw new Error(`parçacık bölgesi değerlendirilemedi: ${e.message}`);
  }
  const m = fabrika();

  // Fizik sabitleri: bileşenin kare döngüsünden ÇIPAYLA okunur.
  const sabit = (desen, ad) => {
    const x = ham.match(desen);
    if (!x) throw new Error(`ÇIPA KAYDI: parçacık sabiti yok: ${ad}`);
    return Number(x[1]);
  };
  const fizik = {
    dtTavani: sabit(/Math\.min\(([\d.]+), \(now - last\) \/ 1000\)/, 'dt tavanı'),
    kareCarpani: sabit(/const step = dt \* (\d+)/, 'kare çarpanı'),
    yercekimi: sabit(/p\.vy \+= ([\d.]+) \* step/, 'yerçekimi'),
    kozTitremesi: sabit(/p\.vx \+= \(Math\.random\(\) - 0\.5\) \* ([\d.]+) \* step/, 'köz titremesi'),
  };

  const rnd = mulberry32(seed);
  const gercek = Math.random;
  Math.random = rnd;
  let dogus;
  try {
    m.particles.length = 0;
    m.emit('ember', 100, 200, 6, 1.5);
    m.emit('spark', 10, 20, 4, 1);
    m.emit('keycap', 0, 0, 3, 2);
    m.emit('steam', 5, 5, 3, 1);
    dogus = m.particles.map((p) => ({
      kind: p.kind, x: p.x, y: p.y, vx: p.vx, vy: p.vy,
      life: p.life, size: p.size, rot: p.rot, vr: p.vr, char: p.char,
    }));
  } finally {
    Math.random = gercek;
  }

  return { seed, enFazla: m.MAX_PARTICLES, karakterler: [...m.KEYCAP_CHARS], fizik, dogus,
           boya: parcacikBoyasi(ham) };
}

// (M1-C4) Kare döngüsünün ÇİZİM yarısı — dört türün boyası. Bölge
// `g.clearRect` ile `g.globalAlpha = 1` arası; türler `} else if` ile kesilir.
// Her değer çıpayla okunur; çıpa kaybolursa üretici DURUR (sessiz varsayılan yok).
function parcacikBoyasi(ham) {
  const hx = (s) => s.replace('#', '').toUpperCase();
  const bas = ham.indexOf('g.clearRect');
  const son = ham.indexOf('g.globalAlpha = 1\n', bas);
  if (bas < 0 || son < 0) throw new Error('ÇIPA KAYDI: particles.tsx çizim bölgesi yok');
  const bolge = ham.slice(bas, son);
  const kes = (a, b) => {
    const i = bolge.indexOf(a);
    const j = b ? bolge.indexOf(b, i + a.length) : bolge.length;
    if (i < 0 || j < 0) throw new Error(`ÇIPA KAYDI: çizim bölgesinde "${a}" yok`);
    return bolge.slice(i, j);
  };
  const koz = kes("if (p.kind === 'ember') {", "} else if (p.kind === 'spark')");
  const kiv = kes("} else if (p.kind === 'spark')", "} else if (p.kind === 'keycap')");
  const tus = kes("} else if (p.kind === 'keycap')", '} else {');
  const buh = kes('} else {', null);
  const al = (metin, desen, ad) => {
    const m = metin.match(desen);
    if (!m) throw new Error(`ÇIPA KAYDI: parçacık boyası yok: ${ad}`);
    return m;
  };
  const kozRenk = al(koz, /fillStyle = k > ([\d.]+) \? '(#\w+)' : '(#\w+)'/, 'köz rengi');
  const kozOp = al(koz, /globalAlpha = k \* \(([\d.]+) \+ Math\.random\(\) \* ([\d.]+)\)/, 'köz opaklığı');
  const tusDolgu = [...tus.matchAll(/fillStyle = '(#\w+)'/g)].map((m) => m[1]);
  if (tusDolgu.length !== 2) throw new Error('ÇIPA KAYDI: tuş konfetisinde iki dolgu yok');
  const buhYar = al(buh, /p\.size \* \(([\d.]+) - k \* ([\d.]+)\)/, 'buhar yarıçapı');
  return {
    kozSicak: hx(kozRenk[2]), kozSoguk: hx(kozRenk[3]),
    kozGolge: hx(al(koz, /shadowColor = '(#\w+)'/, 'köz gölgesi')[1]),
    kozEsik: Number(kozRenk[1]),
    kozBulanik: Number(al(koz, /shadowBlur = ([\d.]+)/, 'köz bulanıklığı')[1]),
    kozOpaklikTaban: Number(kozOp[1]), kozOpaklikOynak: Number(kozOp[2]),
    kivilcim: hx(al(kiv, /strokeStyle = '(#\w+)'/, 'kıvılcım rengi')[1]),
    kivilcimGolge: hx(al(kiv, /shadowColor = '(#\w+)'/, 'kıvılcım gölgesi')[1]),
    kivilcimBulanik: Number(al(kiv, /shadowBlur = ([\d.]+)/, 'kıvılcım bulanıklığı')[1]),
    kivilcimIz: Number(al(kiv, /p\.x - p\.vx \* ([\d.]+)/, 'kıvılcım izi')[1]),
    tusOpaklikCarpani: Number(al(tus, /globalAlpha = Math\.min\(1, k \* ([\d.]+)\)/, 'tuş opaklığı')[1]),
    tusZemin: hx(tusDolgu[0]),
    tusKenar: hx(al(tus, /strokeStyle = '(#\w+)'/, 'tuş kenarı')[1]),
    tusKenarKalinlik: Number(al(tus, /lineWidth = ([\d.]+)/, 'tuş kenar kalınlığı')[1]),
    tusKose: Number(al(tus, /roundRect\(-s \/ 2, -s \/ 2, s, s, ([\d.]+)\)/, 'tuş köşesi')[1]),
    tusHarf: hx(tusDolgu[1]),
    tusHarfOrani: Number(al(tus, /Math\.round\(s \* ([\d.]+)\)/, 'tuş harf oranı')[1]),
    buharOpaklik: Number(al(buh, /globalAlpha = k \* ([\d.]+)/, 'buhar opaklığı')[1]),
    buhar: hx(al(buh, /fillStyle = '(#\w+)'/, 'buhar rengi')[1]),
    buharTaban: Number(buhYar[1]), buharCarpan: Number(buhYar[2]),
  };
}

// ── (B) iOS'un kalan saf çekirdekleri ─────────────────────────────────────
const AJAN_BAGLAM = {
  leverage: 2, keyboardName: null, tier: 'paragon', mode: 'play', marketId: 'BTC',
  prices: { BTC: 84_000, ETH: 2_700, SOL: 200, JUP: 0.5 },
  positions: [], watches: ['SOL'], conditions: [],
};
const AJAN_KOMUT_VEKTORLERI = [
  '', 'help', '?', 'what can you do', 'trade for me', 'autopilot please',
  'swap 2 sol to usdc on jupiter', 'buy 10 h2o', 'buy 3 sol real',
  'guide', 'what next', 'close', 'close now', 'tp 82000', 'tp', 'sl 80000', 'trail 1%', 'trail 0',
  'craft', 'play', 'switch to craft', 'go to play mode',
  'clear alerts', 'alert sol above 100 then long', 'tell me when btc < 80k', 'alert eth breaks 3000',
  'alert above 100', 'alerts', 'conditions',
  'unwatch', 'unwatch sol', 'stop watching eth', 'watch eth', 'watch all', 'watch', 'watching',
  'brief sol', 'how is btc looking', 'analyze', 'what is the trend',
  'long sol 250', 'short btc', 'buy eth 100', 'sell jup', 'sol', 'long', 'long sol 250 10x', 'bitcoin',
  'my position', 'pnl', 'quests', 'trial', 'gold', 'balance', 'how much h2o',
  'open forge', 'arcade', 'take me to the wallet', 'show leaderboards', 'join royale', 'terminal',
  'what is leverage', 'explain batteries', 'liquidation', 'what is h2o', 'keys',
  'gm', 'hello there', 'who are you', 'satoshi', 'thanks', 'asdf qwerty zxcv',
];

async function cekirdekler() {
  const arcade = await ice('src/sim/arcade.ts');
  const arena = await ice('src/sim/arena.ts');
  const mf = await ice('src/sim/merge-fall.ts');
  const comp = await ice('src/sim/competition.ts');
  const growth = await ice('src/sim/growth.ts');
  const dice = await ice('src/sim/dice.ts');
  const tlog = await ice('src/sim/trade-log.ts');
  const agent = await ice('src/sim/agent.ts');
  const trial = await ice('src/sim/trial.ts');
  const hash = await ice('src/sim/hash.ts');

  // arcade: tur · havuz · uzlaşma
  const havuz = (up, down) => ({ up, down });
  const uzlas = (u, d, side, stake, lock, close) => {
    const r = arcade.settle(havuz(u, d), side, stake, lock, close);
    return { u, d, side, stake, lock, close, outcome: r.outcome, winningSide: r.winningSide,
             payout: r.payout, profit: r.profit, jackpot: r.jackpot };
  };
  const tur = (m, ms, now) => {
    const a = arcade.runningRound(m, ms, now), b = arcade.nextRound(m, ms, now);
    return { market: m, roundMs: ms, now,
             running: { id: a.id, openAt: a.openAt, lockAt: a.lockAt, closeAt: a.closeAt },
             next: { id: b.id, openAt: b.openAt, lockAt: b.lockAt, closeAt: b.closeAt } };
  };

  // ELO · lig
  const elo = (e, r, o) => ({ elo: e, rakip: r, outcome: o,
    expected: arena.expectedScore(e, r), delta: arena.eloDelta(e, r, o),
    points: arena.duelPoints(o, e, r) });

  // merge-fall: gerçek bir tahta senaryosu
  const cells = mf.emptyCells();
  let id = 1;
  const koy = (col, tier) => {
    const row = mf.landingRow(cells, col);
    if (row >= 0) cells[mf.cellIndex(col, row)] = { id: id++, tier };
  };
  koy(0, 0); koy(0, 0); koy(1, 1);
  const dus = mf.dropKeycap(cells, 1, { id: 99, tier: 1 });

  // ⚠ İKİNCİ SENARYO KOMŞU SIRASINI AYIRT EDER. Birincisi etmiyordu:
  //   sırayı bozan mutasyon (alt ↔ sol) hiçbir farka yol açmadı, yani vektör
  //   o kuralı ÖLÇMÜYORDU. Burada düşen tuşun HEM altında HEM solunda aynı
  //   kademeden komşu var; hangisiyle birleştiği sıraya bağlı.
  const cells2 = mf.emptyCells();
  let id2 = 1;
  const koy2 = (col, tier) => {
    const row = mf.landingRow(cells2, col);
    if (row >= 0) cells2[mf.cellIndex(col, row)] = { id: id2++, tier };
  };
  koy2(0, 0); koy2(0, 0); koy2(1, 0);
  const dus2 = mf.dropKeycap(cells2, 1, { id: 98, tier: 0 });

  // işlem kaydı: kanonik dize + imza
  const trade = {
    id: 't1', marketId: 'BTC', side: 'long', leverage: 10, margin: 1000, size: 10000,
    entryPrice: 100.01, exitPrice: 101.5, openedAt: 1, closedAt: 2, reason: 'manual',
    keyboardId: 'kb', mode: 'play', waived: false, payout: 1148.5, pnlNet: 148.5, pnlPct: 14.85,
    costs: { open: 6, impact: 0.004, slippage: 1, borrow: 0.12, close: 6, total: 13.124 },
    giftedCosts: 0,
  };
  const sir = tlog.sessionSecret('world-1', 'addr-1');
  const imzali = tlog.signTrade(trade, sir);

  return {
    arcade: {
      turlar: [tur('BTC', 60_000, 1_700_000_123_456), tur('SOL', 900_000, 1_700_000_123_456)],
      odemeKati: [[100, 300, 'up'], [100, 300, 'down'], [0, 300, 'up']].map(([u, d, s]) =>
        ({ u, d, side: s, kat: arcade.payoutMultiple(havuz(u, d), s) })),
      katilim: [[100, 300, 'up', 50], [100, 300, 'down', 50]].map(([u, d, s, k]) => {
        const r = arcade.withStake(havuz(u, d), s, k); return { u, d, side: s, stake: k, up: r.up, down: r.down };
      }),
      uzlasmalar: [
        uzlas(1_000, 3_000, 'up', 100, 100, 101),
        uzlas(1_000, 3_000, 'down', 100, 100, 101),
        uzlas(1_000, 3_000, 'up', 100, 100, 100),
        uzlas(300, 5_700, 'up', 100, 100, 101),
      ],
      ikramiye: [['up'], ['down']].map(([s]) => {
        const r = arcade.jackpotPools(havuz(400, 600), s); return { side: s, up: r.up, down: r.down };
      }),
      seriler: [
        ['up', 'up', 'down', 'down', 'down'], ['up'], ['down', 'up'], [],
      ].map((r) => ({ girdi: r, seri: arcade.streakOf(r) })),
    },
    lig: {
      sabitler: { balance: arena.ARENA.balance, eloStart: arena.ARENA.eloStart, eloK: arena.ARENA.eloK,
                  drawBandPct: arena.ARENA.drawBandPct, royalePlayers: arena.ARENA.royalePlayers,
                  royaleEveryMs: arena.ARENA.royaleEveryMs, royaleLobbyMs: arena.ARENA.royaleLobbyMs,
                  eliminationMs: arena.ARENA.eliminationMs, fastEliminationMs: arena.ARENA.fastEliminationMs },
      basamaklar: arena.LEAGUES.map((l) => ({ id: l.id, name: l.name, from: l.from })),
      ligler: [0, 1_099, 1_100, 1_299, 1_500, 1_899, 1_900, 2_400].map((e) =>
        ({ elo: e, lig: arena.leagueOf(e).id })),
      elolar: [elo(1_200, 1_200, 1), elo(1_200, 1_200, 0), elo(1_200, 1_200, 0.5),
               elo(1_000, 1_600, 1), elo(1_600, 1_000, 1), elo(1_500, 1_450, 0)],
      duelloSonuclari: [[5, 3], [3, 5], [5, 5.005], [-2, -2.02]].map(([a, b]) =>
        ({ sen: a, onlar: b, sonuc: arena.duelOutcome(a, b) })),
      royalePuanlari: [1, 2, 3, 4, 10, 11, 20].map((p) => ({ sira: p, puan: arena.royalePoints(p) })),
      royaleKozmetik: [1, 2, 3, 4].map((p) => ({ sira: p, rarity: arena.royaleCosmetic(p) })),
    },
    mergefall: {
      sabitler: { cols: mf.MF.cols, rows: mf.MF.rows, spawnBps: [...mf.MF.spawnBps],
                  softDropMs: mf.MF.softDropMs, goldPerPoints: mf.MF.goldPerPoints,
                  goldCap: mf.MF.goldCap, palTier: mf.PAL_TIER },
      dogus: [[1, 0], [1, 1], [1, 2], [7, 3], [99, 17]].map(([s, i]) =>
        ({ seed: s, index: i, tier: mf.spawnTier(s, i) })),
      kademePuani: [0, 1, 2, 3, 6].map((t) => ({ tier: t, puan: mf.tierPoints(t) })),
      zincir: [0, 1, 2, 3, 5].map((c) => ({ zincir: c, carpan: mf.chainMultiplier(c) })),
      dusus: [0, 0.02, 0.1, 0.3, 5].map((v) => ({ vol: v, ms: mf.fallMsPerRow(v) })),
      aralik: (() => {
        const now = 1_000_000;
        const s = [{ t: now - 90_000, price: 50 }, { t: now - 30_000, price: 100 },
                   { t: now - 10_000, price: 110 }, { t: now, price: 105 }];
        return { simdi: now, yuzde: mf.rangePct(s, now) };
      })(),
      dusmeSansi: [0, 1, 2, 3, 4, 5, 6].map((t) => ({ tier: t, sans: mf.mfDropChance(t) })),
      gold: [0, 399, 400, 4_000, 999_999].map((s) => ({ skor: s, gold: mf.mfGold(s) })),
      senaryo: {
        yerlesti: dus.placed,
        olaylar: dus.events.map((e) => ({ col: e.col, row: e.row, fromTier: e.fromTier,
                                          toTier: e.toTier, chain: e.chain, points: e.points })),
        dolu: dus.cells.filter(Boolean).length,
      },
      senaryoKomsu: {
        yerlesti: dus2.placed,
        olaylar: dus2.events.map((e) => ({ col: e.col, row: e.row, fromTier: e.fromTier,
                                           toTier: e.toTier, chain: e.chain, points: e.points })),
        // Tahtanın kendisi: hangi hücrede hangi kademe kaldı (sıra buradan okunur).
        tahta: dus2.cells.map((c) => (c ? c.tier : -1)),
      },
      hash: [[1, 0], [1, 1], [2_166_136_261, 5]].map(([s, i]) =>
        ({ seed: s, index: i, birim: hash.unitHash(s, i) })),
      tohum: ['a', 'sk', 'merge-fall'].map((s) => ({ metin: s, tohum: hash.seedHash(s) })),
    },
    kesim: {
      gunMs: comp.DAY_MS,
      anahtarlar: [0, 1_700_000_000_000, 1_764_547_200_000, 1_767_225_600_000].map((ms) =>
        ({ ms, gun: new Date(ms).toISOString().slice(0, 10), gunBasi: comp.utcMidnight(ms),
           hafta: comp.weekKey(ms), ay: comp.monthKey(ms), sonraki: comp.nextCutoffAt(ms) })),
      kapanis: [1_767_225_600_000, 1_767_312_000_000, 1_766_620_800_000, 1_700_000_000_000].map((ms) =>
        ({ ms, hafta: comp.closesWeek(ms), ay: comp.closesMonth(ms) })),
    },
    seri: {
      gold: [0, 1, 2, 5, 26, 100].map((g) => ({ gun: g, gold: growth.streakGold(g) })),
      taslar: growth.STREAK_MILESTONES.map((m) => ({ gun: m.day, kozmetik: m.cosmeticId, rozet: m.badgeId })),
      sonraki: [0, 7, 8, 30, 100, 101].map((g) => ({ gun: g, sonraki: growth.nextMilestone(g)?.day ?? null })),
    },
    zar: {
      taahhut: ['server-seed-1', 'abc'].map((s) => ({ tohum: s, hash: dice.commitSeed(s).hash })),
      atislar: [['server-seed-1', 'client-1', 0], ['server-seed-1', 'client-1', 1],
                ['server-seed-1', 'client-2', 0], ['abc', 'x', 42]].map(([s, c, n]) =>
        ({ sunucu: s, oyuncu: c, nonce: n, bps: dice.rollBps(s, c, n) })),
      dogrulama: (() => {
        const s = 'server-seed-1', c = 'client-1', n = 3;
        const bps = dice.rollBps(s, c, n), h = dice.commitSeed(s).hash;
        return [
          { ad: 'dogru', ok: dice.verifyRoll({ serverSeed: s, hash: h, clientSeed: c, nonce: n, bps }) },
          { ad: 'bozuk-bps', ok: dice.verifyRoll({ serverSeed: s, hash: h, clientSeed: c, nonce: n, bps: bps + 1 }) },
          { ad: 'bozuk-hash', ok: dice.verifyRoll({ serverSeed: s, hash: 'deadbeef', clientSeed: c, nonce: n, bps }) },
        ];
      })(),
    },
    islem: {
      kanonik: tlog.canonicalTrade(trade),
      sir, anahtarId: tlog.sessionKeyId(sir), imza: imzali.signature,
      dogrulama: [
        { ad: 'dogru', ok: tlog.verifyTrade(imzali, sir) },
        { ad: 'baska-sir', ok: tlog.verifyTrade(imzali, tlog.sessionSecret('world-2', 'addr-1')) },
        { ad: 'degistirilmis', ok: tlog.verifyTrade({ ...imzali, pnlNet: 999 }, sir) },
      ],
    },
    ajan: {
      vektorler: [
        'swap 2 sol to usdc', 'swap $1,250.5 usdc for keys', 'buy 3 sol',
        'buy 10 h2o with usdc', 'sell 5 keys', 'sell 2 sol for jup',
        'swap 0 sol to usdc', 'swap 2 sol to sol', 'swap 2 xyz to usdc', 'merhaba',
      ].map((t) => ({ metin: t, istek: agent.parseRealTx(t) })),
      maliyet: { slippageBps: agent.REAL_TX.slippageBps, networkFeeSol: agent.REAL_TX.networkFeeSol,
                 impact: agent.REAL_TX.impactPctPerUsd },
      // (e) KOMUT AYRIŞTIRICI (M1-D I-d): `parseCommand`in EYLEMİ — tür + alanlar.
      // Cümle metni karşılaştırılmaz (ürün dili Fun/Ranked + EN/TR); eylem
      // birebir. Bağlam sabit: Paragon, 2.0x, Play, BTC, SOL izleniyor.
      kapsam: Object.fromEntries(Object.entries(agent.AGENT_SCOPE).map(([t, s]) => [t, { watches: s.watches, conditions: s.conditions, deep: s.deep, crossMarket: s.crossMarket }])),
      komutlar: AJAN_KOMUT_VEKTORLERI.map((t) => {
        const a = agent.parseCommand(t, AJAN_BAGLAM).action;
        return { metin: t, eylem: a == null ? null : JSON.parse(JSON.stringify(a)) };
      }),
    },
    deneme: {
      sureMs: 30 * 60_000,
      acilimlar: trial.TRIAL_UNLOCKS.map((u) => ({ tier: u.tier, plus: u.plus, atMs: u.atMs })),
      id: ['paragon', 'ancient'].map((t) => ({ tier: t, id: trial.trialIdOf(t) })),
      evreler: [0, 1, 10 * 60_000, 20 * 60_000, 30 * 60_000 - 1_000, 30 * 60_000, 40 * 60_000].map((ms) => {
        const f = trial.trialPhase(0, ms);
        return { gecen: ms, elapsed: f.elapsed, remaining: f.remaining, acilan: f.unlocked.length,
                 sonraki: f.next?.tier ?? null, ending: f.ending, ended: f.ended };
      }),
      yol: trial.TRIAL_PATH.map((s) => ({ id: s.id, fromMin: s.fromMin, toMin: s.toMin,
                                          route: s.route, module: s.module, replay: s.replay ?? null })),
      gorunen: trial.visiblePath().map((s) => s.id),
    },
  };
}

// ── (d) KURAL VEKTÖRLERİ ──────────────────────────────────────────────────
async function kurallar() {
  const kb = await ice('src/sim/keyboard.ts');
  const fg = await ice('src/sim/forge.ts');
  const rw = await ice('src/sim/rewards.ts');
  const pp = await ice('src/sim/perps.ts');
  const fmt = await ice('src/core/format.ts');
  const demo = await ice('src/config/demo-params.ts');

  const f = demo.DEMO.forge;
  const params = {
    keysFirst: fg.calibrateKeysFirst(f.targetDaysToPal, f.topTwoDailyKeys, f.keysRatio),
    keysRatio: f.keysRatio,
    goldBase: f.goldBase,
    usdBase: f.usdBase,
    growth: f.growth,
    chanceBps: f.chanceBps,
    transformChanceBps: f.transformChanceBps,
  };

  const BTC = {
    id: 'BTC', symbol: 'BTCUSDT', name: 'Bitcoin',
    openFeeBps: 6, closeFeeBps: 6, impactUsdPerBps: 2_500_000,
    borrowPctPerHour: 0.0012, slippageBps: 1,
  };

  const adim = (tier, plus) => {
    const s = fg.nextStep({ tier, plus });
    const c = fg.stepCost(s, params);
    return {
      tier, plus, type: s.type,
      index: s.index ?? null,
      toTier: s.to?.tier ?? null,
      toPlus: s.to?.plus ?? null,
      gold: c.gold, usd: c.usd, key: c.key,
      chanceBps: fg.chanceBps(s, params, false),
      chanceBpsBoost: fg.chanceBps(s, params, true),
    };
  };

  const q = (side, margin, leverage, mark) => {
    const r = pp.quote(BTC, side, margin, leverage, mark);
    return {
      side, margin, leverage, mark,
      size: r.size, qty: r.qty, entryPrice: r.entryPrice,
      openFee: r.openFee, impactFee: r.impactFee, slippageUsd: r.slippageUsd,
      closeFee: r.closeFee, borrowPerHour: r.borrowPerHour,
      collateral: r.collateral, liqPrice: r.liqPrice, openCosts: r.openCosts,
    };
  };

  // İşaretleme (I-c): `openPosition` yerine kotasyondan kurulan Position; alanlar `markPosition`ın okudukları.
  const mk = (side, margin, leverage, mark, price, heldMs, trailPct, anchor) => {
    const r = pp.quote(BTC, side, margin, leverage, mark);
    const pos = {
      id: 'v', marketId: 'BTC', side, leverage, margin, size: r.size, qty: r.qty, entryPrice: r.entryPrice,
      markAtOpen: mark, openedAt: 1_000, keyboardId: 'k', mode: 'play', waived: false,
      openFee: r.openFee, impactFee: r.impactFee, entrySlippageUsd: r.slippageUsd, collateral: r.collateral,
      closeFeeBps: BTC.closeFeeBps, borrowPctPerHour: BTC.borrowPctPerHour, slippageBps: BTC.slippageBps,
      tp: null, sl: null, trailPct, trailAnchor: anchor,
    };
    const m = pp.markPosition(pos, price, 1_000 + heldMs);
    return {
      side, margin, leverage, mark, price, heldMs, trailPct, anchor,
      exitPrice: m.exitPrice, upnl: m.upnl, borrow: m.borrow, closeFee: m.closeFee,
      equity: m.equity, pnlNet: m.pnlNet, pnlPct: m.pnlPct, liqPrice: m.liqPrice,
      nextAnchor: pp.nextTrailAnchor(pos, price), trailStop: pp.trailStopPrice(pos),
    };
  };

  return {
    merdiven: {
      TOTAL_LEVELS: kb.TOTAL_LEVELS,
      KEYS_STEPS: kb.KEYS_STEPS,
      tiers: kb.TIERS.map((t) => ({ id: t.id, name: t.name, from: t.from, to: t.to, levels: t.levels })),
      kaldiraclar: [
        ['standard', 0], ['standard', 3], ['standard', 10],
        ['paragon', 0], ['paragon', 30], ['paragon', 80],
        ['ancient', 1], ['ancient', 150],
        ['legendary', 250], ['ancient-legendary', 750], ['primal', 1250], ['pal', 0],
      ].map(([t, p]) => ({ tier: t, plus: p, leverage: kb.leverageOf(t, p), name: kb.keyboardName(t, p), fmt: kb.fmtLeverage(kb.leverageOf(t, p)) })),
      bataryalar: [
        ['play', 250], ['craft', 250], ['play', 1], ['craft', 10.5],
      ].map(([m, l]) => ({ mode: m, leverage: l, ...kb.batteryCost(m, l) })),
    },
    forge: {
      TOTAL_STEPS: fg.TOTAL_STEPS,
      STANDARD_STEPS: fg.STANDARD_STEPS,
      params,
      KEY_PER_KEYS: fmt.KEY_PER_KEYS,
      keysForFullCurve: fg.keysForFullCurve(params),
      adimlar: [
        ['standard', 0], ['standard', 9], ['standard', 10],
        ['paragon', 0], ['paragon', 4], ['paragon', 80],
        ['ancient', 0], ['primal', 1250], ['pal', 0],
      ].map(([t, p]) => adim(t, p)),
      globalLevel: [
        ['standard', 0], ['standard', 10], ['paragon', 0], ['paragon', 1], ['primal', 1250],
      ].map(([t, p]) => ({ tier: t, plus: p, level: fg.globalLevel({ tier: t, plus: p }), steps: fg.stepsTaken({ tier: t, plus: p }) })),
    },
    odul: {
      LANE_POOL_KEYS: rw.LANE_POOL_KEYS,
      PAID_RANKS: rw.PAID_RANKS,
      TOKEN_ACCOUNT_RENT_SOL: rw.TOKEN_ACCOUNT_RENT_SOL,
      harmonik: [1, 2, 10, 100].map((n) => ({ n, h: rw.harmonic(n) })),
      seritOdulu: [0, 1, 2, 3, 50, 99, 100, 101].map((r) => ({ rank: r, reward: rw.laneReward(r) })),
      toplam: Array.from({ length: rw.PAID_RANKS }, (_, i) => rw.laneReward(i + 1)).reduce((a, b) => a + b, 0),
      takimPayi: [
        [10, 5, 0, -3, 2],
        [0, 0, 0, 0, 0],
        [-1, -2],
      ].map((v) => ({ girdi: v, pay: rw.teamSplit(v) })),
      kira: [
        [200, 0.05], [150, 0.02],
      ].map(([sol, keys]) => ({ solUsd: sol, keysUsd: keys, keys: rw.rentInKeys(sol, keys) })),
    },
    perps: {
      MAINTENANCE_RATE: pp.MAINTENANCE_RATE,
      market: BTC,
      kotasyonlar: [
        q('long', 1_000, 10, 100),
        q('short', 1_000, 10, 100),
        q('long', 1_000, 5, 100),
        q('long', 250, 250, 65_000),
        q('short', 40, 3, 2_500.5),
      ],
      isaretler: [
        mk('long', 1_000, 10, 100, 101.5, 3_600_000, null, 100.01),
        mk('long', 1_000, 10, 100, 98, 60_000, 2, 100.01),
        mk('short', 1_000, 10, 100, 101.5, 3_600_000, 1.5, 99.99),
        mk('short', 40, 3, 2_500.5, 2_400, 7_200_000, null, 2_500.25),
        mk('long', 250, 1, 65_000, 65_650, 2_820_000, 1, 65_100),
      ],
    },
  };
}

// ── (b) SES SENTEZİ ───────────────────────────────────────────────────────
// `audio.ts` tarayıcıya bağlı: `window` + `AudioContext` ister ve gürültüyü
// `Math.random()`tan alır. Üçü de burada DETERMİNİSTİK karşılıklarıyla
// değiştirilir; değiştirilen şey ORTAM, kaynağın kendisi değil.
//
// ⚠ Tohumlu RNG'nin aynısı Swift tarafında da var (`SKSesSentezi.mulberry32`).
//   İki dil aynı sayıları üretmezse eşlik testi anlamsız olurdu.
export function mulberry32(seed) {
  let a = seed >>> 0;
  return () => {
    a = (a + 0x6d2b79f5) >>> 0;
    let t = a;
    t = Math.imul(t ^ (t >>> 15), t | 1) >>> 0;
    t = (t ^ (t + Math.imul(t ^ (t >>> 7), t | 61))) >>> 0;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

const SES_ADLARI = [
  'click', 'thock', 'tick', 'heartbeat', 'chime', 'hiss', 'whoosh', 'clang',
  'wake', 'hammer', 'stamp', 'rarity', 'crate', 'fire', 'zap', 'target',
];

export async function sesler({ sampleRate = 48_000, seed = 1 } = {}) {
  const tamponlar = [];
  class SahteTampon {
    constructor(len, sr) { this.length = len; this.sampleRate = sr; this._d = new Float32Array(len); }
    getChannelData() { return this._d; }
  }
  class SahteKaynak {
    constructor() { this.buffer = null; this.playbackRate = { value: 1 }; }
    connect() {} start() {}
  }
  class SahteKazanc {
    constructor() { this.gain = { value: 0, setValueAtTime() {} }; }
    connect() {}
  }
  class SahteContext {
    constructor() { this.sampleRate = sampleRate; this.state = 'running'; this.destination = {}; this.currentTime = 0; }
    createBuffer(_ch, len) { const b = new SahteTampon(len, sampleRate); tamponlar.push(b); return b; }
    createGain() { return new SahteKazanc(); }
    createBufferSource() { const s = new SahteKaynak(); this._son = s; return s; }
    resume() {}
  }

  const rnd = mulberry32(seed);
  const gercekRandom = Math.random;
  const gercekWindow = globalThis.window;
  Math.random = rnd;
  const ctx = new SahteContext();
  globalThis.window = { AudioContext: function () { return ctx; } };

  try {
    const a = await ice('src/fx/audio.ts');
    if (!a.unlockAudio()) throw new Error('unlockAudio false döndü — sahte ortam yetmedi');
    if (tamponlar.length !== SES_ADLARI.length) {
      throw new Error(`ses sayısı ${tamponlar.length}, beklenen ${SES_ADLARI.length}`);
    }
    // Ad → tampon eşlemesi SIRAYA değil, `play(name)`in ATADIĞI tampona
    // bakılarak kurulur: sıra bir gün değişirse eşleme yanlışlamaz.
    const out = {};
    for (const ad of SES_ADLARI) {
      a.play(ad, { gain: 1, rate: 1 });
      const buf = ctx._son?.buffer;
      if (!buf) throw new Error(`play('${ad}') hiçbir tampon atamadı`);
      out[ad] = { sampleRate: buf.sampleRate, length: buf.length, samples: Array.from(buf.getChannelData()) };
    }
    return { sampleRate, seed, sesler: out };
  } finally {
    Math.random = gercekRandom;
    if (gercekWindow === undefined) delete globalThis.window;
    else globalThis.window = gercekWindow;
  }
}

/** Tam örnek dizisi yerine dosyaya konacak ÖZET (tam karşılaştırma nöbette). */
function sesOzeti(s) {
  const out = {};
  for (const [ad, v] of Object.entries(s.sesler)) {
    const d = v.samples;
    let peak = 0, toplam = 0;
    for (const x of d) { const m = Math.abs(x); if (m > peak) peak = m; toplam += m; }
    const ornek = [];
    for (let i = 0; i < d.length; i += 512) ornek.push(Number(d[i].toFixed(9)));
    out[ad] = {
      sampleRate: v.sampleRate,
      length: v.length,
      peak: Number(peak.toFixed(9)),
      ortalamaMutlak: Number((toplam / d.length).toFixed(9)),
      ilk32: d.slice(0, 32).map((x) => Number(x.toFixed(9))),
      son32: d.slice(-32).map((x) => Number(x.toFixed(9))),
      her512: ornek,
    };
  }
  return { sampleRate: s.sampleRate, seed: s.seed, sesler: out };
}

/**
 * (M1-C3) Klavyenin MALZEMESİ: `tierPalette.ts` (yedi kademe + efsane) ve
 * `keyboard.css`in uyanış/flaş kuralları + geçiş süreleri + `KeyboardArt.tsx`
 * flaş katmanı. Renkler `#`sız büyük harfe normalize edilir (Swift tablosu
 * `SKTema` emsalinde öyle yazılır); başka hiçbir dönüşüm yok.
 */
async function malzeme() {
  const hx = (s) => s.replace('#', '').toUpperCase();
  const paletYol = join(KOK, 'src/components/keyboard/tierPalette.ts');
  const ham = readFileSync(paletYol, 'utf8');
  const bas = ham.indexOf('export const LEGEND_LOOK');
  if (bas < 0 || !ham.includes('export const TIER_LOOK')) {
    throw new Error('ÇIPA KAYDI: tierPalette.ts LEGEND_LOOK/TIER_LOOK bulunamadı');
  }
  const kod = ham.slice(bas)
    .replace(/export const (\w+):\s*[^=]+=/g, 'const $1 =');
  const { LEGEND_LOOK, TIER_LOOK } = new Function(`${kod}\nreturn { LEGEND_LOOK, TIER_LOOK };`)();
  const gorunum = (l) => ({
    caseTop: hx(l.caseTop), caseBottom: hx(l.caseBottom), caseEdge: hx(l.caseEdge),
    cap: hx(l.cap), capEdge: hx(l.capEdge), dish: hx(l.dish), legend: hx(l.legend),
    glow: hx(l.glow), glowBase: l.glowBase,
  });

  const css = readFileSync(join(KOK, 'src/styles/keyboard.css'), 'utf8');
  const kural = (secici) => {
    const i = css.indexOf(secici + ' {');
    if (i < 0) throw new Error(`ÇIPA KAYDI: keyboard.css "${secici}" kuralı yok`);
    return css.slice(i, css.indexOf('}', i));
  };
  const deger = (govde, ozellik, secici) => {
    const m = govde.match(new RegExp(`(?:^|[;{\\s])${ozellik}:\\s*([^;]+);`));
    if (!m) throw new Error(`ÇIPA KAYDI: "${secici}" içinde ${ozellik} yok`);
    return m[1].trim();
  };
  const u = (s, o) => deger(kural(s), o, s);
  const ms = (s, o, ad) => {
    const m = u(s, o).match(new RegExp(`${ad}\\s+(\\d+)ms`));
    if (!m) throw new Error(`ÇIPA KAYDI: "${s}" ${o} içinde ${ad} süresi yok`);
    return Number(m[1]);
  };
  const uyanik = {
    capEdge: hx(u('.kb.awake:is(.tier-standard, .tier-paragon) .keycap', 'stroke')),
    dish: hx(u('.kb.awake:is(.tier-standard, .tier-paragon) .dish', 'fill')),
    legend: hx(u('.kb.awake:is(.tier-standard, .tier-paragon) .legend', 'fill')),
    paragonCaseEdge: hx(u('.kb.awake.tier-paragon .case', 'stroke')),
    standardGlow: Number(u('.kb.awake.tier-standard', '--glow-base')),
    paragonGlow: Number(u('.kb.awake.tier-paragon', '--glow-base')),
  };
  const art = readFileSync(join(KOK, 'src/components/keyboard/KeyboardArt.tsx'), 'utf8');
  const katman = art.match(/className="flashlayer"[^>]*fill="(#[0-9a-fA-F]{6})"/);
  if (!katman) throw new Error('ÇIPA KAYDI: KeyboardArt.tsx flashlayer dolgusu yok');
  const kf = css.match(/@keyframes kb-flash \{\s*0% \{\s*opacity: ([\d.]+);/);
  if (!kf) throw new Error('ÇIPA KAYDI: keyboard.css kb-flash 0% opaklığı yok');
  const cokme = u('.kb .key.flash', 'transform').match(/translate3d\(0, (\d+)px, 0\)/);
  if (!cokme) throw new Error('ÇIPA KAYDI: .key.flash çökmesi yok');
  const flas = {
    cap: hx(u('.kb .key.flash .keycap', 'fill')),
    capEdge: hx(u('.kb .key.flash .keycap', 'stroke')),
    dish: hx(u('.kb .key.flash .dish', 'fill')),
    legend: hx(u('.kb .key.flash .legend', 'fill')),
    layer: hx(katman[1]),
    layerOpacity: Number(kf[1]),
  };
  const flasSure = css.match(/\.kb\.pulse \.flashlayer \{\s*animation: kb-flash (\d+)ms/);
  if (!flasSure) throw new Error('ÇIPA KAYDI: kb-flash süresi yok');
  const sureler = {
    capMs: ms('.kb .keycap', 'transition', 'fill'),
    caseMs: ms('.kb .case', 'transition', 'stroke'),
    glowMs: ms('.kb .glowlayer', 'transition', 'opacity'),
    flashLayerMs: Number(flasSure[1]),
    pressPx: Number(cokme[1]),
  };
  // Isı (`setHeat`): `.kb .glowlayer` opaklığı `glow-base + heat-pos·A − heat-neg·B`,
  // `.kb .emberlayer` `max(0, heat-pos − eşik)·çarpan`; köz dolgusu `KeyboardArt.tsx`.
  const parlamaCalc = u('.kb .glowlayer', 'opacity')
    .match(/var\(--heat-pos\) \* ([\d.]+) - var\(--heat-neg\) \* ([\d.]+)/);
  if (!parlamaCalc) throw new Error('ÇIPA KAYDI: .kb .glowlayer ısı katsayıları yok');
  const kozCalc = u('.kb .emberlayer', 'opacity').match(/max\(0, var\(--heat-pos\) - ([\d.]+)\) \* ([\d.]+)/);
  if (!kozCalc) throw new Error('ÇIPA KAYDI: .kb .emberlayer ısı eşiği yok');
  const kozDolgu = art.match(/className="emberlayer"[\s\S]*?<rect[^>]*fill="(#[0-9a-fA-F]{6})"/);
  if (!kozDolgu) throw new Error('ÇIPA KAYDI: KeyboardArt.tsx emberlayer dolgusu yok');
  const isi = {
    glowPos: Number(parlamaCalc[1]),
    glowNeg: Number(parlamaCalc[2]),
    emberThreshold: Number(kozCalc[1]),
    emberGain: Number(kozCalc[2]),
    ember: hx(kozDolgu[1]),
  };
  return {
    isi,
    tier: Object.fromEntries(Object.entries(TIER_LOOK).map(([k, v]) => [k, gorunum(v)])),
    tierOrder: Object.keys(TIER_LOOK),
    legend: gorunum(LEGEND_LOOK),
    uyanik,
    flas,
    sureler,
    doku: doku(),
  };
}

/**
 * (M2 · I3-i) Klavyenin DOKUSU — renk dışı malzeme: `KeyboardArt.tsx`in
 * ENGRAVED/CRACKS dizileri, `wear` deseni, `seams`, `soft`/`glow` filtreleri,
 * köz sızıntısı; `keyboard.css`in `.engrave`/`.engrave-glow`/`.cracks`/`.seams`
 * kuralları; `app.css`in `heartbeat` ve `ember-flicker` keyframe'leri.
 */
function doku() {
  const hx = (s) => s.replace('#', '').toUpperCase();
  const art = readFileSync(join(KOK, 'src/components/keyboard/KeyboardArt.tsx'), 'utf8');
  const css = readFileSync(join(KOK, 'src/styles/keyboard.css'), 'utf8');
  const app = readFileSync(join(KOK, 'src/styles/app.css'), 'utf8');
  const sart = (m, ad) => { if (!m) throw new Error(`ÇIPA KAYDI: ${ad}`); return m; };
  const dizi = (ad) => {
    const m = sart(art.match(new RegExp(`const ${ad} = \\[([\\s\\S]*?)\\]\\n`)), `KeyboardArt.tsx ${ad}`);
    return [...m[1].matchAll(/'([^']*)'/g)].map((x) => x[1]);
  };
  const blur = (id) => Number(sart(art.match(new RegExp(`id=\\{\`${id}-\\$\\{uid\\}\`\\}[^>]*>\\s*<feGaussianBlur stdDeviation="([\\d.]+)"`)), `${id} filtresi`)[1]);
  const asinma = sart(art.match(/<pattern id=\{`wear-\$\{uid\}`\} width="(\d+)" height="\d+" patternUnits="userSpaceOnUse" patternTransform="rotate\((\d+)\)">\s*<line[^>]*stroke="(#[0-9a-fA-F]{6})" strokeWidth="([\d.]+)" opacity="([\d.]+)"/), 'wear deseni');
  const dikis = sart(art.match(/className="seams" x=\{PAD - (\d+)\}[^>]*rx="(\d+)" fill="(#[0-9a-fA-F]{6})"/), 'seams');
  const catlak = sart(art.match(/strokeWidth="(\d+)">\s*\{CRACKS[\s\S]*?<g stroke="(#[0-9a-fA-F]{6})" strokeWidth="(\d+)">/), 'çatlak çizgileri');
  const sizinti = sart(art.match(/legend \? 0\.4 : ([\d.]+)\)\s*\}, legend \? \d+ : (\d+)\)/), 'köz sızıntısı');
  const kural = (secici) => { const i = css.indexOf(secici + ' {'); if (i < 0) throw new Error(`ÇIPA KAYDI: ${secici}`); return css.slice(i, css.indexOf('}', i)); };
  const eng = kural('.kb .engrave');
  const anim = (secici, ad) => { const m = sart(kural(secici).match(new RegExp(`animation: ${ad} ([\\d.]+)s ease-in-out infinite`)), `${secici} animasyonu`); return Math.round(Number(m[1]) * 1000); };
  const kareler = (ad) => {
    const i = app.indexOf(`@keyframes ${ad} {`); if (i < 0) throw new Error(`ÇIPA KAYDI: @keyframes ${ad}`);
    let d = 0, j = app.indexOf("{", i); do { if (app[j] === '{') d++; else if (app[j] === '}') d--; j++; } while (d > 0);
    const govde = app.slice(app.indexOf('{', i) + 1, j - 1);
    const out = [];
    for (const m of govde.matchAll(/([\d%,\s]+)\{\s*opacity:\s*([\d.]+);\s*\}/g)) {
      for (const y of m[1].split(',').map((s) => s.trim()).filter(Boolean)) out.push([Number(y.replace('%', '')) / 100, Number(m[2])]);
    }
    return out.sort((a, b) => a[0] - b[0]);
  };
  return {
    kazima: dizi('ENGRAVED'),
    catlaklar: dizi('CRACKS'),
    parlamaBulanik: blur('glow'),
    yumusakBulanik: blur('soft'),
    asinma: { adim: Number(asinma[1]), aci: Number(asinma[2]), renk: hx(asinma[3]), kalinlik: Number(asinma[4]), opaklik: Number(asinma[5]) },
    dikis: { tasma: Number(dikis[1]), kose: Number(dikis[2]), renk: hx(dikis[3]) },
    catlak: { pariltiKalinlik: Number(catlak[1]), cekirdek: hx(catlak[2]), cekirdekKalinlik: Number(catlak[3]) },
    kazimaYazi: { punto: Number(sart(eng.match(/font-size: (\d+)px/), '.engrave punto')[1]), aralikEm: Number(sart(eng.match(/letter-spacing: ([\d.]+)em/), '.engrave aralık')[1]) },
    kazimaParilti: Number(sart(kural('.kb .engrave-glow').match(/opacity: ([\d.]+)/), 'engrave-glow')[1]),
    kazimaPariltiAL: Number(sart(kural('.kb.tier-ancient-legendary .engrave-glow').match(/opacity: ([\d.]+)/), 'AL engrave-glow')[1]),
    kalpAtisiMs: anim('.kb .cracks', 'heartbeat'),
    korTitremesiMs: anim('.kb .seams', 'ember-flicker'),
    kalpAtisi: kareler('heartbeat'),
    korTitremesi: kareler('ember-flicker'),
    sizinti: { ms: Number(sizinti[2]), guc: Number(sizinti[1]) },
  };
}

// Besleme tazeliği (denetim D, 2026-09-25): `STALE_MS` + `staleTimer`
// aralığı prototipten; karar kuralının METNİ çıpadır — kural değişirse
// (ör. `>` yerine `>=`) üretici durur, tablo sessizce kaymaz.
function besleme() {
  const ham = readFileSync(join(KOK, 'src/sim/prices.ts'), 'utf8');
  const sayi = (s) => Number(s.replace(/_/g, ''));
  const stale = ham.match(/const STALE_MS = ([\d_]+)/);
  if (!stale) throw new Error('ÇIPA KAYDI: prices.ts STALE_MS yok');
  const aralik = ham.match(/this\.staleTimer = setInterval\(\(\) => \{[\s\S]*?\}, ([\d_]+)\)/);
  if (!aralik) throw new Error('ÇIPA KAYDI: prices.ts staleTimer aralığı yok');
  if (!ham.includes("this.status === 'live' && Date.now() - this.lastMessage > STALE_MS"))
    throw new Error('ÇIPA KAYDI: prices.ts bayatlık kuralının metni değişti');
  const STALE_MS = sayi(stale[1]);
  const yaslar = [0, 2_000, 14_999, 15_000, 15_001, 17_000, 60_000];
  return { STALE_MS, CHECK_MS: sayi(aralik[1]), yaslar, bayat: yaslar.map((y) => y > STALE_MS) };
}

// ── (M4 · I5-0) SUNUCU KÖKÜ ───────────────────────────────────────────────
// M4'ün iki kaynağı sunucudadır: BTC Fall kuralları (prototipte BTC Fall YOK;
// kaynak Unity → `Server/src/features/sk-arena/btc-fall.rules.ts`) ve kural
// vektörleri (`Server/tests/sk/vektorler/*.json`, tek kaynak üç tüketici).
// Kök: nöbet `SK_SUNUCU_KOKU` verir (`sunucu_koprusu.sh --yol`); elle koşuda
// `SK_SUNUCU_WORKTREE` (KARDEŞ klasör adı, yol değil) ya da ana `Server`.
function sunucuKoku() {
  if (process.env.SK_SUNUCU_KOKU) return process.env.SK_SUNUCU_KOKU;
  const ad = process.env.SK_SUNUCU_WORKTREE || 'Server';
  if (ad === '.' || ad === '..' || ad.includes('/')) {
    throw new Error(`SK_SUNUCU_WORKTREE yalnız kardeş klasör adı olabilir: '${ad}'`);
  }
  return resolve(IOS_KOK, '..', ad);
}

const sunucuIce = async (yol) => {
  const tam = join(sunucuKoku(), yol);
  if (!existsSync(tam)) throw new Error(`sunucu dosyası yok: ${yol} (kök ${sunucuKoku().replace(homedir(), '~')})`);
  return import(pathToFileURL(tam).href);
};

// ── (M4 · I5-0) LFK — prototip `sim/lfa.ts` ────────────────────────────────
async function lfa() {
  const l = await ice('src/sim/lfa.ts');
  const hash = await ice('src/sim/hash.ts');
  const tohumlar = [hash.seedHash('m7'), 12_345];
  const kombolar = [-1, 0, 1, 10, 39, 40, 41, 90];
  const esya = (baseId, rarity, plus, roll, affix = 'gold', affixRoll = 0) =>
    ({ baseId, rarity, plus, roll, affix, affixRoll });
  const donanimlar = [
    [esya('lens', 'common', 0, 0.5, 'gold', 0.5), esya('diode', 'rare', 3, 0.2, 'window', 1),
     esya('sigil', 'epic', 10, 1, 'drop', 0.3), esya('heatsink', 'relic', 7, 0.9, 'points', 0.7)],
    [esya('scope', 'common', 0, 0, 'gold', 0), esya('scope', 'relic', 10, 1, 'window', 0.25),
     esya('heatsink', 'relic', 10, 1), esya('heatsink', 'relic', 10, 1), esya('heatsink', 'relic', 10, 1),
     esya('heatsink', 'relic', 10, 1), esya('heatsink', 'relic', 10, 1)],
  ];
  const dusus = (d) => ({ ...d });
  return {
    sabitler: {
      reflex: { ...l.REFLEX },
      focus: { stake: l.FOCUS.stake, durationsMs: [...l.FOCUS.durationsMs], winPoints: l.FOCUS.winPoints,
               pnlPointsPerPct: l.FOCUS.pnlPointsPerPct },
      maxPlus: l.LFA_MAX_PLUS,
      rarities: [...l.RARITIES],
      rarityPower: l.RARITIES.map((r) => l.RARITY_POWER[r]),
      bases: l.LFA_BASES.map((b) => ({ id: b.id, mode: b.mode, unit: b.passive.unit, min: b.passive.min,
                                       max: b.passive.max, active: b.active.id, durationMs: b.active.durationMs })),
      affixes: l.AFFIX_IDS.map((a) => ({ id: a, unit: l.LFA_AFFIXES[a].unit, min: l.LFA_AFFIXES[a].min,
                                         max: l.LFA_AFFIXES[a].max })),
      gradeGold: ['S', 'A', 'B', 'C'].map((g) => l.GRADE_GOLD[g]),
    },
    hedefKodlari: [...l.TARGET_CODES],
    hedefler: tohumlar.flatMap((s) => Array.from({ length: 10 }, (_, i) => {
      const bos = l.targetCode(s, i, []);
      return { seed: s, index: i, bos, kacinan: l.targetCode(s, i, [bos]) };
    })),
    omur: [0, 11_250, 22_500, 45_000, 90_000].flatMap((e) => [0, 10].map((b) =>
      ({ gecen: e, bonus: b, ms: l.targetLifeMs(e, b) }))),
    enCokHedef: [0, 14_999, 15_000, 29_999, 30_000, 44_999].map((e) => ({ gecen: e, sayi: l.maxTargetsAt(e) })),
    kombo: kombolar.map((c) => ({
      kombo: c, carpan: l.comboMultiplier(c), pencere: l.comboWindowMs(c), pencereBonus: l.comboWindowMs(c, 100),
      dusme: l.dropChance(c), dusmeBonus: l.dropChance(c, 50), agirlik: l.rarityWeights(c),
    })),
    vurus: [[0, 0, 1_000, 0], [10, 500, 1_000, 0], [40, 999, 1_000, 20], [5, 1_500, 1_000, 0], [3, 250, 700, 7.5]]
      .map(([c, r, life, b]) => ({ kombo: c, tepki: r, omur: life, bonus: b, puan: l.hitPoints(c, r, life, b) })),
    nadirlikSec: [0, 20, 40].flatMap((c) => [0, 0.5, 0.7, 0.9, 0.99].map((u) =>
      ({ kombo: c, u, nadirlik: l.pickRarity(c, u) }))),
    pasif: l.LFA_BASES.flatMap((b) => ['common', 'relic'].flatMap((r) => [0, 10].flatMap((p) => [0, 0.5, 1].map((z) =>
      ({ base: b.id, rarity: r, plus: p, roll: z, deger: l.passiveValue(esya(b.id, r, p, z)) }))))),
    ek: l.AFFIX_IDS.flatMap((a) => [0, 0.37, 1].flatMap((z) => [0, 5].map((p) =>
      ({ affix: a, affixRoll: z, plus: p, deger: l.affixValue({ affix: a, affixRoll: z, plus: p }) })))),
    arti: Array.from({ length: 12 }, (_, p) => ({ plus: p, sansBps: l.plusChanceBps(p), bedel: l.plusCostGold(p) })),
    reforgeBedeli: l.RARITIES.map((r) => ({ rarity: r, gold: l.reforgeCostGold(r) })),
    reforge: [[0, 0], [2_499, 9_999], [2_500, 5_000], [9_999, 1_234]].map(([a, r]) =>
      ({ affixBps: a, rollBps: r, ...l.reforgeAffix(a, r) })),
    donanim: donanimlar.map((d) => l.loadoutEffects(d)),
    dusus: [
      ...[0, 30].flatMap((c) => Array.from({ length: 12 }, (_, i) =>
        dusus(l.rollDrop({ seed: 's', runId: 'r1', index: i, combo: c, bonusPct: 0 })))),
      dusus(l.rollDrop({ seed: 's', runId: 'r2', index: 0, combo: 5, bonusPct: 20, force: 'item' })),
      dusus(l.rollDrop({ seed: 's', runId: 'r2', index: 1, combo: 0, bonusPct: 0, force: 'relic' })),
    ],
    odakDusmeKombosu: [0, 1, 7].map((n) => l.focusDropCombo(n)),
    not: [0, 0.49, 0.5, 0.69, 0.7, 0.849, 0.85, 1].map((q) => ({ kalite: q, not: l.gradeOf(q) })),
    laserKalitesi: [
      { maxCombo: 5, hits: 10, misses: 10, wrong: 5, avgReactionRatio: 0.8 },
      { maxCombo: 40, hits: 50, misses: 0, wrong: 0, avgReactionRatio: 0.1 },
      { maxCombo: 0, hits: 0, misses: 0, wrong: 0, avgReactionRatio: 0.5 },
    ].map((r) => l.reflexQuality(r)),
    lsaKalitesi: [
      { maxCombo: 6, wins: 8, trades: 10, pnlPct: 2 },
      { maxCombo: 2, wins: 1, trades: 3, pnlPct: -1 },
      { maxCombo: 0, wins: 0, trades: 0, pnlPct: 0.7 },
    ].map((r) => l.focusQuality(r)),
    kosuGold: ['S', 'A', 'B', 'C'].flatMap((g) => [0, 12.5].map((p) => ({ not: g, goldYuzde: p, gold: l.runGold(g, p) }))),
    lsaKapanisi: [
      { combo: 2, pnlNet: 5, balanceBefore: 1_000, keepLossPct: 0, lockOn: false, pointsPct: 0 },
      { combo: 2, pnlNet: 5, balanceBefore: 1_000, keepLossPct: 0, lockOn: true, pointsPct: 7 },
      { combo: 4, pnlNet: -5, balanceBefore: 1_000, keepLossPct: 1, lockOn: false, pointsPct: 0 },
      { combo: 4, pnlNet: -20, balanceBefore: 1_000, keepLossPct: 1, lockOn: false, pointsPct: 0 },
      { combo: 3, pnlNet: 0, balanceBefore: 0, keepLossPct: 0, lockOn: false, pointsPct: 0 },
    ].map((a) => ({ ...l.focusClose(a) })),
    lsaBitisPuani: [[-3, 0], [1.5, 0], [0.123, 8]].map(([p, b]) => l.focusEndPoints(p, b)),
  };
}

// ── (M4 · I5-0) BTC FALL — sunucu `btc-fall.rules.ts` (kaynak Unity) ───────
async function btcfall() {
  const b = await sunucuIce('src/features/sk-arena/btc-fall.rules.ts');
  const tohumlar = ['s', 'game-42'];
  return {
    kademeler: b.BTC_FALL_TIERS.map((t) => ({ tier: t.tier, art: t.art })),
    sabitler: {
      maxTier: b.BTC_FALL.maxTier, dropWeights: [...b.BTC_FALL.dropWeights],
      openingCount: b.BTC_FALL.opening.count, openingWeights: [...b.BTC_FALL.opening.weights],
      openingStepMs: b.BTC_FALL.opening.stepMs, dropIntervalMs: b.BTC_FALL.dropIntervalMs,
      dangerGraceMs: b.BTC_FALL.dangerGraceMs, dangerMs: b.BTC_FALL.dangerMs,
      powerCooldownMs: b.BTC_FALL.powerCooldownMs, powers: [...b.BTC_FALL_POWERS],
    },
    kademePuani: Array.from({ length: 13 }, (_, i) => i - 1).map((t) => ({ tier: t, puan: b.tierPoints(t) })),
    birlesmePuani: Array.from({ length: 11 }, (_, t) => ({ tier: t, puan: b.mergePoints(t) })),
    gucPuani: b.BTC_FALL_POWERS.flatMap((p) => [1, 5, 8, 9].flatMap((t) => [0, 1, 3].map((n) =>
      ({ guc: p, tier: t, adet: n, puan: b.powerPoints(p, t, n) })))),
    dusme: tohumlar.flatMap((s) => Array.from({ length: 30 }, (_, i) => b.dropTier(s, i))),
    acilis: tohumlar.flatMap((s) => Array.from({ length: 12 }, (_, i) => b.openingTier(s, i))),
  };
}

// ── (M4 · I5-0) KURAL VEKTÖRLERİ — prototipin KENDİ koduna karşı ──────────
// Sunucunun TEK yorumlayıcısı (`tests/sk/vektorler/yorumlayici.ts`) aynen
// koşar; kayıt prototipin fonksiyonlarıdır (store dahil — m9-store
// senaryoları). Swift aynı dosyaları `tools/sk-cekirdek/Vektor.swift` ile
// yorumlar; nöbet iki sonucu vektör vektör karşılaştırır.
const VEKTOR_DOSYALARI = ['lfk', 'merge-fall', 'arena', 'btc-fall'];

async function vektorler() {
  const { stripTypeScriptTypes } = await import('node:module');
  const kok = sunucuKoku();
  const dizin = join(kok, 'tests/sk/vektorler');
  const yol = join(dizin, 'yorumlayici.ts');
  if (!existsSync(yol)) throw new Error(`vektör yorumlayıcısı yok: tests/sk/vektorler/yorumlayici.ts`);
  // Parametre özellikleri (`constructor(public readonly …)`) tip-soymayla
  // koşmaz → `transform` kipi; kaynak DEĞİŞMEZ, bellekte dönüştürülür.
  const js = stripTypeScriptTypes(readFileSync(yol, 'utf8'), { mode: 'transform' });
  const y = await import('data:text/javascript;base64,' + Buffer.from(js).toString('base64'));

  // Prototip deposu tarayıcı belleğine yazar; testteki bellek ikamesi (m9-store.test.ts:3-12).
  const bellek = new Map();
  globalThis.localStorage = {
    getItem: (k) => bellek.get(k) ?? null, setItem: (k, v) => void bellek.set(k, v),
    removeItem: (k) => void bellek.delete(k), clear: () => bellek.clear(), key: () => null, length: 0,
  };
  const lfaM = await ice('src/sim/lfa.ts');
  const mfM = await ice('src/sim/merge-fall.ts');
  const arenaM = await ice('src/sim/arena.ts');
  const { seedHash } = await ice('src/sim/hash.ts');
  const { visiblePath } = await ice('src/sim/trial.ts');
  const { fmtOrdinal } = await ice('src/core/format.ts');
  const { buildCutoffRecord } = await ice('src/store/cutoff.ts');
  const { useGame } = await ice('src/store/store.ts');

  const fn = Object.fromEntries(Object.entries({ ...lfaM, ...mfM, ...arenaM, seedHash, visiblePath, fmtOrdinal,
    buildCutoffRecord }).filter(([, f]) => typeof f === 'function'));
  fn['store.getState'] = () => useGame.getState();
  fn['store.setState'] = (s) => useGame.setState(s);
  fn['store.reset'] = () => { bellek.clear(); useGame.setState(useGame.getInitialState(), true); };
  const kayit = { fn, sabit: { REFLEX: lfaM.REFLEX, MF: mfM.MF, PAL_TIER: mfM.PAL_TIER, ARENA: arenaM.ARENA } };

  const cagrilar = (x, out = new Set()) => {
    if (Array.isArray(x)) x.forEach((e) => cagrilar(e, out));
    else if (x && typeof x === 'object') {
      if (typeof x.$cagir === 'string' && !x.$cagir.startsWith('@')) out.add(x.$cagir);
      Object.values(x).forEach((e) => cagrilar(e, out));
    }
    return out;
  };

  const sonuc = {};
  for (const ad of VEKTOR_DOSYALARI) {
    const dosya = join(dizin, `${ad}.json`);
    if (!existsSync(dosya)) throw new Error(`vektör dosyası yok: tests/sk/vektorler/${ad}.json`);
    const j = JSON.parse(readFileSync(dosya, 'utf8'));
    for (const v of j.vektorler) {
      if (v.tur === 'iskelet') { sonuc[v.id] = { durum: 'todo' }; continue; }
      // Depo eylemleri ad ad (`store.joinRoyale` → `getState().joinRoyale`).
      for (const c of cagrilar(v.adimlar)) {
        if (c.startsWith('store.') && !fn[c]) fn[c] = (...a) => useGame.getState()[c.slice(6)](...a);
      }
      try {
        const r = y.kos(v, kayit);
        sonuc[v.id] = { durum: 'gecti', iddia: r.iddia };
      } catch (e) {
        if (e instanceof y.KuralFarki) {
          sonuc[v.id] = { durum: 'fark', eksik: [...cagrilar(v.adimlar)].filter((c) => typeof fn[c] !== 'function').sort() };
        } else {
          sonuc[v.id] = { durum: 'kirmizi', hata: String(e.message ?? e) };
        }
      }
    }
  }
  return sonuc;
}

async function main() {
  const bolum = process.argv.includes('--bolum') ? process.argv[process.argv.indexOf('--bolum') + 1] : null;
  const tam = process.argv.includes('--tam-ses');

  if (bolum === 'ses-tam' || tam) {
    process.stdout.write(JSON.stringify(await sesler()));
    return;
  }

  const rapor = {
    kaynak: KOK.replace(homedir(), '~'),
    uretim: 'tools/sk-cekirdek/referans-uret.mjs',
    duzen: await duzen(),
    vuruslar: await vuruslar(),
    kurallar: await kurallar(),
    cekirdekler: await cekirdekler(),
    parcacik: parcaciklar(),
    ses: sesOzeti(await sesler()),
    malzeme: await malzeme(),
    besleme: besleme(),
    lfa: await lfa(),
    btcfall: await btcfall(),
    vektorler: await vektorler(),
  };
  const secili = bolum ? { kaynak: rapor.kaynak, [bolum]: rapor[bolum] } : rapor;
  process.stdout.write(JSON.stringify(secili, null, 1));
}

if (import.meta.url === pathToFileURL(process.argv[1]).href) {
  main().catch((e) => {
    console.error('🔴 ÖLÇÜLEMEDİ:', e.message);
    process.exit(2);
  });
}
