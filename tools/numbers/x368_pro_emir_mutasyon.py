#!/usr/bin/env python3
"""X368 · X369 · X370 · X371 — mutasyon koşusu (2026-11-17) · tools/numbers/x368_pro_emir_guard.py

Nöbetin okuduğu Swift ağacının GEÇİCİ kopyası bozulur; nöbet `SK_X368_KOK=<kopya>` ile koşar ve beklenen yasayla
KIRMIZI olmalı. KONTROL yeşil kalır. Depoya YAZILMAZ. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x368_pro_emir_guard.py"
DEGER = "CryptoHighway/NewComponents/Crypto/CoinValue.swift"
SAYI = "CryptoHighway/SK/Cekirdek/SKSayi.swift"
EMIR = "CryptoHighway/NewComponents/Terminal/LongShortSheet/LongShortSheet.swift"
PNL = "CryptoHighway/View/Main/Activity/PnlAnalysisView.swift"
CIFT = "CryptoHighway/Model/SKCiftDegisim.swift"
SATIR = "CryptoHighway/NewComponents/Sheets/SelectPairSheet.swift"
KART = "CryptoHighway/NewComponents/Terminal/TerminalMerchantsCard.swift"
YENI = "CryptoHighway/Components/CryptoMarket/X368Mutant.swift"

YENI_YUZDE = '''import SwiftUI
struct X368Mutant: View {
    let p: Double?
    var body: some View { Text(p.map { SKSayi.yuzde($0, dil: AppLocale.paraDili) } ?? "—%") }
}
'''
YENI_RENK = '''import SwiftUI
struct X368Mutant: View {
    let pair: PairData
    var body: some View { Text(pair.priceChange24h).foregroundStyle(pair.priceChange24h.contains("-") ? Color.rdlZararCH : Color.rdlKazancCH) }
}
'''

MUTANTLAR = [
    # Y — X368
    ("M1 CoinValue «—%» geri döner (kusur)", DEGER, 'SKSayi.yuzde($0, dil: AppLocale.paraDili) } ?? "—" }', 'SKSayi.yuzde($0, dil: AppLocale.paraDili) } ?? "—%" }', "Y"),
    ("M2 CoinValue TR «%—»", DEGER, 'SKSayi.yuzde($0, dil: AppLocale.paraDili) } ?? "—" }', 'SKSayi.yuzde($0, dil: AppLocale.paraDili) } ?? "%—" }', "Y"),
    ("M3 rozet ikinci biçim yolu", DEGER, "Text(yuzdeMetni)",
     'Text(changePct.map { SKSayi.yuzde($0, dil: AppLocale.paraDili) } ?? "—" + "%")', "Y"),
    ("M4 yuzdeYeri «—» dalı düşer", SAYI, '        if govde == "—" { return govde }\n', "", "Y"),
    ("M5 yuzdeYeri «—» dalı yalnız EN", SAYI, 'if govde == "—" { return govde }', 'if govde == "—" && dil == .en { return govde }', "Y"),
    ("M6 yeni okuyucu «—%» basar", None, None, YENI_YUZDE, "Y"),
    # L — X369
    ("M7 Limit Fiyat tek satır değil (kusur)", EMIR,
     "                .foregroundStyle(isLimitPriceActive ? Color.rdlMetin : Color.rdlSolukIkincil)\n", None, "L"),
    ("M8 Limit Fiyat ölçeksiz", EMIR, "                .lineLimit(1)\n                .minimumScaleFactor(0.5)\n                .padding(.top, normalizeHeight(8))\n\n            Spacer()\n\n            HStack(spacing: normalizeWidth(4)) {",
     "                .lineLimit(1)\n                .padding(.top, normalizeHeight(8))\n\n            Spacer()\n\n            HStack(spacing: normalizeWidth(4)) {", "L"),
    ("M9 «Düzenlemek için dokun» iki satır", EMIR, "                    .foregroundStyle(Color.rdlSoluk)\n                    // X369 (rol kuralı): komşu kutunun «serbest» hapıyla aynı tek satır (TR «Düzenlemek için dokun» bölünüyordu).\n                    .lineLimit(1)\n",
     "                    .foregroundStyle(Color.rdlSoluk)\n", "L"),
    ("M10 ödeme kutusu ölçeği düşer", EMIR, "            .lineLimit(1)\n            .minimumScaleFactor(0.5)\n            .padding(.top, normalizeHeight(8))",
     "            .padding(.top, normalizeHeight(8))", "L"),
    # G — X370
    ("M11 «— GOLD» geri döner (kusur)", PNL, "{ return ZeroLaw.unknownTight }", '{ return ZeroLaw.unknownTight + " GOLD" }', "G"),
    ("M12 bilinmeyen gold 0 GOLD", PNL, "if b.goldValue == 0 && b.value != 0 { return ZeroLaw.unknownTight }", "if false { return ZeroLaw.unknownTight }", "G"),
    # C — X371
    ("M13 hacim kapısı yok (0 değişim bilinen sayılır)", CIFT, "guard let h = Double(hacim), h.isFinite, h > 0,", "guard let h = Double(hacim), h.isFinite, h >= 0,", "C"),
    ("M14 bilinmeyen değişim 0'a düşer", CIFT, "              let d = Double(degisim), d.isFinite else { return nil }\n        return d",
     "              let d = Double(degisim), d.isFinite else { return 0 }\n        return d", "C"),
    ("M15 yön ham işaretten (−0,004 kırmızı)", CIFT, "degisim.map { SKSayi.yuzdeYonu($0, hane: 2) } ?? 0", "degisim.map { $0 < 0 ? -1 : ($0 > 0 ? 1 : 0) } ?? 0", "C"),
    ("M16 bilinen sıfır yeşil", SATIR, "yon < 0 ? Color.rdlZararCH : (yon > 0 ? Color.rdlKazancCH : Color.rdlSoluk)",
     "yon < 0 ? Color.rdlZararCH : Color.rdlKazancCH", "C"),
    ("M17 liste ham değişimi basar (kusur)", SATIR, "SKSayi.yuzde(degisim ?? .nan, dil: AppLocale.paraDili, hane: 2)",
     "SKSayi.yuzde(Double(pair.priceChange24h) ?? .nan, dil: AppLocale.paraDili, hane: 2)", "C"),
    ("M18 kart çipi kapısız", KART, "            let degisim = SKCiftDegisim.bilinen(hacim: pair.volume24h, degisim: pair.priceChange24h)\n",
     "            let degisim = Double(pair.priceChange24h)\n", "C"),
    ("M19 kart çipi bilinen sıfır yeşil", KART, "yon < 0 ? Color.rdlZararCH : (yon > 0 ? Color.rdlKazancCH : Color.rdlSoluk)",
     "yon < 0 ? Color.rdlZararCH : Color.rdlKazancCH", "C"),
    ("M20 fiyatsız çift boş", SATIR, 'Text(pair.lastPrice ?? "—")', 'Text(pair.lastPrice ?? "")', "C"),
    ("M21 yeni okuyucu ham eksi rengi", None, None, YENI_RENK, "C"),
    ("KONTROL yorum satırı", CIFT, "    /// Gösterilecek 24 sa yüzdesi;", "    /// Gösterilecek (kontrol) 24 sa yüzdesi;", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X368_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=900)
    return p.returncode, (p.stdout + p.stderr).strip()


def yalniz_swift(dizin: str, adlar: list[str]) -> list[str]:
    return [a for a in adlar if not os.path.isdir(os.path.join(dizin, a)) and not a.endswith(".swift")]


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x368-mut-") as d:
        kopya = Path(d)
        shutil.copytree(KOK / "CryptoHighway", kopya / "CryptoHighway", ignore=yalniz_swift)
        k, c = kos(kopya)
        print(f"M0 temiz kopya exit={k}  {c.splitlines()[-1][:110] if c else ''}")
        if k != 0:
            print(c)
            return 1
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            if dosya is None:
                p = kopya / YENI
                p.write_text(yeni, encoding="utf-8")
                k, c = kos(kopya)
                p.unlink()
            else:
                p = kopya / dosya
                t = p.read_text(encoding="utf-8")
                if yeni is None:   # M7: büyük sayının sığdırma satırları silinir (ilk 32 pt bloğu: limit kutusu)
                    i = t.find(eski + "                // X369")
                    j = t.find("                .padding(.top, normalizeHeight(8))", i)
                    if i < 0 or j < 0:
                        print(f"🔴 {ad}: çapa yok ({dosya})")
                        continue
                    m = t[:i] + eski + t[j:]
                elif eski not in t:
                    print(f"🔴 {ad}: çapa yok ({dosya})")
                    continue
                else:
                    m = t.replace(eski, yeni, 1)
                p.write_text(m, encoding="utf-8")
                k, c = kos(kopya)
                p.write_text(t, encoding="utf-8")
            son = c.splitlines()[-1][:100] if c else ""
            ok = (k == 0) if beklenen is None else (k != 0 and any(l.strip().startswith(beklenen + " ") for l in c.splitlines()))
            tamam += ok
            print(f"{'✅' if ok else '🔴'} {ad} → exit={k} {('(' + beklenen + ')') if beklenen else '(kontrol)'} {son}")
    print(f"TOPLAM {tamam}/{len(MUTANTLAR)}")
    return 0 if tamam == len(MUTANTLAR) else 1


if __name__ == "__main__":
    raise SystemExit(main())
