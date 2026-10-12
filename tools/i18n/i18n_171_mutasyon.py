#!/usr/bin/env python3
"""
MUTASYON SINAVI — i18n_171_guard.py (iOS Blok 171, 2026-10-09)

Her mutasyon KENDİ yasasını kırmalıdır; kontrol mutasyonu (yasa None) nöbeti
yeşil bırakmalıdır. Kaynak her mutasyondan sonra baytı baytına geri konur (SHA).
⚠ Nöbet DEĞİLDİR (kaynağı yazar); keşif deseni bilerek taşınmaz.
"""
import hashlib
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
EN = UYG / "Localization" / "en.lproj" / "Localizable.strings"
TR = UYG / "Localization" / "tr.lproj" / "Localizable.strings"
GUNLUK = UYG / "View" / "Main" / "DailyChallenge" / "DailyChallengeView.swift"
KART = UYG / "NewComponents" / "Activity" / "DailyChallengeActivityCard.swift"
FA = UYG / "View" / "Main" / "Games" / "FightArena"
BOUT = FA / "FightBoutView.swift"
ODA = FA / "StanceChamberView.swift"
KAPI = FA / "DojoGateView.swift"
DURUS = FA / "FightStance.swift"
BAGLA = UYG / "SK" / "Uyanis" / "SKUyanisBaglantiSahnesi.swift"
DEFTER = Path(__file__).with_name("i18n171_onaysiz_tr.txt")
NOBET = Path(__file__).with_name("i18n_171_guard.py")

MUTASYONLAR = [
    ("M1 Daily sayacı sabit SYNCING'e döndü", "S1", GUNLUK,
     'Text(vm.resetCountdown ?? AppLocale.t("daily.card.syncing"))', 'Text(vm.resetCountdown ?? "SYNCING")'),
    ("M2 Activity Daily kartında çıplak yedek", "S2", KART,
     'Text(vm.resetCountdown ?? AppLocale.t("daily.card.syncing"))', 'Text(vm.resetCountdown ?? "Syncing")'),
    ("M3 EQUIPPED çipi sabit EN", "F1", ODA,
     'BrandChip(AppLocale.t("fight.stance.equipped"),', 'BrandChip("EQUIPPED",'),
    ("M4 Dōjō başlığı sabit", "F1", KAPI,
     '.navigationTitle(AppLocale.t("page.dojo"))', '.navigationTitle("Dōjō")'),
    ("M5 WHIFF sayımı sabit EN", "F1", BOUT,
     'ceremonyStat(AppLocale.t("etiket.whiff"),', 'ceremonyStat("MISS",'),
    ("M6 özel ad dışı pad etiketi", "F1", BOUT,
     'FightPad(label: "ART",', 'FightPad(label: "BLOCK",'),
    ("M7 stil imzası sabit EN döndürüyor", "F1", DURUS,
     'case .tempest: return AppLocale.t("fight.stance.style.tempest")', 'case .tempest: return "STRIKE VELOCITY"'),
    ("M8 NEW BEST çipi başka anahtar okuyor", "F2", BOUT,
     'BrandChip(AppLocale.t("fight.bout.newBest"),', 'BrandChip(AppLocale.t("fight.bout.firstClear"),'),
    ("M9 PARRY özel ad dayanağı düştü (TR çevrildi)", "K1", TR,
     '"clash.card.parry" = "PARRY";', '"clash.card.parry" = "SAVUŞTUR";'),
    ("M10 çıplak Connect düğmesi", "B1", BAGLA,
     'Text(SKUyanisMetin.t("uyanis.baglanti.bagla"))', 'Text("Connect")'),
    ("M11 TR satırı beklenenden kaydı", "D1", TR,
     '"fight.bout.newBest" = "YENİ REKOR";', '"fight.bout.newBest" = "YENİ EN İYİ";'),
    ("M12 EN satırı beklenenden kaydı", "D1", EN,
     '"fight.stance.equipped" = "EQUIPPED";', '"fight.stance.equipped" = "Equipped";'),
    ("M13 onaylı satır deftere geri döner (Blok 212)", "D1", DEFTER,
     "\n# Blok 212 (", "\nfight.bout.newBest\n# Blok 212 ("),
    ("C1 KONTROL yorumda sabit çip (yorum taranmaz)", None, ODA,
     "    // MARK: - Eylem (kuşan / sahiplik bilgisi)",
     '    // eski: BrandChip("EQUIPPED", accent: …)\n    // MARK: - Eylem (kuşan / sahiplik bilgisi)'),
    ("C2 KONTROL yorumda Connect sözü", None, BAGLA,
     'Text(SKUyanisMetin.t("uyanis.baglanti.bagla"))',
     'Text(SKUyanisMetin.t("uyanis.baglanti.bagla"))   // eskiden "Connect"'),
    ("C3 KONTROL özel ad pad'ler yer değiştirdi", None, BOUT,
     'FightPad(label: "STRIKE",', 'FightPad(label: "PARRY",'),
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
