#!/usr/bin/env python3
"""soz_395_guard MUTASYON SINAVI — her bilinçli bozma 🔴, kontroller ✅; dosyalar bayt bayt geri yazılır."""
from __future__ import annotations
import pathlib
import subprocess
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
NOBET = KOK / "tools" / "i18n" / "soz_395_guard.py"
LOC = KOK / "CryptoHighway" / "Localization"
TR = LOC / "tr.lproj" / "Localizable.strings"
EN = LOC / "en.lproj" / "Localizable.strings"
LFK = LOC / "tr.lproj" / "SKLfk.strings"
BARE = LOC / "tr.lproj" / "BareChain.strings"
SEFER = LOC / "tr.lproj" / "Sefer.strings"
SEFER_BEK = KOK / "ContentPacks" / "sefer" / "Sefer.tr.strings.pending"
SEFER_JSON = KOK / "ContentPacks" / "sefer" / "sefer-icerik.json"
ANTE_BEK = KOK / "ContentPacks" / "anteroom" / "Anteroom.tr.strings.pending"
BILGI_CH = KOK / "CryptoHighway" / "SK" / "Bilgi" / "icerik-tr" / "ch.icerik.tr.json"
EQUIP = KOK / "CryptoHighway" / "Components" / "LFAGame" / "LFAItemEquipSection.swift"
DEFTER = KOK / "tools" / "i18n" / "soz395_onaysiz_tr.txt"
ONAYLI = KOK / "tools" / "i18n" / "soz395_onayli.txt"
FP2_ONAYLI = "CryptoHighway/Localization/tr.lproj/Localizable.strings\tsubs.basic.fp2\n"
FP2_DEFTER = "CryptoHighway/Localization/tr.lproj/Localizable.strings\tsubs.basic.fp2\tReforge'a hazır 1 taban teçhizat\n"
DEFTER_SON = "defter boş. soz_395_guard S5 ters kural.\n"
B1 = "3x Boost Scroll (teçhizatta her biri +%5, klavyede %100 başarı)"

