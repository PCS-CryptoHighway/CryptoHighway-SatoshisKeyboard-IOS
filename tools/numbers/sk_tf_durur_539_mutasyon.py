#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — Blok 539 (TF 2013 kabulü D1 · D2 · D5 · G3) nöbetleri gerçekten görüyor mu

Her mutant bir düzeltmeyi bozar ya da ESKİ hâli (70166247) geri getirir; dört nöbetten (`sk_tf_durur_539_guard` ·
`sk_defter_sunum_534_guard` · `sk_train_rol_535a_guard` · `sk_train_guard`) EN AZ BİRİyle ölmek zorundadır (çıkış 1).
Kaynak ağacın GEÇİCİ kopyası (`sk_train_mutasyon.kopya`) bozulur, nöbetler `SK_TRAIN_KOK=<kopya>` ile koşar. Depoya
YAZILMAZ. (Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.)
X275 · orkestra b194c933 11-15: süren tur sayılır (AÇIK ya da BEKLİYOR), üst sınır toplam — M14–M19 karara göre çevrildi
(M15 artık ESKİ 539 hâlini geri getirir); M24–M28 P07 karne numarasının şeritle aynı kuraldan gelişini bozar.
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
NOBETLER = [KOK / "tools/numbers" / n for n in ("sk_tf_durur_539_guard.py", "sk_defter_sunum_534_guard.py",
                                                  "sk_train_rol_535a_guard.py", "sk_train_guard.py")]
T = "CryptoHighway/SK/Train/"
SAF, GOR, SUN, DEF = T + "SKTrainRolSunum.swift", T + "SKTrainRolGorunumu.swift", T + "SKDefterSunum.swift", T + "SKDefter.swift"
SER, SIN, TPS = T + "SKTurDurumu.swift", T + "Kalip/SKKalipSinyal.swift", T + "Kalip/SKKalipTpSlTur.swift"
P07K = T + "SKP07Karnesi.swift"
HEX = "CryptoHighway/SK/Terminal/SKTerminalDurumu.swift"

