#!/usr/bin/env python3
"""X333 LFA AÇILIŞ — mutasyon koşusu (2026-11-16) · tools/numbers/x333_lfa_acilis_guard.py

`CryptoHighway`nin GEÇİCİ kopyası bozulur; nöbet `SK_X333_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI olmalı.
KONTROL yeşil kalır. Depoya YAZILMAZ. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x333_lfa_acilis_guard.py"
TEC = "CryptoHighway/View/Main/Game/LFAGame.swift"
CORE = "CryptoHighway/View/Main/Game/LFAPlayView.swift"
STREAK = "CryptoHighway/View/Main/Streak/StreakHubView.swift"
BOSTA = "CryptoHighway/Components/Common/SKBosta.swift"
KOORD = "CryptoHighway/Coordinators/AppCoordinator.swift"
GUNLUK = "CryptoHighway/View/Main/DailyChallenge/DailyChallengeView.swift"
YAPISKAN = "CryptoHighway/Components/LFAGame/LFAPairSelectCard.swift"
ROUTER = "CryptoHighway/Routing/MainFlowRouter.swift"
BASLIK = "CryptoHighway/Components/Common/PageTitleModifier.swift"
ACTIVITY = "CryptoHighway/View/Main/Activity/ActivityView.swift"

BASLA = "        .onAppear { if !kademeBasladi { kademeBasladi = true; kademeIlerlet() } }\n"
ATLA = "        SKBosta.calistir {\n            kademe += 1"
ATLA_ASYNC = "        DispatchQueue.main.async {\n            kademe += 1"
DUR = "        guard kademe < Self.sonKademe else { return }\n"

T_K1 = "                    if kademe >= 1 {   // X333 kademe 1 — hero (alt şerit aşağıdaki ikinci blokta)\n"
T_K1_ALT = "                if kademe >= 1 {   // X333 kademe 1 — alt şerit (çıplak zincir · köprü · PLAY)\n"
T_KAP = ("                ScrollView(showsIndicators: false) {\n"
         "                    // X265: kart kaydırma kabının sabitlenen başlığı; SK itilen ekranında çubuk içerikte.\n"
         "                    LFAYapiskanIcerik(mod: .equipment) {\n")
S_KAP = ("                ScrollViewReader { proxy in\n"
         "                ScrollView(showsIndicators: false) {\n"
         "                    // X265: kart kaydırma kabının sabitlenen başlığı; SK itilen ekranında çubuk içerikte.\n"
         "                    LFAYapiskanIcerik(mod: .hub) {\n")
SINYAL = "            router.dismissNavLoading()\n"
SINYAL_CORE = "        .onAppear { router.dismissNavLoading() }\n"
T_K2 = "                        if kademe >= 2 {   // X333 kademe 2 — FOOTING + STATS\n"
T_K3 = "                        if kademe >= 3 {   // X333 kademe 3 — kıvrımın altı\n"
T_ZEMIN = '            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))\n\n            VStack(spacing: 0) {\n\n                // Header'
C_K1 = "            if kademe >= 1 {   // X333 kademe 1 — sahnenin tamamı\n                sahne\n"
S_K1 = "                    if kademe >= 1 {   // X333 kademe 1 — başlık + hero + gün sınırı + karolar\n"
S_K2 = "                        if kademe >= 2 {   // X333 kademe 2 — düşüş oranı kartı ve altı\n"

# ── T · LFA Teçhizatı ────────────────────────────────────────────────────────────────────────────────────────────────
MUTANT_T = [
    ("T1 hero ilk turda kurulur", TEC, T_K1, "                    if true {   // X333 kademe 1 — hero (alt şerit aşağıdaki ikinci blokta)\n", "T"),
    ("T23 alt şerit ilk turda kurulur", TEC, T_K1_ALT, "                if true {   // X333 kademe 1 — alt şerit (çıplak zincir · köprü · PLAY)\n", "T"),
    ("T24 alt şerit bloğu PLAY düğmesini dışarıda bırakır", TEC, "                .padding(.bottom, normalizeHeight(12))\n\n                // PLAY Button",
     "                .padding(.bottom, normalizeHeight(12))\n                }\n                if kademe >= 0 {\n                // PLAY Button", "T"),
    ("T2 FOOTING + STATS hero ile aynı turda", TEC, T_K2, "                        if kademe >= 1 {   // X333 kademe 2 — FOOTING + STATS\n", "T"),
    ("T3 kıvrımın altı STATS ile aynı turda", TEC, T_K3, "                        if kademe >= 2 {   // X333 kademe 3 — kıvrımın altı\n", "T"),
    ("T4 kıvrımın altı ilk turda (koşul 0)", TEC, T_K3, "                        if kademe >= 0 {   // X333 kademe 3 — kıvrımın altı\n", "T"),
    ("T5 kademe atlaması uyku beklemeyen async'e döner", TEC, ATLA, ATLA_ASYNC, "T"),
    ("T6 kuruluş her görünüşte yeniden başlar", TEC, BASLA, "        .onAppear { kademeIlerlet() }\n", "T"),
    ("T7 son kademe 2'ye iner (kıvrımın altı hiç gelmez)", TEC, "    private static let sonKademe = 3\n", "    private static let sonKademe = 2\n", "T"),
    ("T8 sayaç her görünüşte sıfırlanır", TEC, BASLA,
     "        .onAppear { kademe = 0; if !kademeBasladi { kademeBasladi = true; kademeIlerlet() } }\n", "T"),
    ("T9 son kademede durma koşulu kalkar", TEC, DUR, "", "T"),
    ("T10 zemin kademe 1'e ertelenir", TEC, T_ZEMIN, "            if kademe >= 1 { " + T_ZEMIN.lstrip().replace("\n\n            VStack", " }\n\n            VStack", 1), "T"),
    ("T22 zemin sayfadan düşer (yalnız sheet zemini kalır)", TEC, T_ZEMIN, '            VStack(spacing: 0) {\n\n                // Header', "T"),
    ("T11 kademe 0'a zincir sahnesi sızar", TEC, "                HeaderView(avatarUrl: authVM.user?.avatarUrl ?? \"\")\n",
     "                HeaderView(avatarUrl: authVM.user?.avatarUrl ?? \"\")\n                ZincirSahnesi(yuvalar: [])\n", "T"),
    ("T12 başlık kademe 1'e iner (Classic üst çubuğu gecikir)", TEC, "                HeaderView(avatarUrl: authVM.user?.avatarUrl ?? \"\")\n", "", "T"),
    ("T13 hero düşer (kademe 1 içerik bloğu boş kalır)", TEC, "                        heroSection\n                            .padding(.top, normalizeHeight(20))\n", "", "T"),
    ("T14 nabız kart kurulmadan başlar (döngü karta bağlanmaz)", TEC, "        guard kademe >= 2 else { return }\n", "", "T"),
    ("T15 kartın nabız tetiği kalkar", TEC, "                        .onAppear { mrNabziBaslat() }\n", "", "T"),
    ("T16 nabız kökte doğrudan yazılır", TEC, "        .onAppear { mrNabziBaslat() }\n", "        .onAppear { mrPulse = true }\n", "T"),
    ("T17 EQUIPMENT kartı FOOTING ile aynı kademeye çıkar", TEC,
     "                        cardWrap {\n                            LFAItemEquipSection()\n                        }\n", "", "T"),
    ("T18 zincir sahnesi düşer (eksiltme)", TEC, "                        ZincirSahnesi(yuvalar:", "                        EmptyView().id(", "T"),
    ("T19 çıplak zincir satırı düşer (eksiltme)", TEC, "                BareChainSatiri(", "                bosSatir(", "T"),
    ("T20 FOOTING şeridi düşer (eksiltme)", TEC, "                        FootingSerit(alan: .lfa)\n                            .padding(.horizontal, normalizeWidth(16))\n", "", "T"),
    ("T21 kademe koşulu başka biçime döner", TEC, T_K2, "                        if kademe > 1 {   // X333 kademe 2 — FOOTING + STATS\n", "T"),
]

# ── C · LFA Core ─────────────────────────────────────────────────────────────────────────────────────────────────────
MUTANT_C = [
    ("C1 sahne ilk turda kurulur", CORE, C_K1, "            if true {   // X333 kademe 1 — sahnenin tamamı\n                sahne\n", "C"),
    ("C2 kademe atlaması uyku beklemeyen async'e döner", CORE, ATLA, ATLA_ASYNC, "C"),
    ("C3 kuruluş her görünüşte yeniden başlar", CORE, BASLA, "        .onAppear { kademeIlerlet() }\n", "C"),
    ("C4 son kademe 0'a iner (sahne hiç gelmez)", CORE, "    private static let sonKademe = 1\n", "    private static let sonKademe = 0\n", "C"),
    ("C5 taban rengi kalkar", CORE, "                Color.rdlDerinlik\n                    .ignoresSafeArea()\n            }   // X333 kademe 1\n",
     "                EmptyView()\n            }   // X333 kademe 1\n", "C"),
    ("C6 varış sıralaması gövdeye taşınır (sahne kurulmadan koşar)", CORE, BASLA,
     BASLA + "        .onAppear { withAnimation { floorLit = true } }\n", "C"),
    ("C7 yaşayan oda taban karesine sızar", CORE, "                Color.rdlDerinlik\n                    .ignoresSafeArea()\n            }   // X333 kademe 1\n",
     "                FocusChamberEnvironment(phase: lfaPhase)\n                Color.rdlDerinlik\n                    .ignoresSafeArea()\n            }   // X333 kademe 1\n", "C"),
    ("C8 kademe 1 bloğuna sahne dışı parça girer", CORE, C_K1, C_K1 + "                LFASlashOverlay()\n", "C"),
    ("C9 taban karesinde sekme kaydırması açık kalır", CORE,
     "        // Taban karesinde de: yatay sekme kaydırması kapalı, sistem gezinme çubuğu gizli (`sahne` ile aynı).\n        .preference(key: DisableTabSwipeKey.self, value: true)\n        .toolbar(.hidden, for: .navigationBar)\n        // X333",
     "        .toolbar(.hidden, for: .navigationBar)\n        // X333", "C"),
    ("C10 oturum ölçümü düşer (eksiltme)", CORE, "            FunnelTelemetry.shared.lfaSessionStart()\n", "", "C"),
    ("C11 sayaç her görünüşte sıfırlanır", CORE, BASLA,
     "        .onAppear { kademe = 0; if !kademeBasladi { kademeBasladi = true; kademeIlerlet() } }\n", "C"),
    ("C12 son kademede durma koşulu kalkar", CORE, DUR, "", "C"),
]

# ── S · Streak ───────────────────────────────────────────────────────────────────────────────────────────────────────
MUTANT_S = [
    ("S1 başlık + hero ilk turda kurulur", STREAK, S_K1,
     "                    if true {   // X333 kademe 1 — başlık + hero + gün sınırı + karolar\n", "S"),
    ("S2 düşüş oranı ve altı hero ile aynı turda", STREAK, S_K2, "                        if kademe >= 1 {   // X333 kademe 2 — düşüş oranı kartı ve altı\n", "S"),
    ("S3 kademe atlaması uyku beklemeyen async'e döner", STREAK, ATLA, ATLA_ASYNC, "S"),
    ("S4 kuruluş her görünüşte yeniden başlar", STREAK, BASLA, "        .onAppear { kademeIlerlet() }\n", "S"),
    ("S5 son kademe 1'e iner (kıvrımın altı hiç gelmez)", STREAK, "    private static let sonKademe = 2\n", "    private static let sonKademe = 1\n", "S"),
    ("S6 doktrin çizgisi kökte açılır (başlık kurulmadan)", STREAK, "            triggerSyncedRefresh()\n            // Plan §59",
     "            triggerSyncedRefresh()\n            chromeRevealed = true\n            // Plan §59", "S"),
    ("S7 rozet merdiveni kademe 1'e çıkar", STREAK, "                        chainsAndBonusRow\n\n" + S_K2,
     "                        chainsAndBonusRow\n\n                        streakFramesShowcase\n\n" + S_K2, "S"),
    ("S8 hero düşer (eksiltme)", STREAK, "                        streakHero\n                            .padding(.top, normalizeHeight(8))\n                            .coachmarkAnchor(\"streak.hero\")\n", "", "S"),
    ("S9 PLAY çapası düşer (eksiltme)", STREAK, '                            .coachmarkAnchor("streak.play")\n', "", "E"),
    ("S10 sayfa sonu çapası düşer (eksiltme)", STREAK, '                            .id("streak.son")', "", "E"),
    ("S11 son kademede durma koşulu kalkar", STREAK, DUR, "", "S"),
    ("S12 başlık kademe 1'e iner (Classic üst çubuğu gecikir)", STREAK,
     '                HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "", replay: .streak)\n', "", "S"),
    ("S13 zemin kademe 1'e ertelenir", STREAK,
     '            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))\n\n            VStack(spacing: 0) {\n                // X60',
     '            if kademe >= 1 { DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")) }\n\n            VStack(spacing: 0) {\n                // X60', "S"),
]

# ── Ç · üst çubuk + ray 0. kademede ──────────────────────────────────────────────────────────────────────────────────
MUTANT_CUBUK = [
    ("Ç1 Teçhizat: kap 1. kademeye geri iner (çubuk + ray kırpışır)", TEC, T_KAP + T_K1, T_K1 + T_KAP, "Ç"),
    ("Ç2 Teçhizat: yalnız yapışkan kap kademeye iner", TEC,
     "                    LFAYapiskanIcerik(mod: .equipment) {\n" + T_K1, T_K1 + "                    LFAYapiskanIcerik(mod: .equipment) {\n", "Ç"),
    ("Ç3 Streak: kap 1. kademeye geri iner (çubuk + ray kırpışır)", STREAK, S_KAP + S_K1, S_K1 + S_KAP, "Ç"),
    ("Ç4 Streak: yalnız yapışkan kap kademeye iner", STREAK,
     "                    LFAYapiskanIcerik(mod: .hub) {\n" + S_K1, S_K1 + "                    LFAYapiskanIcerik(mod: .hub) {\n", "Ç"),
    ("Ç5 yapışkan kap çubuğu çizmez", YAPISKAN, "                SKCamCubuk(dunya: dunya, etkinCip: etkinCip)\n", "                EmptyView()\n", "Ç"),
    ("Ç6 yapışkan kap çubuğu koşulsuz çizer (Classic'te çift çubuk)", YAPISKAN, "            if cubukIcerikte {\n", "            if true {\n", "Ç"),
    ("Ç7 Teçhizat: ikinci bir kap kademe 1'de kurulur", TEC, T_K1, T_K1 + "                    ScrollView(.horizontal) { EmptyView() }\n", "Ç"),
]

# ── H · hazır sinyali ────────────────────────────────────────────────────────────────────────────────────────────────
MUTANT_HAZIR = [
    ("H1 Streak hazır sinyali düşer (perde itilen sayfayı örter)", STREAK, SINYAL + "            triggerSyncedRefresh()\n", "            triggerSyncedRefresh()\n", "H"),
    ("H2 Streak sinyali başlık yazımından ayrı `.onAppear`a taşınır", STREAK,
     [(SINYAL + "            triggerSyncedRefresh()\n", "            triggerSyncedRefresh()\n"),
      ("        .onChange(of: disclaimerVM.showFirstLaunchModal) { _, showing in\n            if !showing { coachmark.startIfNeeded(.streak) }",
       "        .onAppear {\n" + SINYAL + "        }\n        .onChange(of: disclaimerVM.showFirstLaunchModal) { _, showing in\n            if !showing { coachmark.startIfNeeded(.streak) }")], None, "H"),
    ("H3 LFA Core hazır sinyali düşer", CORE, SINYAL_CORE, "", "H"),
    ("H4 LFA Core sinyali sahneye iner (bir tur geç)", CORE,
     [(SINYAL_CORE, ""), ("            router.pageTitle = \"LFA Play\"\n", "            router.pageTitle = \"LFA Play\"\n" + SINYAL)], None, "H"),
    ("H5 Günlük Görev hazır sinyali düşer", GUNLUK, SINYAL + "            vm.fetchToday()\n", "            vm.fetchToday()\n", "H"),
    ("H6 yönlendirici perde süresini iptal etmez", ROUTER, "    func dismissNavLoading() {\n        curtainArmedSession = nil\n",
     "    func dismissNavLoading() {\n", "H"),
    ("H7 yeni bir ekran başlığı elle yazar, sinyal vermez", TEC, '        .pageTitle(AppLocale.t("page.lfaEquipment"))\n',
     '        .onAppear { router.pageTitle = AppLocale.t("page.lfaEquipment") }\n', "H"),
    ("H8 açık istisna kapanır (Activity sinyal verir) ama listede kalır", ACTIVITY, '            router.pageTitle = "ACTIVITY"\n',
     '            router.pageTitle = "ACTIVITY"\n' + SINYAL, "H"),
    ("H9 başlık değiştiricisi sinyali bırakır (rolün emsali)", BASLIK, "            router.dismissNavLoading()\n", "", "H"),
    ("H10 Streak sinyali iki kez", STREAK, SINYAL + "            triggerSyncedRefresh()\n", SINYAL + SINYAL + "            triggerSyncedRefresh()\n", "H"),
    ("H11 yönlendirici perde süresini kurmaz", ROUTER, "        curtainArmedSession = mySession\n", "", "H"),
]

# ── B · İ · kontrol ──────────────────────────────────────────────────────────────────────────────────────────────────
MUTANT_ORTAK = [
    ("B1 SKBosta uykuyu beklemeden koşar", BOSTA, "            } else if kutu.uykuBasi > 0, simdi - kutu.uykuBasi >= enAzUyku {",
     "            } else {", "B"),
    ("B2 SKBosta işi iki kez koşabilir", BOSTA, "            guard !kutu.bitti else { return }\n", "", "B"),
    ("İ1 ölçüm iskelesi repoya sızar", KOORD, "        let router = MainFlowRouter()\n",
     "        let router = MainFlowRouter()\n        _ = ProcessInfo.processInfo.arguments.contains(\"-x333\")\n", "İ"),
    ("KONTROL yorum satırı", TEC, "    private static let sonKademe = 3\n", "    private static let sonKademe = 3\n    // kontrol\n", None),
]

MUTANTLAR = MUTANT_T + MUTANT_C + MUTANT_S + MUTANT_CUBUK + MUTANT_HAZIR + MUTANT_ORTAK


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X333_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=600)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x333-mut-") as d:
        kopya = Path(d)
        shutil.copytree(KOK / "CryptoHighway", kopya / "CryptoHighway",
                        ignore=shutil.ignore_patterns("*.xcassets", "*.png", "*.json", "*.ttf", "*.otf", "*.strings"))
        k, c = kos(kopya)
        print(f"M0 temiz kopya exit={k}  {c.splitlines()[-1][:110] if c else ''}")
        if k != 0:
            print(c)
            return 1
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            p = kopya / dosya
            t = p.read_text(encoding="utf-8")
            # Çok adımlı mutant: `eski` (çapa, yenisi) çiftlerinin listesi, `yeni` None.
            adimlar = eski if isinstance(eski, list) else [(eski, yeni)]
            if any(a not in t for a, _ in adimlar):
                print(f"🔴 {ad}: çapa yok ({dosya})")
                continue
            m = t
            for a, b in adimlar:
                m = m.replace(a, b, 1)
            p.write_text(m, encoding="utf-8")
            k, c = kos(kopya)
            p.write_text(t, encoding="utf-8")
            son = c.splitlines()[-1][:100] if c else ""
            if beklenen is None:
                ok = k == 0
            else:
                ok = k != 0 and any(l.strip().startswith(beklenen + " ") for l in c.splitlines())
            tamam += ok
            print(f"{'✅' if ok else '🔴'} {ad} → exit={k} {('(' + beklenen + ')') if beklenen else '(kontrol)'} {son}")
    print(f"TOPLAM {tamam}/{len(MUTANTLAR)}")
    return 0 if tamam == len(MUTANTLAR) else 1


if __name__ == "__main__":
    raise SystemExit(main())
