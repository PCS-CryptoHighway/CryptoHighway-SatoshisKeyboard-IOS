"""
MUTASYON SINAVI — u2_ekonomi_guard.py (U2 ekonomi, 2026-10-08)

Her mutasyon KENDİ yasasını kırmalıdır; kaynak her mutasyondan sonra baytı
baytına geri konur (SHA). ⚠ Nöbet DEĞİLDİR (kaynağı yazar). Paralel Server
dalında `SK_SUNUCU_WORKTREE=Server-u1u5` ile koşulur (değişken alt sürece geçer).
"""
import hashlib
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
EN = UYG / "Localization/en.lproj/Localizable.strings"
TR = UYG / "Localization/tr.lproj/Localizable.strings"
NOBET = Path(__file__).with_name("u2_ekonomi_guard.py")

MUTASYONLAR = [
    ("U1 EN tavan sayısı kayar", "T1", EN,
     '"lfa.gold.bonusLine" = "Gold bonus +%@%% · up to 1,000 Gold a day";',
     '"lfa.gold.bonusLine" = "Gold bonus +%@%% · up to 2,000 Gold a day";'),
    ("U2 TR tavan EN biçiminde", "T1", TR,
     '"lfa.gold.bonusLine" = "Gold bonusu +%%%@ · günde en çok 1.000 Gold";',
     '"lfa.gold.bonusLine" = "Gold bonusu +%%%@ · günde en çok 1,000 Gold";'),
    ("U3 TR tavan cümlesi EN kopyası", "M1", TR,
     '"lfa.gold.capFull" = "Bugünün Gold bonusu doldu.";',
     '"lfa.gold.capFull" = "Today\'s Gold bonus is full.";'),
    ("U4 uyku tostu şablondan ayrışır", "M1", EN,
     "Your badge passive %@ is asleep: you don't own it. It wakes when you do.",
     "Your badge passive %@ is asleep."),
    ("U5 eski etiket geri gelir", "E1", UYG / "Model/LFAEquipment.swift",
     'case .ultimateMaster: return "Gold Bonus"',
     'case .ultimateMaster: return "Virtual $ Multiplier"'),
    ("U6 goldEarned çözülmez", "S1", UYG / "Service/RealTime/RealTimeService.swift",
     '                        goldEarned: p.goldEarned ?? "0",\n',
     '                        goldEarned: "0",\n'),
    ("U7 sonuç bandı tavanı söylemez", "S1", UYG / "Components/LFAGame/DropMultiplierLockedOverlayHost.swift",
     'Text(AppLocale.t("lfa.gold.capFull"))', 'Text("")'),
    ("U8 seçici yine ham kod", "P1", UYG / "View/Main/Game/LFAGame.swift",
     "Button(lfaVM.pasifEsyaAdi(passive)) {", "Button(passive) {"),
    ("U9 Activity yine dizi bekler", "P1", UYG / "Model/LFABadge.swift",
     "[String: Double].self, forKey: .passives", "[String: [Double]].self, forKey: .passives"),
    ("U10 PASSIVE_NOT_OWNED eşlenmez", "H1", UYG / "Utils/ErrorMapper.swift",
     'code: .passiveNotOwned, key: "errors.backend.passiveNotOwned"',
     'code: .passiveNotOwned, key: "errors.backend.unknown"'),
    ("U11 uyku tostu her okumada", "U1", UYG / "ViewModel/LFAViewModel.swift",
     "        guard defaults.string(forKey: anahtar) != kod else { return }\n", ""),
    ("U13 kilitli rozet yine Ultimate sözü", "K1", UYG / "NewComponents/Activity/LFABadgeSection.swift",
     'Text(AppLocale.t("lfa.passive.badgeRule"))', 'Text(AppLocale.t("activity.badge.unlocks"))'),
    ("U12 kapsam cümlesi basılmaz", "K1", UYG / "View/Main/Purchase/PurchaseScreen.swift",
     'Text(AppLocale.t("subs.ultimate.scope"))', 'Text(AppLocale.t("subs.activated.sub"))'),
]


def kos():
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=KOK)
    return r.returncode, r.stdout


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def main():
    rc, cikti = kos()
    if rc != 0:
        print("🔴 KONTROL: nöbet mutasyonsuz ağaçta yeşil değil —\n" + cikti)
        return 1
    gecen = 0
    for ad, yasa, dosya, eski, yeni in MUTASYONLAR:
        once = sha(dosya)
        metin = dosya.read_text(encoding="utf-8")
        if metin.count(eski) != 1:
            print("🔴 %s: bozulacak metin kaynakta %d kez — sınav bayat." % (ad, metin.count(eski)))
            continue
        try:
            dosya.write_text(metin.replace(eski, yeni, 1), encoding="utf-8")
            rc, cikti = kos()
        finally:
            dosya.write_text(metin, encoding="utf-8")
        if sha(dosya) != once:
            print("🔴 %s: kaynak geri konamadı!" % ad)
            return 1
        if rc == 1 and (yasa + " ") in cikti:
            gecen += 1
            print("✅ %s → KIRMIZI (%s)" % (ad, yasa))
        else:
            print("🔴 %s → nöbet %s yasasını YAKALAMADI (rc=%d)\n%s" % (ad, yasa, rc, cikti))
    rc, _ = kos()
    print("── %d/%d mutasyon kırmızı · geri yüklemede nöbet %s"
          % (gecen, len(MUTASYONLAR), "YEŞİL" if rc == 0 else "KIRMIZI"))
    return 0 if gecen == len(MUTASYONLAR) and rc == 0 else 1


# Keşif deseni bilerek tek parça yazılmaz (emsal `sk_pnl_renk_mutasyon.py`).
_kod = main()
sys.exit(_kod)
