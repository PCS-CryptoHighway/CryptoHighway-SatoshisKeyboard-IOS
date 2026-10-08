#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
BARBELL KAYNAK NÖBETİ — Barbell durumunun tek sahibi cüzdan (2026-10-08)

═══ NEDEN DOĞDU ══════════════════════════════════════════════════════════════
Kabul turu iOS sk 59799879 (sim SK-m1c, TR + EN): aynı hesapta Signal ekranı
"Piyasa riski kapalı" (anahtar KAPALI), Activity "%10 piyasa riski aktif"
(anahtar AÇIK). İki ekran da aynı `BarbellToggleCard`ı çiziyordu; kart
durumu yerel `@State isBarbellOn = false`a kopyalıyor ve yalnız `.onAppear`da
`userVM.wallet?.strategyMode` okuyordu. Cüzdan o anda `nil` ise kopya
"kapalı" doğuyor ve cüzdan inince GÜNCELLENMİYORDU. Tek doğru kaynak Server
`MemoryCore.strategyMode` (GET /memory-cores); istemcide tek türevi
`UserWallet.isBarbellActive`.

═══ YASALAR ══════════════════════════════════════════════════════════════════
  B1 · YEREL KOPYA YOK — hiçbir View dosyasında Barbell/strateji durumunu
                         tutan `@State`/`@AppStorage` Bool yok; hiçbir yerde
                         `… = userVM.wallet?.strategyMode` / `…isBarbellActive`
                         bir saklanan değişkene ATANMAZ (türetilir, kopyalanmaz).
  B2 · TEK TÜREV       — `strategyMode == "BARBELL"` karşılaştırması yalnız
                         `Model/UserWallet.swift`te (`isBarbellActive`); öteki
                         her yüzey o türevi okur.
  B3 · BİLİNMEYEN≠KAPALI — kart `barbellDurumu: Bool?` =
                         `userVM.wallet.map(\\.isBarbellActive)`; alt metin
                         `barbellDurumu.map { riskOn/riskOff } ?? "—"`;
                         anahtar `get: { barbellDurumu == true }`; cüzdan
                         yokken anahtar yerine `ProgressView`.
  B4 · ONAPPEAR YOK    — kart `.onAppear` ile durum okumaz (anlık fotoğraf
                         yok; SwiftUI cüzdanı kendi yeniden çizer).
  B5 · TEK KART        — Barbell durumunu gösteren her yüzey AYNI kartı
                         (`BarbellToggleCard()`) kullanır; en az 2 çağıran
                         (Signal + Activity/Wallet). Azsa VAKUM.
VAKUM: dosyalar yoksa / çağıran < 2 / Swift ağacı < 100 dosya → YEŞİL DEMEZ (2).
Mutasyon: `python3 tools/numbers/sk_barbell_kaynak_mutasyon.py`.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
KART = UYG / "Components/Signal/BarbellToggleCard.swift"
MODEL = UYG / "Model/UserWallet.swift"
SIGNAL = UYG / "View/Main/Signal/Signal.swift"
WALLET = UYG / "View/Main/Profile/ProfileSubViews/Wallet.swift"

# B1: durum tutan saklanan değişken (ad barbell/strateji/strategy içerir, Bool)
# (`showBarbellInfo` gibi sunum bayrakları DEĞİL: ad, durumun kendisini
#  adlandırıyorsa — isBarbell…, barbellOn/Active/Aktif/Acik/Durum…, strategyMode…)
SAKLANAN = re.compile(
    r"@(?:State|AppStorage[^\n]*?)\s+(?:private\s+)?var\s+"
    r"(?:[Ii]sBarbell\w*|[Bb]arbell(?:On|Active|Enabled|Aktif|Acik|Açık|Durum)\w*|[Ss]trategyMode\w*|[Ss]trateji\w*)"
    r"\s*:\s*Bool",
)
# B1: cüzdandan kopya atama (`x = userVM.wallet?.strategyMode`, `x = wallet.isBarbellActive`)
KOPYA = re.compile(r"\b\w+\s*=\s*(?:userVM\.|self\.)?wallet\??\.(?:strategyMode|isBarbellActive)\b")
# B2: ham dize karşılaştırması
HAM = re.compile(r"strategyMode\s*==\s*\"BARBELL\"")


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return re.sub(r"//[^\n]*", "", t)


