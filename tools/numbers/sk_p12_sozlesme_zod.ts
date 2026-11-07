// sk_p12_sozlesme_zod — I-P12a-1 SÖZLEŞME PROBU (P12-PLAN §3 «Uçlar»). Nöbet değildir; `sk_train_guard` T10 her koşuda
// Server'ın KENDİ tsx'iyle, Server kökünde çalıştırır (`tsx <bu dosya> <kök> <fikstür>`). Sınanan: iOS P12 fikstürü (çözüm
// probunun girdisi) Server S-P12-1 Zod şemalarından geçer — `/ilerleme` (`IlerlemeDtoSemasi`, üst düzey `kayipAynasi`) ve
// tp-sl görünür durum (`TpSlGorunurDurumSemasi`, `kapatIstegiMs`) · I-P12a: önizleme (`P12OnizlemeDtoSemasi`) ve — istek dosyası
// verilirse (`tsx <bu dosya> <kök> <fikstür> <istekler>`, `sk_p12_t9_probe` yazar) — iOS'un KURDUĞU istekler: önizleme sorgusu
// (`P12OnizlemeSorgusuSemasi`) · tur gövdesi (`TurAcGovdesiSemasi` + `p12GovdeDogrula` strict `{}`) · ŞİMDİ KAPAT gövdesi iki
// katman (motor sarmalı `KararGovdesiSemasi` + iç `P12KapatKarariSemasi`). Vakum: şemalar gerçekten reddediyor mu.
// Çıktı son satırı: `ZOD <iddia> DUSEN <düşen>`; düşen her örnek `✕` satırı.
import fs from 'fs';
import path from 'path';

const [kok, fiksturYolu, istekYolu] = process.argv.slice(2);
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
for (const o of F.ilerleme) sina(S.IlerlemeDtoSemasi, o.yanit, `fikstür ilerleme ${o.ad}`);
for (const o of F.gorunurDurum) sina(S.TpSlGorunurDurumSemasi, o.yanit, `fikstür görünür durum ${o.ad}`);
for (const o of F.onizleme ?? []) sina(S.P12OnizlemeDtoSemasi, o.yanit, `fikstür önizleme ${o.ad}`);
if (istekYolu) {
  // eslint-disable-next-line @typescript-eslint/no-var-requires, @typescript-eslint/no-require-imports
  const K = require(path.join(kok!, 'src/features/sk-train/kalip/tp-sl-tur.ts'));
  const I: H = JSON.parse(fs.readFileSync(istekYolu, 'utf8'));
  sina(S.P12OnizlemeSorgusuSemasi, I.onizlemeSorgusu, 'iOS önizleme sorgusu');
  sina(S.TurAcGovdesiSemasi, { kalip: 'tp-sl-tur', karar: I.turKarari }, 'iOS tur gövdesi (dış)');
  sina({ safeParse: (x: H) => { try { K.p12GovdeDogrula(x); return { success: true }; } catch (e) { return { success: false, error: { issues: [{ path: [], message: String(e) }] } }; } } },
    I.turKarari, 'iOS tur kararı (p12GovdeDogrula)');
  sina(S.KararGovdesiSemasi, { karar: I.kapatKarari }, 'iOS ŞİMDİ KAPAT gövdesi (motor sarmalı)');
  sina(K.P12KapatKarariSemasi, I.kapatKarari, 'iOS ŞİMDİ KAPAT iç kararı');
  // Vakum: iç şema fazla alanı, sorgu şeması sorguyu, P12 kararı dolu gövdeyi reddediyor.
  let p12Ret = false;
  try { K.p12GovdeDogrula({ slAtr: 1 }); } catch { p12Ret = true; }
  const v = [K.P12KapatKarariSemasi.safeParse({ islem: 'kapat', x: 1 }).success, S.P12OnizlemeSorgusuSemasi.safeParse({ iv: '15m' }).success, !p12Ret];
  iddia += 1;
  if (v.some(Boolean)) { dusen += 1; console.log(`  ✕ VAKUM P12 istek şemaları fazla alanı kabul etti (${v.map(Number).join('')})`); }
}
const dolu = F.ilerleme.find((o: H) => o.yanit.kayipAynasi)?.yanit;
const g0 = F.gorunurDurum[0]?.yanit;
const { kayipAynasi: _k, ...aynasiz } = dolu ?? {};
const { kapatIstegiMs: _g, ...istegsiz } = g0 ?? {};
// Vakum: alan zorunlu (`.strict()`), fazla alan (`puan`, K3) ve ham izleme durumu (KARAR 149) yok, ms tamsayı.
const ret = [
  !S.KayipAynasiDtoSemasi,
  !dolu || !g0,
  S.IlerlemeDtoSemasi.safeParse(aynasiz).success,
  S.IlerlemeDtoSemasi.safeParse({ ...dolu, kayipAynasi: { ...dolu.kayipAynasi, puan: 1 } }).success,
  S.IlerlemeDtoSemasi.safeParse({ ...dolu, kayipAynasi: { ...dolu.kayipAynasi, izleme: 'IZLENIYOR' } }).success,
  S.TpSlGorunurDurumSemasi.safeParse(istegsiz).success,
  S.TpSlGorunurDurumSemasi.safeParse({ ...g0, kapatIstegiMs: 1.5 }).success,
];
iddia += 1;
if (ret.some(Boolean)) {
  dusen += 1;
  console.log(`  ✕ VAKUM: Server şeması eksik/fazla alanı kabul etti ya da KayipAynasiDtoSemasi yok (${ret.map(Number).join('')})`);
}
console.log(`ZOD ${iddia} DUSEN ${dusen}`);
process.exit(dusen === 0 ? 0 : 1);
