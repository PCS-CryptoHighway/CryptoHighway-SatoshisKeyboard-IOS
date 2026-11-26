#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — `x443_ax1_train_guard.py` (#443, 2026-11-20)

Her mutasyon bir kusuru geri getirir; nöbet o iz harfiyle KIRMIZI olmalı. Dosyalar GERÇEKTEN değiştirilir ve her
koşudan sonra bayt bayt geri konur. Koşarken dosya düzenlenmez; alarmla kesilmez.
"""
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
U = KOK / "CryptoHighway"
NOBET = KOK / "tools/numbers/x443_ax1_train_guard.py"
IKI = U / "SK/Bilgi/SKIkiKatman.swift"
OYN = U / "SK/Train/SKDersOynatici.swift"
KART = U / "SK/Train/SKDersKarti.swift"
KOKU = U / "SK/Train/SKTrainKoku.swift"
YUZEY = U / "SK/Bilesen/SKYuzeyKarti.swift"
P03 = U / "SK/Train/SKP03Parcalari.swift"
KOT = U / "SK/Bilesen/SKKotasyonSatiri.swift"
CAGRI = U / "SK/Train/Kalip/SKKalipCagri.swift"
SINYAL = U / "SK/Train/Kalip/SKKalipSinyal.swift"
KABUK = U / "SK/Kabuk/SKKokKabuk.swift"
KOORD = U / "Coordinators/AppCoordinator.swift"
P18T = U / "SK/Train/SKP18PiyasaTablosu.swift"
AKIS = U / "SK/Train/Kalip/SKKalipAkis.swift"
TURD = U / "SK/Train/SKTurDurumu.swift"
P15K = U / "SK/Train/SKP15Karnesi.swift"
P16K = U / "SK/Train/SKP16Karnesi.swift"
P16P = U / "SK/Train/SKP16Parcalari.swift"
P10K = U / "SK/Train/SKP10Karnesi.swift"
P10P = U / "SK/Train/SKP10Parcalari.swift"
P11K = U / "SK/Train/SKP11Karnesi.swift"
P12K = U / "SK/Train/SKP12Karnesi.swift"
P17K = U / "SK/Train/SKP17Karnesi.swift"
P14K = U / "SK/Train/SKP14Kosu.swift"
BOLGE = U / "SK/Train/Kalip/SKKalipBolge.swift"
DEFTER = U / "SK/Train/SKDefter.swift"
KALIPK = U / "SK/Train/SKKalipKarnesi.swift"
MANIP = U / "SK/Ekranlar/Manipulation/SKManipDefterKarti.swift"
ROZET = U / "SK/Bilesen/SKRozet.swift"
CANLI = U / "SK/Bilesen/SKCanliRozeti.swift"
P18K = U / "SK/Train/SKP18Karnesi.swift"
P11O = U / "SK/Train/SKP11GenislikOlcumu.swift"
P10O = U / "SK/Train/SKP10GenislikOlcumu.swift"
P07K = U / "SK/Train/SKP07Karnesi.swift"
P09K = U / "SK/Train/SKP09Karnesi.swift"
TKOK = U / "SK/Terminal/SKTerminalKoku.swift"
FGRAF = U / "SK/Terminal/SKFiyatGrafigi.swift"
AKISP = U / "SK/Terminal/SKAkisPaneli.swift"
UYG = U / "SK/Uyanis/SKUyanisGold.swift"
USTB = U / "SK/Kabuk/SKUstBar.swift"
ARK = U / "SK/Ekranlar/Arcade/SKArcadeKoku.swift"
P09P = U / "SK/Train/SKP09Parcalari.swift"
COINA = U / "Components/CryptoMarket/CoinAction.swift"
STRK = U / "SK/Ekranlar/SKStreakKoku.swift"
ARKB = U / "SK/Ekranlar/Arcade/SKArcadeBilesenleri.swift"
P06P = U / "SK/Train/SKP06Parcalari.swift"
ONB = U / "View/Onboarding/Onboarding.swift"
AUTHO = U / "View/Auth/AuthOptions.swift"
P07P = U / "SK/Train/SKP07Parcalari.swift"
LIKP = U / "SK/Train/Kalip/SKKalipLikidite.swift"
ACT = U / "NewComponents/Activity"
APNL = ACT / "ActivityPnl.swift"
AMKT = ACT / "CryptoMarketActivityCard.swift"
ADLY = ACT / "DailyChallengeActivityCard.swift"
ALFA = ACT / "LFAActivityCard.swift"
AALT = ACT / "ActivityKartAltSatiri.swift"
KULV = U / "SK/Terminal/SKKulvarPaneli.swift"
X469 = U / "SK/Terminal/SKX469RozetOlcumu.swift"
GECM = U / "SK/Terminal/SKIslemGecmisi.swift"
POZP = U / "SK/Terminal/SKPozisyonPaneli.swift"
EMIR = U / "SK/Terminal/SKEmirPaneli.swift"
X490 = U / "SK/Terminal/SKX490PozisyonOlcumu.swift"
ESIK = U / "SK/Esik/SKEsik.swift"
KORUNAN = [ESIK, EMIR, X490, ONB, AUTHO, KULV, X469, GECM, POZP, APNL, AMKT, ADLY, ALFA, AALT, ARKB, P06P, P07P, LIKP, TKOK, FGRAF, AKISP, UYG, USTB, ARK, P09P, COINA, STRK, ROZET, CANLI, MANIP, DEFTER, KALIPK, P18K, P11O, P10O, P07K, P09K, P10K, P10P, P11K, P12K, P17K, P14K, BOLGE, P16P, IKI, OYN, KART, KOKU, YUZEY, P03, KOT, CAGRI, SINYAL, KABUK, KOORD, P18T, AKIS, TURD, P15K, P16K]

KURAL = 'Text(verbatim: "› " + satir)\n                        .rdlYazi(.satirMetni)\n                        .foregroundStyle(Color.rdlSoluk)\n                        .skSatirSarar()'
OVAAT = 'Text(verbatim: ders.kart.vaat)\n                    .rdlYazi(.satirMetni)\n                    .foregroundStyle(Color.rdlMetin)\n                    .skSatirSarar()'
KVAAT = 'Text(verbatim: kart.vaat)\n                    .rdlYazi(.satirMetni)\n                    .foregroundStyle(Color.rdlMetin)\n                    .skSatirSarar()'
BBASLIK = 'Text(verbatim: d.baslik)\n                .rdlYazi(.kartBasligi)\n                .foregroundStyle(Color.rdlAmber)\n                .skSatirSarar()'
SARAR = "        self.multilineTextAlignment(.leading)\n            .fixedSize(horizontal: false, vertical: true)\n"
P03ET = ".skTekSatir()\n                .fixedSize()   // doğal en: sütun etiketin kendisi kadar, ölçek tabanına hiç inmez\n                .frame(minWidth: normalizeWidth(36), alignment: .leading)"
P03SOZ = ".foregroundStyle(sozRengi)\n                    .skSatirSarar()"
P03DEG = ".foregroundStyle(degerRengi)\n                    .lineLimit(1)\n                    .fixedSize()"
KOTET = ".foregroundStyle(Color.rdlSoluk)\n                .skSatirSarar()\n                .frame(minWidth: 0, idealWidth: normalize(Self.etiketAsgari)"

MUT = [
    ("M1 kural satırı yeniden tek satır", OYN, KURAL, KURAL.replace(".skSatirSarar()", ".skTekSatir()"), "C1"),
    ("M2 kural satırı küçülür", OYN, KURAL, KURAL + "\n                        .minimumScaleFactor(0.76)", "C1"),
    ("M3 kural satırı ikinci rol", OYN, KURAL, KURAL.replace(".rdlYazi(.satirMetni)", ".rdlYazi(.satirMetni)\n                        .rdlYazi(.etiket)"), "C1"),
    ("M4 kural satırı elle font", OYN, KURAL, KURAL + "\n                        .font(.system(size: 11))", "C1"),
    ("M5 oynatıcı vaat tek satır", OYN, OVAAT, OVAAT.replace(".skSatirSarar()", ".skTekSatir()"), "C1"),
    ("M6 oynatıcı başlık sarmaz", OYN, ", baslikSarar: true) {", ") {", "C1"),
    ("M7 ders listesi başlık sarmaz", KART, "bilgi: bilgiKimligi, baslikSarar: true)", "bilgi: bilgiKimligi)", "C2"),
    ("M8 ders listesi vaat tek satır", KART, KVAAT, KVAAT.replace(".skSatirSarar()", ".skTekSatir()"), "C2"),
    ("M9 bugünün dersi başlık tek satır", KOKU, BBASLIK, BBASLIK.replace(".skSatirSarar()", ".skTekSatir()"), "C3"),
    ("M10 bugünün dersi vaat tek satır", KOKU, "SKYuzeyDurumu(metin: d.vaat, sarar: true)", "SKYuzeyDurumu(metin: d.vaat)", "C3"),
    ("M11 SKYuzeyKarti dalı tek satır", YUZEY, ".foregroundStyle(Color.rdlMetin)\n                                .skSatirSarar()", ".foregroundStyle(Color.rdlMetin)\n                                .skTekSatir()", "C4"),
    ("M12 cümle sözleşmesi satır sınırı", IKI, SARAR, SARAR.replace("vertical: true)\n", "vertical: true)\n            .lineLimit(2)\n"), "C0"),
    ("M13 cümle sözleşmesi sarmaz", IKI, SARAR, "        self.multilineTextAlignment(.leading)\n", "C0"),
    ("M14 P03 etiket sabit 36", P03, P03ET, ".skTekSatir()\n                .frame(width: normalizeWidth(36), alignment: .leading)", "R1"),
    ("M15 P03 söz tek satır", P03, P03SOZ, ".foregroundStyle(sozRengi)\n                    .skTekSatir()", "R1"),
    ("M16 P03 değer küçülür", P03, P03DEG, ".foregroundStyle(degerRengi)\n                    .skTekSatir()", "R1"),
    ("M17 P03 ızgara HStack'e döner", P03, "Grid(alignment: .leadingFirstTextBaseline", "VStack(alignment: .leading", "R1"),
    ("M18 almadığın satırı sarmaz", CAGRI, "etiketSarar: true) { // #443", "etiketSarar: false) { // #443", "R2"),
    ("M19 kotasyon sarma dalı tek satır", KOT, KOTET, ".foregroundStyle(Color.rdlSoluk)\n                .skTekSatir()\n                .frame(minWidth: 0, idealWidth: normalize(Self.etiketAsgari)", "R2"),
    ("M77 kotasyon üst üste dizilişi yok", KOT, "            ViewThatFits(in: .horizontal) {\n                yanYana\n                ustUste\n            }", "            yanYana", "R2"),
    ("M78 kotasyon etiketi asgarisiz (ezilir)", KOT, ".frame(minWidth: 0, idealWidth: normalize(Self.etiketAsgari), maxWidth: .infinity, alignment: .leading)\n", "", "R2"),
    ("M79 üst üste değer tek satır", KOT, "                    .multilineTextAlignment(.trailing)\n                    .fixedSize(horizontal: false, vertical: true)",
     "                    .lineLimit(1)\n                    .fixedSize()", "R2"),
    ("M24 P03 etiket küçülür (doğal en yok)", P03, P03ET, P03ET.replace("                .fixedSize()   // doğal en: sütun etiketin kendisi kadar, ölçek tabanına hiç inmez\n", ""), "R1"),
    ("M25 kart başlığı Spacer'la eni paylaşır", YUZEY, "                                .layoutPriority(1)   // Spacer'la eni paylaşmaz: cümle tüm satırı kullanır\n", "", "C4"),
    ("M26 P03 söz önceliksiz", P03, ".skSatirSarar()\n                    .layoutPriority(1)", ".skSatirSarar()", "R1"),
    ("M27 Train yığını ortamı kurmaz", KABUK, "        .environment(\\.skKotasyonEtiketiSarar, dunya == .train)\n", "", "R3"),
    ("M28 ortam her dünyada açık", KABUK, ".environment(\\.skKotasyonEtiketiSarar, dunya == .train)", ".environment(\\.skKotasyonEtiketiSarar, true)", "R3"),
    ("M29 ortam varsayılanı true", KOT, "static let defaultValue = false", "static let defaultValue = true", "R3"),
    ("M30 bileşen ortamı okumaz", KOT, "if etiketSarar || ortamSarar {", "if etiketSarar {", "R3"),
    ("M31 P18 vitrini ortamsız", KOORD, "SKP18Vitrini().environment(\\.skKotasyonEtiketiSarar, true)", "SKP18Vitrini()", "R3"),
    ("M32 Train çağrısı ortamı ezer", SINYAL, "deger: SKSanalDolar.fiyat(c.fiyat, dil: AppLocale.paraDili))",
     "deger: SKSanalDolar.fiyat(c.fiyat, dil: AppLocale.paraDili), etiketSarar: false)", "R3"),
    ("M33 P18 başlığı doğal ensiz", P18T, "            .skTekSatir()\n            .fixedSize()\n    }", "            .skTekSatir()\n    }", "R4"),
    ("M34 P18 başlık rozeti alta inmez", P18T, "ViewThatFits(in: .horizontal) {", "Group {", "R4"),
    # #445 / #446 (son tarama 8)
    ("M35 okuma birimi bölünür", IKI, 'with: String(bolunmez))', 'with: " ")', "R5"),
    ("M36 P18 defter satır başına kotasyon", AKIS, "SKBirimListesi(satirlar: kartlar.map { k in", "SKKotasyonListesi(satirlar: kartlar.map { k in", "R6"),
    ("M37 liste etiketi birim değil", KOT, "Text(verbatim: SKOkumaBirimi.bir(s.etiket))", "Text(verbatim: s.etiket)", "R6"),
    ("M38 liste tek diziliş seçmez", KOT, "        ViewThatFits(in: .horizontal) {\n            VStack(alignment: .leading, spacing: normalizeHeight(6)) {\n                ForEach(satirlar)",
     "        Group {\n            VStack(alignment: .leading, spacing: normalizeHeight(6)) {\n                ForEach(satirlar)", "R6"),
    ("M39 liste etiketi küçülür", KOT, "etiket(s).skSatirSarar()", "etiket(s).skTekSatir()", "R6"),
    ("M40 liste yan yana dalı doğal ensiz", KOT, "                        deger(s).lineLimit(1).fixedSize()\n", "                        deger(s).lineLimit(1)\n", "R6"),
    ("M41 tur başlığı tek satır", TURD, "                    .skSatirSarar()\n                    .layoutPriority(1)\n                Spacer(minLength: 0)",
     "                    .skTekSatir()\n                    .layoutPriority(1)\n                Spacer(minLength: 0)", "R7"),
    ("M42 tur etiketi ikinci boy", TURD, "                Spacer(minLength: 0)\n                // P06 d2",
     "                Text(verbatim: sayac).rdlYazi(.etiket)\n                Spacer(minLength: 0)\n                // P06 d2", "R7"),
    ("M43 tur etiketi birim değil", TURD, 'Text(verbatim: "  " + SKOkumaBirimi.bir(etiket))', 'Text(verbatim: "  " + etiket)', "R7"),
    ("M44 rozet doğal ensiz", TURD, "bicim: .cerceve)\n                    .fixedSize()", "bicim: .cerceve)", "R7"),
    ("M45 üçlü satıra inmez", KOT, "        ViewThatFits(in: .horizontal) {\n            HStack(alignment: .top, spacing: normalizeWidth(24))",
     "        Group {\n            HStack(alignment: .top, spacing: normalizeWidth(24))", "R8"),
    ("M46 üçlü bitişik (aralık 12)", KOT, "HStack(alignment: .top, spacing: normalizeWidth(24))", "HStack(alignment: .top, spacing: normalizeWidth(12))", "R8"),
    ("M47 üçlü etiket kesilir", KOT, "            .skSatirSarar()   // yan yana dalda", "            .skTekSatir()   // yan yana dalda", "R8"),
    ("M52 üçlü değer küçülür", KOT, "            .skTekSatir()\n            .fixedSize()   // değer doğal eninde: ölçek tabanına hiç inmez, kesilmez\n    }\n}\n// SK-BUYUK-UCLU:SON",
     "            .skTekSatir()\n    }\n}\n// SK-BUYUK-UCLU:SON", "R8"),
    ("M81 P03 aralık üçlüsü ortaksız", P03, "        SKBuyukUclu(kolonlar: ucu.map", "        SKEskiUclu(kolonlar: ucu.map", "R8"),
    ("M82 P03 tur sonu ortaksız", P03, "        SKBuyukUclu(kolonlar: [\n            kolon(", "        SKEskiUclu(kolonlar: [\n            kolon(", "R8"),
    ("M83 P10 karne üçlüsü ortaksız", P10K, "            SKBuyukUclu(kolonlar: [\n                Self.buyuk(", "            SKEskiUclu(kolonlar: [\n                Self.buyuk(", "R8"),
    ("M84 P10 sayaç ortaksız", P10P, "        SKBuyukUclu(kolonlar: [\n            hucre(", "        SKEskiUclu(kolonlar: [\n            hucre(", "R8"),
    ("M85 P15 üçlü ortaksız", P15K, "SKBuyukUclu(kolonlar: k.uclu.map", "SKEskiUclu(kolonlar: k.uclu.map", "R8"),
    ("M86 P16 üçlü ortaksız", P16K, "SKBuyukUclu(kolonlar: k5.uclu.map", "SKEskiUclu(kolonlar: k5.uclu.map", "R8"),
    ("M87 başka yerde elle üçlü sütunu (tarama)", P14K, "    var body: some View {",
     "    var x: some View {\n        VStack(alignment: .leading, spacing: 2) {\n            Text(verbatim: a).rdlYazi(.etiket).skTekSatir()\n"
     "            Text(verbatim: b).rdlYazi(.buyukDeger).skTekSatir()\n        }\n        .frame(maxWidth: .infinity, alignment: .leading)\n    }\n    var body: some View {", "R8"),
    ("M88 üçlü satırı tek VoiceOver öğesi değil", KOT, "                        Self.deger(k.deger, k.renk)\n                    }\n                    .accessibilityElement(children: .combine)\n                }\n            }\n        }",
     "                        Self.deger(k.deger, k.renk)\n                    }\n                }\n            }\n        }", "R8"),
    ("M48 ders listesi meta tek satır", KART, ".skSatirSarar()   // #446 meta satırı sarar («…KAPATINCA Bİ…»)", ".skTekSatir()", "R9"),
    ("M49 oynatıcı meta tek satır", OYN, ".skSatirSarar()   // #446 meta satırı sarar\n", ".skTekSatir()\n", "R9"),
    ("M50 Train kökü meta tek satır", KOKU, ".skSatirSarar()   // #446 meta satırı sarar; ders kartı", ".skTekSatir()   // #446 meta satırı sarar; ders kartı", "R9"),
    ("M51 Train kökü meta ikinci görünüm", KOKU, "                    .monospacedDigit()\n                    .foregroundStyle(Color.rdlSoluk)\n                    .skSatirSarar()   // #446",
     "                    .foregroundStyle(Color.rdlSoluk)\n                    .skSatirSarar()   // #446", "R9"),
    ("M53 ızgara sütun arası 6", KOT, "horizontalSpacing: normalizeWidth(12), verticalSpacing", "horizontalSpacing: normalizeWidth(6), verticalSpacing", "R10"),
    ("M54 ızgara sayı sütunu sabit en", KOT, "                .fixedSize()   // doğal en: ölçek tabanına hiç inmez, komşu sütuna",
     "                .frame(width: normalizeWidth(64))   // doğal en: ölçek tabanına hiç inmez, komşu sütuna", "R10"),
    ("M55 ızgara esnek sütun sarmaz", KOT, "                .skSatirSarar()\n                .frame(minWidth: 0, idealWidth: normalizeWidth(Self.esnekAsgari), maxWidth: .infinity",
     "                .skTekSatir()\n                .frame(minWidth: 0, idealWidth: normalizeWidth(Self.esnekAsgari), maxWidth: .infinity", "R10"),
    ("M74 ızgara yığına geçmez", KOT, "        ViewThatFits(in: .horizontal) {\n            izgara\n            yigin\n        }", "        izgara", "R10"),
    ("M75 esnek sütun ideal eni doğal (asgari yok)", KOT, ".frame(minWidth: 0, idealWidth: normalizeWidth(Self.esnekAsgari), maxWidth: .infinity",
     ".frame(maxWidth: .infinity", "R10"),
    ("M76 yığın satırı tek satır (kesik)", KOT, "                                        .foregroundStyle(Color.rdlSoluk)\n                                        .skSatirSarar()",
     "                                        .foregroundStyle(Color.rdlSoluk)\n                                        .skTekSatir()", "R10"),
    ("M56 P18 tablosu eski satır", P18T, "SKDefterIzgarasi(basliklar: [AppLocale.t(\"sk.train.p18.tablo.okuma\"", "SKEskiTablo(basliklar: [AppLocale.t(\"sk.train.p18.tablo.okuma\"", "R10"),
    ("M57 P16 sabit sütun", P16K, "        SKDefterIzgarasi(basliklar: basliklar,", "        HStack { Text(verbatim: \"\").frame(width: i == 0 ? nil : normalizeWidth(64)) }\n        SKDefterIzgarasi(basliklar: basliklar,", "R10"),
    ("M58 P15 ızgarasız", P15K, "        SKDefterIzgarasi(basliklar: basliklar,", "        SKEskiTablo(basliklar: basliklar,", "R10"),
    ("M59 P16 son itkiler sabit mum sütunu", P16P, "            }, satirRolu: .satir)", "            }, satirRolu: .satir)\n            Text(\"\").frame(width: normalizeWidth(56), alignment: .trailing)", "R10"),
    ("M60 P16 son itki birimi bölünür", P16P, "SKOkumaBirimi.bir(SKP09Sunum.saat(i.mumMs)", "(SKP09Sunum.saat(i.mumMs)", "R10"),
    ("M61 P10 ızgarasız", P10K, "SKDefterIzgarasi(basliklar: [AppLocale.t(\"sk.train.p10.tablo.cift\"", "SKEskiTablo(basliklar: [AppLocale.t(\"sk.train.p10.tablo.cift\"", "R11"),
    ("M62 P10 sabit 44 pt sütun geri", P10K, "            SKDefterIzgarasi(basliklar: [AppLocale.t(\"sk.train.p10.tablo.cift\"",
     "            Text(verbatim: \"\").skTekSatir().frame(width: normalizeWidth(44), alignment: .trailing)\n            SKDefterIzgarasi(basliklar: [AppLocale.t(\"sk.train.p10.tablo.cift\"", "R11"),
    ("M63 P10 veri kalın değil", P10K, "kalin: $0.rol == .veri", "kalin: false", "R11"),
    ("M64 P17 ızgarasız", P17K, "        SKDefterIzgarasi(basliklar: baslik.map", "        SKEskiTablo(basliklar: baslik.map", "R11"),
    ("M65 P17 elle GridRow", P17K, "        SKDefterIzgarasi(basliklar: baslik.map", "        GridRow { }\n        SKDefterIzgarasi(basliklar: baslik.map", "R11"),
    ("M66 P11 eski defter satırı", P11K, "            SKDefterIzgarasi(basliklar: Self.basliklar,", "            SKP11DefterSatiri(basliklar: Self.basliklar,", "R11"),
    ("M67 P12 eski defter satırı", P12K, "            SKDefterIzgarasi(basliklar: Self.basliklar,", "            SKP12DefterSatiri(basliklar: Self.basliklar,", "R11"),
    ("M68 P12 sabit sütun (sabit en + tek satır)", P12K, 'SKKarneBasligi(metin: AppLocale.t("sk.train.p12.defter", value: "Round ledger"))\n            // #446 ek',
     'SKKarneBasligi(metin: AppLocale.t("sk.train.p12.defter", value: "Round ledger"))\n            Text(verbatim: "#").rdlYazi(.satirMetni).foregroundStyle(Color.rdlMetin).skTekSatir()\n                .frame(width: normalizeWidth(54), alignment: .trailing)\n            // #446 ek', "R11"),
    ("M69 P04 ızgarasız", BOLGE, "SKDefterIzgarasi(basliklar: [AppLocale.t(\"sk.train.p04.tablo.bolge\"", "SKEskiTablo(basliklar: [AppLocale.t(\"sk.train.p04.tablo.bolge\"", "R11"),
    ("M70 P04 elle Grid", BOLGE, "                SKDefterIzgarasi(basliklar: [AppLocale.t(\"sk.train.p04.tablo.bolge\"",
     "                Grid { GridRow { } }\n                SKDefterIzgarasi(basliklar: [AppLocale.t(\"sk.train.p04.tablo.bolge\"", "R11"),
    ("M71 başka Train karnesinde sabit sütun (tarama)", P14K, "value: \"FILL LOG\"))\n                    .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()",
     "value: \"FILL LOG\"))\n                    .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir().frame(width: normalizeWidth(40))", "R11"),
    ("M72 ızgara sayıları sola dayalı", KOT, "solaDayali.contains(i) ? .leading : .trailing", "solaDayali.contains(i) ? .leading : .leading", "R10"),
    ("M73 ızgara esnek varsayılanı yok", KOT, "var esnek: Set<Int> = [0]", "var esnek: Set<Int> = []", "R10"),
    # #453 — defter satırı (D1) · Train durum cümlesi (D2)
    ("M90 defter satırı yeniden tek satır HStack", DEFTER, "            SKDefterIkiYan(sol: { sarar in\n                ForEach(Array(sol.enumerated())",
     "            HStack(spacing: normalizeWidth(8)) { }\n            SKEskiIkiYan(sol: { sarar in\n                ForEach(Array(sol.enumerated())", "D1"),
    ("M91 defter parçası küçülür (skTekSatir)", DEFTER, "                .foregroundStyle(parca.rol.renk)\n                .skSatirSarar(dogalEn: !sarar)",
     "                .foregroundStyle(parca.rol.renk)\n                .skTekSatir()", "D1"),
    ("M91b iki hâlli sözleşme küçültür", IKI, "            .fixedSize(horizontal: dogalEn, vertical: true)", "            .fixedSize(horizontal: dogalEn, vertical: true).lineLimit(1)", "D1"),
    ("M92 iki yan sığmazsa alta inmez", DEFTER, "            VStack(alignment: .leading, spacing: normalizeHeight(2)) {\n                ViewThatFits(in: .horizontal) {",
     "            VStack(alignment: .leading, spacing: normalizeHeight(2)) {\n                Group {", "D1"),
    ("M93 sağ grup alt satırda sağa dayalı değil", DEFTER, "VStack(alignment: .trailing, spacing: normalizeHeight(2)) { sag(true) }",
     "VStack(alignment: .leading, spacing: normalizeHeight(2)) { sag(false) }", "D1"),
    ("M94 dolum satırı tek satır", DEFTER, "        // #453: tur satırıyla aynı iki yan düzen (AX1'de sığmazsa ücret alt satıra; kesme / küçültme yok).\n        SKDefterIkiYan(",
     "        HStack { }\n        SKEskiSatir(", "D1"),
    ("M95 funding tutarı küçülür", DEFTER, "                    .foregroundStyle(SKTrainPara.renk(tutar))\n                    .skSatirSarar(dogalEn: !sarar)",
     "                    .foregroundStyle(SKTrainPara.renk(tutar))\n                    .skSatirSarar(dogalEn: !sarar).minimumScaleFactor(0.76)", "D1"),
    ("M96 durum cümlesi Train'de sarmaz", IKI, "        if sarar || trainSarar || yiginSarar {", "        if sarar || yiginSarar {", "D2"),
    ("M97 P11 ölçümü dikey sabitsiz", P11O, "                    .frame(width: w)\n                    .fixedSize(horizontal: false, vertical: true)\n",
     "                    .frame(width: w)\n", "D2"),
    ("M98 P11 ölçümü Train ortamsız", P11O, "                    .environment(\\.skKotasyonEtiketiSarar, true)\n", "", "D2"),
    # #454 — karne başlık rolü (B1)
    ("M100 karne başlığı tek satır (küçülür)", KALIPK, "                .foregroundStyle(Color.rdlMetin)\n                .skSatirSarar()\n            Spacer(minLength: 0)",
     "                .foregroundStyle(Color.rdlMetin)\n                .skTekSatir()\n            Spacer(minLength: 0)", "B1"),
    ("M101 karne başlığı kart başlığı rolü", KALIPK, "            Text(verbatim: metin)\n                .rdlYazi(.satirMetni)",
     "            Text(verbatim: metin)\n                .rdlYazi(.kartBasligi)", "B1"),
    ("M102 karne başlığı gri", KALIPK, "                .foregroundStyle(Color.rdlMetin)\n                .skSatirSarar()", "                .foregroundStyle(Color.rdlSoluk)\n                .skSatirSarar()", "B1"),
    ("M103 P18 «Fark turu» kalın", P18K, '            SKKarneBasligi(metin: AppLocale.t("sk.train.p18.karne.baslik", value: "Delta round")) {',
     '            Text(AppLocale.t("sk.train.p18.karne.baslik", value: "Delta round")).rdlYazi(.kartBasligi)\n            SKKarneBasligi(metin: "") {', "B1"),
    ("M104 P18 «OKUMALARIN» gri etiket", P18K, '        SKKarneBasligi(metin: AppLocale.t("sk.train.p18.defter.okuma", value: "Your reads")).padding(.top, normalizeHeight(4))',
     '        Text(verbatim: AppLocale.t("sk.train.p18.defter.okuma", value: "Your reads")).rdlYazi(.etiket)', "B1"),
    ("M105 P15 başlık yardımcısı ortaksız", P15K, "        SKKarneBasligi(metin: m)\n", "        Text(verbatim: m).rdlYazi(.satirMetni).foregroundStyle(Color.rdlMetin).skTekSatir()\n", "B1"),
    ("M106 P16 tur özeti ortaksız", P16K, "                SKKarneBasligi(metin: k5.baslik)", "                Text(verbatim: k5.baslik).rdlYazi(.satirMetni).foregroundStyle(Color.rdlMetin).skTekSatir()", "B1"),
    ("M107 P09 «Tur kapanışı» elle", P09K, '            SKKarneBasligi(metin: AppLocale.t("sk.train.p09.turKapanisi", value: "Round close")) {',
     '            Text(verbatim: AppLocale.t("sk.train.p09.turKapanisi", value: "Round close"))\n            SKKarneBasligi(metin: "") {', "B1"),
    ("M108 P07 başlık elle", P07K, '            SKKarneBasligi(metin: AppLocale.t("sk.train.p07.karne.izBaslik", value: "Guess vs book"))',
     '            Text(verbatim: AppLocale.t("sk.train.p07.karne.izBaslik", value: "Guess vs book")).rdlYazi(.satirMetni)', "B1"),
    ("M109 ortak başlık özel", KALIPK, "struct SKKarneBasligi<Sag: View>: View {", "private struct SKKarneBasligi<Sag: View>: View {", "B1"),
    # #455 — P10 tahmin defteri ızgarası (I1)
    ("M110 birim ideali satır eni", KOT, "        guard let w = proposal.width else { return (enDar, enDar) }", "        guard let w = proposal.width else { return (dogal, enDar) }", "I1"),
    ("M110b birimli sütun büyür (komşuyu ezer)", KOT, "return (esnek ? max(w, enDar) : enDar, enDar)", "return (esnek ? max(w, enDar) : max(w, enDar), enDar)", "I1"),
    ("M111 P10 defteri birimsiz", P10K, "esnek: [1], solaDayali: [0, 1], birimli: [0, 1])", "esnek: [1], solaDayali: [0, 1])", "I1"),
    ("M112 P10 saat tek parça", P10K, "Self.saatBirimleri(s.saat)", "s.saat", "I1"),
    ("M113 yığında çift sağa yaslı", KOT, "                        } else if solaDayali.contains(i), i >= basliklar.count || basliklar[i].isEmpty {",
     "                        } else if false {", "I1"),
    ("M114 birimli dal yok", KOT, "        if birimli.contains(i) {", "        if false {", "I1"),
    ("M80 P10 tahmin defteri eski satır", P10K, "                SKDefterIzgarasi(basliklar: [],\n", "                SKP10DefterSatiri(basliklar: [],\n", "R11"),
    # #458 — P03 «Kırılım defterin» / P05 YAKIN-KOVALAMA ortak ızgarada; kesme / küçültme geri gelirse kırmızı.
    ("M115 P03 kırılım tablosu ızgarasız", KALIPK, 'SKDefterIzgarasi(basliklar: [AppLocale.t("sk.train.p03.tablo.secim"',
     'SKEskiTablo(basliklar: [AppLocale.t("sk.train.p03.tablo.secim"', "R12"),
    ("M116 P05 yakın/kovalama ızgarasız", KALIPK, 'return SKDefterIzgarasi(\n            basliklar: ["", AppLocale.t("sk.train.p05.yakin"',
     'return SKEskiTablo(\n            basliklar: ["", AppLocale.t("sk.train.p05.yakin"', "R12"),
    ("M117 eski tablo satırı geri", KALIPK, "// MARK: - P02\n", "private struct SKKarneTabloSatiri: View { var body: some View { EmptyView() } }\n// MARK: - P02\n", "R12"),
    ("M118 P03 NET sütunu tavanlı (52 pt, «NET…»)", KALIPK, "            SKKarneBasligi(metin: AppLocale.t(\"sk.train.p03.defter\", value: \"Your breakout ledger\"))\n",
     "            SKKarneBasligi(metin: AppLocale.t(\"sk.train.p03.defter\", value: \"Your breakout ledger\"))\n"
     "            Text(verbatim: \"NET\").skTekSatir().frame(maxWidth: normalizeWidth(52), alignment: .trailing)\n", "R12"),
    ("M119 BEKLE tutarı küçülür", KALIPK, "                SKDefterIzgarasi.Hucre(metin: KB.pnl(net), renk: KB.renk(net))]",
     "                SKDefterIzgarasi.Hucre(metin: KB.pnl(net), renk: KB.renk(net))]\n        _ = Text(\"\").minimumScaleFactor(0.76)", "R12"),
    ("M121 P03 ad sütunu harf bölünür", KALIPK, "nesneDegeri ?? [:]) },\n                             // Seçim adı yalnız sözcük arasından sarar (AX1 TR «SEÇİLMED / İ» harf bölünmesi); sığmazsa yığın.\n                             birimli: [0])",
     "nesneDegeri ?? [:]) })", "R12"),
    ("M122 P05 ad sütunu harf bölünür", KALIPK, "h(stop(l), .rdlMetin)],\n            ], birimli: [0])", "h(stop(l), .rdlMetin)],\n            ])", "R12"),
    ("M123 TAPE yer sütunu yeniden sabit 44 + tek satır", MANIP, ".skSatirSarar(dogalEn: !sarar)\n                            .frame(minWidth: normalizeWidth(44), alignment: .trailing)",
     ".skTekSatir().frame(width: normalizeWidth(44), alignment: .trailing)", "R12"),
    ("M124 TAPE iki yan değil (tek HStack)", MANIP, "SKDefterIkiYan(sol: { sarar in", "SKEskiSerit(sol: { sarar in", "R12"),
    ("M125 TAPE fiyat küçülür", MANIP, ".foregroundStyle(r.side == \"buy\" ? Color.rdlVeri : Color.rdlZarar)\n                            .skSatirSarar(dogalEn: !sarar)",
     ".foregroundStyle(r.side == \"buy\" ? Color.rdlVeri : Color.rdlZarar)\n                            .skTekSatir()", "R12"),
    ("M126 TAPE SEN vurgusu silinir", MANIP, ".background(r.mine ? Color.rdlVurgu.opacity(0.08) : Color.clear, in: Capsule())", ".background(Color.clear)", "R12"),
    ("M127 rozet yazısı yeniden küçülür", ROZET, "RDLCarpanliMetin(metin)\n                    .rdlYazi(.rozet)\n                    .skSatirSarar(dogalEn: true)", "RDLCarpanliMetin(metin)\n                    .rdlYazi(.rozet)\n                    .skTekSatir()", "R13"),
    ("M128 rozet boyu yeniden sabit 18", ROZET, ".frame(minHeight: RDLOlcu.rozetYuksekligi)", ".frame(height: RDLOlcu.rozetYuksekligi)", "R13"),
    ("M129 LIVE rozeti küçülür", CANLI, "            .skSatirSarar(dogalEn: true)   // #458: rozet yazısı doğal eninde, küçülmez\n            .foregroundStyle(Color.rdlVeri)",
     "            .skTekSatir()\n            .foregroundStyle(Color.rdlVeri)", "R13"),
    ("M130 rozet çağrısı dıştan ölçeklenir", MANIP, "SKRozet(metin: SKPiyasaMetin.t(\"sk.m3.piyasa.sen\", \"YOU\"), renk: .rdlVurgu, bicim: .dolgu)",
     "SKRozet(metin: SKPiyasaMetin.t(\"sk.m3.piyasa.sen\", \"YOU\"), renk: .rdlVurgu, bicim: .dolgu).minimumScaleFactor(0.7)", "R13"),
    # #469 — rozet puntosu küçülmez (R14) · Terminal satırı kesilmez (R15)
    ("M131 Uyanış gold rozeti yeniden küçülür", UYG, "                .rdlYazi(.rozet)\n                .skSatirSarar(dogalEn: true)",
     "                .rdlYazi(.rozet)\n                .skTekSatir()", "R14"),
    ("M132 Uyanış gold rozeti yeniden sabit 18", UYG, ".frame(minHeight: RDLOlcu.rozetYuksekligi)", ".frame(height: RDLOlcu.rozetYuksekligi)", "R14"),
    ("M133 üst bar REHBER rozeti küçülür", USTB, "        Text(AppLocale.t(\"sk.bar.guide\", value: \"GUIDE\"))\n            .rdlYazi(.rozet)\n            .skSatirSarar(dogalEn: true)",
     "        Text(AppLocale.t(\"sk.bar.guide\", value: \"GUIDE\"))\n            .rdlYazi(.rozet)\n            .skTekSatir()", "R14"),
    ("M134 Arcade filtresi sabit boy", ARK, ".frame(minHeight: RDLOlcu.rozetYuksekligi + normalize(6))", ".frame(height: RDLOlcu.rozetYuksekligi + normalize(6))", "R14"),
    ("M135 P09 rozeti sözleşmesiz (düz Text)", P09P, "            .foregroundStyle(Self.renk(okuma))\n            .skSatirSarar(dogalEn: true)",
     "            .foregroundStyle(Self.renk(okuma))", "R14"),
    ("M136 Classic SIMULATED mührü lineLimit", COINA, "                    .skSatirSarar(dogalEn: true)   // #469: mühür küçülmez, sözcük bölünmez",
     "                    .lineLimit(1)", "R14"),
    ("M137 sözleşme zincirin başına (rozetten önce) skTekSatir", STRK, "                    Text(verbatim: SKIlerlemeMetin.t(\"ilerleme.adimlar.dene\"))\n",
     "                    Text(verbatim: SKIlerlemeMetin.t(\"ilerleme.adimlar.dene\"))\n                        .skTekSatir()\n", "R14"),
    ("M138 Terminal durum cümlesi sarmaz", IKI, "        if sarar || trainSarar || yiginSarar {", "        if sarar || trainSarar {", "R15"),
    ("M139 Terminal kökü sarma ortamı kurmaz", TKOK, "                .environment(\\.skDurumSarar, true)\n", "", "R15"),
    ("M140 fiyat satırı yığın dalı yok", TKOK, "                            fiyatDurumu(durum, tik: tik, yasMs: yasMs, sarar: true)",
     "                            fiyatDurumu(durum, tik: tik, yasMs: yasMs, sarar: false)", "R15"),
    ("M141 grafik üstü satır yeniden tek satır", FGRAF, "SKYuzeyDurumu(metin: satir, sarar: true)", "SKYuzeyDurumu(metin: satir)", "R15"),
    ("M142 grafik üstü zemin yeniden Capsule", FGRAF, "in: SKSarilanKapsul(kose: normalize(12)))", "in: Capsule())", "R15"),
    ("M143 akış satırı sabit sütun eni", AKISP, "                .frame(minWidth: normalize(40), alignment: .leading)", "                .frame(width: normalize(40), alignment: .leading)", "R14"),
    ("M144 akış satırı yeniden skTekSatir", AKISP, "                .foregroundStyle(long ? Color.rdlVeri : Color.rdlZarar)\n                .skSatirSarar(dogalEn: !sarar)",
     "                .foregroundStyle(long ? Color.rdlVeri : Color.rdlZarar)\n                .skTekSatir()", "R15"),
    ("M145 Arcade çipleri yeniden HStack", ARKB, "        SKAkisDuzeni(aralik: normalizeWidth(6), satirAraligi: normalizeHeight(6)) {",
     "        HStack(spacing: normalizeWidth(6)) {", "R14"),
    ("M146 P06 başlığı yeniden tek satır doğal en", P06P, ".foregroundStyle(b.renk).multilineTextAlignment(.trailing).skSatirSarar()",
     ".foregroundStyle(b.renk).skSatirSarar(dogalEn: true)", "R14"),
    ("M147 P07 sütunları hep yan yana", LIKP, "SKTahminSutunlari(semboller: g.sira) { s in", "HStack { ForEach(g.sira, id: \\.self) { s in", "R14"),
    ("M148 P07 durum sözü yuvası yok", P07P, "            .padding(normalize(4))\n            .hidden()\n", "            .padding(normalize(4))\n", "R14"),
    ("M149 Arcade seri rozeti yeniden çift x", ARKB, "SKSayi.sayi(Double(seri.count), hane: 0...0, dil: AppLocale.paraDili)",
     "SKSayi.carpan(Double(seri.count), dil: AppLocale.paraDili)", "R16"),
    ("M150 başka x'li dize çarpanla doldurulur", COINA, "                    .skSatirSarar(dogalEn: true)   // #469: mühür küçülmez, sözcük bölünmez",
     "                    .skSatirSarar(dogalEn: true)   // #469: mühür küçülmez, sözcük bölünmez\n"
     "                    .accessibilityValue(AppLocale.t(\"trial.taste.cta\", SKSayi.carpan(2, dil: .en)))", "R16"),
    ("M151 PNL satırı yeniden tek HStack", APNL, "            ViewThatFits(in: .horizontal) {\n                HStack {\n                    baslik",
     "            HStack {\n                HStack {\n                    baslik", "R17"),
    ("M152 dönem etiketi doğal en değil (24s / a)", APNL,
     "                .font(.inter(normalize(12), weight: .medium))\n                .skSatirSarar(dogalEn: true)\n            PnlValueView(value: deger)\n        }\n    }\n\n    /// En dar",
     "                .font(.inter(normalize(12), weight: .medium))\n            PnlValueView(value: deger)\n        }\n    }\n\n    /// En dar", "R17"),
    ("M153 PnL değeri yeniden küçülür", APNL, "                .skSatirSarar(dogalEn: true)\n                // VoiceOver",
     "                .lineLimit(1)\n                .minimumScaleFactor(0.5)\n                // VoiceOver", "R17"),
    ("M154 Piyasa alt satırı yeniden HStack", AMKT, "ActivityKartAltSatiri { openPositionsPill } eylem: { openMarketCTA }",
     "HStack(spacing: normalizeWidth(8)) { openPositionsPill; Spacer(); openMarketCTA }", "R17"),
    ("M155 HENÜZ DEĞİL çipi yeniden skTekSatir", AMKT,
     "ZeroLaw.notYet))\n                    .foregroundStyle(Color.rdlMetin.opacity(0.5))\n                    .rdlYazi(.satir)\n                    .skSatirSarar()",
     "ZeroLaw.notYet))\n                    .foregroundStyle(Color.rdlMetin.opacity(0.5))\n                    .rdlYazi(.satir)\n                    .skTekSatir()", "R17"),
    ("M156 ortak alt satırda yığın dalı sağa dayalı değil", AALT, "                eylem()\n                    .frame(maxWidth: .infinity, alignment: .trailing)",
     "                eylem()", "R17"),
    ("M157 LFA başlığı yeniden küçülür", ALFA, ".skSatirSarar()   // #470: başlık küçülmez", ".minimumScaleFactor(0.7)   // #470: başlık küçülmez", "R17"),
    ("M158 Günlük alt satırı yeniden HStack", ADLY, "ActivityKartAltSatiri { countdownPill } eylem: { enterCTA }",
     "HStack(spacing: normalizeWidth(8)) { countdownPill; Spacer(); enterCTA }", "R17"),
    ("M159 açıklama yeniden iki satırda kesilir", AMKT, ".skSatirSarar()   // #470: açıklama iki satırda kesilmez",
     ".lineLimit(2)   // #470: açıklama iki satırda kesilmez", "R17"),
    # R18 — #481 Ranked › KEYS KULVARLARI kartı (AX1 sola taşma)
    ("M160 gizlilik satırı yeniden tek HStack (kart sola taşar)", KULV,
     "            ViewThatFits(in: .horizontal) {\n                HStack(spacing: normalize(6)) {\n                    canliGizleCipi",
     "            Group {\n                HStack(spacing: normalize(6)) {\n                    canliGizleCipi", "R18"),
    ("M161 gizlilik yığın dalı ⓘ'yi düşürür", KULV,
     "                        kopyaEngelleCipi\n                        SKBilgiDugmesi(kimlik: \"craft.privacy\")",
     "                        kopyaEngelleCipi", "R18"),
    ("M162 gizlilikte çip elle (yardımcı dışı)", KULV,
     "                HStack(spacing: normalize(6)) {\n                    canliGizleCipi",
     "                HStack(spacing: normalize(6)) {\n                    SKYuzdeCipi(etiket: \"\", sikisik: true) {}\n                    canliGizleCipi", "R18"),
    ("M163 başlık satırı yeniden tek HStack", KULV,
     "        ViewThatFits(in: .horizontal) {\n            HStack(spacing: normalize(6)) {\n                baslik",
     "        Group {\n            HStack(spacing: normalize(6)) {\n                baslik", "R18"),
    ("M164 başlık doğal eninde değil", KULV,
     "RANKED · KEYS LANES\"))\n            .fixedSize()", "RANKED · KEYS LANES\"))", "R18"),
    ("M165 kesim sayacı yeniden küçülür", KULV,
     ".monospacedDigit()\n                        .skSatirSarar(dogalEn: true)", ".monospacedDigit()\n                        .skTekSatir()", "R18"),
    ("M166 Leaderboards yeniden skTekSatir", KULV,
     "                        .rdlYazi(.dugme)\n                        .skSatirSarar()", "                        .rdlYazi(.dugme)\n                        .skTekSatir()", "R18"),
    ("M167 panel ortak gövdeyi bırakır", KULV, "SKKulvarGovdesi(kayit: k) {", "SKKulvarGovdesiEski(kayit: k) {", "R18"),
    ("M168 ölçüm kökü yine yalnız tek çip ölçer", X469,
     "SKKulvarGovdesi(kayit: kulvarKaydi(), tahtalar: {})", "SKYuzdeCipi(etiket: \"\", sikisik: true, sec: {})", "R18"),
    # R19 — #483 imzalı işlem kaydı · karne · açık kart başlığı (EN AX1 kesik)
    ("M169 kayıt başlığı yeniden tek satır", GECM, 'value: "SIGNED TRADE RECORD"), sarar: true)', 'value: "SIGNED TRADE RECORD"))', "R19"),
    ("M170 sütun adları okuma birimi değil", GECM, '.components(separatedBy: " · ").map(SKOkumaBirimi.bir).joined(separator: " · ")', '', "R19"),
    ("M171 SKYuzeyEtiketi sarar dalı yeniden küçülür", IKI, "                    .foregroundStyle(Color.rdlSoluk)\n                    .skSatirSarar()\n            } else {", "                    .foregroundStyle(Color.rdlSoluk)\n                    .skTekSatir()\n            } else {", "R19"),
    ("M172 satır kartı ilk sırası yeniden HStack", GECM, "            SKDefterIkiYan(sol: { sarar in\n                Text(verbatim: AppLocale.t(long",
     "            HStack(spacing: normalize(6)) { Spacer(minLength: 0) }\n            SKDefterIkiYan(sol: { sarar in\n                Text(verbatim: AppLocale.t(long", "R19"),
    ("M173 PnL yüzdesi yeniden kesilir", GECM, "                    .multilineTextAlignment(.trailing)\n                    .skSatirSarar(dogalEn: !sarar)",
     "                    .multilineTextAlignment(.trailing)\n                    .skTekSatir()", "R19"),
    ("M174 maliyet sırası yeniden tek satır", GECM, "                .foregroundStyle(kayit.reason == \"liquidation\" ? Color.rdlZarar : Color.rdlSoluk)\n                .skSatirSarar()",
     "                .foregroundStyle(kayit.reason == \"liquidation\" ? Color.rdlZarar : Color.rdlSoluk)\n                .lineLimit(1)", "R19"),
    ("M175 maliyet okuma birimi değil", GECM, 'SKOkumaBirimi.bir(AppLocale.t("sk.terminal.kayit.maliyet", SKSanalDolar.metin(kayit.costs.total, dil: AppLocale.paraDili)))',
     'AppLocale.t("sk.terminal.kayit.maliyet", SKSanalDolar.metin(kayit.costs.total, dil: AppLocale.paraDili))', "R19"),
    ("M176 imza sırası tek HStack", GECM, "                ViewThatFits(in: .horizontal) {\n                    HStack(spacing: normalize(6)) {\n                        Spacer(minLength: 0)\n                        imzaKodu(kod)",
     "                Group {\n                    HStack(spacing: normalize(6)) {\n                        Spacer(minLength: 0)\n                        imzaKodu(kod)", "R19"),
    ("M177 imza kodu yeniden küçülür", GECM, "            .foregroundStyle(Color.rdlSoluk)\n            .skSatirSarar(dogalEn: true)\n    }",
     "            .foregroundStyle(Color.rdlSoluk)\n            .minimumScaleFactor(0.76)\n    }", "R19"),
    ("M178 açık kart başlığı yeniden HStack + Spacer", POZP, "    private func baslik(_ m: SKPozisyonIsareti?) -> some View {\n        SKDefterIkiYan(sol: { sarar in",
     "    private func baslik(_ m: SKPozisyonIsareti?) -> some View {\n        HStack { Spacer(minLength: 0) }\n        return SKDefterIkiYan(sol: { sarar in", "R19"),
    ("M179 karne başlığı yeniden HStack", POZP, "            SKDefterIkiYan(sol: { sarar in\n                VStack(alignment: .leading, spacing: normalize(4)) {\n                    Text(verbatim: SKPozisyonKarti.taraf(long, kayit.marketId",
     "            HStack(alignment: .top) {\n                VStack(alignment: .leading, spacing: normalize(4)) {\n                    Text(verbatim: SKPozisyonKarti.taraf(long, kayit.marketId", "R19"),
    ("M180 karne yüzdesi yeniden kesilir", POZP, "                        .foregroundStyle(skYuzdeYonRengi(SKSanalDolar.pnlYuzdesi(kayit.pnlPct, tutar: kayit.pnlNetUsd)))\n                        .skSatirSarar(dogalEn: true)",
     "                        .foregroundStyle(skYuzdeYonRengi(SKSanalDolar.pnlYuzdesi(kayit.pnlPct, tutar: kayit.pnlNetUsd)))\n                        .skTekSatir()", "R19"),
    ("M181 CH_13 satırı yeniden HStack + Spacer", POZP, "            SKDefterIkiYan(sol: { sarar in\n                Text(verbatim: SKPozisyonKarti.taraf(long, pozisyon.marketId, pozisyon.leverage))",
     "            HStack { Spacer(minLength: 0) }\n            SKDefterIkiYan(sol: { sarar in\n                Text(verbatim: SKPozisyonKarti.taraf(long, pozisyon.marketId, pozisyon.leverage))", "R19"),
    ("M182 taraf yazısı okuma birimsiz", POZP, '([SKOkumaBirimi.bir((long ? "↑ " : "↓ ") + AppLocale.t(long ? "sk.terminal.long" : "sk.terminal.short")) + " " + marketId,\n          SKOkumaBirimi.bir("· " + SKKlavyeMerdiveni.kaldiracYazisi(kaldirac, dil: AppLocale.paraDili))]',
     '([(long ? "↑ " : "↓ ") + AppLocale.t(long ? "sk.terminal.long" : "sk.terminal.short") + " " + marketId,\n          "· " + SKKlavyeMerdiveni.kaldiracYazisi(kaldirac, dil: AppLocale.paraDili)]', "R19"),
    ("M183 karne düğmesi yeniden küçülür", POZP, ".skSatirSarar(dogalEn: true)   // #483: düğme sözü küçülmez", ".skTekSatir()   // #483: düğme sözü küçülmez", "R19"),
    ("M184 karne taraf yazısı yardımcıdan kopar", POZP, "Text(verbatim: SKPozisyonKarti.taraf(long, kayit.marketId, kayit.leverage))",
     "Text(verbatim: kayit.marketId)", "R19"),
    ("M185 karne makbuz satırları yeniden küçülür", POZP, "            .environment(\\.skKotasyonEtiketiSarar, true)\n            // dil-rol K11", "            // dil-rol K11", "R19"),
    ("M120 başka Train dosyasında tavanlı sütun", P17K, "        SKDefterIzgarasi(basliklar: baslik.map",
     "        Text(verbatim: \"\").frame(maxWidth: normalizeWidth(48)).skTekSatir()\n        SKDefterIzgarasi(basliklar: baslik.map", "R12"),
    ("M186 marka adı yeniden tek Text (CryptoHighw…)", ONB, "                ViewThatFits(in: .horizontal) {\n                    markaAdi(Text(\"CryptoHighway\"))",
     "                Group {\n                    markaAdi(Text(\"CryptoHighway\"))", "R20"),
    ("M187 marka adı harf ortasından bölünür", ONB, 'markaAdi(Text(verbatim: "Crypto"))\n                        markaAdi(Text(verbatim: "Highway"))',
     'markaAdi(Text(verbatim: "CryptoHigh"))\n                        markaAdi(Text(verbatim: "way"))', "R20"),
    ("M188 marka adı doğal en değil", ONB, "            .foregroundStyle(Color.brandCyan)\n            .fixedSize()\n",
     "            .foregroundStyle(Color.brandCyan)\n", "R20"),
    ("M189 marka adı yeniden küçülür", ONB, "            .foregroundStyle(Color.brandCyan)\n            .fixedSize()\n",
     "            .foregroundStyle(Color.brandCyan)\n            .minimumScaleFactor(0.6)\n            .fixedSize()\n", "R20"),
    ("M190 sayfa başlığı tek satırda kesilir", ONB, '                Text(AppLocale.t("lfa.name"))\n                    .font(.inter(24, weight: .bold))',
     '                Text(AppLocale.t("lfa.name"))\n                    .font(.inter(24, weight: .bold))\n                    .lineLimit(1)', "R20"),
    ("M191 iki satırlı ad VoiceOver'da iki öğe", ONB, '                .accessibilityLabel(AppLocale.t("a11y.brand.mark"))\n', "", "R20"),
    ("M192 çıplak ad markaAdi dışında", ONB, "                Text(AppLocale.t(\"onboarding.s1.tagline\"))",
     "                Text(\"CryptoHighway\")\n                Text(AppLocale.t(\"onboarding.s1.tagline\"))", "R20"),
    ("M193 hoş geldin sayfası kaydırma kabı dışında", ONB, "sayfaKabi { welcomePage }.tag(0)", "welcomePage.tag(0)", "R20"),
    ("M194 kaydırma kabı sığan sayfayı ortalamıyor", ONB, "                    .frame(maxWidth: .infinity, minHeight: g.size.height)",
     "                    .frame(maxWidth: .infinity)", "R20"),
    ("M195 slogan yeniden dikeyde ezilir (Streak'ini bü…)", ONB,
     "                    .multilineTextAlignment(.center)\n                    .fixedSize(horizontal: false, vertical: true)\n            }\n\n            // ─",
     "                    .multilineTextAlignment(.center)\n            }\n\n            // ─", "R20"),
    ("M196 Quantum Reforge başlığı dikeyde ezilir", ONB,
     'Text(AppLocale.t("onboarding.quantumReforge"))\n                    .font(.inter(24, weight: .bold))\n                    .foregroundStyle(Color.rdlMetin)\n                    .multilineTextAlignment(.center)\n                    .fixedSize(horizontal: false, vertical: true)',
     'Text(AppLocale.t("onboarding.quantumReforge"))\n                    .font(.inter(24, weight: .bold))\n                    .foregroundStyle(Color.rdlMetin)\n                    .multilineTextAlignment(.center)', "R20"),
    ("M197 AuthOptions başlığı yeniden düz anahtar (CryptoHighway' / e…)", AUTHO,
     'Text(Self.markaBolunur(AppLocale.t("welcome_message")))', 'Text(LocalizedStringKey("welcome_message"))', "R20"),
    ("M198 markaBolunur kırılma fırsatı koymuyor", AUTHO, 'with: "Crypto\\u{200B}Highway")', 'with: "CryptoHighway")', "R20"),
    ("M199 AuthOptions başlığı dikeyde ezilir", AUTHO,
     "                        .multilineTextAlignment(.center)\n                        .fixedSize(horizontal: false, vertical: true)\n                        .foregroundStyle(LinearGradient",
     "                        .multilineTextAlignment(.center)\n                        .foregroundStyle(LinearGradient", "R20"),
    ("M200 AuthOptions başlığı küçülür", AUTHO,
     "                        .fixedSize(horizontal: false, vertical: true)\n                        .foregroundStyle(LinearGradient",
     "                        .fixedSize(horizontal: false, vertical: true)\n                        .minimumScaleFactor(0.6)\n                        .foregroundStyle(LinearGradient", "R20"),
    ("M201 markaBolunur satır sonunu yutar", AUTHO, "(interpretedSyntax: .inlineOnlyPreservingWhitespace)", "(interpretedSyntax: .full)", "R20"),
    ("M202 amblem AX1'de yine 220", ONB, "dinamikTip.isAccessibilitySize ? 150 : 220", "dinamikTip.isAccessibilitySize ? 220 : 220", "R20"),
    # R21 — #490 açık pozisyon kartının yan yana kotasyonu (AX1 «Likida…», «Ödenen…», «Borçla…»)
    ("M203 çift hücre etiketi yeniden küçülür", KOT,
     "                .foregroundStyle(Color.rdlSoluk)\n                .skSatirSarar(dogalEn: true)\n            if let bilgi = h.bilgi {",
     "                .foregroundStyle(Color.rdlSoluk)\n                .skTekSatir()\n            if let bilgi = h.bilgi {", "R21"),
    ("M204 çift hücre değeri yeniden küçülür", KOT,
     "            .foregroundStyle(SKKotasyonSatiri<EmptyView>.gorunenRenk(deger: h.deger, renk: h.renk))\n            .skSatirSarar(dogalEn: true)",
     "            .foregroundStyle(SKKotasyonSatiri<EmptyView>.gorunenRenk(deger: h.deger, renk: h.renk))\n            .lineLimit(1)", "R21"),
    ("M205 çiftler sığmazsa alt alta inmez", KOT,
     "    var body: some View {\n        ViewThatFits(in: .horizontal) {\n            VStack(spacing: normalize(4)) {\n                // Yan yana",
     "    var body: some View {\n        Group {\n            VStack(spacing: normalize(4)) {\n                // Yan yana", "R21"),
    ("M206 alt alta dalı etiketi sarmaz", KOT,
     "degerRengi: h.renk, etiketSarar: true)", "degerRengi: h.renk)", "R21"),
    ("M207 açık kart dl'i yeniden elle çift", POZP,
     "        SKKotasyonCiftleri(siralar: Self.dlSiralari(pozisyon, isaret: m,",
     "        HStack(spacing: normalize(16)) { EmptyView() }\n        return SKKotasyonCiftleri(siralar: Self.dlSiralari(pozisyon, isaret: m,", "R21"),
    ("M208 dl'den Borrow so far düşer", POZP,
     'AppLocale.t("sk.terminal.poz.odunc", value: "Borrow so far")', 'AppLocale.t("sk.terminal.poz.borc", value: "Borrow so far")', "R21"),
    ("M209 CH_13 satırı elle çift", POZP,
     "            SKKotasyonCiftleri(siralar: [[\n                .init(etiket: AppLocale.t(\"sk.terminal.poz.entry\"",
     "            SKKotasyonCiftleri(siralar2: [[\n                .init(etiket: AppLocale.t(\"sk.terminal.poz.entry\"", "R21"),
    ("M210 kotasyon tablosu sarma ortamı düşer", EMIR,
     "        .environment(\\.skKotasyonEtiketiSarar, true)\n    }\n}", "    }\n}", "R21"),
    ("M212 sığan sıra eşit yarımı kaybeder", KOT,
     "        if (ideal.max() ?? 0) <= yari { return ideal.map { _ in yari } }", "", "R21"),
    ("M211 ölçüm kökü gerçek dl'i çizmez", X490,
     "SKKotasyonCiftleri(siralar: SKPozisyonKarti.dlSiralari(", "SKKotasyonCiftleri(siralar: SKPozisyonKarti.dlSatirlari(", "R21"),
    # R22 — #488 SK eşiği (AX1 «GERÇEK D…», «Ayarlar'dan değiştirebilirs…»)
    ("M212 slogan yeniden tek satır (GERÇEK D…)", ESIK,
     '                .rdlYazi(.etiket)\n                .multilineTextAlignment(.center)\n                .skSatirSarar()\n                .foregroundStyle(Color.rdlSoluk)\n                .padding(.top, normalize(24))',
     '                .rdlYazi(.etiket)\n                .skTekSatir()\n                .foregroundStyle(Color.rdlSoluk)\n                .padding(.top, normalize(24))', "R22"),
    ("M213 Ayarlar cümlesi yeniden kesilir", ESIK,
     '                .rdlYazi(.bilgi)\n                .multilineTextAlignment(.center)\n                .skSatirSarar()',
     '                .rdlYazi(.bilgi)\n                .lineLimit(1)', "R22"),
    ("M214 Görünümünü seç küçülür", ESIK,
     'Text(SKEsikMetin.t("esik.secici"))\n                .rdlYazi(.etiket)\n                .multilineTextAlignment(.center)\n                .skSatirSarar()',
     'Text(SKEsikMetin.t("esik.secici"))\n                .rdlYazi(.etiket)\n                .minimumScaleFactor(0.76)', "R22"),
    ("M215 Devam sola yaslı sarar", ESIK,
     '                    .rdlYazi(.dugme)\n                    .multilineTextAlignment(.center)\n',
     '                    .rdlYazi(.dugme)\n', "R22"),
    ("M216 Devam düğmesi sabit boy", ESIK, ".frame(minHeight: normalize(44))\n                    .background(", ".frame(height: normalize(44))\n                    .background(", "R22"),
    ("M217 marka adı tek Text", ESIK,
     '            ViewThatFits(in: .horizontal) {\n                markaAdi(Text(SKEsikMetin.t("esik.marka")))',
     '            VStack {\n                markaAdi(Text(SKEsikMetin.t("esik.marka")))', "R22"),
    ("M218 marka adı harf ortasından bölünür", ESIK,
     'markaAdi(Text(verbatim: "CRYPTO"))\n                    markaAdi(Text(verbatim: "HIGHWAY"))',
     'markaAdi(Text(verbatim: "CRYPTOHIG"))\n                    markaAdi(Text(verbatim: "HWAY"))', "R22"),
    ("M219 marka adı doğal en değil", ESIK, "            .skHarfAraligi(2)\n            .fixedSize()\n", "            .skHarfAraligi(2)\n", "R22"),
    ("M220 iki satırlı marka VoiceOver'da iki öğe", ESIK, "            .accessibilityElement(children: .ignore)\n            .accessibilityLabel(Text(SKEsikMetin.t", "            .accessibilityLabel(Text(SKEsikMetin.t", "R22"),
    ("M221 slogan birim ortasından bölünür", ESIK, ".map(SKOkumaBirimi.bir)", ".map { $0 }", "R22"),
    ("M222 slogan birimsiz çizilir", ESIK, 'Text(Self.sloganBirimli(SKEsikMetin.t("esik.slogan")))', 'Text(SKEsikMetin.t("esik.slogan"))', "R22"),
    ("M223 seçici satırı elle HStack", ESIK, "                SKDefterIkiYan(sol: { sarar in", "                Spacer(minLength: normalize(8))\n                SKDefterIkiYan(sol: { sarar in", "R22"),
    ("M224 seçici değeri yeniden tek satır", ESIK, "Text(verbatim: tema.ad).rdlYazi(.kartBasligi).skSatirSarar(dogalEn: !sarar)", "Text(verbatim: tema.ad).rdlYazi(.kartBasligi).skTekSatir()", "R22"),
    ("M225 seçenek adı yeniden tek satır", ESIK, "                    Text(baslik)\n                        .rdlYazi(.kartBasligi)\n                        .skSatirSarar()", "                    Text(baslik)\n                        .rdlYazi(.kartBasligi)\n                        .skTekSatir()", "R22"),
    ("M226 alt başlık kesilir", ESIK, "                .skHarfAraligi(3)\n                .multilineTextAlignment(.center)\n                .skSatirSarar()", "                .skHarfAraligi(3)\n                .skTekSatir()", "R22"),
]


def kos():
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=str(KOK), timeout=300)
    return r.returncode, r.stdout + r.stderr


def main():
    yedek = {p: p.read_bytes() for p in KORUNAN}

    def geri():
        for p, b in yedek.items():
            p.write_bytes(b)

    sonuc = []
    try:
        rc, cikti = kos()
        print(f"TABAN rc={rc} {'🟢' if rc == 0 else '🔴 taban kırmızı — mutasyon anlamsız'}")
        if rc != 0:
            print(cikti)
            return 1
        for ad, p, eski, yeni, iz in MUT:
            t = p.read_text(encoding="utf-8")
            n = t.count(eski)
            if n != 1:
                print(f"✕ {ad}: çıpa tek değil ({n}) — sınav bayat")
                sonuc.append(False)
                continue
            p.write_text(t.replace(eski, yeni, 1), encoding="utf-8")
            rc, cikti = kos()
            geri()
            yakaladi = rc != 0 and f"  {iz} ·" in cikti
            print(f"{'✓' if yakaladi else '✕'} {ad}: rc={rc} iz={iz} {'yakalandı' if yakaladi else 'KAÇTI'}")
            sonuc.append(yakaladi)
    finally:
        geri()
    rc, _ = kos()
    tamam = all(sonuc) and rc == 0
    print(f"{'✅' if tamam else '🔴'} #443 + #469 + #470 + #481 + #483 + #485 + #490 + #488 AX1 MUTASYON {sum(sonuc)}/{len(sonuc)} · geri yüklemede nöbet {'YEŞİL' if rc == 0 else 'KIRMIZI'}")
    return 0 if tamam else 1


if __name__ == "__main__":
    raise SystemExit(main())
