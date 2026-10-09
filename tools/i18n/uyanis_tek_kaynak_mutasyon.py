#!/usr/bin/env python3
"""
MUTASYON SINAVI — uyanis_tek_kaynak_guard.py (iOS Blok 143, KARAR 88, 2026-10-09)

Her mutasyon KENDİ yasasını kırmalıdır; kaynak her mutasyondan sonra baytı
baytına geri konur (SHA). Yeşil kalması gerekenler (`yasa=None`) nöbetin
yoruma takılmadığını ölçer.

⚠ Nöbet DEĞİLDİR (kaynağı yazar); keşif deseni bilerek taşınmaz.
⚠ Koşarken aynı ağaçta düzenleme ya da derleme yapma: mutant okunur.
"""
from __future__ import annotations

import hashlib
import os
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
NOBET = Path(__file__).with_name("uyanis_tek_kaynak_guard.py")
UY_EN = UYG / "Localization" / "en.lproj" / "SKUyanis.strings"
UY_TR = UYG / "Localization" / "tr.lproj" / "SKUyanis.strings"
METIN = UYG / "SK" / "Uyanis" / "SKUyanisMetin.swift"
ARCADE = UYG / "SK" / "Uyanis" / "SKUyanisArcadeSahnesi.swift"
STRIKE = UYG / "SK" / "Uyanis" / "SKUyanisStrikeSahnesi.swift"
SD_EN = UYG / "Localization" / "en.lproj" / "SKUyanis.stringsdict"

MUTASYONLAR = [
    ("M1 uyanış cümlesi tabloya geri döner", "U1", UY_EN,
     '"uyanis.tablo.sen" = "YOU";', '"uyanis.tablo.sen" = "YOU";\n"uyanis.arcade.gitti" = "Bitcoin went %@.";'),
    ("M2 yedek sözlüğe uyanış yön sözü döner", "U1", METIN,
     '"uyanis.tablo.sen": "YOU",', '"uyanis.tablo.sen": "YOU",\n        "uyanis.arcade.up": "Up",'),
    ("M3 sonuç cümlesi katalog yerine uyanış anahtarını okur", "U1", ARCADE,
     ': AppLocale.t("sk.arcade.gitti", value: "Price went %@.")',
     ': SKUyanisMetin.t("uyanis.arcade.gitti")'),
    ("M4 yön sözü katalog etiketinden kopar", "U2", ARCADE,
     "    SKArcadeYon.ad(taraf)\n", '    taraf == SKArcadeTaraf.up.rawValue ? "Up" : "Down"\n'),
    ("M5 küçük taraf cümlesi katalogdan kopar", "U2", ARCADE,
     '? AppLocale.t("sk.arcade.gitti.kucuk", value: "Price went %@ · the smaller side won.")',
     '? AppLocale.t("sk.arcade.gitti", value: "Price went %@.")'),
    ("M6 TR kendi satırı küçük harfe döner", "U3", UY_TR,
     '"uyanis.tablo.sen" = "SEN";', '"uyanis.tablo.sen" = "Sen";'),
    ("M7 EN kendi satırı küçük harfe döner", "U3", UY_EN,
     '"uyanis.tablo.sen" = "YOU";', '"uyanis.tablo.sen" = "You";'),
    ("M8 tablo satırı adı atlar, yedeği doğrudan basar", "U3", STRIKE,
     "Text(verbatim: Self.kendiAdi(SKCuzdanServisi.ortak.durum, kullaniciAdi: authVM.user?.username))",
     'Text(SKUyanisMetin.t("uyanis.tablo.sen"))'),
    ("M9 bağlılık yüklemi düşer (ad hep basılır)", "U3", STRIKE,
     "guard let durum, durum.connected || durum.account.linked, !ad.isEmpty else {",
     "guard durum != nil, !ad.isEmpty else {"),
    ("M10 başlık sunucu penceresini bırakır", "U4", STRIKE,
     'SKUyanisMetin.t("uyanis.tablo.baslik"), SKStrikeSaatBicimi.metin(alan.windowHours',
     'SKUyanisMetin.t("uyanis.tablo.baslik"), SKStrikeSaatBicimi.metin(24'),
    ("M11 TR 'bu dakika' yazılır", "U4", UY_TR,
     '"uyanis.tablo.sen" = "SEN";', '"uyanis.tablo.sen" = "SEN";\n"uyanis.tablo.dakika" = "İLK STRIKE · BU DAKİKA";'),
    ("M12 EN tekil biçim düşer ('1 players live')", "U6", SD_EN,
     "\t\t\t<key>one</key>\n\t\t\t<string>%d player live</string>\n", ""),
    ("M13 canlı sayaç düz biçime döner", "U6", STRIKE,
     'Text(verbatim: SKUyanisMetin.cogul("uyanis.tablo.canli", n))',
     'Text(verbatim: String(format: SKUyanisMetin.t("uyanis.tablo.canli"), "\\(n)"))'),
    ("K1 yorumdaki eski anahtar sayılmaz (yeşil kalmalı)", None, ARCADE,
     "    SKArcadeYon.ad(taraf)\n", '    SKArcadeYon.ad(taraf) // eski: "uyanis.arcade.up"\n'),
]


def sha(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def kos() -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=os.environ.copy())
    return r.returncode, r.stdout


def calis() -> int:
    rc, cikti = kos()
    if rc != 0:
        print("🔴 taban kırmızı — mutasyon anlamsız\n" + cikti)
        return 1
    kotu = 0
    for ad, yasa, yol, eski, yeni in MUTASYONLAR:
        once = sha(yol)
        ham = yol.read_text(encoding="utf-8")
        if ham.count(eski) != 1:
            print(f"⚪ {ad}: çapa bulunamadı ({ham.count(eski)}) — mutasyon kurulamadı")
            kotu += 1
            continue
        try:
            yol.write_text(ham.replace(eski, yeni), encoding="utf-8")
            rc, cikti = kos()
        finally:
            yol.write_text(ham, encoding="utf-8")
        assert sha(yol) == once, f"geri konmadı: {yol}"
        if yasa is None:
            tamam = rc == 0
            print(f"{'✅ yeşil kaldı' if tamam else '🔴 YANLIŞ KIRMIZI'} · {ad}")
        else:
            tamam = rc == 1 and f"· {yasa} " in cikti
            print(f"{'🔴 yakalandı' if tamam else '🟢 KAÇTI'} · {ad} ({yasa})")
        if not tamam:
            print("   " + cikti.strip().replace("\n", "\n   ")[:600])
        kotu += 0 if tamam else 1
    rc, _ = kos()
    if rc != 0:
        print("🔴 son ağaç yeşil değil")
        kotu += 1
    print(f"{len(MUTASYONLAR) - kotu}/{len(MUTASYONLAR)} mutasyon tuttu")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(calis())
