#!/usr/bin/env python3
"""
MUTASYON SINAVI — sk_paket_ad_oran_guard.py (Blok 117, 2026-10-09)

Her mutasyon KENDİ yasasını kırmalıdır; kaynak her mutasyondan sonra baytı
baytına geri konur (SHA). Server ağacına YAZILMAZ. Sunucu kökü
`SK_SUNUCU_WORKTREE` ile (nöbetle aynı).
⚠ Nöbet DEĞİLDİR (kaynağı yazar); keşif deseni bilerek taşınmaz.
"""
from __future__ import annotations

import hashlib
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
SERVIS = UYG / "SK/Paket/SKPaketServisi.swift"
KART = UYG / "SK/Paket/SKPaketKarti.swift"
KOKU = UYG / "SK/Paket/SKPaketlerKoku.swift"
ORAN = UYG / "SK/Paket/SKOranTablosu.swift"
ORS = UYG / "SK/Ors/SKOrsServisi.swift"
EN_LOC = UYG / "Localization/en.lproj/Localizable.strings"
TR_LOC = UYG / "Localization/tr.lproj/Localizable.strings"
TR_PAKET = UYG / "Localization/tr.lproj/SKPaket.strings"
TR_TRIAL_BILGI = UYG / "SK/Bilgi/icerik-tr/trial.icerik.tr.json"
NOBET = Path(__file__).with_name("sk_paket_ad_oran_guard.py")

MUTASYONLAR = [
    ("M1 kart başlığı sunucunun EN name'ine döner", "A1", KART,
     "Text(verbatim: paket.ad)", "Text(verbatim: paket.name)"),
    ("M2 onay penceresi EN ad", "A1", KOKU,
     "var satirlar: [String] = [i.paket.ad]", "var satirlar: [String] = [i.paket.name]"),
    ("M3 sandık başlığı EN ad", "A1", KOKU,
     ': s.istek.paket.ad\n', ': s.istek.paket.name\n'),
    ("M4 scroll ad anahtarı düşer", "A2", SERVIS,
     '        case "scroll": return AppLocale.t("sk.paket.ad.scroll", value: name)\n', ""),
    ("M5 dinamik ad anahtarı", "A2", SERVIS,
     '        case "cosmetic": return AppLocale.t("sk.paket.ad.cosmetic", value: name)\n',
     '        case "cosmetic": return AppLocale.t("sk.paket.ad.\\(id)", value: name)\n'),
    ("M6 bilinmeyen kimlik boş ad", "A2", SERVIS,
     "        default: return name\n", '        default: return ""\n'),
    ("M7 oran satırı EN label", "O1", ORAN,
     "Text(verbatim: satir.etiket(paket: paketId))", "Text(verbatim: satir.label)"),
    ("M8 kart paket kimliğini vermez", "O1", KART,
     "SKOranTablosu(paketId: paket.id, oranlar: paket.odds)", 'SKOranTablosu(paketId: "", oranlar: paket.odds)'),
    ("M9 oran anahtarı paketi atlar", "O2", SERVIS,
     '"sk.paket.oran.\\(paket).\\(id)" }', '"sk.paket.oran.\\(id)" }'),
    ("M9b etiket yedeğe düşer", "O2", SERVIS,
     "AppLocale.t(etiketAnahtari(paket: paket), value: label)", "label"),
    ("M10 TR oran satırı eksik", "D1", TR_LOC,
     '"sk.paket.oran.cosmetic.relic" = "Kalıntı kozmetik";\n', ""),
    ("M11 EN ad Server'dan sapar", "D1", EN_LOC,
     '"sk.paket.ad.scroll" = "Scroll Pack";', '"sk.paket.ad.scroll" = "Scrolls Pack";'),
    ("M12 TR ad EN kalır", "D1", TR_LOC,
     '"sk.paket.ad.cosmetic" = "Kozmetik Paketi";', '"sk.paket.ad.cosmetic" = "Cosmetic Pack";'),
    ("M13 TR hata EN paket adına döner", "D2", TR_LOC,
     "Hediye paketi yalnız kozmetik paketi olabilir.", "Hediye paketi yalnız Cosmetic Pack olabilir."),
    ("M14 başka TR tablosunda EN paket adı", "D2", TR_PAKET,
     '"paket.hediye.etiket" = "HEDİYE";', '"paket.hediye.etiket" = "HEDİYE · Scroll Pack";'),
    ("M15 forge katalog Server'dan sapar (TR)", "F1", TR_LOC,
     '"sk.ors.engel.boostyok" = "Boost Scroll kalmadı. Onsuz vur ya da bir Scroll paketi aç.";',
     '"sk.ors.engel.boostyok" = "Boost Scroll kalmadı — Boost\'u kapat.";'),
    ("M16 forge kod yanlış anahtara", "F1", ORS,
     'case "NO_COPY_SCROLL": return "sk.ors.engel.copyyok"', 'case "NO_COPY_SCROLL": return "sk.ors.engel.genel"'),
    ("M17 sunucu cümlesi atlanır", "F1", ORS,
     "sunucu?.metin ?? AppLocale.t(anahtar(kod))", "AppLocale.t(anahtar(kod))"),
    # iOS Blok 137 (Server 128, KARAR 57 d): TRIAL / LEGEND_LOST yedek kataloğu.
    ("M18 TR trial eski söze döner (edilmez)", "F1", TR_LOC,
     '"sk.ors.engel.trial" = "Deneme klavyeleri reforge edilemez.";',
     '"sk.ors.engel.trial" = "Deneme klavyeleri reforge edilmez.";'),
    ("M19 TR kayıp eşya yeniden Keyboard", "F1", TR_LOC,
     "Kaybedilen klavye reforge edilemez.", "Kaybedilen Keyboard reforge edilemez."),
    ("M20 TRIAL kodu genel satıra", "F1", ORS,
     'case "TRIAL": return "sk.ors.engel.trial"', 'case "TRIAL": return "sk.ors.engel.genel"'),
    ("M21 EN kayıp kesme dışında sapar", "F1", EN_LOC,
     "A lost keyboard can't be reforged.", "A lost keyboard cannot be reforged."),
    # iOS Blok 165 (Server 146 Not-3): `EN_KESME` istisnası silindi — tipografik
    # kesme artık hiçbir kodda örtülmez.
    ("M22 EN trial tipografik kesmeye döner (istisna yok)", "F1", EN_LOC,
     '"sk.ors.engel.trial" = "Trial keyboards can\'t be reforged.";',
     '"sk.ors.engel.trial" = "Trial keyboards can\u2019t be reforged.";'),
    ("M23 EN kayıp tipografik kesmeye döner (istisna yok)", "F1", EN_LOC,
     "A lost keyboard can't be reforged.", "A lost keyboard can\u2019t be reforged."),
    # F2 tek söz (Server 146 SOR-3 aynası).
    ("M24 TR seçici deneme rozeti eski söze döner (edilmez)", "F2", TR_LOC,
     '"sk.ors.secici.trial" = "Deneme · reforge edilemez";',
     '"sk.ors.secici.trial" = "Deneme · reforge edilmez";'),
    ("M25 TR kayıp rozeti başka söz", "F2", TR_LOC,
     '"sk.ors.secici.kayipnosuz" = "Kaybedildi · reforge edilemez";',
     '"sk.ors.secici.kayipnosuz" = "Kaybedildi · reforge yok";'),
    ("M26 EN seçici rozeti tipografik kesme", "F2", EN_LOC,
     '"sk.ors.secici.trial" = "Trial · can\'t be reforged";',
     '"sk.ors.secici.trial" = "Trial · can\u2019t be reforged";'),
    ("M27 TR ⓘ deneme sayfası edilmez", "F2", TR_TRIAL_BILGI,
     "Takas edilemez, reforge edilemez.", "Takas edilemez, reforge edilmez."),
    ("M28 TR CH hata satırı başka söz", "F2", TR_LOC,
     '"forge.err.notRefinable" = "Bu eşya reforge edilemez.";',
     '"forge.err.notRefinable" = "Bu eşya işlenemez.";'),
]

