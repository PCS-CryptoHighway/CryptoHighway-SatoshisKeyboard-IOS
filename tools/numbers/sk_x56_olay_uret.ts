// sk_x56_olay_uret — X56 OLAY FİKSTÜRÜ (nöbet değil). `sk_x56_olay_guard` her koşuda Server'ın KENDİ tsx'iyle, Server kökünde
// çalıştırır: `tsx <bu dosya> <kök> <çıktı>`. Kaynak yalnız Server: X15 gerçek dolum fikstürünün açık P11 turu
// (`tests/sk/train/p11-dolum-fikstur.json › acik`) + Server'ın `tpSlKapanisCumlesi`nin kurduğu olay cümleleri. Her kapanan tur
// açık turun görünür durumuna Server cümlesi takılarak kurulur ve `TpSlGorunurDurumSemasi`ndan GEÇMEK ZORUNDADIR (alan biçimi
// Server'ın); geçmeyen vaka çıktıya girmez ve `✕` basar. Elle yazılmış cümle YOK. Son satır: `URET <vaka> DUSEN <düşen>`.
import fs from 'fs';
import path from 'path';

const [kok, cikti] = process.argv.slice(2);
// eslint-disable-next-line @typescript-eslint/no-var-requires, @typescript-eslint/no-require-imports
const S = require(path.join(kok!, 'src/features/sk-train/train.schema.ts'));
// eslint-disable-next-line @typescript-eslint/no-var-requires, @typescript-eslint/no-require-imports
const K = require(path.join(kok!, 'src/features/sk-train/kalip/tp-sl-tur.ts'));
// eslint-disable-next-line @typescript-eslint/no-explicit-any
type H = any;
const F: H = JSON.parse(fs.readFileSync(path.join(kok!, 'tests/sk/train/p11-dolum-fikstur.json'), 'utf8'));
const acik: H = F.acik;
let dusen = 0;

function tur(ad: string, ders: string, sira: number, durum: string, netP1x: number | null, sonuc: H) {
  const cumle = K.tpSlKapanisCumlesi({ sira, durum, netP1x, sonuc, durumVerisi: { ders } });
  const g = { ...acik.gorunurDurum, ders, olay: cumle };
  const r = S.TpSlGorunurDurumSemasi.safeParse(g);
  if (!r.success) {
    dusen += 1;
    console.log(`  ✕ ${ad}: ${r.error.issues.slice(0, 2).map((x: H) => `${x.path.join('.')} ${x.message}`).join(' · ')}`);
    return null;
  }
  return { ad, beklenen: cumle, tur: { ...acik, id: `x56-${ad}`, sira, durum, netP1x, sonuc, gorunurDurum: g } };
}

const vakalar = [
  tur('p01-tp', 'P01', 3, 'KAPANDI', 4519, { res: 'TP', brutP1x: 13560 }),
  tur('p01-sl', 'P01', 4, 'KAPANDI', -10002, { res: 'SL', brutP1x: -2671 }),
  tur('p01-void', 'P01', 5, 'VOID', null, null),
  tur('p11-tp', 'P11', 2, 'KAPANDI', 0, { res: 'TP', brutP1x: 9040 }),
  tur('p11-tp-eksi', 'P11', 6, 'KAPANDI', -5201, { res: 'TP', brutP1x: 3213 }),
  tur('p11-sl', 'P11', 7, 'KAPANDI', -12000, { res: 'SL', brutP1x: -2960 }),
  tur('p11-void', 'P11', 8, 'VOID', null, null),
  tur('p05-sl', 'P05', 9, 'KAPANDI', -10000, { res: 'SL', brutP1x: -9000 }),
].filter(Boolean);
const acikG = S.TpSlGorunurDurumSemasi.safeParse(acik.gorunurDurum);
if (!acikG.success || acik.gorunurDurum.olay !== null) {
  dusen += 1;
  console.log('  ✕ açık tur: görünür durum Server şemasından geçmedi ya da `olay` null değil');
}
fs.writeFileSync(cikti!, JSON.stringify({ acik, vakalar }, null, 1));
console.log(`URET ${vakalar.length} DUSEN ${dusen}`);
