#!/usr/bin/env python3
"""X340 SAYI AYRACI UYGULAMA DİLİNDEN — TF 2017 söz doğrulaması Y2 (2026-11-16)

Kanıt: `TF-2017-kanit/son-dogrulama-79c36e7e/RAPOR-SOZ.md` Y2 · kare `soz/tr/s25-cuzdan-kutular`:
Pro › Cüzdan «Eşya» kutusu TR'de «43,222 Eşya» basıyordu; aynı sayı Envanter'de «43.222», aynı
sayfada para «$97,94». Kök: `Wallet.countFormatter` sabit `Locale(identifier: "en_US")`.
Rol: oyuncunun gördüğü tam adet tek biçimleyiciden geçer — `formattedQuantity(_, dil: AppLocale.paraDili)`
(EN «43,222» · TR «43.222»; G21 c83446f5'in aracı).

  A · Ad hoc ayraç: çekirdek biçimleyicilerin dışında (`Extensions&Enums/SymbolFormatting.swift`,
      `Extensions&Enums/TrueScale.swift`, `SK/**` — dilli imzalar `SKSayi`ye devreder, dilsizler
      `deprecated` ve `eski_ch_sayi_guard` E1'de) gruplu sayı ayracını uygulama dilinden koparan
      üç kalıp yoktur:
        A1 `Locale(identifier: "en_US")` / `"en_US_POSIX"` taşıyan `.decimal` biçimleyici (TR'de virgül),
        A2 `locale` atanmamış `.decimal` biçimleyici (cihaz yereli: TR süreç + en_US cihaz → virgül),
        A3 `NumberFormatter.localizedString(…, number: .decimal)` (cihaz yereli).
      `LanguageManager.shared.locale` / `AppLocale.locale` atanan biçimleyici uygulama dilini izler: serbest.
      İzin: YOK (B3, 2026-11-16 — `View/Main/Game/LFAPlayView.swift` ×3 sk-x333 inince kapandı; koç
      havuzu `i18n:[K]` EN kalır, yalnız rakamın ayracı dilden). İzin listesi boş kalır; yeni izin
      yalnız gerekçeyle ve kendiliğinden kapanan (fazlası da eksiği de 🔴).
  Ç · Çivi: onarılan yerler (X340 + B3 LFA ×3) `formattedQuantity(_, dil: AppLocale.paraDili)` çağırır.
  V · Vakum: Swift dosyası ≥ 400, çivi dosyaları okunur.

`SK_X340_KOK=<kök>` ile `CryptoHighway` başka kökten okunur (mutasyon koşusu).
Çıkış: 0 yeşil · 1 ihlal. Mutasyon: `x340_sayi_ayrac_mutasyon.py`.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
CH = Path(os.environ.get("SK_X340_KOK", str(KOK))) / "CryptoHighway"

CEKIRDEK = ("Extensions&Enums/SymbolFormatting.swift", "Extensions&Enums/TrueScale.swift")
IZIN: dict[str, int] = {}   # B3: LFAPlayView ×3 kapandı (sk-x333 indi, e07dcd97)

CIVI = [
    ("View/Main/Profile/ProfileSubViews/Wallet.swift", "let n = formattedQuantity(totalItemCount, dil: AppLocale.paraDili)"),
    ("View/Main/HighwayPassView.swift", "formattedQuantity(n, dil: AppLocale.paraDili)"),
    ("Components/LFAGame/LFAOmegatsuResultHost.swift", "        return formattedQuantity(n, dil: AppLocale.paraDili)\n    }\n\n    /// PEAK APS"),
    ("View/Main/Forge/FullPathCostView.swift", "formattedQuantity(v, dil: AppLocale.paraDili)"),
    ("View/Main/Purchase/PurchaseScreen.swift", "formattedQuantity(gold, dil: AppLocale.paraDili)"),
    ("ViewModel/FounderOfferViewModel.swift", "let goldText = formattedQuantity(pack.gold, dil: AppLocale.paraDili)"),
    ("View/Main/Terminal/TerminalCaravanView.swift", "let peakStr = formattedQuantity(peakCombo, dil: AppLocale.paraDili)"),
    ("View/Main/Terminal/TerminalCaravanView.swift", "let climbStr = formattedQuantity(climb, dil: AppLocale.paraDili)"),
    ("View/Main/Game/LFAPlayView.swift", "let peakStr = formattedQuantity(newPeak, dil: AppLocale.paraDili)"),
    ("View/Main/Game/LFAPlayView.swift", "let prevStr = formattedQuantity(senseiRememberedPeak, dil: AppLocale.paraDili)"),
    ("View/Main/Game/LFAPlayView.swift", "                let peakStr = formattedQuantity(senseiRememberedPeak, dil: AppLocale.paraDili)\n                // i18n:[K]"),
]

DECIMAL = re.compile(r"(\w+)\.numberStyle\s*=\s*\.decimal")
SABIT_EN = re.compile(r'Locale\(identifier:\s*"en_US(_POSIX)?"\)')
LOCALIZED = re.compile(r"NumberFormatter\.localizedString\(")


def kod(satir: str) -> str:
    i = satir.find("//")
    return satir if i < 0 else satir[:i]


def main() -> int:
    hata: list[str] = []

    def yasa(harf: str, kosul: bool, ileti: str) -> None:
        if not kosul:
            hata.append(f"{harf} {ileti}")

    dosyalar = sorted(CH.rglob("*.swift"))
    yasa("V", len(dosyalar) >= 400, f"Swift dosyası {len(dosyalar)} < 400")

    ihlal: dict[str, list[str]] = {}
    taranan_bicim = 0
    for p in dosyalar:
        rel = p.relative_to(CH).as_posix()
        if rel in CEKIRDEK or rel.startswith("SK/"):
            continue
        satirlar = [kod(s) for s in p.read_text(encoding="utf-8", errors="ignore").splitlines()]
        for i, s in enumerate(satirlar):
            if LOCALIZED.search(s) and ".decimal" in " ".join(satirlar[i:i + 3]):
                ihlal.setdefault(rel, []).append(f"{rel}:{i + 1} A3 localizedString")
            m = DECIMAL.search(s)
            if not m:
                continue
            taranan_bicim += 1
            ad = m.group(1)
            # Biçimleyicinin kurulum bloğu: `.decimal` satırının ±8 satırı, aynı değişken adı.
            blok = satirlar[max(0, i - 8): i + 9]
            yer = [b for b in blok if re.search(rf"\b{re.escape(ad)}\.locale\s*=", b)]
            if not yer:
                ihlal.setdefault(rel, []).append(f"{rel}:{i + 1} A2 yerelsiz .decimal")
            elif any(SABIT_EN.search(b) for b in yer):
                ihlal.setdefault(rel, []).append(f"{rel}:{i + 1} A1 sabit en_US")

    for rel, yerler in sorted(ihlal.items()):
        izin = IZIN.get(rel, 0)
        if len(yerler) > izin:
            yasa("A", False, "ayraç uygulama dilinden kopuk: " + ", ".join(yerler))
    for rel, izin in IZIN.items():
        n = len(ihlal.get(rel, []))
        yasa("A", n == izin, f"izin bayat: {rel} izin {izin}, bulunan {n} (kapandıysa izni düşür)")
    yasa("V", taranan_bicim >= 2, f"çekirdek dışı .decimal biçimleyici {taranan_bicim} < 2 (Inventory + HaritaMetin; tarama kör)")

    for rel, civi in CIVI:
        p = CH / rel
        yasa("V", p.exists(), f"çivi dosyası yok: {rel}")
        if p.exists():
            yasa("Ç", civi in p.read_text(encoding="utf-8"), f"{rel}: «{civi}» yok (X340 onarımı geri döndü)")

    if hata:
        print("\n".join(hata))
        print(f"🔴 x340_sayi_ayrac: {len(hata)} ihlal")
        return 1
    print(f"✅ x340_sayi_ayrac: A {len(dosyalar)} Swift, çekirdek dışı {taranan_bicim} .decimal biçimleyici dilden · izin {sum(IZIN.values())} · Ç {len(CIVI)} çivi")
    return 0


if __name__ == "__main__":
    sys.exit(main())
