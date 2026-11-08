// sk_p18_vitrin_zod — I-P18b vitrin fikstürü (YALNIZ DEBUG `-sk_p18_vitrin`) Server şemalarından geçer mi. Nöbet değildir;
// Server'ın KENDİ tsx'iyle, Server kökünde koşar (`tsx <bu dosya> <kök> <fikstür>`). Çıktı son satırı: `ZOD <iddia> DUSEN <düşen>`.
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
    console.log(`  ✕ ${ad}: ${r ? r.error.issues.slice(0, 3).map((x: H) => `${x.path.join('.')} ${x.message}`).join(' · ') : 'şema yok'}`);
  }
}
for (const [d, x] of Object.entries(F.dersler as Record<string, H>)) sina(S.DersDetayDtoSemasi, x, `ders detay ${d}`);
for (const [ad, s] of Object.entries(F.seferler as Record<string, H>)) {
  sina(S.SeferDtoSemasi, s, `sefer ${ad}`);
  for (const t of s.turlar) sina(S.AkisGorunurDurumSemasi, t.gorunurDurum, `${ad} tur ${t.sira} görünür`);
  if (s.karne) sina(S.AkisKarnesiSemasi, s.karne, `${ad} karne`);
  if (s.araKarne) sina(S.AkisKarnesiSemasi, s.araKarne, `${ad} ara karne`);
}
console.log(`ZOD ${iddia} DUSEN ${dusen}`);
