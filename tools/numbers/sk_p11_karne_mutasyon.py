#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — I-P11b (P11 tur defteri + karne + kart `mumSecimi`) nöbeti gerçekten görüyor mu

Her mutant bir kuralı bozar (açık tur n + 1 · satır sınırı · üst sınır · biçim · rol · boş hâl · aritmetik · kablo ·
kart · fikstür · sözlük); `sk_p11_karne_guard` onunla ölmek zorundadır (çıkış 1). Kaynak ağacın GEÇİCİ kopyası
(`sk_train_mutasyon.kopya`) bozulur, nöbet `SK_TRAIN_KOK=<kopya>` ile koşar. Depoya YAZILMAZ.
(Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.)
"""
from __future__ import annotations

import os
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from sk_train_mutasyon import kopya  # noqa: E402

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/sk_p11_karne_guard.py"
K11 = "CryptoHighway/SK/Train/SKP11Karnesi.swift"
KK = "CryptoHighway/SK/Train/SKKalipKarnesi.swift"
KA = "CryptoHighway/SK/Train/SKKarne.swift"
KART = "CryptoHighway/SK/Train/SKDersKarti.swift"
FX = "CryptoHighway/SK/Train/SKP11GenislikFiksturu.swift"
TR = "CryptoHighway/Localization/tr.lproj/Localizable.strings"
EN = "CryptoHighway/Localization/en.lproj/Localizable.strings"

MUTANTLAR = [
    # ── açık tur n + 1 · satır sınırı (iniş denetimi I-P11b 1) ──
    ("M1 açık tur sunucunun sırasıyla (VOID kayması: n + 2)", K11, "let sira = k + 1", "let sira = k + 2"),
    ("M2 açık tur VOID sayısı kadar kayar", K11, "acikSirasi(n: n, kapanan: turlar.count, hedef: hedef)",
     "acikSirasi(n: n.map { $0 + (sayi(k[\"void\"]) ?? 0) }, kapanan: turlar.count, hedef: hedef)"),
    ("M3 defter hedefi aşar (12 satır)", K11, "hedef.map { min(max($0, 0), azamiSatir) }", "hedef.map { max($0, 12) }"),
    ("M4 hedef doluyken açık satır yine eklenir", K11, "        if let hedef, sira > min(hedef, azamiSatir) { return nil }\n", ""),
    ("M5 dev `i` süzülmez", K11, "i >= 1, i <= Double(azamiSatir), i == i.rounded()", "i >= 1, i == i.rounded()"),
    ("M6 geçen sürede üst sınır yok (Int tuzağı)", K11, "min((simdiMs - girisMs) / 1000, azamiSure)", "(simdiMs - girisMs) / 1000"),
    ("M7 dev hedef sınırsız", K11, "static let azamiSatir = 100", "static let azamiSatir = 1_000_000"),
    # ── biçim · rol ──
    ("M8 TP/SL rolü tek renk", K11, "SKDefterSunum.seviyeRolu(cikis: r).map { Hucre(metin: r, rol: rol($0)) }",
     "SKDefterSunum.seviyeRolu(cikis: r).map { _ in Hucre(metin: r, rol: .amber) }"),
    ("M9 Ü÷R bir hane", K11, "SKSayi.yuzdeIsaretsiz(f * 100, dil: dil, hane: 0)", "SKSayi.yuzdeIsaretsiz(f * 100, dil: dil, hane: 1)"),
    ("M10 STOP üç hane", K11, "SKSayi.yuzdeIsaretsiz($0, dil: dil, hane: 2) }", "SKSayi.yuzdeIsaretsiz($0, dil: dil, hane: 3) }"),
    ("M11 oynanmayan mum «—» değil", K11, "guard let f, let n, n > 0 else { return bos }", "guard let n else { return bos }\n        let f = f ?? 0"),
    ("M12 ücret zarar rolünü yitirir", K11, 'ucret: oynandi ? para(sayi(k["ucretP1x"]).map { -$0 }, dil) : bos,',
     'ucret: oynandi ? (sayi(k["ucretP1x"]).map { Hucre(metin: SKSanalDolar.pnl(-SKTrainPara.dolar(ortalama: $0), dil: dil), rol: .metin) } ?? bos) : bos,'),
    ("M13 rozet ayracı", K11, 'tam(x, dil) + " / " + tam(Double($0), dil)', 'tam(x, dil) + "/" + tam(Double($0), dil)'),
    ("M14 «n rounds left» tekil sayıyla", K11, '[tam(kalan, dil)], Int(kalan))', '[tam(kalan, dil)], 1)'),
    ("M15 VOID 0 iken dipnot", K11, "if let v = void, v > 0 {", "if let v = void, v >= 0 {"),
    ("M16 bekleme sayacı hedefi sayar", K11, "tam(Double(bitenTur), dil), h)", "h, h)"),
    ("M17 n = 0 iken karne satırları dolu", K11, "let oynandi = (n ?? 0) > 0", "let oynandi = true"),
    ("M18 açık turun STOP'u uydurulur", K11, "            bos,\n            hucre(a.ucretOrani, .vurgu)", "            Hucre(metin: \"0%\", rol: .metin),\n            hucre(a.ucretOrani, .vurgu)"),
    # ── aritmetik (KARAR 61) ──
    ("M19 istisna dışı işlem", K11, 'tam($0, dil) + " / " + tam(n ?? 0, dil)', 'tam($0, dil) + " / " + tam((n ?? 0) - 0, dil)'),
    ("M20 K5 gerekçesi silinir", K11, "HESAP İSTİSNASI (gerekçeli, `sk_p11_karne_guard` K5)", "Kalan"),
    # ── kablo ──
    ("M21 SKKarne açık turun sırasını okur", KA, "let g = t.gorunurDurum ?? [:]", "let g = t.gorunurDurum ?? [:]; _ = t.sira"),
    ("M22 varMi P11'i taşımaz", KK, '"P10", "P11", ', '"P10", '),
    ("M23 karne açık turu almaz", KK, "bitenTur: bitenTur, acik: p11Acik,", "bitenTur: bitenTur, acik: nil,"),
    # ── kart `mumSecimi` (§4 S5 · K8) ──
    ("M24 kart iki kez aynı mum", KART, "mumEtiketi(m.araliklar.first), mumEtiketi(m.araliklar.dropFirst().first), m.tur)",
     "mumEtiketi(m.araliklar.first), mumEtiketi(m.araliklar.first), m.tur)"),
    ("M25 K8 tanınmayan aralık ham basılır", KART, 'default: return "—"', 'default: return aralik ?? "—"'),
    ("M26 kart «10 × 15M»", KART, 'return AppLocale.plural("sk.train.kart.mumSecimi",', 'return "\\(m.tur) × 15M" + AppLocale.plural("sk.train.kart.mumSecimi",'),
    # ── fikstür · sözlük ──
    ("M27 375 fikstürü elle değişir", FX, "enum SKP11GenislikFiksturu {", "enum SKP11GenislikFiksturu { // elle"),
    ("M28 EN ayna Server'dan ayrışır", EN, '"sk.train.p11.tpIsabeti" = "TP HITS";', '"sk.train.p11.tpIsabeti" = "TP HIT";'),
    ("M29 TR anahtar yok", TR, '"sk.train.p11.tpIsabeti" = "TP İSABETİ";\n', ""),
    ("M30 iOS'ta doğan anahtar (A4)", K11, 'AppLocale.t("sk.train.p11.tpIsabeti", value: "TP HITS")', 'AppLocale.t("sk.train.p11.tpIsabet", value: "TP HITS")'),
    ("X198-a ücret rengi ham işaretten («$0.00» zarar)", K11, 'ucret: oynandi ? para(sayi(k["ucretP1x"]).map { -$0 }, dil) : bos,',
     'ucret: oynandi ? (sayi(k["ucretP1x"]).map { Hucre(metin: SKSanalDolar.pnl(-SKTrainPara.dolar(ortalama: $0), dil: dil), rol: $0 > 0 ? .zarar : .metin) } ?? bos) : bos,'),
    ("X198-b para rolü ham işaretten (yön geçidi yok)", K11, "return Hucre(metin: SKSanalDolar.pnl(usd, dil: dil), rol: rol(SKDefterSunum.yonRolu(usd)))",
     "return Hucre(metin: SKSanalDolar.pnl(usd, dil: dil), rol: usd < 0 ? .zarar : (usd > 0 ? .veri : .soluk))"),
]


def kos(td: Path) -> int:
    env = {**os.environ, "SK_TRAIN_KOK": str(td)}
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env).returncode


def main() -> int:
    kotu = 0
    with tempfile.TemporaryDirectory() as t:
        td = Path(t)
        kopya(td)
        r = kos(td)
        print(f"{'✅' if r == 0 else '🔴'} kontrol (bozulmamış kopya) → çıkış {r}")
        kotu += r != 0
        for ad, dosya, eski, yeni in MUTANTLAR:
            p = td / dosya
            asil = p.read_text(encoding="utf-8")
            if asil.count(eski) != 1:
                print(f"🔴 {ad}: ÇAPA {asil.count(eski)} (1 olmalı)")
                kotu += 1
                continue
            try:
                p.write_text(asil.replace(eski, yeni, 1), encoding="utf-8")
                r = kos(td)
            finally:
                p.write_text(asil, encoding="utf-8")
            print(f"{'✅' if r == 1 else '🔴'} {ad} → çıkış {r}")
            kotu += r != 1
    print(f"{'✅' if kotu == 0 else '🔴'} MUTASYON {len(MUTANTLAR) + 1 - kotu}/{len(MUTANTLAR) + 1}")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(main())
