// sk_p16_vitrin_zod — I-P16a vitrin fikstürü (YALNIZ DEBUG `-sk_p16_vitrin`) Server şemalarından geçer mi. Nöbet değildir;
// `sk_p16_itki_guard` R yasası Server'ın KENDİ tsx'iyle, Server kökünde koşar (`tsx <bu dosya> <kök> <fikstür>`).
// Çıktı son satırı: `ZOD <iddia> DUSEN <düşen>`.
import fs from 'fs';
import path from 'path';

const [kok, fiksturYolu] = process.argv.slice(2);
// eslint-disable-next-line @typescript-eslint/no-var-requires, @typescript-eslint/no-require-imports
const S = require(path.join(kok!, 'src/features/sk-train/train.schema.ts'));
// eslint-disable-next-line @typescript-eslint/no-explicit-any
type H = any;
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
for (const [ad, s] of Object.entries(F.seferler as Record<string, H>)) {
  sina(S.SeferDtoSemasi, s, `sefer ${ad}`);
  for (const t of s.turlar) {
    sina(S.ItkiGorunurDurumSemasi, t.gorunurDurum, `${ad} tur ${t.sira} görünür`);
    if (t.sonuc) sina(S.ItkiSonucSemasi, t.sonuc, `${ad} tur ${t.sira} sonuç`);
  }
  // I-P16b: karne hâlleri — sunucunun karnesi kalıbın kendi şemasıyla (`ItkiKarnesiSemasi`).
  if (s.karne) sina(S.ItkiKarnesiSemasi, s.karne, `${ad} karne`);
  if (s.araKarne) sina(S.ItkiKarnesiSemasi, s.araKarne, `${ad} ara karne`);
}
if (F.onizleme) sina(S.ItkiOnizlemeDtoSemasi, F.onizleme, 'önizleme');
console.log(`ZOD ${iddia} DUSEN ${dusen}`);
