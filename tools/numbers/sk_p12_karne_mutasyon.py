#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — I-P12b (P12 kayıp aynası + tur defteri + öğretmen cümlesinin katalog çoğulu) nöbeti gerçekten görüyor mu

Her mutant bir kuralı bozar (açık tur n + 1 · satır sınırı · üst sınır · SONRA anlamı · paydaya girmeyen … / VOID ·
biçim · rol · boş hâl · aritmetik · kablo · tek bileşen · çoğul · sözlük); `sk_p12_karne_guard` onunla ölmek zorundadır
(çıkış 1). Kaynak ağacın GEÇİCİ kopyası (`sk_train_mutasyon.kopya` + TurkceSayiEki + fikstür) bozulur, nöbet `SK_TRAIN_KOK=<kopya>` ile koşar.
Depoya YAZILMAZ. (Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.)
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from sk_train_mutasyon import kopya  # noqa: E402

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/sk_p12_karne_guard.py"
K12 = "CryptoHighway/SK/Train/SKP12Karnesi.swift"
KK = "CryptoHighway/SK/Train/SKKalipKarnesi.swift"
KA = "CryptoHighway/SK/Train/SKKarne.swift"
TR = "CryptoHighway/Localization/tr.lproj/Localizable.strings"
EN = "CryptoHighway/Localization/en.lproj/Localizable.strings"
IL = "CryptoHighway/SK/Train/SKTrainIlerleme.swift"
MO = "CryptoHighway/SK/Train/SKTrainModelleri.swift"
FX = "CryptoHighway/SK/Train/SKP12GenislikFiksturu.swift"
DK = "CryptoHighway/SK/Train/SKDersKarti.swift"

