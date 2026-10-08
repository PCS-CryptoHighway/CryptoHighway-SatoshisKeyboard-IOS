#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — sk_kabuk_sozlesme_guard.py

Her mutasyon KENDİ yasasını kırmalıdır. Yeşil kalan bir mutasyon üç şeyden
birini söyler: kural iki yerde yaşıyor · iddia yanlış bloğu eşleştiriyor ·
ya da nöbet o yasayı hiç aramıyor.

⚠ Mutasyon YORUMA yazılmaz — nöbet yorumları ayıklar, yoruma yazılan sahte
ihlal görünmez ve sınav nöbeti haksız yere suçlar.
⚠ Bu dosya nöbet DEĞİLDİR: koşucunun keşif deseni (`sys.exit(main( ))`)
  bilerek taşınmaz, çünkü kaynağı YAZAN bir betik süite paralel giremez.
"""
import shutil
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KABUK = KOK / "CryptoHighway" / "SK" / "Kabuk"
KAYNAK = KABUK / "SKDunya.swift"
KOK_KABUK = KABUK / "SKKokKabuk.swift"
UST_BAR = KABUK / "SKUstBar.swift"
CRYPTO = KOK / "CryptoHighway" / "View" / "Main" / "Terminal" / "CryptoView.swift"
SIGNAL = KOK / "CryptoHighway" / "View" / "Main" / "Signal" / "Signal.swift"
DOSYALAR = (KAYNAK, KOK_KABUK, UST_BAR, CRYPTO, SIGNAL)
SETTER = "guard yeni != dunya else { kendiTusu(yeni); return }"
NOBET = Path(__file__).with_name("sk_kabuk_sozlesme_guard.py")

MUTASYONLAR = [
    ("M1 bir çip düştü (EVENTS)", "Y1",
     '        .init(ad: "EVENTS",       hedef: .yol(.events)),\n',
     ''),
    ("M2 ray sırası bozuldu (Pro: ACTIVITY ↔ ITEM TERMINAL)", "Y1",
     '        .init(ad: "ACTIVITY",        hedef: .yol(.activity)),\n'
     '        .init(ad: "ITEM TERMINAL",   hedef: .yol(.itemTerminal)),\n',
     '        .init(ad: "ITEM TERMINAL",   hedef: .yol(.itemTerminal)),\n'
     '        .init(ad: "ACTIVITY",        hedef: .yol(.activity)),\n'),
    ("M3 pil etiketi değişti (DŌJŌ → DOJO)", "Y2",
     '.init(anahtar: "dojo", etiket: "DŌJŌ")',
     '.init(anahtar: "dojo", etiket: "DOJO")'),
    ("M4 kendi tuşu ötekilerde yine çekmece", "Y3",
     "        self == .pro ? .coinDongusu : .tepeYenile",
     "        self == .pro ? .coinDongusu : .cekmece"),
    # 🔴 BEŞİNCİ MUTASYON SÖKÜCÜYÜ ÖLÇER, LİSTEYİ DEĞİL: gerçek çipi silip
    #    aynı satırı YORUM olarak geri koyar. Nöbet yorumu kod sayarsa yeşil
    #    kalır ve o gün sahte bir yeşil üretiyor demektir.
    ("M5 çip yoruma taşındı (SEFER)", "Y1",
     '        .init(ad: "SEFER",           hedef: .yol(.sefer)),\n',
     '        // .init(ad: "SEFER",           hedef: .yol(.sefer)),\n'),
    # ── Reader KARARI 2026-09-23: tekrar basış ÇEKMECE AÇMAZ ──────────────
    ("M6 enum'a `cekmece` vakası geri döndü", "Y3",
     "    case tepeYenile\n    case coinDongusu\n",
     "    case tepeYenile\n    case cekmece\n    case coinDongusu\n"),
    ("M7 tekrar basış çekmece açar (sayaç yerine)", "Y4",
     "            hapticFeedback()\n            tekrarBasis[d, default: 0] += 1\n",
     "            hapticFeedback()\n            cekmeceAcik = true\n", "kok"),
    ("M8 tekrar basış sayaçla BİRLİKTE çekmece açar", "Y4",
     "            tekrarBasis[d, default: 0] += 1\n",
     "            tekrarBasis[d, default: 0] += 1\n            cekmeceAcik = true\n", "kok"),
    ("M9 sayaç yığına inmiyor", "Y4",
     "        .environment(\\.skTekrarBasis, tekrar)\n", "", "kok"),
    ("M10 Pro'nun coin döngüsü düştü", "Y4",
     "            router.proCoinCycleCounter += 1\n        case .tepeYenile:",
     "        case .tepeYenile:", "kok"),
    ("M11 kök çekmece açıcıyı yayınlamıyor", "Y5",
     "            .environment(\\.skCekmeceAc, { cekmeceAcik = true })\n", "", "kok"),
    ("M12 üst çubuğun çekmece düğmesi söküldü", "Y5",
     "                hapticFeedback()\n                cekmeceAc()\n",
     "                hapticFeedback()\n", "bar"),
]

# ── DENETİM 2026-09-24 (orkestra, `DENETIM-DORT-TESLIMAT-2026-09-24.md` A):
#    ilk nöbet bu 15 bozmanın 14'ünde YEŞİL kaldı. Adları denetçininki
#    (B = bypass.py, X = denetci_mutasyon.py); hepsi kırmızı yakmalı.
#    Çok parçalı bozma: `eski` yerine [(eski, yeni), …] listesi.
MUTASYONLAR += [
    ("B1 setter tekrar basışta çekmece açar", "Y4a",
     SETTER, "guard yeni != dunya else { cekmeceAcik = true; return }", "kok"),
    ("B2 setter kendiTusu ile BİRLİKTE çekmece açar", "Y4a",
     SETTER, "guard yeni != dunya else { cekmeceAcik = true; kendiTusu(yeni); return }", "kok"),
    ("B3 üst çubuk sayaç değişiminde çekmece açar", "Y5b",
     # Çapa I4-K2'de tazelendi: köprü E-2'den beri kökte, sayacı `let` alır
     # (DENETIM-M1B #47); eski çapa `@Environment(\.skTekrarBasis)` yoktu.
     [("    let tekrarBasis: Int\n",
       "    let tekrarBasis: Int\n"
       "    @Environment(\\.skCekmeceAc) private var cekmeceAcici\n"),
      ("                userVM.getUnreadNotificationCount()\n",
       "                userVM.getUnreadNotificationCount()\n                cekmeceAcici()\n")], "bar"),
    ("B4 tekrar basış kendiTusu'na hiç gitmez", "Y4a",
     SETTER, "guard yeni != dunya else { return }", "kok"),
    ("X1 çekmeceyi FARKLI ADLI yardımcıyla açar", "Y4b",
     [("            tekrarBasis[d, default: 0] += 1\n        }\n",
       "            tekrarBasis[d, default: 0] += 1\n            menuyuGoster()\n        }\n"),
      ("    /// DEBUG-ONLY ölçüm satırı",
       "    private func menuyuGoster() { cekmeceAcik = true }\n\n    /// DEBUG-ONLY ölçüm satırı")], "kok"),
    ("X2 setter kendiTusu'yu atlayıp çekmece açar", "Y4a",
     SETTER, "guard yeni != dunya else { cekmeceAcik = true; return }", "kok"),
    ("X3 ☰ çağrısı yoruma alındı", "Y5b",
     "                hapticFeedback()\n                cekmeceAc()\n",
     "                hapticFeedback()\n                // cekmeceAc()\n", "bar"),
    ("X4 ☰ düğmesi .disabled(true)", "Y5b",
     '            .accessibilityLabel(AppLocale.t("sk.bar.menu", value: "Menu"))\n',
     '            .accessibilityLabel(AppLocale.t("sk.bar.menu", value: "Menu"))\n'
     '            .disabled(true)\n', "bar"),
    ("X5 SKCekmece ağaçtan söküldü", "Y5a",
     "            SKCekmece(acik: $cekmeceAcik)\n", "", "kok"),
    ("X6 Pro ternary ters", "Y4c",
     "        self == .pro ? .coinDongusu : .tepeYenile",
     "        self == .pro ? .tepeYenile : .coinDongusu"),
    ("X7 Pro sayaçları tepeYenile dalına taşındı", "Y4b",
     "        case .coinDongusu:\n            router.proScrollToTopCounter += 1\n"
     "            router.proCoinCycleCounter += 1\n        case .tepeYenile:\n",
     "        case .coinDongusu:\n            break\n        case .tepeYenile:\n"
     "            router.proScrollToTopCounter += 1\n            router.proCoinCycleCounter += 1\n", "kok"),
    ("X8 Pro döngü sırası BTC→SOL→ETH", "Y4d",
     'let coins = ["BTC", "ETH", "SOL"]', 'let coins = ["BTC", "SOL", "ETH"]', "cry"),
    ("X9 üst çubuk yenileme dinleyicisi boşaltıldı", "Y6",
     "                userVM.getUserWallet(forceRefresh: true)\n"
     "                userVM.getUnreadNotificationCount()\n"
     "                signalVM.fetchSignalProgress()\n", "", "bar"),
    ("X10 sayaç artışı if false içinde", "Y4b",
     "            tekrarBasis[d, default: 0] += 1\n        }\n",
     "            if false { tekrarBasis[d, default: 0] += 1 }\n        }\n", "kok"),
    ("X11 sekme sabit 0 sayaç alır", "Y4e",
     "tekrar: tekrarBasis[d, default: 0],",
     "tekrar: 0,", "kok"),
    # ── bu turun ekleri: yön, toggle, akış ───────────────────────────────
    ("E1 Pro döngüsü geri yöne (idx - 1)", "Y4d",
     "let next = coins[(idx + 1) % coins.count]",
     "let next = coins[(idx + coins.count - 1) % coins.count]", "cry"),
    ("E2 tekrar basış çekmeceyi .toggle() ile açar", "Y4b",
     "            tekrarBasis[d, default: 0] += 1\n        }\n",
     "            tekrarBasis[d, default: 0] += 1\n            cekmeceAcik.toggle()\n        }\n", "kok"),
    ("E3 ☰ düğmesi .allowsHitTesting(false)", "Y5b",
     '            .accessibilityLabel(AppLocale.t("sk.bar.menu", value: "Menu"))\n',
     '            .accessibilityLabel(AppLocale.t("sk.bar.menu", value: "Menu"))\n'
     '            .allowsHitTesting(false)\n', "bar"),
    ("E4 Signal tekrar basışta yenilemez", "Y6",
     "                    refreshView(ustBarTazeler: true)\n                    #if DEBUG\n",
     "                    #if DEBUG\n", "sig"),
    ("E5 Signal tekrar basışta tepeye kaymaz", "Y6",
     "                    withAnimation(RDLMotion.honest(.easeInOut(duration: 0.28))) {\n                        proxy.scrollTo(Self.tepeCapasi, anchor: .top)\n                    }\n",
     "                    withAnimation(RDLMotion.honest(.easeInOut(duration: 0.28))) {\n                    }\n", "sig"),
    ("E6 Signal sayacı okumaz", "Y6",
     "    @Environment(\\.skTekrarBasis) private var tekrarBasis\n",
     "    private var tekrarBasis = 0\n", "sig"),
    # Çapa I4-K2'de tazelendi: köprü çubukta değil KÖKTE tek yerde (#47).
    ("E7 üst çubuk köprüsü kökten söküldü", "Y6",
     "            .modifier(SKUstBarKoprusu(tekrarBasis: tekrarBasis.values.reduce(0, +)))\n", "", "kok"),
    ("E8 tekrar basış dünyanın değil hep Signal'in sayacını artırır", "Y4b",
     "            tekrarBasis[d, default: 0] += 1\n        }\n",
     "            tekrarBasis[.signal, default: 0] += 1\n        }\n", "kok"),
    # ── Reader 2026-09-24: fren + çift istek ────────────────────────────
    ("F1 fren söküldü (guard gitti)", "Y4b",
     "            guard Self.frenGecer(simdi: simdi, son: sonTekrarBasis[d]) else {\n",
     "            if false {\n", "kok"),
    ("F2 fren süresi 0", "Y4f",
     "static let tekrarBasisFreni: TimeInterval = 0.5",
     "static let tekrarBasisFreni: TimeInterval = 0", "kok"),
    ("F3 fren kararı hep geçer", "Y4f",
     "        return simdi.timeIntervalSince(son) >= tekrarBasisFreni\n",
     "        return true\n", "kok"),
    ("F4 fren kararı ters (<)", "Y4f",
     "simdi.timeIntervalSince(son) >= tekrarBasisFreni",
     "simdi.timeIntervalSince(son) < tekrarBasisFreni", "kok"),
    ("F5 fren son basışı kaydetmiyor", "Y4b",
     "            sonTekrarBasis[d] = simdi\n", "", "kok"),
    ("F6 Signal tekrar basışta tam refreshView (çift istek geri)", "Y6",
     "                    refreshView(ustBarTazeler: true)\n",
     "                    refreshView()\n", "sig"),
    ("F7 refreshView seriyi koşulsuz ister", "Y6",
     "            if !ustBarTazeler { signalVM.fetchSignalProgress() }\n",
     "            signalVM.fetchSignalProgress()\n", "sig"),
    ("F8 Signal tekrar basışta seriyi doğrudan ister", "Y6",
     "                    refreshView(ustBarTazeler: true)\n",
     "                    refreshView(ustBarTazeler: true)\n                    signalVM.fetchSignalProgress()\n", "sig"),
    ("F9 aşağı çekip yenileme üst çubuk kipine düştü", "Y6",
     "eylem: { refreshView() }", "eylem: { refreshView(ustBarTazeler: true) }", "sig"),
    # ── M3 varışı (I4-K 2026-09-28) ─────────────────────────────────────
    ("V1 M3 çipi henuzYok'a geri düştü (VOTE)", "Y7",
     '        .init(ad: "VOTE",              hedef: .yol(.vote)),\n',
     '        .init(ad: "VOTE",              hedef: .henuzYok("M3")),\n'),
    ("V2 M3 çipi yanlış yola bağlandı (ARCADE → games)", "Y7",
     '        .init(ad: "ARCADE",       hedef: .yol(.arcade)),\n',
     '        .init(ad: "ARCADE",       hedef: .yol(.games)),\n'),
    # ── M4 varışı (I5-0 2026-09-29) ─────────────────────────────────────
    ("V3 M4 çipi henuzYok'a geri düştü (LASER)", "Y8",
     '        .init(ad: "LASER",           hedef: .yol(.laser)),\n',
     '        .init(ad: "LASER",           hedef: .henuzYok("M4")),\n'),
    ("V4 PVP eski M3 etiketine döndü", "Y8",
     '        .init(ad: "PVP",      hedef: .yol(.arenaDuel)),\n',
     '        .init(ad: "PVP",      hedef: .henuzYok("M3")),\n'),
]
# ── sk-gezinme 2026-09-26 (DENETIM-GEZINME A2 · A4 · A5 · A7 · A8 · N2–N6) ──
DUNYA_KOKU = KABUK / "SKDunyaKoku.swift"
LFA = KOK / "CryptoHighway" / "View" / "Main" / "Game" / "LFAPlayView.swift"
SK_KABUK_SW = KABUK / "SKKabuk.swift"
MUTASYONLAR += [
    ("G1 Pro tepe dinleyicisi eski `\"top\"` işaretine döndü", "Y4d",
     '                        proxy.scrollTo(Self.sayfaTepesi, anchor: .top)\n                    }\n                }\n                .onChange(of: skTepeye)',
     '                        proxy.scrollTo("top", anchor: .top)\n                    }\n                }\n                .onChange(of: skTepeye)', "cry"),
    ("G2 gerçek tepe işareti HeaderView'ın altına taşındı", "N2",
     [("                    Color.clear.frame(height: 1).id(Self.sayfaTepesi)\n", ""),
      ("                    ProCoinCard(\n", "                    Color.clear.frame(height: 1).id(Self.sayfaTepesi)\n                    ProCoinCard(\n")], "cry"),
    ("G3 setter dünya girişinde tepeye kanalını yayınlamıyor", "N3",
     "                tepeye[yeni, default: 0] += 1\n", "", "kok"),
    ("G4 setter değişim zamanını yazmıyor (çift dokunuş penceresi ölü)", "N3",
     "                sonDunyaDegisimi = Date()\n", "", "kok"),
    ("G5 tepeye kanalı yığına inmiyor", "N3",
     "        .environment(\\.skTepeye, tepe)\n", "", "kok"),
    ("G6 CryptoView tepeye kanalında yeniliyor", "N3",
     "                    withTransaction(t) {\n                        proxy.scrollTo(Self.sayfaTepesi, anchor: .top)\n                    }\n                }\n                // Coachmark",
     "                    withTransaction(t) {\n                        proxy.scrollTo(Self.sayfaTepesi, anchor: .top)\n                    }\n                    handleRefresh(isForced: false)\n                }\n                // Coachmark", "cry"),
    ("G7 CryptoView tepeye kanalı animasyonlu", "N3",
     "                    var t = Transaction()\n                    t.disablesAnimations = true\n                    withTransaction(t) {\n                        proxy.scrollTo(Self.sayfaTepesi, anchor: .top)",
     "                    var t = Transaction()\n                    withTransaction(t) {\n                        proxy.scrollTo(Self.sayfaTepesi, anchor: .top)", "cry"),
    ("G8 Signal tepeye kanalını dinlemiyor", "N3",
     "                .onChange(of: tepeye) { _, _ in\n                    var t = Transaction()\n                    t.disablesAnimations = true\n                    withTransaction(t) {\n                        proxy.scrollTo(Self.tepeCapasi, anchor: .top)\n                    }\n                }\n",
     "", "sig"),
    ("G9 Signal tepeye kanalında yeniliyor", "N3",
     "                        proxy.scrollTo(Self.tepeCapasi, anchor: .top)\n                    }\n                }\n            }\n        }\n    }",
     "                        proxy.scrollTo(Self.tepeCapasi, anchor: .top)\n                    }\n                    refreshView()\n                }\n            }\n        }\n    }", "sig"),
    ("G10 çift dokunuş penceresi 0 (hep kendi tuşu)", "Y4g",
     "static let ciftDokunusPenceresi: TimeInterval = 0.4",
     "static let ciftDokunusPenceresi: TimeInterval = 0", "kok"),
    ("G11 çift dokunuş kararı hep false", "Y4g",
     "        return simdi.timeIntervalSince(degisim) < ciftDokunusPenceresi\n",
     "        return false\n", "kok"),
    ("G12 çift dokunuş dalı coin döngüsünü de ateşliyor", "Y4b",
     "            tepeye[d, default: 0] += 1\n            Self.tekrarBasisProbu(d, kademe: \"ciftDokunusTepeye\",",
     "            tepeye[d, default: 0] += 1\n            router.proCoinCycleCounter += 1\n            Self.tekrarBasisProbu(d, kademe: \"ciftDokunusTepeye\",", "kok"),
    ("G13 iki aşama düştü (kaydırılmışken de ikinci kademe)", "Y4b",
     "        if Self.tusKademesi(ofset: SKUstKayma.icin(d).ofset) == .tepeye {\n",
     "        if false {\n", "kok"),
    ("G13b kaydırılmışken tepeye + yenileme birlikte (Signal eski hâli)", "Y4b",
     "            if d.kendiTusu == .coinDongusu { router.proScrollToTopCounter += 1 }\n",
     "            if d.kendiTusu == .coinDongusu { router.proScrollToTopCounter += 1 }\n            tekrarBasis[d, default: 0] += 1\n", "kok"),
    ("G14 kademe kararı ters", "Y4g",
     "        ofset > SKUstKayma.tepePayi ? .tepeye : .ikinciKademe",
     "        ofset > SKUstKayma.tepePayi ? .ikinciKademe : .tepeye", "kok"),
    ("G15 tepe payı 240 (her yerde 'tepede')", "Y4g",
     "    static let tepePayi: CGFloat = 24\n", "    static let tepePayi: CGFloat = 240\n", "kabuk"),
    ("G16 kendi tuşu kapsülü sıfırlamıyor", "Y4b",
     "        NavigatorKuculmesi.skKabuk.sifirla()\n        let simdi = Date()\n",
     "        let simdi = Date()\n", "kok"),
    ("G17 SK kökü bayrağı yazmıyor (HeaderView SK'de geri gelir)", "N4",
     "            .environment(\\.skKabukIcinde, true)\n", "", "koku"),
    ("G18 CryptoView HeaderView'ı bayrağa bakmadan çiziyor", "N4",
     "                    if !skKabukIcinde {\n                        HeaderView(",
     "                    if true {\n                        HeaderView(", "cry"),
    ("G19 LFAPlayView HeaderView'ı bayrağa bakmadan çiziyor", "N4",
     "                if !skKabukIcinde {\n                    HeaderView(",
     "                if true {\n                    HeaderView(", "lfa"),
    ("G20 MainTabView bayrağı yazıyor (Classic'e sızdı)", "N4",
     "    var body: some View {\n        // ─────────────────────────────────────────────────────────────────────\n        // 🔴 XCODE 27 BU ZİNCİRDE VAZGEÇTİ",
     "    @Environment(\\.skKabukIcinde) private var skKabukIcinde\n    var body: some View {\n        // ─────────────────────────────────────────────────────────────────────\n        // 🔴 XCODE 27 BU ZİNCİRDE VAZGEÇTİ", "mtv"),
    ("G21 canlılık noktası üst çubuktan söküldü (eksiltme)", "N4",
     "            canlilikNoktasi\n\n            Spacer(minLength: normalizeWidth(8))",
     "            Spacer(minLength: normalizeWidth(8))", "bar"),
    ("G22 tur tekrar satırı çekmeceden söküldü (eksiltme)", "N4",
     "                if let ekran = Self.turEkrani(dunya, pilDegeri: secenek.anahtar) {\n                    turSatiri(dunya: dunya, ekran: ekran)\n                }\n",
     "", "cek"),
    ("G23 çekmece satırı turu başlatmıyor", "N4",
     "                coachmark.start(ekran)\n", "", "cek"),
    ("G24 tur ⓘ üst çubuğa geri döndü (GUIDE çipi silinir)", "N4",
     # Çapa I4-K2'de tazelendi (girinti 12; I4-K "İDDİA TUTMADI" kaydı).
     "            zilDugmesi\n",
     "            zilDugmesi\n            CoachmarkReplayButton(screen: .pro)\n", "bar"),
    # ── I4-K2 (denetim EKSİLTME 2026-10-01) ──────────────────────────────
    ("K1 SIGNAL BOARD henuzYok'a geri düştü", "Y9",
     '        .init(ad: "SIGNAL BOARD", hedef: .yol(.skSinyalTahtasi)),\n',
     '        .init(ad: "SIGNAL BOARD", hedef: .henuzYok("M3")),\n'),
    ("K2 LIVE FLOW köke geri döndü (görünmez çip)", "Y9",
     '        .init(ad: "LIVE FLOW",    hedef: .yol(.skAkis)),\n',
     '        .init(ad: "LIVE FLOW",    hedef: .kok),\n'),
    ("K3 MINERIFT kapısı ölçülmüyor", "Y10",
     "        if !FeatureGate.riftSurfaceEnabled { k.insert(.rift) }\n", "", "kapi"),
    ("K4 CLASH kapısı yanlış yola bağlı", "Y10",
     "        case .clash:       return .clash\n", "        case .games:       return .clash\n"),
    ("K5 ray kapalı çipte ekranı açıyor (404 menüsü)", "Y10",
     "            if kapali {\n                kapaliSoyle(cip)\n            } else {\n",
     "            if false {\n                kapaliSoyle(cip)\n            } else {\n", "ray"),
    ("K5b kapalı çip sessiz (neden söylenmiyor)", "Y10",
     '                "message": SKKabukMetin.t("kabuk.kapi.ipucu"),\n', "", "ray"),
    ("K6 kök belirişi kapıları tazelemiyor", "Y10",
     "        SKKapiDurumu.ortak.tazele()\n", "", "katman"),
    ("K7 Train varsayılanı LESSONS'a döndü", "Y11",
     '                         bilgiKimligi: "pill.mid",\n                         acikVarsayilan: "dojo")',
     '                         bilgiKimligi: "pill.mid")'),
    ("K8 rozet claim'i Train'e gösteriyor (yanlış kapı)", "Y12",
     "        if toplanacak > 0 { return d == .pro ? (toplanacak, .claim) : nil }\n",
     "        if toplanacak > 0 { return d == .train ? (toplanacak, .claim) : nil }\n", "nav"),
    ("K8b Train nabzını Pro'ya gösteriyor (yanlış kapı)", "Y12",
     "        if trainNabiz > 0 { return d == .train ? (trainNabiz, .notice) : nil }\n",
     "        if trainNabiz > 0 { return d == .pro ? (trainNabiz, .notice) : nil }\n", "nav"),
    ("K9 rozet iki dünyada birden (tek rozet kuralı)", "Y12",
     "        if seriRiskte { return d == .train ? (1, .notice) : nil }\n",
     "        if seriRiskte && d == .train { return (1, .notice) }\n", "nav"),
    ("K10 Signal pozisyonu yine Signal'i istiyor (ölü dokunuş)", "Y13",
     "                SKKabukDurumu.ortak.dunyaKokuneGit(.terminal, pil: nil, router: router)\n",
     "                router.navigateToTerminal(.signal)\n", "koku"),
    ("K11 açık çipte dünya tuşu köke dönmüyor", "Y4b",
     "        if durum.acikCipiKapat(d) {\n            NavigatorKuculmesi.skKabuk.sifirla()\n            return\n        }\n",
     "", "kok"),
]
HEDEF = {"dunya": KAYNAK, "kok": KOK_KABUK, "bar": UST_BAR, "cry": CRYPTO, "sig": SIGNAL,
         "koku": DUNYA_KOKU, "lfa": LFA, "kabuk": SK_KABUK_SW,
         "mtv": KOK / "CryptoHighway" / "View" / "MainTabView.swift",
         "cek": KABUK / "SKCekmece.swift",
         "kapi": KABUK / "SKKapiDurumu.swift", "ray": KABUK / "SKRaySatiri.swift",
         "katman": KABUK / "SKKokKatmani.swift", "nav": KABUK / "SKAltNavigator.swift"}
DOSYALAR = DOSYALAR + (DUNYA_KOKU, LFA, SK_KABUK_SW, HEDEF["mtv"], HEDEF["cek"],
                       HEDEF["kapi"], HEDEF["ray"], HEDEF["katman"], HEDEF["nav"])


def koş():
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    yedekler = {f: f.with_suffix(".swift.orijinal") for f in DOSYALAR}
    for f, y in yedekler.items():
        shutil.copy2(f, y)
    satirlar, geçen = [], 0
    try:
        kod, _ = koş()
        if kod != 0:
            print("🔴 ÖN KOŞUL — nöbet mutasyondan ÖNCE zaten kırmızı; sınav anlamsız.")
            return 1
        for m in MUTASYONLAR:
            if isinstance(m[2], list):          # (ad, yasa, [(eski, yeni), …], hedef)
                ad, yasa, eski, yeni = m[0], m[1], m[2], None
                dosya = HEDEF[m[3]]
            else:                               # (ad, yasa, eski, yeni[, hedef])
                ad, yasa, eski, yeni = m[:4]
                dosya = HEDEF[m[4]] if len(m) > 4 else KAYNAK
            yedek = yedekler[dosya]
            metin = yedek.read_text(encoding="utf-8")
            parcalar = eski if isinstance(eski, list) else [(eski, yeni)]
            yeni_metin, tuttu = metin, True
            for e, y in parcalar:
                if yeni_metin.count(e) != 1:
                    satirlar.append(f"🔴 {ad:52s} → İDDİA TUTMADI "
                                    f"({yeni_metin.count(e)} eşleşme)")
                    tuttu = False
                    break
                yeni_metin = yeni_metin.replace(e, y, 1)
            if not tuttu:
                continue
            dosya.write_text(yeni_metin, encoding="utf-8")
            if dosya.read_text(encoding="utf-8") == metin:
                satirlar.append(f"🔴 {ad:52s} → DOSYA DEĞİŞMEDİ (koşucu hatası)")
                continue
            kod, çıktı = koş()
            if kod != 0:
                geçen += 1
                ilk = next((s for s in çıktı.splitlines() if "✕" in s), "")
                satirlar.append(f"🟢 {ad:52s} → {yasa} kırıldı  {ilk.strip()[:44]}")
            else:
                satirlar.append(f"🔴 {ad:52s} → {yasa} KIRILMADI (nöbet kör)")
            shutil.copy2(yedek, dosya)
        for f, y in yedekler.items():
            shutil.copy2(y, f)
        kod, son = koş()
        satirlar.append(f"ⓘ  kapanış ölçümü{' ' * 36}→ "
                        f"{'🟢' if kod == 0 else '🔴'} {son.splitlines()[0] if son else ''}")
    finally:
        for f, y in yedekler.items():
            shutil.copy2(y, f)
            y.unlink(missing_ok=True)

    print("═══ MUTASYON KARNESİ — sk_kabuk_sozlesme_guard ═══\n")
    print("\n".join(satirlar))
    print(f"\n{geçen}/{len(MUTASYONLAR)} mutasyon kendi yasasını kırdı.")
    return 0 if geçen == len(MUTASYONLAR) else 1


_kod = main()
sys.exit(_kod)
