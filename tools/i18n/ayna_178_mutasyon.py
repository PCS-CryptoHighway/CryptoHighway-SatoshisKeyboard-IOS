#!/usr/bin/env python3
"""
MUTASYON SINAVI — ayna_178_guard.py (iOS Blok 178, 2026-10-10)

Her mutasyon KENDİ yasasını kırmalıdır; kontrol mutasyonu (yasa None) nöbeti
yeşil bırakmalıdır. Kaynak her mutasyondan sonra baytı baytına geri konur (SHA).
Sunucu kökü ortamdan: `SK_SUNUCU_WORKTREE=Server-166 python3 tools/i18n/ayna_178_mutasyon.py`.
⚠ Nöbet DEĞİLDİR (kaynağı yazar); keşif deseni bilerek taşınmaz.
"""
import hashlib
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
L = UYG / "Localization"
EN_SD = L / "en.lproj" / "Localizable.stringsdict"
TR_SD = L / "tr.lproj" / "Localizable.stringsdict"
EN = L / "en.lproj" / "Localizable.strings"
TR = L / "tr.lproj" / "Localizable.strings"
SEFER_SD = L / "en.lproj" / "Sefer.stringsdict"
ARCADE = UYG / "SK" / "Ekranlar" / "Arcade" / "SKArcadeListeleri.swift"
ADALET = UYG / "SK" / "Ors" / "SKAdaletKarti.swift"
TRAIN = UYG / "SK" / "Train" / "Kalip" / "SKKalipSinyal.swift"
SEFER_V = UYG / "Components" / "Sefer" / "SeferView.swift"
POZ = UYG / "Components" / "CryptoMarket" / "Positions" / "PositionsCard.swift"
NOBET = Path(__file__).with_name("ayna_178_guard.py")

MUTASYONLAR = [
    ("M1 EN stringsdict one biçimi Server'dan kaydı", "C1", EN_SD,
     "<string>%1$@ player today</string>", "<string>%1$@ players today</string>"),
    ("M2 TR stringsdict other biçimi kaydı", "C1", TR_SD,
     "<string>%1$d / %2$d açıklanan atış tutuyor ✓</string>\n\t\t</dict>",
     "<string>%1$d / %2$d açıklanan atış tutmuyor ✓</string>\n\t\t</dict>"),
    ("M3 .strings K ≠ Server _other", "C1", EN,
     '"sk.boards.puan" = "%@ pts";', '"sk.boards.puan" = "%@ points";'),
    ("M4 Arcade tur çağrısı AppLocale.t'ye döndü", "C2", ARCADE,
     'AppLocale.plural("sk.arcade.tahta.tur", "\\(r.rounds)", r.rounds)',
     'String(format: AppLocale.t("sk.arcade.tahta.tur"), "\\(r.rounds)")'),
    ("M5 Adalet dinamik anahtar AppLocale.t", "C2", ADALET,
     '        if r.hepsiTutuyor { return AppLocale.plural("sk.ors.adalet.tutuyor", r.tutan, r.denetlenen, r.denetlenen) }\n'
     '        return AppLocale.plural("sk.ors.adalet.tutmuyor", r.tutan, r.denetlenen, r.denetlenen)',
     '        let anahtar = r.hepsiTutuyor ? "sk.ors.adalet.tutuyor" : "sk.ors.adalet.tutmuyor"\n'
     '        return String(format: AppLocale.t(anahtar), r.tutan, r.denetlenen)'),
    ("M6 Train ölçüm satırı çoğulsuz", "C2", TRAIN,
     'AppLocale.plural("sk.train.p02.olcum",', 'AppLocale.t("sk.train.p02.olcum",'),
    ("M7 Sefer stringsdict one kaydı", "C3", SEFER_SD,
     "<string>%1$d hour without it. This is what the absence paid.</string>",
     "<string>%1$d hours without it. This is what the absence paid.</string>"),
    ("M8 SeferView tf'ye döndü", "C3", SEFER_V,
     'SeferMetin.cogul("sefer.returned.body", s.saatSayisi, s.saatSayisi)',
     'SeferMetin.tf("sefer.returned.body", s.saatSayisi)'),
    ("M9 pozisyon kartı EN literal", "C4", POZ,
     'formatItemName(AppLocale.t("item.cins.keyboard"), level: level)', 'formatItemName("Keyboard", level: level)'),
    ("M10 TR cins adı Server'dan ayrıştı", "C4", TR,
     '"item.cins.keyboard" = "Klavye";', '"item.cins.keyboard" = "Keyboard";'),
    ("C1 KONTROL yorumda EN literal", None, POZ,
     '   // cins adı Server CINS_AD (TR Klavye)', '   // eski: formatItemName("Keyboard", level: level)'),
    ("C2 KONTROL ayna blok yorumu değişti (plist aynı)", None, EN_SD,
     "<!-- ── /sk.* çoğul aynası ── -->", "<!-- ── /sk.* çoğul aynası (son) ── -->"),
]


def sha(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def kos() -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return r.returncode, r.stdout


def calis() -> int:
    rc, _ = kos()
    if rc != 0:
        print("🔴 taban kırmızı — mutasyon anlamsız")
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
            ok = rc == 0
            print(f"{'✅ yeşil kaldı' if ok else '🔴 YANLIŞ KIRMIZI'} · {ad}")
        else:
            ok = rc != 0 and f"   {yasa} " in cikti
            print(f"{'🔴 yakalandı' if ok else '🟢 KAÇTI'} · {ad} ({yasa})")
        kotu += 0 if ok else 1
    rc, _ = kos()
    print(f"{len(MUTASYONLAR) - kotu}/{len(MUTASYONLAR)} · geri alma sonrası nöbet {'✅' if rc == 0 else '🔴'}")
    return 1 if kotu or rc else 0


if __name__ == "__main__":
    sys.exit(calis())