MUTANTLAR = [
    # ── açık tur n + 1 · satır sınırı · üst sınır ──
    ("M1 açık tur VOID kaymasıyla (n + 2)", K12, "let sira = k + 1", "let sira = k + 2"),
    ("M2 açık tur VOID sayısı kadar kayar", K12, "acikSirasi(n: n, kapanan: turlar.count, hedef: hedef)",
     "acikSirasi(n: n.map { $0 + (sayi(z[\"void\"]) ?? 0) }, kapanan: turlar.count, hedef: hedef)"),
    ("M3 defter hedefi aşar (12 satır)", K12, "hedef.map { min(max($0, 0), azamiSatir) }", "hedef.map { max($0, 12) }"),
    ("M4 hedef doluyken açık satır yine eklenir", K12, "        if let hedef, sira > min(hedef, azamiSatir) { return nil }\n", ""),
    ("M5 dev `i` süzülmez", K12, "i >= 1, i <= Double(azamiSatir), i == i.rounded()", "i >= 1, i == i.rounded()"),
    ("M6 geçen sürede üst sınır yok (Int tuzağı)", K12, "min((simdiMs - girisMs) / 1000, azamiSure)", "(simdiMs - girisMs) / 1000"),
    ("M7 dev hedef sınırsız", K12, "static let azamiSatir = 100", "static let azamiSatir = 1_000_000"),
    # ── SONRA (d1 K4) · ELLE sayımı (DÜZELT-1) ──
    ("M8 SONRA `res`'ten türemez (fiyatın kapattığı turda «…»)", K12, '        guard res == "HAND" else { return bos }\n', ""),
    ("M9 izlenen tur «—» (… yok)", K12, 'case .yok?, nil:\n            return Hucre(metin: "…", rol: .soluk)', 'case .yok?, nil:\n            return bos'),
    ("M10 SONRA VOID zarar rengi", K12, 'if s == "VOID" { return Hucre(metin: soz.t("sk.train.p12.void", "VOID"), rol: .soluk) }',
     'if s == "VOID" { return Hucre(metin: soz.t("sk.train.p12.void", "VOID"), rol: .zarar) }'),
    ("M11 ELLE seviye rengiyle", K12, 'Hucre(metin: soz.t("sk.train.p12.elle", "HAND"), rol: .veri)', 'Hucre(metin: soz.t("sk.train.p12.elle", "HAND"), rol: .amber)'),
    ("M12 VOID sayımı düşer", K12, '        if let v = void, v > 0 { s += " · " + tam(v, dil) + " " + soz.t("sk.train.p12.void", "VOID") }\n', ""),
    ("M13 izleniyor sayımı düşer", K12, '        if let w = izleniyor, w > 0 { s += " · " + tam(w, dil) + " …" }\n', ""),
    ("M14 payda elle kapanan (biten değil)", K12, 'var s = tam(isabet, dil) + " / " + tam(bitti, dil)', 'var s = tam(isabet, dil) + " / " + tam(n, dil)'),
    # ── biçim · rol · boş hâl ──
    ("M15 oran iki hane", K12, "SKSayi.carpan($0, dil: dil, hane: 1...1)", "SKSayi.carpan($0, dil: dil, hane: 2...2)"),
    ("M16 çubuk büyük olana oranlanmaz", K12, "return min(x / enBuyuk, 1)", "return 1"),
    ("M17 tutma süresi yukarı yuvarlar", K12, "min(max(ms, 0) / 1000, azamiSure)", "min((max(ms, 0) / 1000).rounded(.up), azamiSure)"),
    ("M18 n = 0 iken ayna dolu", K12, "let oynandi = (n ?? 0) > 0", "let oynandi = true"),
    ("M19 ücret zarar rolünü yitirir", K12, 'ucret: oynandi ? para(sayi(z["ucretP1x"]).map { -$0 }, dil) : bos)',
     'ucret: oynandi ? (sayi(z["ucretP1x"]).map { Hucre(metin: SKSanalDolar.pnl(-SKTrainPara.dolar(ortalama: $0), dil: dil), rol: .metin) } ?? bos) : bos)'),
    ("M20 «n rounds left» tekil sayıyla", K12, "[tam(kalan, dil)], Int(kalan))", "[tam(kalan, dil)], 1)"),
    ("M21 «n rounds» çoğul sayısı sabit", K12, 'soz.cogul("sk.train.p12.turSayisi", [tam(x, soz.dil)], Int(x))', 'soz.cogul("sk.train.p12.turSayisi", [tam(x, soz.dil)], 2)'),
    ("M22 VOID 0 iken dipnot", K12, "        if let v = void, v > 0 {\n            parca", "        if let v = void, v >= 0 {\n            parca"),
    ("M23 bekleme sayacı hedefi sayar", K12, "tam(Double(bitenTur), dil), h)", "h, h)"),
    ("M24 TP/SL rolü tek renk", K12, "SKDefterSunum.seviyeRolu(cikis: res).map { Hucre(metin: res, rol: rol($0)) }",
     "SKDefterSunum.seviyeRolu(cikis: res).map { _ in Hucre(metin: res, rol: .vurgu) }"),
    ("M25 giriş anı yokken süre uydurulur", K12, "girisMs.map { SKM3Bicim.gecen(TimeInterval(gecenSaniye(girisMs: $0, simdiMs: simdiMs))) } ?? \"—\"",
     "SKM3Bicim.gecen(TimeInterval(gecenSaniye(girisMs: girisMs ?? 0, simdiMs: simdiMs)))"),
    # ── aritmetik (KARAR 61) ──
    ("M26 istisna dışı işlem", K12, 'tam($0, dil) + " / " + tam(n ?? 0, dil)', 'tam($0, dil) + " / " + tam((n ?? 0) - 0, dil)'),
    # ── kablo · tek bileşen · cümle çoğulu ──
    ("M27 SKKarne P12 açık turunu almaz", KA, 'guard ["P11", "P12"].contains(', 'guard ["P11"].contains('),
    # X171 (aynı tür): `varMi` listesi büyüdü (P14 araya girdi) — çapa güncel listeye bağlandı.
    ("M28 varMi P12'yi taşımaz", KK, '"P11", "P12", "P14", "P15"', '"P11", "P14", "P15"'),
    ("M29 karne açık turu almaz", KK, "acikVar: p11Acik != nil,", "acikVar: false,"),
    ("M30 ayna karneden ayrı kurulur (PROGRESS ile iki bileşen)", K12,
     "SKP12Aynasi(ayna: SKP12KarneSunum.ayna(karne, hedef: hedef, ucretOrani: ucretOrani, soz: .uygulama))",
     "SKP12Aynasi(ayna: SKP12KarneSunum.ayna(karne, hedef: nil, ucretOrani: ucretOrani, soz: .uygulama))"),
    ("M31 katalog çoğulu sabit sayıyla («3 is»)", KA, "return katalog(k, d.map { Self.bicim($0, dil: dil) } + [Int(n)])",
     "return katalog(k, d.map { Self.bicim($0, dil: dil) } + [1])"),
    ("M32 katalog çoğul kümesi boş", KA, 'static let cogulKatalog: Set<String> = ["sk.train.p12.cumle.izleniyor"]', "static let cogulKatalog: Set<String> = []"),
    # ── sözlük ──
    ("M33 EN ayna Server'dan ayrışır", EN, '"sk.train.p12.elle" = "HAND";', '"sk.train.p12.elle" = "HANDS";'),
    ("M34 TR anahtar yok", TR, '"sk.train.p12.elle" = "ELLE";\n', ""),
    ("M35 iOS'ta doğan anahtar (A4)", K12, 'soz.t("sk.train.p12.elle", "HAND")', 'soz.t("sk.train.p12.el", "HAND")'),
    # ── PROGRESS kartı (§4 S4 · d1 K9) · 375 fikstürü ──
    ("M36 PROGRESS aynası ayrı kurulur (hedefsiz)", IL, "SKP12KarneSunum.ayna(a.karne, hedef: v.p12Hedef,", "SKP12KarneSunum.ayna(a.karne, hedef: nil,"),
    ("M37 DTO bir alanı taşımaz (hwVoid)", MO, '("hwIzleniyor", hwIzleniyor), ("hwVoid", hwVoid), ', '("hwIzleniyor", hwIzleniyor), '),
    ("M38 alt kümede ELLE satırları «—» (hwN yok kuralı)", K12, "guard n.map({ $0 > 0 }) ?? [bitti, izleniyor ?? 0, void ?? 0].contains(where: { $0 > 0 }) else { return bos }",
     "guard n.map({ $0 > 0 }) ?? false else { return bos }"),
    # ── ders kartı «MIRROR IN» (S-P12-3) ──
    ("M40 kart satırı ders kimliğinden", DK, 'guard kart.aynaYeri == "ilerleme" else { return nil }', 'guard kart.id == "P12" else { return nil }'),
    ("M41 kart satırı çizilmez", DK, "if let a = Self.aynaYeriSatiri(kart) {", "if let a = Self.aynaYeriSatiri(kart), false {"),
    ("M42 kart değeri iOS'ta doğan söz", DK, 'AppLocale.t("sk.train.kart.aynaYeri.deger", value: "TRAIN › PROGRESS")', '"TRAIN › PROGRESS"'),
    ("M39 375 fikstürü elle değişir", FX, "enum SKP12GenislikFiksturu {", "enum SKP12GenislikFiksturu { // elle"),
    ("X198-a ücret rengi ham işaretten («$0.00» zarar)", K12, 'ucret: oynandi ? para(sayi(z["ucretP1x"]).map { -$0 }, dil) : bos)',
     'ucret: oynandi ? (sayi(z["ucretP1x"]).map { Hucre(metin: SKSanalDolar.pnl(-SKTrainPara.dolar(ortalama: $0), dil: dil), rol: $0 > 0 ? .zarar : .metin) } ?? bos) : bos)'),
]


