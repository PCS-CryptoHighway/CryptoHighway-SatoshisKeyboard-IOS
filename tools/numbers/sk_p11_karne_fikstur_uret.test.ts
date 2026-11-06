// sk_p11_karne_fikstur_uret — `sk_p11_karne_fikstur.json` üreticisi (iOS I-P11b · P10 emsali). Nöbet değildir.
// Server'ın KENDİ kodu: `tpSlEki.karne` (kalip.kayit.ts → `p11Karne` + `p11Cumleleri`) · turlar kalıbın motoruyla
// (`BellekTurMotoru` + `tpSlKalibi`, Server `sk-train-kalip-p11.test.ts` `oyna` ile aynı) gerçek BTCUSDT vektöründen
// (tests/sk/train/vektorler/p11.json; üç defter). Açık turun görünür durumu `tpSlGorunurDurum` (S-P11-2 `iv` · `ucretOrani`).
// Koşum: `sk_p11_karne_fikstur_uret.sh` bu dosyayı Server `tests/sk/`e geçici kopyalar, DB'siz jest ile koşar ve siler.
import fs from 'fs';
import path from 'path';
import type { Mum } from '../../src/features/market/klines.service';
import { TAZE_MS } from '../../src/features/sk-onboarding/strike.fiyat';
import { BellekTurMotoru, type BellekTur, type DersSabitleri } from '../../src/features/sk-train/kalip.arayuz';
import { trainKalipKaydi } from '../../src/features/sk-train/kalip.kayit';
import { aggTradeOrnegi, ornekMi, tpSlGorunurDurum, tpSlKalibi, type P11Karari, type TpSlDurumu } from '../../src/features/sk-train/kalip/tp-sl-tur';

// eslint-disable-next-line @typescript-eslint/no-explicit-any
type H = any;
const KOK = path.join(__dirname, '../..');
const DERS = JSON.parse(fs.readFileSync(path.join(KOK, 'src/content/sk/train/dersler/p11.json'), 'utf8'));
const V = JSON.parse(fs.readFileSync(path.join(KOK, 'tests/sk/train/vektorler/p11.json'), 'utf8'));
const S: DersSabitleri = DERS.sabitler;
type Satir = [number, number, number, number, number, number, number];
const mum = (r: Satir): Mum => ({ openTime: r[0], open: r[1], high: r[2], low: r[3], close: r[4], volume: r[5], closeTime: r[6] });
const kanitCoz = (x: H[]): Mum => (x[0] === 'a' ? aggTradeOrnegi({ a: x[3], p: x[2], q: 0, T: x[1] }) : mum(x.slice(1) as Satir));
const karari = (t: H): P11Karari => ({ ders: 'P11', iv: t.iv, slAtr: t.slAtr, tpAtr: 2 * t.slAtr, atr: t.atr.deger, atrMumMs: t.atr.sonMumMs, atrMumSayisi: t.atr.mumSayisi, atrAraligi: t.iv });

/** Vektör turunu motorla oyna (Server testi `oyna` ile aynı): canlı giriş → kanıt → KAPANDI. */
function oyna(t: H): BellekTur {
  let simdi = t.giris.zamanMs + 400;
  const motor = new BellekTurMotoru({ saat: () => simdi, tazeMs: TAZE_MS, kaliplar: [tpSlKalibi] });
  const sefer = motor.seferAc({ userId: 'u1', dersId: 'P11', icerikSurumu: 1, baslangicP1x: 0, hedefTur: 10, sabitler: S });
  const tur = motor.turAc({ seferId: sefer.id, kalip: 'tp-sl-tur', karar: karari(t), canli: { sembol: 'BTCUSDT', fiyat: t.giris.fiyat, zamanMs: t.giris.zamanMs }, idemKey: `i-${t.ad}`, oyuncuKarari: true });
  const d = t.cikis.dokunan;
  const kanit = (t.kanit ? (t.kanit as H[][]).map(kanitCoz) : [aggTradeOrnegi({ a: d.a, p: d.p, q: 0, T: d.T })]).sort(
    (a: Mum, b: Mum) => a.openTime - b.openTime || (ornekMi(a) && ornekMi(b) ? a.sira - b.sira : 0),
  );
  simdi = kanit[kanit.length - 1]!.closeTime + 5_000;
  motor.mumlariIsle(tur.id, kanit);
  return motor.turlar.get(tur.id)!;
}
const OYNANAN = new Map<string, BellekTur>(V.turlar.map((t: H) => [t.ad, oyna(t)]));
const ozet = (b: BellekTur, sira: number) => ({ durum: b.durum, oyuncuKarari: true, netP1x: b.netP1x, sonuc: b.sonuc, sira });
const VOID = (sira: number) => ({ durum: 'VOID', oyuncuKarari: true, netP1x: null, sonuc: { void: 'market-data-unavailable' }, sira });

