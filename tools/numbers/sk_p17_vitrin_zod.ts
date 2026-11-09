// sk_p17_vitrin_zod — I-P17a vitrin fikstürü (YALNIZ DEBUG `-sk_p17_vitrin`) Server şemalarından geçer mi. Nöbet değildir;
// `sk_p17_kabul_ret_guard` R yasası Server'ın KENDİ tsx'iyle, Server kökünde koşar (`tsx <bu dosya> <kök> <fikstür>`).
// Çıktı son satırı: `ZOD <iddia> DUSEN <düşen>`.
import fs from 'fs';
import path from 'path';

const [kok, fiksturYolu] = process.argv.slice(2);
// eslint-disable-next-line @typescript-eslint/no-var-requires, @typescript-eslint/no-require-imports
const S = require(path.join(kok!, 'src/features/sk-train/train.schema.ts'));
// eslint-disable-next-line @typescript-eslint/no-explicit-any
type H = any;
// eslint-disable-next-line @typescript-eslint/no-var-requires, @typescript-eslint/no-require-imports
const K = require(path.join(kok!, 'src/features/sk-train/kalip/kabul-ret.ts'));
const F: H = JSON.parse(fs.readFileSync(fiksturYolu!, 'utf8'));
let iddia = 0;
let dusen = 0;
function sina(sema: H, veri: H, ad: string) {
  iddia += 1;
  const r = sema?.safeParse(veri);
  if (!r?.success) {
    dusen += 1;
    console.log(`  ✕ ${ad}: ${r ? r.error.issues.slice(0, 2).map((x: H) => `${x.path.join('.')} ${x.message}`).join(' · ') : 'şema yok'}`);
  }
}
sina(S.DersDetayDtoSemasi, F.ders, 'ders detay');
sina(S.DersDetayDtoSemasi, F.dersTr, 'ders detay TR');
// d2: kart P04'ün `bolge` alanıyla («IV mum · en çok MAXZ bölge»); ayrı `kabulRet` alanı yok.
iddia += 1;
if (F.ders?.bolge?.aralik !== '1h' || F.ders?.bolge?.enCok !== 3 || 'kabulRet' in (F.ders ?? {})) {
  dusen += 1;
  console.log('  ✕ ders kartı `bolge {aralik: 1h, enCok: 3}` değil ya da `kabulRet` alanı var');
}
for (const [ad, h] of Object.entries(F.haller as Record<string, H>)) {
  sina(S.SeferDtoSemasi, h.sefer, `sefer ${ad}`);
  for (const t of h.sefer.turlar) sina(S.KabulRetGorunurDurumSemasi, t.gorunurDurum, `${ad} tur ${t.sira} görünür`);
  if (h.onizleme) sina(S.KabulRetOnizlemeDtoSemasi, h.onizleme, `${ad} önizleme`);
  // I-P17b: karne Server şemasından geçer VE tur sayıları fikstürün bölgelerinden Server'ın kendi işleviyle aynı (uydurma sayı yok).
  const karne = h.sefer.karne ?? h.sefer.araKarne;
  if (karne) {
    sina(S.KabulRetTurKarnesiSemasi, karne.tur, `${ad} tur karnesi`);
    sina(S.KabulRetKarnesiSemasi, karne.ders, `${ad} ders karnesi`);
    const { kapandi, ...hesap } = K.kabulRetTurKarnesi(h.sefer.turlar.flatMap((t: H) => t.sonuc?.bolgeKayitlari ?? t.gorunurDurum.bolgeler));
    void kapandi;
    iddia += 1;
    for (const [alan, deger] of Object.entries(hesap)) {
      if (JSON.stringify(karne.tur[alan]) !== JSON.stringify(deger)) {
        dusen += 1;
        console.log(`  ✕ ${ad} tur karnesi ${alan} bölgelerle uyuşmuyor`);
      }
    }
  }
  if (h.taslak) sina(S.KabulRetOnizlemeSorgusuSemasi, { a: String(h.taslak.a), b: String(h.taslak.b), dokunus: h.taslak.dokunus ? '1' : '0' }, `${ad} taslak sorgusu`);
}
console.log(`ZOD ${iddia} DUSEN ${dusen}`);