def kos(td: Path) -> int:
    env = {**os.environ, "SK_TRAIN_KOK": str(td)}
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env).returncode


def main() -> int:
    kotu = 0
    with tempfile.TemporaryDirectory() as t:
        td = Path(t)
        kopya(td)
        # Kesimin istediği (536i emsali): TR sayı eki + fikstür kopyada; nöbet kaynakları kopyadan okur.
        for rel in ("CryptoHighway/Utils/TurkceSayiEki.swift", "CryptoHighway/Coordinators/AppCoordinator.swift", "tools/numbers/sk_p12_karne_fikstur.json"):
            (td / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(KOK / rel, td / rel)
        r = kos(td)
        print(f"{'✅' if r == 0 else '🔴'} kontrol (bozulmamış kopya) → çıkış {r}", flush=True)
        kotu += r != 0
        for ad, dosya, eski, yeni in MUTANTLAR:
            p = td / dosya
            asil = p.read_text(encoding="utf-8")
            if asil.count(eski) != 1:
                print(f"🔴 {ad}: ÇAPA {asil.count(eski)} (1 olmalı)", flush=True)
                kotu += 1
                continue
            try:
                p.write_text(asil.replace(eski, yeni, 1), encoding="utf-8")
                r = kos(td)
            finally:
                p.write_text(asil, encoding="utf-8")
            print(f"{'✅' if r == 1 else '🔴'} {ad} → çıkış {r}", flush=True)
            kotu += r != 1
    print(f"{'✅' if kotu == 0 else '🔴'} MUTASYON {len(MUTANTLAR) + 1 - kotu}/{len(MUTANTLAR) + 1}")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(main())
