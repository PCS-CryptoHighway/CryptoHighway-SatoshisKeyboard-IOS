// sk_p03_vitrin_zod — #462 P03 vitrin fikstürü (YALNIZ DEBUG `-sk_p03_vitrin`) Server şemalarından geçer mi. Nöbet değildir;
// `sk_p03_vitrin_uret.py` ve `x462_p03_vitrin_guard` Server kökünde koşar (`tsx <bu dosya> <kök> <fikstür>`).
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
for (const dil of ['en', 'tr']) sina(S.DersDetayDtoSemasi, F.dersler?.[dil], `ders detay ${dil}`);
const beklenen = ['cagri', 'bekle', 'girildi', 'cikti', 'karne'];
iddia += 1;
if (JSON.stringify(Object.keys(F.seferler ?? {})) !== JSON.stringify(beklenen)) { dusen += 1; console.log(`  ✕ hâller: ${Object.keys(F.seferler ?? {})}`); }
for (const [ad, s] of Object.entries(F.seferler as Record<string, H>)) {
  sina(S.SeferDtoSemasi, s, `sefer ${ad}`);
  for (const t of s.turlar) sina(S.CagriGorunurDurumSemasi, t.gorunurDurum, `${ad} tur ${t.sira} görünür`);
  for (const r of s.p03Izleme ?? []) sina(S.P03IzlemeSatiriSemasi, r, `${ad} izleme ${r.sembol}`);
}
console.log(`ZOD ${iddia} DUSEN ${dusen}`);
