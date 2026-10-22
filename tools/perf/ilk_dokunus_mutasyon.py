#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — ilk_dokunus_guard.py (Blok 263; Blok 373 Y8)

Blok 373: Blok 365'in `.task` gövdelerine eklediği `#if DEBUG || SK_K4_ABLATION`
gecikme yuvası 14 mutasyonu bayatlatmıştı (17/29, "bozulacak metin kaynakta
YOK"); `gecik()` yardımcısıyla yuva metne dahil edildi.

Kum havuzu: ilgili dosyalar geçici bir kopyaya alınır, nöbet o kopyada
koşturulur; GERÇEK AĞACA DOKUNULMAZ. Her mutasyon kendi yasasını kırmalı
(çıkış 1 + yasa kodu çıktıda). Kontrol mutasyonları yeşil kalmalı.

⚠ Bu dosya nöbet DEĞİLDİR (kuyruk `_kod = main()`).
"""
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("ilk_dokunus_guard.py")
K = "CryptoHighway/"
DOSYALAR = [
    K + "ViewModel/LFAViewModel.swift",
    K + "NewComponents/Activity/LFAEquipmentSection.swift",
    K + "NewComponents/Activity/LFABadgeSection.swift",
    K + "NewComponents/Terminal/MarketProvenanceLine.swift",
    K + "NewComponents/Terminal/LongShortSheet/LongShortSheet.swift",
    K + "View/Main/Game/LFAGame.swift",
    K + "Components/LFAGame/CryptoMarketEquipSection.swift",
    K + "Components/LFAGame/LFAItemEquipSection.swift",
    K + "View/Main/Game/LFAModeSelectionView.swift",
    K + "View/Main/Game/CryptoEquipmentView.swift",
    K + "View/Main/Profile/ProfileSubViews/ItemStageView.swift",
    K + "View/Main/Activity/ActivityView.swift",
    K + "Components/Signal/LFAButton.swift",
    "scripts/kaydirma-olc.sh",
    "scripts/kaydirma-trace-oku.py",
    K + "View/Main/Terminal/CryptoView.swift",
    K + "NewComponents/Activity/CharacterHeroCard.swift",
    K + "Components/TrueMind/TrueMindCard.swift",
    K + "NewComponents/Activity/GameModulesCard.swift",
    K + "NewComponents/Activity/DailyReturnActivityCard.swift",
    K + "NewComponents/Activity/DailyChallengeActivityCard.swift",
    K + "NewComponents/Activity/QuestStripView.swift",
    K + "NewComponents/Activity/OrderPresenceCard.swift",
    K + "NewComponents/Common/IdentityLinesRail.swift",
    K + "View/Main/Purchase/PurchaseScreen.swift",
]
(VM, EQUIP, BADGE, PROV, LS, GAME, CME, LIE, MODE, CEV, STAGE, ACT, BTN, OLC, OKU, PRO,
 HERO, TMC, GMC, DRC, DCC, QSV, OPC, ILR, PUR) = DOSYALAR


def gecik(girinti: int, etiket: str = "") -> str:
    """Blok 365/371 ölçüm yuvası (`.task` gövdesinin ilk üç satırı), kaynakta yazıldığı gibi."""
    g = " " * girinti
    yorum = ("Blok 365 K4 (v) + Blok 371 `kimlik` etiketi; varsayılan kapalı" if etiket
             else "Blok 365 K4 (v) ölçüm anahtarı; varsayılan kapalı")
    arg = '"%s"' % etiket if etiket else ""
    return "%s#if DEBUG || SK_K4_ABLATION\n%sawait SKK4Ablation.taskGecik(%s)   // %s\n%s#endif\n" % (g, g, arg, yorum, g)


# (ad, beklenen yasa ya da None=kontrol yeşil, dosya, eski, yeni)
MUTASYONLAR = [
    ("M1 LFAEquipmentSection fetch onAppear'a geri döner", "Y1", EQUIP,
     "        .task {\n" + gecik(12, "lfaequip") + "            lfaVM.fetchAllBadgeSlots()\n        }",
     "        .onAppear {\n" + gecik(12, "lfaequip") + "            lfaVM.fetchAllBadgeSlots()\n        }"),
    ("M2 MarketProvenanceLine (Pro kökü) onAppear'a geri döner", "Y1", PROV,
     "        .task {\n" + gecik(12) + "            // Bayrak gemisi", "        .onAppear {\n" + gecik(12) + "            // Bayrak gemisi"),
    ("M3 ActivityView DispatchQueue.main.async sarmalıyla onAppear'da", "Y1", ACT,
     "        .task {\n" + gecik(12, "activity") + "            userVM.getUserItems()\n            userVM.getUserWallet()\n            lfaVM.fetchEquippedItems()\n        }",
     "        .onAppear {\n            DispatchQueue.main.async {\n                userVM.getUserItems()\n                userVM.getUserWallet()\n                lfaVM.fetchEquippedItems()\n            }\n        }"),
    ("M4 LongShortSheet fetch'ler onAppear'a geri döner", "Y1", LS,
     "        .task {\n            // 2026-05-04 — Leverage", "        .onAppear {\n            // 2026-05-04 — Leverage"),
    ("M5 LFAGame fetch'ler onAppear'a geri döner", "Y1", GAME,
     "        .task {\n            lfaVM.fetchEquippedItems()\n            lfaVM.fetchAllBadgeSlots()",
     "        .onAppear {\n            lfaVM.fetchEquippedItems()\n            lfaVM.fetchAllBadgeSlots()"),
    ("M6 LFAButton tek-atım kapısı onAppear'a geri döner", "Y1", BTN,
     "            .task {\n" + gecik(16, "lfabutton") + "                guard !hasLoaded else { return }",
     "            .onAppear {\n" + gecik(16, "lfabutton") + "                guard !hasLoaded else { return }"),
    ("M7 ItemStageView dört fetch onAppear'a geri döner", "Y1", STAGE,
     "        .task {\n            // Üyelik + slot durumu", "        .onAppear {\n            // Üyelik + slot durumu"),
    ("M8 LFABadgeSection onAppear'a geri döner", "Y1", BADGE,
     "        .task {\n" + gecik(12) + "            lfaVM.fetchBadgeStatus()", "        .onAppear {\n" + gecik(12) + "            lfaVM.fetchBadgeStatus()"),
    ("M9 onAppear(perform:) kalıbıyla kaçış", "Y1", MODE,
     "        .task {\n            lfaVM.fetchEquippedItems()\n        }",
     "        .onAppear(perform: {\n            lfaVM.fetchEquippedItems()\n        })"),
    ("M10 LFAEquipmentSection çağrı silinir (eksiltme)", "Y2", EQUIP,
     "        .task {\n" + gecik(12, "lfaequip") + "            lfaVM.fetchAllBadgeSlots()\n        }", ""),
    ("M11 CryptoEquipmentView çağrı onChange'e kaçar", "Y2", CEV,
     "        .task {\n            lfaVM.fetchCryptoEquippedItems()\n        }",
     "        .onChange(of: showPickerSheet) { _, _ in\n            lfaVM.fetchCryptoEquippedItems()\n        }"),
    ("M12 VM doktrin uzlaştırması düşer", "Y3", VM,
     "// Badge slotları taze — kimlik item'ı burada olabilir, doktrini uzlaştır.\n                self?.syncWornDoctrine()\n",
     "// Badge slotları taze — kimlik item'ı burada olabilir, doktrini uzlaştır.\n"),
    ("M13 VM ağ çağrısı düşer", "Y3", VM,
     "                LFAService.shared.getAllBadgeSlots(bearerToken: token)",
     "                LFAService.shared.getBadgeSlotsCached(bearerToken: token)"),
    ("M14 çek-yenile fetchAllBadgeSlots'u bırakır", "Y4", ACT,
     "                lfaVM.fetchBadgeStatus()\n                lfaVM.fetchAllBadgeSlots()\n                QuestHomeViewModel.shared.fetch()",
     "                lfaVM.fetchBadgeStatus()\n                QuestHomeViewModel.shared.fetch()"),
    ("M15 pasif seçimi sonrası tazeleme düşer", "Y4", GAME,
     "                        lfaVM.selectPassive(slot: 1, itemCode: passive) {\n                            lfaVM.fetchAllBadgeSlots()\n                        }",
     "                        lfaVM.selectPassive(slot: 1, itemCode: passive) {}"),
    ("M16 ölçüm betiği alarm'sız", "Y5", OLC,
     "perl -e 'alarm 1400; exec @ARGV' \\\n    ", ""),
    ("M17 okuyucu sembol dökümünü bırakır", "Y5", OKU,
     "def semboller(", "def sembol_yok("),
    ("M18 Pro grafiği gövdeye geri döner (body TradingChart kurar)", "Y6", PRO,
     "                            proGrafik\n                            .frame(height: normalizeHeight(260))",
     "                            TradingChart(candles: marketVM.candles, symbol: symbol, interval: selectedInterval,\n"
     "                                         dil: AppLocale.paraDili, tintHex: chartTintHex)\n"
     "                            .frame(height: normalizeHeight(260))"),
    ("M19 Pro bayrağı true doğar", "Y6", PRO,
     "@State private var proGrafikHazir = false", "@State private var proGrafikHazir = true"),
    ("M20 Pro grafiği aynı turda (async düşer)", "Y6", PRO,
     "if !proGrafikHazir { DispatchQueue.main.async { proGrafikHazir = true } }",
     "if !proGrafikHazir { proGrafikHazir = true }"),
    ("M21 Pro yer tutucu piksel çizer", "Y6", PRO,
     "        } else {\n            Color.clear\n        }\n    }\n\n    @ViewBuilder\n    private var proChartState",
     "        } else {\n            ProgressView()\n        }\n    }\n\n    @ViewBuilder\n    private var proChartState"),
    ("M22 Pro filigranı düşer (eksiltme)", "Y6", PRO,
     "                            .simulatedChartWatermark()\n", ""),
    ("M23 Pro yer tutucu yüksekliği değişir", "Y6", PRO,
     "                            proGrafik\n                            .frame(height: normalizeHeight(260))",
     "                            proGrafik\n                            .frame(height: normalizeHeight(240))"),
    ("M24 CharacterHeroCard signal/envanter fetch onAppear'a geri döner", "Y7", HERO,
     "        .task {\n" + gecik(12) + "            signalVM.fetchSignalProgress()\n            userVM.getUserItems()\n        }",
     "        .onAppear {\n" + gecik(12) + "            signalVM.fetchSignalProgress()\n            userVM.getUserItems()\n        }"),
    ("M25 TrueMindCard fetchIfStale onAppear'a geri döner", "Y7", TMC,
     "        .task {\n" + gecik(12) + "            vm.fetchIfStale()\n        }", "        .onAppear {\n" + gecik(12) + "            vm.fetchIfStale()\n        }"),
    ("M26 QuestStripView karanlık dalı onAppear'a geri döner", "Y7", QSV,
     "                .task {\n" + gecik(20) + "                    vm.fetchIfStale()\n                }",
     "                .onAppear {\n" + gecik(20) + "                    vm.fetchIfStale()\n                }"),
    ("M27 Pro kökü mum akışı onAppear'a geri döner", "Y7", PRO,
     "                .task {\n" + gecik(20, "cryptoview") + "                    // Aynı turda kaybolan görünüm",
     "                .onAppear {\n" + gecik(20, "cryptoview") + "                    // Aynı turda kaybolan görünüm"),
    ("M28 ActivityView PnL çağrısı silinir (eksiltme)", "Y2", ACT,
     "        .task {\n" + gecik(12) + "            pnlStatsVM.getPnlStats()\n        }\n", ""),
    ("M29 DailyChallenge fetchToday onAppear'a geri döner", "Y7", DCC,
     "            .task {\n" + gecik(16) + "                vm.fetchToday()\n            }", "            .onAppear {\n" + gecik(16) + "                vm.fetchToday()\n            }"),
    ("C1 yorumda fetchAllBadgeSlots onAppear'da anılır (maske)", None, EQUIP,
     "        .task {\n" + gecik(12, "lfaequip") + "            lfaVM.fetchAllBadgeSlots()\n        }",
     "        .onAppear {\n            // lfaVM.fetchAllBadgeSlots() burada DEĞİL, aşağıdaki .task'ta\n        }\n        .task {\n" + gecik(12, "lfaequip") + "            lfaVM.fetchAllBadgeSlots()\n        }"),
    ("C2 .task(priority:) argümanlı kalıp", None, EQUIP,
     "        .task {\n" + gecik(12, "lfaequip") + "            lfaVM.fetchAllBadgeSlots()\n        }",
     "        .task(priority: .userInitiated) {\n" + gecik(12, "lfaequip") + "            lfaVM.fetchAllBadgeSlots()\n        }"),
    ("M30 LFABadgeSection çapası Group'a geri döner", "Y8", BADGE,
     "        VStack(spacing: 0) {\n            Color.clear.frame(height: 0)\n            if let badge",
     "        Group {\n            if let badge"),
    ("M31 LFABadgeSection çapa düğümü düşer (VStack boş kalabilir)", "Y8", BADGE,
     "        VStack(spacing: 0) {\n            Color.clear.frame(height: 0)\n", "        VStack(spacing: 0) {\n"),
    ("M32 çapa ile .task arasına değiştirici girer", "Y8", BADGE,
     "        }\n        // Blok 263 — ağ çağrısı ilk kuruluş turundan sonraki tura (`.task`),",
     "        }\n        .padding(.top, 0)\n        // Blok 263 — ağ çağrısı ilk kuruluş turundan sonraki tura (`.task`),"),
    ("M33 PnL kartı çapası Group'a geri döner", "Y8", ACT,
     "        VStack(spacing: 0) {\n            Color.clear.frame(height: 0)\n            if hasSignal || pnlStatsVM.isLoading {",
     "        Group {\n            if hasSignal || pnlStatsVM.isLoading {"),
    ("M34 OrderStandingStrand istisnası kapanır (kardeş isteği bırakır)", "Y8", PUR,
     "        .onAppear {\n            ordersVM.fetchIfStale()\n            // Birikim diff",
     "        .onAppear {\n            // Birikim diff"),
    ("M35 OrderPresenceCard else dalı düşer (Group boş kalabilir)", "Y8", OPC,
     "            } else {\n                Color.clear.frame(height: 0)\n            }\n        }\n        // Blok 263 — ağ çağrısı ilk kuruluş turundan sonraki tura (`.task`); davranış aynen.\n        .task {",
     "            }\n        }\n        // Blok 263 — ağ çağrısı ilk kuruluş turundan sonraki tura (`.task`); davranış aynen.\n        .task {"),
    ("M36 OrderPresenceCard else dalı EmptyView olur", "Y8", OPC,
     "            } else {\n                Color.clear.frame(height: 0)\n            }\n        }\n        // Blok 263 — ağ çağrısı ilk kuruluş turundan sonraki tura (`.task`); davranış aynen.\n        .task {",
     "            } else {\n                EmptyView()\n            }\n        }\n        // Blok 263 — ağ çağrısı ilk kuruluş turundan sonraki tura (`.task`); davranış aynen.\n        .task {"),
    ("C3 LFABadgeSection çapa .task(priority:) ile", None, BADGE,
     "        .task {\n" + gecik(12) + "            lfaVM.fetchBadgeStatus()",
     "        .task(priority: .userInitiated) {\n" + gecik(12) + "            lfaVM.fetchBadgeStatus()"),
    ("C4 boş kalabilen Group ağ çağrısız görev taşır (yeşil)", None, PUR,
     "        .onAppear { ordersVM.fetchIfStale() }\n    }\n}", "        .onAppear { _ = ordersVM.available }\n    }\n}"),
]


def kum_havuzu(kok: Path):
    for d in DOSYALAR:
        hedef = kok / d
        hedef.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(KOK / d, hedef)
    nobet = kok / "tools" / "perf" / NOBET.name
    nobet.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(NOBET, nobet)
    return nobet


def kos(nobet: Path, kok: Path):
    r = subprocess.run([sys.executable, str(nobet)], capture_output=True, text=True, cwd=kok)
    return r.returncode, r.stdout + r.stderr


def main():
    gercek_once = {d: (KOK / d).read_bytes() for d in DOSYALAR}
    beklenen = sum(1 for m in MUTASYONLAR if m[1] is not None)
    with tempfile.TemporaryDirectory(prefix="ilk-dokunus-mut-") as tmp:
        kok = Path(tmp)
        nobet = kum_havuzu(kok)
        rc, cikti = kos(nobet, kok)
        if rc != 0:
            print("🔴 KONTROL: nöbet mutasyonsuz kopyada yeşil değil —\n" + cikti)
            return 1
        gecen = kontrol = 0
        for ad, yasa, dosya, eski, yeni in MUTASYONLAR:
            p = kok / dosya
            metin = p.read_text(encoding="utf-8")
            if eski not in metin:
                print("🔴 %s: bozulacak metin kaynakta YOK — sınav bayat." % ad)
                continue
            p.write_text(metin.replace(eski, yeni, 1), encoding="utf-8")
            rc, cikti = kos(nobet, kok)
            p.write_text(metin, encoding="utf-8")
            if yasa is None:
                if rc == 0:
                    kontrol += 1
                    print("✅ %s → YEŞİL kaldı" % ad)
                else:
                    print("🔴 %s → kontrol KIRMIZI oldu (rc=%d)\n%s" % (ad, rc, cikti))
            elif rc == 1 and (yasa + " ") in cikti:
                gecen += 1
                print("✅ %s → KIRMIZI (%s)" % (ad, yasa))
            else:
                print("🔴 %s → nöbet %s yasasını YAKALAMADI (rc=%d)\n%s" % (ad, yasa, rc, cikti))
        (kok / EQUIP).unlink()
        rc, cikti = kos(nobet, kok)
        vakum = rc == 1 and "Y0" in cikti
        print("%s V1 dosya yok → %s" % ("✅" if vakum else "🔴", "KIRMIZI (Y0)" if vakum else "yeşil kaldı"))
        shutil.copy2(KOK / EQUIP, kok / EQUIP)
        rc, _ = kos(nobet, kok)
    gercek_sonra = {d: (KOK / d).read_bytes() for d in DOSYALAR}
    dokunulmadi = gercek_once == gercek_sonra
    kontrol_n = sum(1 for m in MUTASYONLAR if m[1] is None)
    print("── %d/%d mutasyon kırmızı · kontrol %d/%d yeşil · vakum %s · geri yüklemede nöbet %s · gerçek ağaç %s"
          % (gecen, beklenen, kontrol, kontrol_n, "✅" if vakum else "🔴",
             "YEŞİL" if rc == 0 else "KIRMIZI", "dokunulmadı ✅" if dokunulmadi else "DEĞİŞTİ 🔴"))
    return 0 if gecen == beklenen and kontrol == kontrol_n and vakum and rc == 0 and dokunulmadi else 1


_kod = main()
sys.exit(_kod)
