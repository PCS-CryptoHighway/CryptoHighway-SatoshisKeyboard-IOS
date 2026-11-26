#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""OKUNAMAYAN SAYI 0 BASILMAZ nöbetinin MUTASYON SINAVI (sk-streak-okunamaz, 2026-10-08).

Her mutasyon BİR düzeltmeyi eski `?? 0` / sıfır sözü hâline geri alır;
`okunamaz_sifir_guard` KIRMIZI yanmalıdır. Kontroller (K*) yeşil KALMALIDIR:
yorum değişikliği ve `.onChange(of:` tetikleri gösterim değildir.

⚠ YEDEK ÖNCE DİSKE: yedekler mutasyondan ÖNCE `karne/okunamaz-sifir/yedek/`
  altına yazılır ve her adım sonunda KOŞULSUZ geri yüklenir.
⚠ Çıpa yoksa/çoksa mutasyon UYGULANMAZ ve "ESLESMEDI" yazılır — kanıt değildir.

Kullanım:  python3 tools/numbers/okunamaz_sifir_mutasyon.py
Çıkış   :  0 hepsi tuttu · 1 kaçan/eşleşmeyen var
"""
import shutil
import subprocess
import sys
from datetime import date
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/okunamaz_sifir_guard.py"
U = KOK / "CryptoHighway"
KARNE = KOK / "karne/okunamaz-sifir"
YEDEK = KARNE / "yedek"
RAPOR = KARNE / f"mutasyon-{date.today().isoformat()}.txt"

HUB = U / "View/Main/Streak/StreakHubView.swift"
HERO = U / "NewComponents/Activity/CharacterHeroCard.swift"
LFA = U / "View/Main/Game/LFAGame.swift"
FOOT = U / "Components/Footing/FootingSerit.swift"
PROF = U / "View/Main/Profile/Profile.swift"
PITEM = U / "Components/Profile/ProfileItem.swift"
MARKET = U / "View/Main/Market/Market.swift"
LSS = U / "NewComponents/Terminal/LongShortSheet/LongShortSheet.swift"
PRO = U / "View/Main/Pro/ProSearchView.swift"
CARAVAN = U / "View/Main/Terminal/TerminalCaravanView.swift"
BUY = U / "Components/Silkroad/BuyItemSheet.swift"
UVM = U / "ViewModel/UserViewModel.swift"
ACH = U / "Model/Achievement.swift"
AVM = U / "ViewModel/AchievementsViewModel.swift"
AVIEW = U / "View/Main/Achievements/AchievementsView.swift"
TEASER = U / "Components/Profile/AchievementsTeaserCard.swift"
PL = U / "Components/ParallelLanes/ParallelLanesReading.swift"
HK = U / "Components/ParallelLanes/HighWaterKaynak.swift"
WATCH = U / "Components/Animations/AchievementWatcher.swift"
TVM = U / "View/Main/Terminal/NewTerminalViewModel.swift"
TVIEW = U / "View/Main/Terminal/NewTerminalView.swift"
CASH = U / "NewComponents/Terminal/TerminalCashCard.swift"
MERCH = U / "NewComponents/Terminal/TerminalMerchantsCard.swift"
HEDEFLER = [HUB, HERO, LFA, FOOT, PROF, PITEM, MARKET, LSS, PRO, CARAVAN, BUY, UVM,
            ACH, AVM, AVIEW, TEASER, PL, HK, WATCH, TVM, TVIEW, CASH, MERCH]

ESKI_SERI = ("DurustSeri.gosterilecek(\n            sayac: signalVM.signalProgress?.currentStreak ?? 0,\n"
             "            sonAktifISO: signalVM.signalProgress?.lastActiveDate)")

# (ad, beklenen, kural, hedef, eski, yeni)
MUTASYONLAR = [
    # ── Streak Hub (görevin dokuz satırı + kahraman) ─────────────────────
    ("M1", "KIRMIZI", "Hub kahraman `currentStreak ?? 0` geri", HUB,
     "        let okunan = okunanSeri\n",
     "        let okunan: Int? = " + ESKI_SERI + "\n"),
    ("M2", "KIRMIZI", "Hub zincir `currentChainCount ?? 0` geri", HUB,
     "        let chains = ilerleme?.currentChainCount\n",
     "        let chains: Int? = signalVM.signalProgress?.currentChainCount ?? 0\n"),
    ("M3", "KIRMIZI", "Hub en iyi zincir `longestChainCount ?? 0` geri", HUB,
     "        let longestChains = ilerleme?.longestChainCount\n",
     "        let longestChains: Int? = signalVM.signalProgress?.longestChainCount ?? 0\n"),
    ("M4", "KIRMIZI", "Hub efor `bestPeakAps ?? 0` geri", HUB,
     "        let bestPeakAps = ilerleme?.bestPeakAps\n",
     "        let bestPeakAps: Double? = signalVM.signalProgress?.bestPeakAps ?? 0\n"),
    ("M5", "KIRMIZI", "Hub en uzun `longestStreak ?? 0` geri", HUB,
     "        let longest = signalVM.signalProgress?.longestStreak\n",
     "        let longest: Int? = signalVM.signalProgress?.longestStreak ?? 0\n"),
    ("M6", "KIRMIZI", "Hub oyun `totalExecutions ?? 0` geri", HUB,
     "        let plays = signalVM.signalProgress?.totalExecutions\n",
     "        let plays: Int? = signalVM.signalProgress?.totalExecutions ?? 0\n"),
    ("M7", "KIRMIZI", "Hub rekora `currentStreak ?? 0` geri", HUB,
     "        let current = okunanSeri\n",
     "        let current: Int? = " + ESKI_SERI + "\n"),
    ("M8", "KIRMIZI", "Hub merdiven `currentStreak ?? 0` geri", HUB,
     "        let streak = okunanSeri ?? 0\n",
     "        let streak = " + ESKI_SERI + "\n"),
    ("M9", "KIRMIZI", "Hub OYNA `currentStreak ?? 0` geri", HUB,
     "        let hasChain = (okunanSeri ?? 0) > 0",
     "        let hasChain = " + ESKI_SERI + " > 0"),
    ("M10", "KIRMIZI", "Hub kahraman bilinmeyende yine DAY ONE", HUB,
     "Text(okunan != nil ? ZeroLaw.dayOne : ZeroLaw.unknownTight)",
     "Text(ZeroLaw.dayOne)"),
    ("M11", "KIRMIZI", "Hub kahraman sesi bilinmeyende yine daysVoice(0)", HUB,
     '?? AppLocale.t("sk.m3.durum.soruluyor"))',
     "?? ZeroLaw.daysVoice(0))"),
    # ── Streak Hub dışı ilerleme gösterimleri ───────────────────────────
    ("M12", "KIRMIZI", "Activity kahraman kartı `currentStreak ?? 0` geri", HERO,
     "        guard let p = signalVM.signalProgress else { return nil }\n        return DurustSeri.gosterilecek(sayac: p.currentStreak, sonAktifISO: p.lastActiveDate)",
     "        return DurustSeri.gosterilecek(sayac: signalVM.signalProgress?.currentStreak ?? 0, sonAktifISO: nil)"),
    ("M13", "KIRMIZI", "Activity kartı cüzdan `p1xBalance ?? \"0\"` geri", HERO,
     "P1XSymbol.dolar(userVM.wallet?.p1xBalance, dil: AppLocale.paraDili)",
     'P1XSymbol.dolar(userVM.wallet?.p1xBalance ?? "0", dil: AppLocale.paraDili)'),
    ("M14", "KIRMIZI", "LFA MR değeri `bestPeakAps ?? 0` geri", LFA,
     "        (signalVM.signalProgress?.bestPeakAps).map { ZeroLaw.measure($0) } ?? ZeroLaw.unknownTight",
     "        ZeroLaw.measure(signalVM.signalProgress?.bestPeakAps ?? 0)"),
    ("M15", "KIRMIZI", "LFA MR sesi `bestPeakAps ?? 0` geri", LFA,
     '.accessibilityLabel((signalVM.signalProgress?.bestPeakAps).map { ZeroLaw.measureVoice($0, label: AppLocale.t("a11y.noun.matchRating")) }\n                    ?? "\\(AppLocale.t("a11y.noun.matchRating")) \\(ZeroLaw.unknown)")',
     '.accessibilityLabel(ZeroLaw.measureVoice(signalVM.signalProgress?.bestPeakAps ?? 0, label: AppLocale.t("a11y.noun.matchRating")))'),
    ("M16", "KIRMIZI", "FOOTING I `longestChainCount ?? 0` geri", FOOT,
     "                    progress: signalVM.signalProgress?.longestChainCount)",
     "                    progress: signalVM.signalProgress?.longestChainCount ?? 0)"),
    ("M17", "KIRMIZI", "High Water zincir `?? 0` geri", PROF,
     "                zincir: signalVM.signalProgress?.longestChainCount,",
     "                zincir: signalVM.signalProgress?.longestChainCount ?? 0,"),
    ("M18", "KIRMIZI", "High Water aps `?? 0` geri", PROF,
     "                apsTepe: (signalVM.signalProgress?.bestPeakAps).map { Int($0.rounded(.down)) },",
     "                apsTepe: Int((signalVM.signalProgress?.bestPeakAps ?? 0).rounded(.down)),"),
    ("M19", "KIRMIZI", "High Water oyun `?? 0` geri", PROF,
     "                oynama: signalVM.signalProgress?.totalExecutions,",
     "                oynama: signalVM.signalProgress?.totalExecutions ?? 0,"),
    ("M20", "KIRMIZI", "High Water nöbet `?? 0` geri", PROF,
     "                nobet: signalVM.signalProgress?.longestStreak\n",
     "                nobet: signalVM.signalProgress?.longestStreak ?? 0\n"),
    ("M21", "KIRMIZI", "High Water okunmayan ölçü yine `notMeasured`", PL,
     "        guard m.bilinen else { return .bilinmiyor }\n",
     ""),
    ("M22", "KIRMIZI", "High Water kaynak yine Int (okunmayan 0 doğar)", HK,
     "                        zincir: Int?,",
     "                        zincir: Int,"),
    # ── Cüzdan gösterimleri ─────────────────────────────────────────────
    ("M23", "KIRMIZI", "Profil cüzdan `?? \"0\"` geri", PROF,
     "itemTitle: P1XSymbol.dolar(userVM.wallet?.p1xBalance, dil: AppLocale.paraDili)",
     'itemTitle: P1XSymbol.dolar(userVM.wallet?.p1xBalance ?? "0", dil: AppLocale.paraDili)'),
    ("M24", "KIRMIZI", "ProfileItem bakiye `?? \"0\"` geri", PITEM,
     "Text(P1XSymbol.dolar(userVM.wallet?.p1xBalance, dil: AppLocale.paraDili))",
     'Text(P1XSymbol.dolar(userVM.wallet?.p1xBalance ?? "0", dil: AppLocale.paraDili))'),
    ("M25", "KIRMIZI", "Market yetersiz bakiye `?? \"0\"` geri", MARKET,
     "            let currentUSD = userVM.wallet?.usdBalance\n",
     '            let currentUSD = userVM.wallet?.usdBalance ?? "0"\n'),
    ("M26", "KIRMIZI", "LongShort kullanılabilir `?? 0` geri", LSS,
     # #518: 1664dab60 (onay 290) çip «Free %@» cümlesine girdi (`serbestMetni`); yokluk yine `ZeroLaw.unknownTight`.
     "                let serbestMetni = userVM.wallet.map {\n                    AppLocale.t(\"trade.sheet.free\", P1XSymbol.dolar($0.marketAvailableBalance, dil: AppLocale.paraDili))\n                } ?? ZeroLaw.unknownTight\n",
     "                let serbestMetni = AppLocale.t(\"trade.sheet.free\", P1XSymbol.dolar(userVM.wallet?.marketAvailableBalance ?? 0, dil: AppLocale.paraDili))\n"),
    ("M27", "KIRMIZI", "BuyItemSheet av mesafesi cüzdan kapısı silindi", BUY,
     "        guard userVM.wallet != nil else { return nil }\n",
     ""),
    # ── Envanter gösterimleri ───────────────────────────────────────────
    ("M28", "KIRMIZI", "ProSearch yetersiz bakiye `availableQuantity ?? 0` geri", PRO,
     ': "\\(userVM.esyaAdedi(item.currency).map { "\\($0)" } ?? ZeroLaw.unknownTight) \\(item.currency)"',
     ': "\\(userVM.userItems.first(where: { $0.itemCode == item.currency })?.availableQuantity ?? 0) \\(item.currency)"'),
    ("M29", "KIRMIZI", "Caravan yetersiz bakiye `availableQuantity ?? 0` geri", CARAVAN,
     ': "\\(userVM.esyaAdedi(item.currency).map { "\\($0)" } ?? ZeroLaw.unknownTight) \\(item.currency)"',
     ': "\\(userVM.userItems.first(where: { $0.itemCode == item.currency })?.availableQuantity ?? 0) \\(item.currency)"'),
    ("M30", "KIRMIZI", "BuyItemSheet künye `availableQuantity ?? 0` geri", BUY,
     '        let qty = userVM.esyaAdedi(itemCurrency).map { "\\($0)" } ?? ZeroLaw.unknownTight\n',
     "        let qty = userVM.userItems.first(where: { $0.itemCode == itemCurrency })?.availableQuantity ?? 0\n"),
    ("M31", "KIRMIZI", "esyaAdedi envanter kapısı silindi", UVM,
     "        guard envanterTam else { return nil }\n",
     ""),
    ("M32", "KIRMIZI", "esyaAdedi GOLD tek kaynağı silindi", UVM,
     '        if kod == "GOLD" { return goldBakiyesi }\n',
     ""),
    # ── Başarım ─────────────────────────────────────────────────────────
    ("M33", "KIRMIZI", "Achievement.progress yine Int", ACH,
     "    let progress: Int?\n",
     "    let progress: Int\n"),
    ("M34", "KIRMIZI", "Başarım seri ilerlemesi okunduysa( kapısız", AVM,
     "                progress: okunduysa(ilerlemeOkundu, streakPeak),\n                unlocked: streakPeak >= 7\n",
     "                progress: streakPeak,\n                unlocked: streakPeak >= 7\n"),
    ("M35", "KIRMIZI", "Başarım ızgarası bilinmeyende `—` basmıyor", AVIEW,
     "                     ?? ZeroLaw.unknownTight)",
     '                     ?? ZeroLaw.toTarget(ach.threshold))'),
    ("M36", "KIRMIZI", "Başarım özet kartı bilinmeyende `—` basmıyor", TEASER,
     "        guard let p = a.progress else { return ZeroLaw.unknownTight }",
     "        guard let p = a.progress else { return ZeroLaw.notYet }"),
    # ── Terminal eşya adedi (O8, borç 2 → 0, 2026-10-08) ─────────────────
    ("M37", "KIRMIZI", "Terminal kasa kartı okunmayanı yine 0 basıyor", CASH,
     "(adet.map { formattedQuantity($0, dil: AppLocale.paraDili) } ?? ZeroLaw.unknownTight))",
     "formattedQuantity(userItem?.availableQuantity ?? 0, dil: AppLocale.paraDili))"),
    ("M38", "KIRMIZI", "Terminal tüccar kartı okunmayanı yine 0 basıyor", MERCH,
     "(adet.map { formattedQuantity($0, dil: AppLocale.paraDili) } ?? ZeroLaw.unknownTight))",
     "(adet.map { formattedQuantity($0, dil: AppLocale.paraDili) } ?? \"0\"))"),
    ("M39", "KIRMIZI", "tek eşya ucu hatayı yine `okundu: true` sayıyor", UVM,
     "promise(.success((esya: nil, okundu: false)))",
     "promise(.success((esya: nil, okundu: true)))"),
    ("M40", "KIRMIZI", "adet okunmadan 0 dönüyor", TVM,
     "        guard okundu else { return nil }\n",
     ""),
    ("M41", "KIRMIZI", "çift değişince okundu bayrakları sıfırlanmıyor", TVM,
     "        baseOkundu = false\n        quoteOkundu = false\n",
     ""),
    ("M42", "KIRMIZI", "ikiz yükleme yolunun biri bayrağı yazmıyor", TVIEW,
     "            .sink { vm.baseUserItem = $0.esya; vm.baseOkundu = $0.okundu }\n            .store",
     "            .sink { vm.baseUserItem = $0.esya }\n            .store"),
    # ── Kontroller ──────────────────────────────────────────────────────
    ("K1", "YESIL", "KONTROL: yorum değişikliği yasayı kırmaz", HUB,
     "    /// Okunmayan sayacın VoiceOver metni",
     "    /// (kontrol) Okunmayan sayacın VoiceOver metni"),
    ("K2", "YESIL", "KONTROL: yorumdaki `?? 0` kod sayılmaz", HUB,
     "    /// Okunmayan sayacın VoiceOver metni",
     "    // eski: signalVM.signalProgress?.currentStreak ?? 0\n    /// Okunmayan sayacın VoiceOver metni"),
]


def yedekle():
    if YEDEK.exists():
        shutil.rmtree(YEDEK)
    YEDEK.mkdir(parents=True)
    for i, h in enumerate(HEDEFLER):
        shutil.copy2(h, YEDEK / f"{i:02d}-{h.name}")


def geri_yukle():
    for i, h in enumerate(HEDEFLER):
        shutil.copy2(YEDEK / f"{i:02d}-{h.name}", h)


def yaz(satir):
    with RAPOR.open("a", encoding="utf-8") as f:
        f.write(satir + "\n")
    print(satir)


def nobet_kos():
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=str(KOK))
    return p.returncode, p.stdout + p.stderr


def main():
    for h in HEDEFLER:
        if not h.exists():
            print("🔴 VAKUM: hedef yok — %s" % h.relative_to(KOK))
            return 2
    KARNE.mkdir(parents=True, exist_ok=True)
    RAPOR.write_text("", encoding="utf-8")
    yedekle()
    yaz("OKUNAMAYAN SAYI 0 BASILMAZ — MUTASYON KARNESİ · %s" % date.today().isoformat())
    kod, cikti = nobet_kos()
    if kod != 0:
        yaz("M0 mutasyonsuz taban KIRMIZI — TABAN BOZUK\n" + cikti)
        return 1
    yaz("M0    mutasyonsuz taban YEŞİL")
    olen = kacan = esles = 0
    m_say = 0
    for ad, beklenen, kural, hedef, eski, yeni in MUTASYONLAR:
        s = hedef.read_text(encoding="utf-8")
        if s.count(eski) != 1:
            esles += 1
            yaz("%-4s ESLESMEDI (çıpa %d kez) — KANIT DEĞİL · %s" % (ad, s.count(eski), kural))
            continue
        hedef.write_text(s.replace(eski, yeni, 1), encoding="utf-8")
        try:
            kod, cikti = nobet_kos()
        finally:
            geri_yukle()
        kosdu = "taranan Swift dosyası" in cikti
        sonuc = "YESIL" if kod == 0 else "KIRMIZI"
        tuttu = kosdu and sonuc == beklenen
        if ad.startswith("M"):
            m_say += 1
            olen += 1 if tuttu else 0
        kacan += 0 if tuttu else 1
        kirilan = " | ".join(x[2:80] for x in cikti.splitlines() if x.startswith("❌")) or "—"
        yaz("%-4s bekle=%-7s sonuc=%-7s %s · %s" % (ad, beklenen, sonuc, "TUTTU" if tuttu else "!!! KACIRDI !!!", kural))
        if ad.startswith("M"):
            yaz("      kırılan: %s" % kirilan[:200])
    son, _ = nobet_kos()
    yaz("── mutasyon %d/%d öldü · kaçan %d · eşleşmeyen %d · geri yükleme sonrası nöbet %s"
        % (olen, m_say, kacan, esles, "YEŞİL" if son == 0 else "KIRMIZI"))
    return 0 if (kacan == 0 and esles == 0 and son == 0) else 1


if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