it('P11 karne fikstürü', () => {
  const ek = trainKalipKaydi().find((k) => k.id === 'tp-sl-tur')!;
  const karne = (durum: H, turlar: H[]) => ek.karne!(S, { dersId: 'P11', durum, turlar } as H);
  // Defter turları sunucunun sıra kuralıyla: her tur (VOID dahil) bir sonraki `sira`yı alır (tur.service `max + 1`).
  const defter = (d: number, adet: number, voidSonra: number[] = []) => {
    const out: H[] = [];
    let sira = 0;
    V.defterler[d].turlar.slice(0, adet).forEach((r: H, j: number) => {
      out.push(ozet(OYNANAN.get(r.kaynak)!, ++sira));
      if (voidSonra.includes(j + 1)) out.push(VOID(++sira));
    });
    return out;
  };
  // Açık tur: vektörün en dar stoplu 1m turu (en yüksek ÜCRET ÷ R → en geniş metin) — kalıbın `ac`ı + görünür durum.
  const t = [...V.turlar].filter((x: H) => x.iv === '1m').sort((a: H, b: H) => a.slAtr - b.slAtr)[0];
  const ac = tpSlKalibi.ac(S, karari(t), { sembol: 'BTCUSDT', fiyat: t.giris.fiyat, zamanMs: t.giris.zamanMs });
  const acikGorunur = tpSlGorunurDurum(S, ac.durumVerisi as TpSlDurumu, karari(t), null, true);
  const out = {
    sunucu: `Server ${process.env.SK_P11_SUNUCU ?? '?'} · tpSlEki.karne (kalip.kayit.ts → p11Karne + p11Cumleleri) · vektör tests/sk/train/vektorler/p11.json (gerçek BTCUSDT)`,
    acikGorunur,
    durumlar: [
      { ad: 'bos', durum: 'ACIK', karne: karne('ACIK', []) },
      // 4 kapanan + 1 VOID (sira 5 harcandı) → açık tur defterde 5. satırda (n + 1), sirası 6.
      { ad: 'ara', durum: 'ACIK', karne: karne('ACIK', defter(1, 4, [2])) },
      // 6 kapanan + 2 VOID → açık tur 7. satırda, defter yine 10 satır.
      { ad: 'void2', durum: 'ACIK', karne: karne('ACIK', defter(1, 6, [1, 4])) },
      { ad: 'uzun', durum: 'BITTI', karne: karne('BITTI', defter(1, 10, [7])) },
      { ad: 'tpYok', durum: 'BITTI', karne: karne('BITTI', defter(0, 10)) },
      { ad: 'hepsiKarda', durum: 'BITTI', karne: karne('BITTI', defter(2, 10)) },
    ],
  };
  const k = Object.fromEntries(out.durumlar.map((x) => [x.ad, x.karne as H]));
  // Akışın kendisi sınanır (yanlış fikstür yazılmaz).
  expect([k.bos.n, k.ara.n, k.ara.void, k.void2.n, k.void2.void, k.uzun.n, k.uzun.void]).toEqual([0, 4, 1, 6, 2, 10, 1]);
  expect([k.ara.cumle, k.uzun.cumle.length > 0, acikGorunur.iv, typeof acikGorunur.ucretOrani]).toEqual([null, true, '1m', 'number']);
  fs.writeFileSync(process.env.SK_P11_CIKTI!, JSON.stringify(out, null, 1));
});
