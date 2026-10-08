#!/usr/bin/env python3
"""MUTASYON — `ritual_dili_guard`: kapı adı yeniden İngilizce literale dönünce KIRMIZI mı?
M1 · `ThresholdEyebrow` yeniden `Text(gate.rawValue)` çizer → kırmızı (R2)
M2 · bir vakanın anahtarı literal değil, hesaplanır → kırmızı (R1)
M3 · TR `auth.gate.handle` EN değere döner → kırmızı (R3)
M4 · TR marka adına kesme işaretsiz ek ("HIGHWAYE KATIL") → kırmızı (R4)
M5 · TR şifre kapısı "ANAHTAR YALNIZ SENİN" → kırmızı (R4, K3)
M6 · "[K] EN kalır" notu geri gelir → kırmızı (R5)
M7 · VAKUM: bir vaka silinir → kırmızı (yeşil kalamaz)
Sonda dosyalar birebir geri yüklenir ve nöbet yeşil olmalı.
Bu dosya nöbet DEĞİLDİR: kaynak YAZAR (koşucunun keşif kuyruğu bilerek yok).
"""
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
G = KOK / "tools/i18n/ritual_dili_guard.py"
UYG = KOK / "CryptoHighway"
B = UYG / "View/Auth/ThresholdBackdrop.swift"
TR = UYG / "Localization/tr.lproj/Localizable.strings"

CAPALAR = {
    B: ["Text(gate.metin)", 'case .proof:   return "auth.gate.proof"', "Dil: KARAR 71 (yukarıdaki not).",
        '    case open    = "THE ROAD IS OPEN"            // ResetPasswordSuccess\n'],
    TR: ['"auth.gate.handle" = "SÖYLEYECEKLERİ AD";', '"auth.create.join" = "HIGHWAY\'E KATIL";',
         '"auth.gate.key" = "ŞİFRE YALNIZ SENİN";'],
}


def kos() -> int:
    return subprocess.run([sys.executable, str(G)], capture_output=True).returncode


def main() -> int:
    asil = {p: p.read_text(encoding="utf-8") for p in CAPALAR}
    for p, parcalar in CAPALAR.items():
        for parca in parcalar:
            if parca not in asil[p]:
                print(f"🔴 ÇAPA YOK ({p.name}): {parca[:50]!r} — kaynak değişti, sınav güncellenmeli")
                return 1
    sonuc = []

    def dene(ad: str, p: Path, eski: str, yeni: str) -> None:
        p.write_text(asil[p].replace(eski, yeni, 1), encoding="utf-8")
        sonuc.append((ad, kos() == 1))
        p.write_text(asil[p], encoding="utf-8")

    try:
        dene("M1 eyebrow rawValue çiziyor", B, "Text(gate.metin)", "Text(gate.rawValue)")
        dene("M2 anahtar hesaplanır oldu", B, 'case .proof:   return "auth.gate.proof"', 'case .proof:   return "auth.gate." + String(describing: self)')
        dene("M3 TR handle EN'e döndü", TR, '"auth.gate.handle" = "SÖYLEYECEKLERİ AD";', '"auth.gate.handle" = "THE NAME THEY WILL SAY";')
        dene("M4 marka adına kesmesiz ek", TR, '"auth.create.join" = "HIGHWAY\'E KATIL";', '"auth.create.join" = "HIGHWAYE KATIL";')
        dene("M5 şifre için 'anahtar'", TR, '"auth.gate.key" = "ŞİFRE YALNIZ SENİN";', '"auth.gate.key" = "ANAHTAR YALNIZ SENİN";')
        dene("M6 [K] notu geri geldi", B, "Dil: KARAR 71 (yukarıdaki not).", "[K] EN kalır (K3: kanonik doktrin dili).")
        dene("M7 VAKUM vaka silindi", B, '    case open    = "THE ROAD IS OPEN"            // ResetPasswordSuccess\n', "")
    finally:
        for p, metin in asil.items():
            p.write_text(metin, encoding="utf-8")
    sonuc.append(("geri yüklendi → yeşil", kos() == 0))
    for ad, ok in sonuc:
        print(("✅ " if ok else "🔴 ") + ad)
    return 0 if all(ok for _, ok in sonuc) else 1


if __name__ == "__main__":
    raise SystemExit(main())