MUTANTLAR = [
    # ── D1 · defter TP rolü ──
    ("M1 P01 TP sütunu vurgu (eski)", SUN, "SKDefterParca(metin: res, rol: seviyeRolu(cikis: res) ?? .zarar),",
     'SKDefterParca(metin: res, rol: res == "TP" ? .vurgu : .zarar),'),
    ("M2 P01 TP HIT rozeti veri (eski)", SUN, "                          seviyeRolu(cikis: res) ?? .zarar), nil)",
     '                          res == "TP" ? .veri : .zarar), nil)'),
    ("M3 seviyeRolu(cikis:) TP → sl", SUN, 'case "TP": return SKTrainRolSunum.seviyeRolu(.tp)', 'case "TP": return SKTrainRolSunum.seviyeRolu(.sl)'),
    ("M4 seviyeRolu(cikis:) TP elle amber", SUN, 'case "TP": return SKTrainRolSunum.seviyeRolu(.tp)', 'case "TP": return .amber'),
    ("M5 seviyeRolu(cikis:) her şeye amber", SUN, "        default: return nil\n        }\n    }\n\n    /// İşaretli $ yön rolü",
     "        default: return .amber\n        }\n    }\n\n    /// İşaretli $ yön rolü"),
    ("M6 seviye tablosu TP vurgu", SAF, "case .tp: return .amber", "case .tp: return .vurgu"),
    # ── D1 · tek rol iki renk ──
    ("M7 vurgu hex amber (eski)", GOR, "case .vurgu: return SKTemaHex.vurgu", "case .vurgu: return SKTemaHex.amber"),
    ("M8 vurgu rengi amber", GOR, "case .vurgu: return .rdlVurgu", "case .vurgu: return .rdlAmber"),
    ("M9 SKTemaHex.vurgu amber paleti", HEX, "@MainActor static var vurgu: String { hex(TemaYonetici.palet.vurgu) }",
     "@MainActor static var vurgu: String { hex(TemaYonetici.palet.amber) }"),
    ("M10 defterde ikinci renk tablosu", DEF, "/// Defterin bir turu:",
     "extension SKDefterRol {\n    var renk2: Color { self == .vurgu ? .rdlVurgu : .rdlAmber }\n}\n\n/// Defterin bir turu:"),
    # ── G3 · P02 neden + kalıp önizleme ──
    ("M11 P02 neden yalnız işaret (eski)", SUN, "rol: seviyeRolu(cikis: neden) ?? yonRolu(SKTrainPara.dolar(Int(netP1x)))",
     "rol: yonRolu(SKTrainPara.dolar(Int(netP1x)))"),
    ("M12 P02 KÂR AL K/Z rengi (eski G3)", SIN,
     "deger: SKSanalDolar.fiyat(s.tp, dil: AppLocale.paraDili) + \" · \" + Self.pnl(s.hedefNetP1x, dil),\n                             degerRengi: SKTrainRolSunum.renk(.tp))",
     "deger: SKSanalDolar.fiyat(s.tp, dil: AppLocale.paraDili) + \" · \" + Self.pnl(s.hedefNetP1x, dil),\n                             degerRengi: skParaYonRengi(Double(s.hedefNetP1x) / 100))"),
    ("M13 P01/P05 önizleme SL K/Z rengi", TPS,
     "deger: SKSanalDolar.fiyat(p.sl, dil: dil) + \" · \" + Self.pnl(p.stopNetP1x, dil),\n                                         degerRengi: SKTrainRolSunum.renk(.sl))",
     "deger: SKSanalDolar.fiyat(p.sl, dil: dil) + \" · \" + Self.pnl(p.stopNetP1x, dil),\n                                         degerRengi: .rdlZarar)"),
    # ── D2 · sayaç (X275 · orkestra b194c933 11-15: süren tur sayılır, üst sınır toplam) ──
    ("M14 sayaç tur.sira (eski)", SER,
     "let s = SKTrainRolSunum.turSirasi(bitenTur: sefer.bitenTur, sureVar: sefer.turlar.contains { $0.durum == .acik || $0.durum == .bekliyor }, hedefTur: sefer.hedefTur)",
     "let s = tur?.sira ?? sefer.bitenTur"),
    ("M15 sayaç bekleyeni saymaz (eski 539)", SER, "sureVar: sefer.turlar.contains { $0.durum == .acik || $0.durum == .bekliyor }",
     "sureVar: sefer.turlar.contains { $0.durum == .acik }"),
    ("M16 sayaç her tur süren", SER, "sureVar: sefer.turlar.contains { $0.durum == .acik || $0.durum == .bekliyor }",
     "sureVar: !sefer.turlar.isEmpty"),
    ("M17 turSirasi hedefi aşar", SAF, "        return min(n, hedefTur)\n", "        return n\n"),
    ("M18 turSirasi süreni saymaz", SAF, "let n = max(0, bitenTur) + (sureVar ? 1 : 0)", "let n = max(0, bitenTur)"),
    ("M19 turSirasi eksi biten", SAF, "let n = max(0, bitenTur) + (sureVar ? 1 : 0)", "let n = bitenTur + (sureVar ? 1 : 0)"),
    ("M20 P03 dalı da turSirasi", SER, "if let cagri = cagriYeri {", "if let cagri = Optional<SKTrainTurYeri?>.none {"),
    # ── X275 · P07 karnesi numarası şeritle aynı kuraldan (VOID sıra harcamaz) ──
    ("M24 P07 karne tur.sira (eski)", P07K,
     "s, sira: SKTrainRolSunum.karneTurNo(kapananSiralar: sefer.turlar.filter { $0.durum == .kapandi }.map(\\.sira),\n"
     "                                                sira: tur.sira, hedefTur: sefer.hedefTur),\n            sembol:",
     "s, sira: tur.sira,\n            sembol:"),
    ("M25 P07 karne VOID'i sayar", P07K, "kapananSiralar: sefer.turlar.filter { $0.durum == .kapandi }.map(\\.sira)",
     "kapananSiralar: sefer.turlar.map(\\.sira)"),
    ("M26 karneTurNo sonraki turları da sayar", SAF, "kapananSiralar.filter { $0 <= sira }.count", "kapananSiralar.count"),
    ("M27 karneTurNo süren sayar", SAF, "sureVar: false, hedefTur: hedefTur)", "sureVar: true, hedefTur: hedefTur)"),
    ("M28 karneTurNo hedefsiz", SAF, "sureVar: false, hedefTur: hedefTur)", "sureVar: false, hedefTur: nil)"),
    # ── D5 · kesme satırı ──
    ("M21 çipler etiketle tek satır (eski)", SIN,
     "                if t.kesmeSecenekleri.isEmpty, t.kesme == \"close\" {\n                    SKRozet(metin: kapanis)\n                }\n",
     "                if t.kesmeSecenekleri.isEmpty, t.kesme == \"close\" {\n                    SKRozet(metin: kapanis)\n                } else {\n"
     "                    kesmeCipleri(t, secili: secili, kapanis: kapanis, dil: dil)\n                }\n"),
    ("M22 ızgara 4 sütun", SIN, "alignment: .leading), count: 2),", "alignment: .leading), count: 4),"),
    ("M23 ViewThatFits yok (yalnız satır)", SIN, "ViewThatFits(in: .horizontal) {", "Group {"),
]


def kos(td: Path) -> int:
    env = {**os.environ, "SK_TRAIN_KOK": str(td)}
    sonuc = 0
    for n in NOBETLER:
        r = subprocess.run([sys.executable, str(n)], capture_output=True, text=True, env=env).returncode
        if r == 1:
            return 1
        sonuc = max(sonuc, r)
    return sonuc


def main() -> int:
    kotu = 0
    with tempfile.TemporaryDirectory() as t:
        td = Path(t)
        kopya(td)
        for rel in ("NewComponents/Crypto/ProActionPanel.swift",):
            (td / "CryptoHighway" / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(KOK / "CryptoHighway" / rel, td / "CryptoHighway" / rel)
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