# Kontrol — yasa dışı değil, nöbet YEŞİL kalmalı (yanlış pozitif sınavı).
KONTROLLER = [
    ("K1 TR'de reforge dışı \"edilmez\" serbest", TR_TRIAL_BILGI,
     "Takas edilemez, reforge edilemez.", "Takas edilmez, reforge edilemez."),
    ("K2 EN olumlu \"be reforged\" TR sözü serbest", EN_LOC,
     '"forge.primal.max.body" = "The ladder ends here. This item cannot be reforged further.";',
     '"forge.primal.max.body" = "The ladder ends here. This item has been reforged to the top.";'),
]


def sha(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def kos() -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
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
        tamam = rc != 0 and f"🔴 {yasa} " in cikti
        print(f"{'🔴 yakalandı' if tamam else '🟢 KAÇTI'} · {ad} ({yasa})")
        kotu += 0 if tamam else 1
    for ad, yol, eski, yeni in KONTROLLER:
        once = sha(yol)
        ham = yol.read_text(encoding="utf-8")
        if ham.count(eski) != 1:
            print(f"⚪ {ad}: çapa bulunamadı ({ham.count(eski)})")
            kotu += 1
            continue
        try:
            yol.write_text(ham.replace(eski, yeni), encoding="utf-8")
            rc, cikti = kos()
        finally:
            yol.write_text(ham, encoding="utf-8")
        assert sha(yol) == once, f"geri konmadı: {yol}"
        print(f"{'🟢 yeşil kaldı' if rc == 0 else '🔴 YANLIŞ POZİTİF'} · {ad}")
        kotu += 0 if rc == 0 else 1
    toplam = len(MUTASYONLAR) + len(KONTROLLER)
    rc, _ = kos()
    print(f"{toplam - kotu}/{toplam} ({len(MUTASYONLAR)} mutasyon + {len(KONTROLLER)} kontrol) tuttu · geri alma sonrası nöbet {'✅' if rc == 0 else '🔴'}")
    return 1 if kotu or rc else 0


if __name__ == "__main__":
    raise SystemExit(calis())
