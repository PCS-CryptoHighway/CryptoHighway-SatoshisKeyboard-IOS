// sk_p17_vitrin_karne_uret — I-P17b vitrin karne hâlleri. Karne sayıları ve cümleler elle yazılmaz: Server'ın KENDİ saf işlevleri
// (`kabulRetTurKarnesi` · `kabulRetDersKarnesi` · `p17Cumleleri` · `p17TurBitmedi`) fikstürün bölgelerinden üretir. Nöbet değildir;
// `sk_p17_vitrin_uret.py` Server kökünde koşar (`tsx <bu dosya> <kök> <fikstür>`). Çıktı: hâl adı → sefer alanları (JSON).
import fs from 'fs';
import path from 'path';

const [kok, fiksturYolu] = process.argv.slice(2);
// eslint-disable-next-line @typescript-eslint/no-var-requires, @typescript-eslint/no-require-imports
const K = require(path.join(kok!, 'src/features/sk-train/kalip/kabul-ret.ts'));
// eslint-disable-next-line @typescript-eslint/no-var-requires, @typescript-eslint/no-require-imports
const C = require(path.join(kok!, 'src/features/sk-train/sonuc.cumlesi.ts'));
// eslint-disable-next-line @typescript-eslint/no-explicit-any
type H = any;
const F: H = JSON.parse(fs.readFileSync(fiksturYolu!, 'utf8'));
const taban: H[] = F.haller['tur-bitti'].sefer.turlar.at(-1).sonuc.bolgeKayitlari;
const [z1, z2, z3] = taban;
const bolge = (z: H, y: H): H => ({ ...z, ...y, olay: null });
const sb = { WICKY: 0.6, MANY: 3 };
const ESIK = 3;

function karne(turZ: H[], dersZ: H[], kip: 'acik' | 'bitti' | 'sure'): H {
  const { kapandi, ...tur } = K.kabulRetTurKarnesi(turZ);
  void kapandi;
  const ders = K.kabulRetDersKarnesi(dersZ);
  const sureSatiri = { anahtar: 'train:p17.sure.kapandi', degerler: { p1: { tur: 'sayi', deger: tur.okunan, ondalik: 0 }, p2: { tur: 'sayi', deger: 14, ondalik: 0 } } };
  return {
    tur: { ...tur, cumle: kip === 'acik' ? C.p17TurBitmedi(ESIK) : null, puan: null, ...(kip === 'sure' ? { sureSatiri } : {}) },
    ders: { ...ders, cumle: ders.puanlanan >= ESIK ? C.p17Cumleleri(K.kabulRetCumleGirdisi(sb, dersZ)) : null, puan: null },
    puan: null,
  };
}

const flat = bolge(z3, { st: 'flat', okuma: 'KABUL', dogru: true, closes: 6, resT: z1.resT, touchT: z1.touchT, touchP: z1.touchP, ol: { fitil: 0.31, govde1: 5, govde4: 2, ziyaret: 4 } });
const gecmis = [bolge(z1, { id: 'g1' }), bolge(z2, { id: 'g2' }), bolge(z1, { id: 'g3', st: 'expired', dogru: null, ol: { fitil: 0.5, govde1: 1, govde4: 0, ziyaret: 1 } })];
const bekleyen = bolge(z2, { id: 'kr-2', st: 'wait', dogru: null, touchT: null, touchP: null, resT: null, closes: null });
const uc = [bolge(z1, { st: 'void', dogru: null }), bolge(z2, { st: 'void', dogru: null }), bolge(z3, { st: 'void', dogru: null })];

const sonuc = (z: H[], k: H) => {
  const { kapandi, ...tur } = K.kabulRetTurKarnesi(z);
  return { ...tur, kapandi, bolgeKayitlari: z, ...(k ?? {}) };
};
console.log(JSON.stringify({
  'karne-ara': { durum: 'ACIK', turDurum: 'BEKLIYOR', bolgeler: [z1, bekleyen], sonuc: null, alan: 'araKarne', karne: karne([z1, bekleyen], [z1, bekleyen], 'acik') },
  'karne-bitti': { durum: 'BITTI', turDurum: 'KAPANDI', bolgeler: [z1, z2, flat], sonuc: sonuc([z1, z2, flat], null), alan: 'karne', karne: karne([z1, z2, flat], [...gecmis, z1, z2, flat], 'bitti') },
  'karne-az': { durum: 'BITTI', turDurum: 'KAPANDI', bolgeler: taban, sonuc: sonuc(taban, null), alan: 'karne', karne: karne(taban, taban, 'bitti') },
  'karne-sure': { durum: 'SURESI_DOLDU', turDurum: 'SURESI_DOLDU', bolgeler: [z1, bekleyen], sonuc: sonuc([z1, bekleyen], null), alan: 'karne', karne: karne([z1, bekleyen], [z1, bekleyen], 'sure') },
  'karne-void': { durum: 'BITTI', turDurum: 'VOID', bolgeler: uc, sonuc: sonuc(uc, { void: 'VERI_YOK' }), alan: 'karne', karne: karne(uc, uc, 'bitti') },
}));