# (ad, dosya, eski, yeni, beklenen: True = kırmızı)
MUTASYON = [
    ("M1 Copy satırı yalnız CH kuralına döner (S1+S2)", TR,
     "Copy Scroll feda eşyasının yerine geçer: klavyede ve Quantum Reforge Master'ında her adımda; teçhizatta",
     "Copy Scroll feda eşyasının yerine geçer: teçhizatta", True),
    ("M2 EN Boost satırına bozuk «(x +25%)» döner (S1+S2)", EN,
     "(max +25%); on keyboards", "(x +25%); on keyboards", True),
    ("M3 çapasız satıra «DONANIM» (yalnız S3)", TR,
     '"equip.slots.title" = "TEÇHİZAT YUVALARI";', '"equip.slots.title" = "DONANIM YUVALARI";', True),
    ("M4 çapasız satıra «kuşam» (yalnız S3)", TR,
     '"equip.slots.title" = "TEÇHİZAT YUVALARI";', '"equip.slots.title" = "KUŞAM YUVALARI";', True),
    ("M5 ⓘ aynada «Kuşanım» geri döner (yalnız S3 ⓘ)", BILGI_CH,
     '"baslik": "Teçhizat",', '"baslik": "Kuşanım",', True),
    ("M6 EN'i Equipment diyen çapasız satıra «kurulum» (yalnız S3 rol)", BARE,
     '"barechain.note.lore" = "Kuşandığın her şey', '"barechain.note.lore" = "Kurulumun', True),
    ("K1 kontrol: rol dışı satırda «kurulum» (EN'de equipment yok) → yeşil", TR,
     '"subs.basic.fp1" = "1.500 Gold";', '"subs.basic.fp1" = "1.500 Gold kurulumu";', False),
    ("M7 «Her upgrade» geri döner (S1+S3+ikiz)", TR,
     'gameplay alone." = "Abonelikler aylık teçhizat + scroll verir — seni hızlandırır, içeriği asla kilitlemez. Her yükseltmeye yalnız oynayarak da ulaşılır.";',
     'gameplay alone." = "Abonelikler aylık teçhizat + scroll verir — seni hızlandırır, içeriği asla kilitlemez. Her upgrade sadece oynayarak ulaşılabilir.";',
     True),
    ("M8 ikiz kayar, EN-anahtarlı satır kalır (yalnız S1 ikiz)", TR,
     '"subs.upgrade.body" = "Abonelikler aylık Gold', '"subs.upgrade.body" = "Abonelikler her ay Gold', True),
    ("M9 EQUIPMENT başlığı verbatim'e döner (S4)", EQUIP,
     'Text("EQUIPMENT")', 'Text(verbatim: "EQUIPMENT")', True),
    ("M10 EQUIPMENT anahtarının TR'si kayar (S4)", TR,
     '"EQUIPMENT" = "TEÇHİZAT";', '"EQUIPMENT" = "EQUIPMENT";', True),
    ("M11 LFK başlığı «DONANIM»a döner (S1+S3)", LFK, '"TEÇHİZAT · GÜÇLER', '"DONANIM · GÜÇLER', True),
    ("M12 Sefer bekleyen a11y «kurulum»a döner (S1+S3)", SEFER_BEK,
     "Dönene kadar teçhizatından çıkar.", "Dönene kadar kurulumundan çıkar.", True),
    ("M13 Sefer tek kaynak JSON eski bayta döner (S1b)", SEFER_JSON,
     "Dönene kadar teçhizatından çıkar.", "Dönene kadar kurulumundan çıkar.", True),
    ("M14 Anteroom kesik satırı «Kurulumun»a döner (S1+S3)", ANTE_BEK,
     '"Teçhizatın bu kesiğe uyuyor."', '"Kurulumun bu kesiğe uyuyor."', True),
    ("M15 Server aynası «parça»ya döner (S1c; Blok 407)", SEFER,
     "Satın alınmış teçhizat sefere girmez.", "Satın alınmış parça sefere girmez.", True),
    ("M15b bekleyen Server aynası «parça»ya döner (S1c)", SEFER_BEK,
     "Satın alınmış teçhizat sefere girmez.", "Satın alınmış parça sefere girmez.", True),
    # Onay 88 (14 ONAY · 2 DÜZELT) → onaylı defter + ters kural
    ("M16 onaylı satır onaysız deftere döner (S5 ters kural)", DEFTER, DEFTER_SON, DEFTER_SON + FP2_DEFTER, True),
    ("M17 onaylı defterden satır düşer (S5)", ONAYLI, FP2_ONAYLI, "", True),
    ("M18 B-1 satırı okumadan önceki bayta döner (S1; onay 88 §B)", TR,
     f'"subs.basic.fp3" = "{B1}";', '"subs.basic.fp3" = "3x Boost Scroll (teçhizatta +%5, klavyede %100 başarı)";', True),
]


def kos() -> bool:
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True).returncode != 0


def main() -> int:
    if kos():
        print("🔴 taban kırmızı — mutasyon koşulmaz")
        return 1
    hata, gecen = [], 0
    for ad, dosya, eski, yeni, kirmizi in MUTASYON:
        asil = dosya.read_bytes()
        metin = asil.decode("utf-8")
        if metin.count(eski) != 1:
            hata.append(f"{ad}: çapa {metin.count(eski)} kez (1 olmalı)")
            continue
        try:
            dosya.write_text(metin.replace(eski, yeni), encoding="utf-8")
            sonuc = kos()
        finally:
            dosya.write_bytes(asil)
        if sonuc == kirmizi:
            gecen += 1
            print(f"  ✓ {ad} → {'🔴' if sonuc else '✅'}")
        else:
            hata.append(f"{ad}: beklenen {'🔴' if kirmizi else '✅'}, çıkan {'🔴' if sonuc else '✅'}")
    if kos():
        hata.append("geri alma sonrası nöbet kırmızı")
    if hata:
        print(f"🔴 soz_395 mutasyon {gecen}/{len(MUTASYON)}")
        for h in hata:
            print("   ·", h)
        return 1
    print(f"✅ soz_395 mutasyon {gecen}/{len(MUTASYON)} ({sum(1 for m in MUTASYON if m[4])} kırmızı + "
          f"{sum(1 for m in MUTASYON if not m[4])} kontrol yeşil; geri alma sonrası ✅)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
