#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — I-P09c Train hoşgörü nöbeti (`sk_train_hosgoru_guard`) gerçekten görüyor mu

Her mutant bir kuralı bozar (düşüş · protokol · ham değer · allCases · çizim · kalıp kaydı · yerel istisna); `sk_train_hosgoru_guard`
onunla ölmek zorundadır (çıkış 1). Kaynak ağacın GEÇİCİ kopyası (`sk_train_mutasyon.kopya`) bozulur, nöbet
`SK_TRAIN_KOK=<kopya>` ile koşar. Depoya YAZILMAZ. (Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.)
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
NOBET = KOK / "tools/numbers/sk_train_hosgoru_guard.py"
M = "CryptoHighway/SK/Train/SKTrainModelleri.swift"
TD = "CryptoHighway/SK/Train/SKTurDurumu.swift"
KG = "CryptoHighway/SK/Train/SKKalipGorunumu.swift"

MUTANTLAR = [
    ("H1 düşüş throw olur (DTO düşer)", M, "self = Self(rawValue: ham) ?? Self.bilinmeyen",
     'guard let d = Self(rawValue: ham) else { throw DecodingError.dataCorruptedError(in: try decoder.singleValueContainer(), debugDescription: ham) }\n        self = d'),
    ("H2 tur durumu protokolsüz", M, "enum SKTrainTurDurumu: String, Codable, SKHosgoruluSayim {", "enum SKTrainTurDurumu: String, Codable, Hashable {"),
    ("H3 yeni ağ sayımı protokolsüz doğar", M, "// MARK: - Zarf", "enum SKTrainYeniSayim: String, Codable { case a }\n\n// MARK: - Zarf"),
    ("H4 SURESI_DOLDU ham değeri sapar", M, '    case suresiDoldu = "SURESI_DOLDU"\n    /// `BIRAKILDI`', '    case suresiDoldu = "EXPIRED"\n    /// `BIRAKILDI`'),
    ("H5 kalıp allCases .bilinmeyen içerir", M, "[.tpSlTur, .sinyalSeferi, .cagri, .bolge, .zamanaYayma, .likidite, .tasfiye, .rejim]",
     "[.tpSlTur, .sinyalSeferi, .cagri, .bolge, .zamanaYayma, .likidite, .tasfiye, .rejim, .bilinmeyen]"),
    ("H6 kilit nedeni allCases yazılmaz", M, "    /// Server'ın nedenleri; `.bilinmeyen` dışarıda.\n    static var allCases: [SKTrainRejimKilitNedeni] { [.MAXO, .SPACE, .HAZIR_DEGIL, .TUR_DOLU, .OFFLINE] }\n", ""),
    ("H7 hoşgörülü çözücü silinir (sentezlenen çözücü DTO'yu düşürür)", M,
     "extension SKHosgoruluSayim {\n    init(from decoder: Decoder) throws {\n        let ham = try decoder.singleValueContainer().decode(String.self)\n        self = Self(rawValue: ham) ?? Self.bilinmeyen\n    }\n}\n", ""),
    ("H8 tur süresi doldu sözü uydurulur", TD, 'case .suresiDoldu:      return ("sk.train.durum.suresiDoldu", "—")', 'case .suresiDoldu:      return ("sk.train.durum.suresiDoldu", "EXPIRED")'),
    ("H9 sefer süresi doldu sözü anahtarsız", TD, 'case .suresiDoldu: return AppLocale.t(SKTrainDurumSozu.suresiDoldu, value: "—")', 'case .suresiDoldu: return "EXPIRED"'),
    ("H10 sefer bilinmeyen rengi zarar", TD, "case .bitti, .void, .suresiDoldu, .bilinmeyen: return .rdlSoluk", "case .bitti, .void, .suresiDoldu: return .rdlSoluk\n        case .bilinmeyen: return .rdlZarar"),
    ("H11 tanınmayan kalıp oynanır", KG, "case .bilinmeyen:   SKKalipIskeleti()", "case .bilinmeyen:   SKKalipRejim(baglam: baglam)"),
    ("H12 yerel istisna Server DTO'suna girer", M, "// MARK: - Zarf", "typealias SKTrainYerelRol = SKDefterRol\n\n// MARK: - Zarf"),
    ("H13 anahtar adı sapar", TD, 'static let suresiDoldu = "sk.train.durum.suresiDoldu"', 'static let suresiDoldu = "sk.train.durum.expired"'),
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
