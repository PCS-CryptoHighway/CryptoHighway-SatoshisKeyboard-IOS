#!/usr/bin/env python3
"""
MUTASYON SINAVI — uyanis_sonuc_alan_guard.py (iOS Blok 302, onay 29 E-1, 2026-10-15)

Her mutasyon KENDİ yasasını kırmalıdır; kaynak her mutasyondan sonra baytı
baytına geri konur (SHA). Yeşil kalması gerekenler (`yasa=None`) nöbetin
yoruma takılmadığını ölçer. Sunucu kökü ortamdan (`SK_SUNUCU_WORKTREE`).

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
NOBET = Path(__file__).with_name("uyanis_sonuc_alan_guard.py")
UY_EN = UYG / "Localization" / "en.lproj" / "SKUyanis.strings"
UY_TR = UYG / "Localization" / "tr.lproj" / "SKUyanis.strings"
METIN = UYG / "SK" / "Uyanis" / "SKUyanisMetin.swift"
STRIKE = UYG / "SK" / "Uyanis" / "SKUyanisStrikeSahnesi.swift"

YOK_DAL = ('''                return String(format: SKUyanisMetin.t("uyanis.sonuc.alan.yok"),
                              SKStrikeSaatBicimi.metin(SKStrikeSaatBicimi.pencereSaat, dil: AppLocale.paraDili))''')

MUTASYONLAR = [
    ("M1 alan-yok dalı kaybeden sözüne döner (E-1 geri)", "S1", STRIKE,
     YOK_DAL, '                return SKUyanisMetin.t("uyanis.sonuc.sanal")'),
    ("M2 alan-yok dalı ilk-sensin sözünü basar", "S1", STRIKE,
     'SKUyanisMetin.t("uyanis.sonuc.alan.yok"),', 'SKUyanisMetin.t("uyanis.sonuc.alan.bos"),'),
    ("M3 alan-yok saati sabit literal", "S1", STRIKE,
     "SKStrikeSaatBicimi.metin(SKStrikeSaatBicimi.pencereSaat, dil", "SKStrikeSaatBicimi.metin(24, dil"),
    ("M4 kaybeden dalı da alan-yok sözünü basar", "S2", STRIKE,
     'SKUyanisMetin.t(duz ? "uyanis.sonuc.duz" : "uyanis.sonuc.sanal")',
     'SKUyanisMetin.t(duz ? "uyanis.sonuc.duz" : "uyanis.sonuc.alan.yok")'),
    ("M5 ilk-sensin dalı sunucu penceresini bırakır", "S2", STRIKE,
     '"uyanis.sonuc.alan.bos"), SKStrikeSaatBicimi.metin(f.windowHours',
     '"uyanis.sonuc.alan.bos"), SKStrikeSaatBicimi.metin(SKStrikeSaatBicimi.pencereSaat'),
    ("M6 TR eski «vuruşlar» sözü döner (onay 3 W33)", "S3", UY_TR,
     "diğer oyuncuların strike'ları oyun", "diğer vuruşlar oyun"),
    ("M7 EN web metninden kayar", "S3", UY_EN,
     "No ranking for the last %@ h yet:", "No ranking for the last %@ hours yet:"),
    ("M8 enYedek satırı düşer", "S3", METIN,
     '        "uyanis.sonuc.alan.yok": "No ranking for the last %@ h yet: other strikers come from the game server.",\n', ""),
    ("M9 TR satırı tablodan düşer", "S3", UY_TR,
     "\"uyanis.sonuc.alan.yok\" = ", "\"uyanis.sonuc.alan.yok.eski\" = "),
    ("M10 pencere Server aynasından kayar", "S4", STRIKE,
     "static let pencereSaat: Double = 24", "static let pencereSaat: Double = 12"),
    ("M11 pencere sabiti kalkar", "S4", STRIKE,
     "static let pencereSaat: Double = 24", "static var pencereSaatEski: Double { 24 }\n    static var pencereSaat: Double { pencereSaatEski }"),
    ("M12 alan-yok rengi kazanan rengine döner", "S5", STRIKE,
     ".foregroundStyle(alanYok ? Color.rdlSoluk : (won ? Color.rdlMetin : Color.rdlVurgu))",
     ".foregroundStyle(won ? Color.rdlMetin : Color.rdlVurgu)"),
    ("M13 alanYok yüklemi kaybedeni de kapsar", "S5", STRIKE,
     "let alanYok = won && sonuc.field == nil", "let alanYok = sonuc.field == nil"),
    ("K1 yorumdaki eski kaybeden sözü sayılmaz (yeşil kalmalı)", None, STRIKE,
     "            guard let f = sonuc.field else {\n",
     '            // eski: guard let f = sonuc.field else { return SKUyanisMetin.t("uyanis.sonuc.sanal") }\n            guard let f = sonuc.field else {\n'),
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