def main() -> int:
    for p in (KART, MODEL, SIGNAL, WALLET):
        if not p.is_file():
            print(f"🔴 VAKUM: {p.relative_to(KOK)} yok")
            return 2
    kirmizi: list[str] = []
    taranan = 0
    cagiran = 0
    for p in sorted(UYG.rglob("*.swift")):
        t = yorumsuz(p.read_text(encoding="utf-8"))
        taranan += 1
        rel = p.relative_to(UYG)
        cagiran += len(re.findall(r"\bBarbellToggleCard\(\)", t)) if p != KART else 0
        for m in SAKLANAN.finditer(t):
            kirmizi.append(f"B1 YEREL KOPYA: {rel} `{m.group(0).strip()}` — durum türetilir, saklanmaz")
        for m in KOPYA.finditer(t):
            kirmizi.append(f"B1 YEREL KOPYA: {rel} `{m.group(0).strip()}` — cüzdan değeri bir değişkene kopyalanıyor")
        if p != MODEL and HAM.search(t):
            kirmizi.append(f"B2 TEK TÜREV: {rel} `strategyMode == \"BARBELL\"` — `UserWallet.isBarbellActive` gerekir")

    model = yorumsuz(MODEL.read_text(encoding="utf-8"))
    if not re.search(r"var\s+isBarbellActive\s*:\s*Bool\s*\{\s*strategyMode\s*==\s*\"BARBELL\"\s*\}", model):
        kirmizi.append("B2 TEK TÜREV: `UserWallet.isBarbellActive { strategyMode == \"BARBELL\" }` yok")

    kart = yorumsuz(KART.read_text(encoding="utf-8"))
    if not re.search(r"var\s+barbellDurumu\s*:\s*Bool\?\s*\{\s*userVM\.wallet\.map\(\\\.isBarbellActive\)\s*\}", kart):
        kirmizi.append("B3 BİLİNMEYEN≠KAPALI: kart `barbellDurumu: Bool? { userVM.wallet.map(\\.isBarbellActive) }` tanımlamıyor")
    secim = re.search(
        r"barbellDurumu\.map\s*\{[^}]*\$0\s*\?\s*\"signal\.barbell\.riskOn\"\s*:\s*\"signal\.barbell\.riskOff\"[^}]*\}\s*\?\?\s*\"—\"",
        kart,
    )
    if not secim:
        kirmizi.append("B3 BİLİNMEYEN≠KAPALI: `riskOn/riskOff` seçimi `barbellDurumu.map { … } ?? \"—\"` değil (nil cüzdan kapalı yazılamaz)")
    if len(re.findall(r"signal\.barbell\.riskOff", kart)) != 1:
        kirmizi.append("B3 BİLİNMEYEN≠KAPALI: `riskOff` metni kartta birden çok yerden basılıyor")
    if not re.search(r"get:\s*\{\s*barbellDurumu\s*==\s*true\s*\}", kart):
        kirmizi.append("B3 BİLİNMEYEN≠KAPALI: anahtar `get: { barbellDurumu == true }` değil")
    if not re.search(r"if\s+isUpdating\s*\|\|\s*barbellDurumu\s*==\s*nil\s*\{\s*ProgressView\(\)", kart):
        kirmizi.append("B3 BİLİNMEYEN≠KAPALI: cüzdan yokken anahtar yerine `ProgressView` çizilmiyor")
    if re.search(r"\.onAppear\b", kart):
        kirmizi.append("B4 ONAPPEAR YOK: kart `.onAppear` ile durum okuyor (anlık fotoğraf)")

    if taranan < 100:
        print(f"🔴 VAKUM: {taranan} Swift dosyası — ağaç okunamadı")
        return 2
    if cagiran < 2:
        print(f"🔴 VAKUM (B5 TEK KART): `BarbellToggleCard()` çağıranı {cagiran} < 2 — Signal + Activity ikisi de kartı çizmeli")
        return 2
    if kirmizi:
        for k in kirmizi:
            print(f"🔴 {k}")
        return 1
    print(f"✅ BARBELL KAYNAĞI: durum yalnız cüzdandan türetilir (UserWallet.isBarbellActive) · yerel kopya 0 · "
          f"cüzdan yokken bilinmiyor · tek kart, {cagiran} çağıran ({taranan} dosya)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
