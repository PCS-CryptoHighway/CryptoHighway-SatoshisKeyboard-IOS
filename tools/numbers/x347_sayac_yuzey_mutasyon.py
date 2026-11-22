"""X347 GERİ SAYIM YÜZEYLERİ — mutasyon koşusu (2026-11-16) · tools/numbers/x347_sayac_yuzey_guard.py

`CryptoHighway`nin GEÇİCİ kopyası bozulur; nöbet `SK_X347_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI olmalı.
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
NOBET = KOK / "tools/numbers/x347_sayac_yuzey_guard.py"
C = "CryptoHighway/"
ETIKET = C + "Components/Common/TimeWindowLabel.swift"
ISTEMCI = C + "SK/Servis/SKM3Istemci.swift"
TOREN = C + "SK/Rehber/SKDenemeToreni.swift"
USTBAR = C + "SK/Kabuk/SKUstBar.swift"
SERIT = C + "SK/Kabuk/SKSinyalSeridi.swift"
P09 = C + "SK/Train/SKP09Parcalari.swift"
P14 = C + "SK/Train/SKP14Kosu.swift"
P08 = C + "SK/Train/SKP08Parcalari.swift"
ARENA_ORTAK = C + "SK/Arena/SKArenaOrtak.swift"
ARENA_DUEL = C + "SK/Arena/SKArenaDuelEkrani.swift"
KURUCU = C + "NewComponents/Terminal/FounderCountdownLabel.swift"
ZIRVE = C + "Components/FounderPeak/FounderPeakCardHost.swift"
GOREV = C + "NewComponents/Activity/QuestStripView.swift"
GUNLUK = C + "NewComponents/Activity/DailyChallengeActivityCard.swift"
MASA = C + "SK/Ekranlar/Arcade/SKTurMasasi.swift"
SERI = C + "View/Main/Streak/StreakHubView.swift"
TUR = C + "SK/Train/SKTurDurumu.swift"
ARCADE_KOK = C + "SK/Ekranlar/Arcade/SKArcadeKoku.swift"
ROYALE = C + "SK/Arena/SKArenaRoyaleEkrani.swift"
GUNLUK_SAYFA = C + "View/Main/DailyChallenge/DailyChallengeView.swift"
EVENTS_KOK = C + "SK/Ekranlar/Events/SKEventsKoku.swift"
EVENT_KARTI = C + "SK/Ekranlar/Events/SKEventKarti.swift"
BILESEN = C + "SK/Ekranlar/Arcade/SKArcadeBilesenleri.swift"
TAKVIM_GORUNUMU = C + "View/Main/LiveEventCalendarView.swift"
SIPARIS = C + "View/Main/OrderHubView.swift"
KADANS = C + "Utils/CountdownCadence.swift"
ITKI = C + "SK/Train/Kalip/SKKalipItki.swift"
CAGRI_K = C + "SK/Train/Kalip/SKKalipCagri.swift"
AKIS = C + "SK/Train/Kalip/SKKalipAkis.swift"

MUTANTLAR = [
    # D · deneme çipi + sinema
    ("M1 deneme çipi yine m:ss (kök geri: 25 dk onar saniye atlar)", USTBAR, "SKDenemeKurali.sayacMetni(d.kalanMs)", "SKDenemeKurali.saatMetni(d.kalanMs)", "D"),
    ("M2 deneme saati kapısız (hep saniyeli)", TOREN, "        TimeWindow.sayac(sayacSaniyesi(kalanMs)) { _ in saatMetni(kalanMs) }\n", "        saatMetni(kalanMs)\n", "D"),
    ("M3 deneme saniyesi aşağı yuvarlanır (eşik bir saniye erken)", TOREN, "        Int(max(0, (kalanMs + 999) / 1000))\n", "        Int(max(0, kalanMs / 1000))\n", "D"),
    ("M4 sinema satırı yine durağan", TOREN, "                    SKSayacTakvimi(.countdown(deadline: bitisAni)) { _ in\n                        let kalan = kalanMs\n",
     "                    Group {\n                        let kalan = kalanMs\n", "D"),
    ("M5 deneme çipi takvimi sabit saniyelik değil, periyodik 10 sn", USTBAR, "SKSayacTakvimi(.countdown(deadline: denemeBitisi(trial))) { _ in",
     "TimelineView(.periodic(from: .now, by: 10)) { _ in", "D"),
    # R · sinyal şeridi
    ("M6 şerit yine saniyeli `sure` (kök geri)", SERIT, "bicim: SKM3Bicim.geriSayim,\n", "bicim: SKM3Bicim.sure,\n", "R"),
    ("M7 saf blok biçimi kendi seçer", SERIT, "        saniye > 0 ? bicim(saniye) : nil\n", "        saniye > 0 ? SKM3Bicim.sure(saniye) : nil\n", "R"),
    ("M8 saf blok kadans takvimini okur", SERIT, "        guard let k = kalan(saniye, bicim: bicim) else { return nil }\n",
     "        guard let k = kalan(saniye, bicim: bicim) else { return nil }\n        _ = CountdownCadence.fine\n", "R"),
    # P · Train P14 / P08
    ("M9 P14 sıradaki adım yine P06 biçimi", P14, 'value: "NEXT STEP IN"), SKM3Bicim.geriSayim(ms / 1_000))', 'value: "NEXT STEP IN"), SKIkiPlanSunum.sure(ms))', "P"),
    ("M10 P14 bitiş sayacı doğrudan `sure`", P14, 'value: "CAMPAIGN ENDS IN"), SKM3Bicim.geriSayim(ms / 1_000))', 'value: "CAMPAIGN ENDS IN"), SKM3Bicim.sure(ms / 1_000))', "P"),
    ("M11 P08 funding yine P06 biçimi", P08, "SKM3Bicim.geriSayim((g.funding.sonrakiMs - simdiMs) / 1_000)))", "SKIkiPlanSunum.sure(g.funding.sonrakiMs - simdiMs)))", "P"),
    # A · Arena
    ("M12 kurul kesimi yine takvimsiz", ARENA_ORTAK, "                    let kalan = Self.kesimeKalan(an.date)\n", "                    let kalan = Self.kesimeKalan(Date())\n", "A"),
    ("M13 «waited» yine kartın geri sayım takviminde", ARENA_DUEL, "SKSayacTakvimi(CountdownSchedule(deadline: nil, saniyelik: true)) { an in\n", "SKSayacTakvimi(.countdown(deadline: SKM3Istemci.an(vm.kuyruk?.expiresAt))) { an in\n", "A"),
    # G · takvimsiz sayaç
    # C · sayaç yaprakta (denetim tur 9)
    ("M14 Arcade kökü yine tek takvim (bütün içerik her tikte kurulur)", ARCADE_KOK, "                    icerik\n", "                    SKSayacTakvimi(.countdown(deadline: nil)) { _ in icerik }\n", "C"),
    ("M33 Events kökü yine tek takvim", EVENTS_KOK, "                    icerik\n", "                    TimelineView(.periodic(from: .now, by: 1)) { _ in icerik }\n", "C"),
    ("M34 havuz kartının sayacı takvimsiz (yaprak söküldü)", BILESEN, "                        SKSayacTakvimi(.countdown(deadline: kilit)) { an in\n", "                        SKZamanKabi(kilit) { an in\n", "G"),
    ("M35 event kartı saatini dışarıdan alır", EVENT_KARTI, "    let servis: SKEventServisi\n", "    let servis: SKEventServisi\n    let simdi: Date\n", "C"),
    ("M36 tur masası vurgusu takvimsiz", MASA, "                TimelineView(.explicit(Self.vurguAnlari(kilit))) { vurgu in\n", "                SKZamanKabi(kilit) { vurgu in\n", "C"),
    ("M37 çekirdeğe çok bitişli takvim geri gelir", KADANS, "rounded(.up) } }\n\n    func entries(", "rounded(.up) } }\n    var otekiler: [Date] = []\n\n    func entries(", "C"),
    ("M46 Royale lobi kartı yine takvim kapanışında (yaprak yalnız metni sarmaz)", ROYALE, "                    let kalan = vm.baslangicaKalan(ctx.date)\n                    Text(verbatim: kalan.map",
     "                    let kalan = vm.baslangicaKalan(ctx.date)\n                    SKArenaKoltukIzgarasi(koltuklar: [], sayi: 0, azami: 0)\n                    Text(verbatim: kalan.map", "C"),
    ("M47 P08 anlık takvimi yeniden kartı sarar (tetik değil)", P08, "                Color.clear.onChange(of: an.date) { _, _ in fundingTiki &+= 1 }\n",
     "                Color.clear.onChange(of: an.date) { _, _ in fundingTiki &+= 1 }\n                SKKaldiracKaydirici(deger: 1, aralik: 1...2, adim: 1, erisimEtiketi: \"\", erisimDegeri: \"\", degisiyor: { _ in }, birakildi: { _ in })\n", "C"),
    ("M48 P08 funding sayacı yapraksız (takvimsiz metin)", P08, "                SKSayacTakvimi(CountdownSchedule(deadline: Date(timeIntervalSince1970: g.funding.sonrakiMs / 1_000))) { an in\n",
     "                SKZamanKabi(g.funding.sonrakiMs) { an in\n", "G"),
    ("M53 P08 funding sayacı cihaz saatiyle", P08, "                let simdiMs: Double = SKTrainZaman.simdi(an.date).timeIntervalSince1970 * 1_000",
     "                let simdiMs: Double = an.date.timeIntervalSince1970 * 1_000", "C"),
    ("M49 P08 kartının ikinci (pay) anı düşer", P08, "        return [an, an.addingTimeInterval(1)]\n", "        return [an]\n", "C"),
    # N · yuvarlanan rakam kendi katmanında
    ("M50 görev şeridi sayacı kendi katmanında değil", GOREV, "                    .skKendiKatmani()   // X347 (X256 emsali): yuvarlanan sayaç rakamı kendi katmanında\n", "", "N"),
    ("M51 Günlük Operasyon hapı kendi katmanında değil", GUNLUK, "                    .skKendiKatmani()   // X347 (X256 emsali): yuvarlanan sayaç rakamı kendi katmanında\n", "", "N"),
    ("M52 Günlük Operasyon sayfası sayacı kendi katmanında değil", GUNLUK_SAYFA, "                        .skKendiKatmani()   // X347 (X256 emsali): yuvarlanan sayaç rakamı kendi katmanında\n", "", "N"),
    # G · sayacın kendi takvimi
    ("M38 tur masası sayacı geri sayım takviminde değil (periyodik)", MASA, "                            SKSayacTakvimi(.countdown(deadline: kilit)) { an in\n",
     "                            TimelineView(.periodic(from: .now, by: 10)) { an in\n", "G"),
    ("M39 P14 sayacının takvimi düşer (işlev takvim dışında çağrılır)", P14, "                SKSayacTakvimi(CountdownSchedule(deadline: Date(timeIntervalSince1970: TimeInterval(hedef) / 1_000))) { an in\n",
     "                SKZamanKabi(hedef) { an in\n", "G"),
    ("M40 dosyada başka bir takvim varken sayaç takvimsiz (Arena kesimi)", ARENA_ORTAK, "                SKSayacTakvimi(.countdown(deadline: Date().addingTimeInterval(Self.kesimeKalan(Date())))) { an in\n",
     "                TimelineView(.animation(paused: true)) { an in\n", "G"),
    # Durağan uzak pencere satırları
    ("M41 durağan satırın sesli etiketi söküldü (LiveEventCalendar)", TAKVIM_GORUNUMU, "                        .accessibilityLabel(countdownText(event, bicim: { TimeWindow.sesli($0, duragan: true) }))   // X347\n", "", "E"),
    ("M42 durağan satır biçimi kendi seçer (OrderHub)", SIPARIS, "bicim: (Int) -> String = TimeWindow.uzak", "bicim: (Int) -> String = TimeWindow.ledger", "G"),
    # D · çip yuvası
    ("M43 çip yuvasız (uzak biçimde büyür)", USTBAR, "SKDenemeKurali.sayacYuvasi(d.kalanMs)", "SKDenemeKurali.sayacMetni(d.kalanMs)", "D"),
    ("M44 yuva görünür çizilir (çip iki metin basar, genişlik yuvadan gelmez)", USTBAR, "            .hidden()\n            .overlay {\n", "            .overlay {\n", "D"),
    ("M45 yuva basamakları atadan gelen ölçeği ezer", USTBAR, "icerik().environment(\\.skYaziOlcegi, olcek * b[2])", "icerik().environment(\\.skYaziOlcegi, b[2])", "D"),
    ("M15 tur şeridi sayacı takvimsiz", TUR, "SKSayacTakvimi(.countdown(deadline: bitis)) { ctx in", "SKZamanKabi(bitis) { ctx in", "G"),
    # L · tek satır
    ("M16 Founder etiketi iki satıra kırılabilir", KURUCU, "                        .skTekSatir()\n                        .accessibilityLabel(AppLocale.t(compact", "                        .accessibilityLabel(AppLocale.t(compact", "L"),
    ("M17 Founder zirve kartı iki satıra kırılabilir", ZIRVE, "                    .skTekSatir()   // X347: «23 sa 59 dk KALDI» kırılmaz\n", "", "L"),
    ("M18 görev şeridi sayacı iki satıra kırılabilir", GOREV, "                    .lineLimit(1)\n                    .accessibilityLabel(DayClock.countdownSesli(from: context.date))\n",
     "                    .accessibilityLabel(DayClock.countdownSesli(from: context.date))\n", "L"),
    ("M19 Günlük Operasyon hapı iki satıra kırılabilir", GUNLUK, "                    .skSatirSarar(dogalEn: true)   // X347: «23 sa 59 dk» iki satıra kırılmaz · #470: küçülmez de\n", "", "L"),
    ("M20 seri sayfası sayacı iki satıra kırılabilir", SERI, "                    .skTekSatir()   // X347: «23 sa 59 dk» kırılmaz\n", "", "L"),
    ("M21 paylaşılan sayaç satırı tek satır değil", ETIKET, "                .skTekSatir()   // X347: sayaç satırı kırılmaz (tek satır sözleşmesi)\n", "", "L"),
    # E · VoiceOver
    ("M22 tur masası sayacı kısaltmayı okutur", MASA, "                                    .accessibilityLabel(SKM3Bicim.kalanSesli(kilit, simdi: an.date))", "                                    .accessibilityHidden(false)", "E"),
    ("M23 paylaşılan satır kısaltmayı okutur", ETIKET, "                        .accessibilityLabel(composed(TimeWindow.sesli(secs)))\n", "", "E"),
    ("M24 deneme çipi süreyi söylemez", USTBAR, "                .accessibilityValue(SKDenemeKurali.sayacSesli(d.kalanMs))\n", "", "E"),
    ("M25 Founder etiketi görünen kısaltmayı okutur", KURUCU, "FounderOfferViewModel.countdownSesli(remaining)))\n                    }\n                    .foregroundStyle(Color.brandAmber)\n                } else {",
     "FounderOfferViewModel.countdownText(remaining)))\n                    }\n                    .foregroundStyle(Color.brandAmber)\n                } else {", "E"),
    # S · saf sınav
    ("M26 sesli metin uzakken saniye söyler (kapı düşer)", ETIKET, "        if !duragan, CountdownCadence.saniyeBasilir(kalan: TimeInterval(s)) {\n", "        if !duragan {\n", "S"),
    # (Eşdeğer mutant, listede yok: `sesli`deki dakikaya kırpma sökülünce sınav yeşil kalır — sistem biçimleyicisi bu
    #  birim kümesinde zaten aşağı kırpıyor; kırpma savunmadır, biçimleyici davranışı değişirse S5 «dakika içinde değişiyor» der.)
    ("M27 sesli metin son 5 dakikada saniyesiz", ETIKET, '("-yakin", [.minute, .second])', '("-yakin", [.minute])', "S"),
    ("M28 sesli metin kısaltmalı (görünenin aynısı)", ETIKET, "                f.unitsStyle = .full\n", "                f.unitsStyle = .abbreviated\n", "S"),
    ("M29 P09 SPACE sayacı hep saniyeli", P09, "        TimeWindow.sayac(kalanSaniye(hedefMs, simdi: simdi)) { String(format: \"%02d:%02d\", $0 / 60, $0 % 60) }\n",
     "        { (s: Int) in String(format: \"%02d:%02d\", s / 60, s % 60) }(kalanSaniye(hedefMs, simdi: simdi))\n", "S"),
    ("M30 geriSayim hep saniyeli", ISTEMCI, "        return TimeWindow.sayac(tam) { _ in sure(saniye) }\n", "        _ = tam\n        return sure(saniye)\n", "S"),
    ("M31 uzak biçim saniye basar", ETIKET, "    static func uzak(_ secs: Int) -> String { secs < 3_600 ? SureBirimi.dakika(max(0, secs) / 60) : ledger(secs) }\n", "    static func uzak(_ secs: Int) -> String { hms(secs) }\n", "S"),
    # Onay 291 — biçim (S7 – S9) ve deneme çipi yuvası (D)
    ("M54 `.hms` sıfır saat geri gelir («0 sa 04 dk 59 sn»)", ETIKET, '        if s < 3600 { return SureBirimi.dakika(s / 60) + " " + sn }\n', "", "S"),
    ("M55 `.hms` 1 dk altında «0 dk 59 sn»", ETIKET, "        if s < 60 { return SureBirimi.saniye(s) }\n", "", "S"),
    ("M56 `.hms` öncü dakika dolgulu («04 dk 59 sn»)", ETIKET, 'return SureBirimi.dakika(s / 60) + " " + sn', 'return SureBirimi.dakika(String(format: "%02d", s / 60)) + " " + sn', "S"),
    ("M57 uzak biçimde «0 sa» öneki geri gelir (RET A)", ETIKET, "{ secs < 3_600 ? SureBirimi.dakika(max(0, secs) / 60) : ledger(secs) }", "{ ledger(secs) }", "S"),
    ("M58 1 saat sınırı kayar («60 dk»)", ETIKET, "{ secs < 3_600 ? SureBirimi.dakika(", "{ secs <= 3_600 ? SureBirimi.dakika(", "S"),
    ("M59 uzak biçim yukarı yuvarlar (durağan «0 dk» yok)", ETIKET, "SureBirimi.dakika(max(0, secs) / 60)", "SureBirimi.dakika((max(0, secs) + 59) / 60)", "S"),
    ("M60 çip yuvası yalnız m:ss (Inter'de 0,9 pt dar)", USTBAR, '                    (baslik + Text(verbatim: " " + SKDenemeKurali.sayacUzakYuvasi(d.kalanMs) + " · ") + kademe)\n'
     "                        .rdlYazi(.rozet)\n                        .monospacedDigit()\n                        .skSatirSarar(dogalEn: true)\n", "", "D"),
    ("M61 çipte birim küçük harf (RET B2 «DENEME 24 dk»)", USTBAR, 'SKDenemeKurali.sayacMetni(d.kalanMs) + " · ") + kademe)\n',
     'SKDenemeKurali.sayacMetni(d.kalanMs) + " · ") + kademe)\n                    .textCase(nil)\n', "D"),
    ("M62 uzak yuva m:ss ölçer", TOREN, "        TimeWindow.uzak(sayacSaniyesi(kalanMs))\n", "        saatMetni(kalanMs)\n", "D"),
    # X347b · delta 7 — sayaç yaprakta (C) + yaprak boyu + P08 geçmiş an
    ("M63 itki: donmuş kartta takvim (bitişsiz = koşulsuz 1 Hz)", ITKI, "                if canli {\n                    SKSayacTakvimi(CountdownSchedule(deadline: bitis)) { an in\n",
     "                if canli {\n                    SKSayacTakvimi(CountdownSchedule(deadline: canli ? bitis : nil)) { an in\n", "C"),
    ("M64 yaprak kap + ikinci metin sarar (kart yaprağa döner)", ARENA_DUEL, "                    SKSayacTakvimi(.countdown(deadline: son)) { ctx in\n",
     "                    SKSayacTakvimi(.countdown(deadline: son)) { ctx in\n                        HStack { Text(verbatim: \"x\") }\n", "C"),
    ("M65 yaprak 12 satırı aşar", P08, "                let simdiMs: Double = SKTrainZaman.simdi(an.date)",
     "                let _ = 0\n" * 6 + "                let simdiMs: Double = SKTrainZaman.simdi(an.date)", "C"),
    ("M66 akış: KAYIT hâlinde de takvim", AKIS, "                if let bitis {\n                    SKSayacTakvimi(CountdownSchedule(deadline: bitis)) { an in\n",
     "                if true {\n                    SKSayacTakvimi(CountdownSchedule(deadline: bitis)) { an in\n", "C"),
    ("M67 kuyruk kartı yine takvim kapanışında", ARENA_DUEL, "SKSayacTakvimi(.countdown(deadline: son)) { ctx in",
     "SKSayacTakvimi(.countdown(deadline: SKM3Istemci.an(vm.kuyruk?.expiresAt))) { ctx in", "C"),
    ("M68 P08 tetik sayacı gövdede okunmaz (funding anında kart yeniden çizilmez)", P08, "        let _ = fundingTiki\n", "", "C"),
    ("M86 Arcade tetiği artmaz", MASA, "Color.clear.onChange(of: vurgu.date) { _, _ in vurguTiki &+= 1 }", "Color.clear.onChange(of: vurgu.date) { _, _ in }", "C"),
    ("M69 çağrı çubuğu yapraksız", CAGRI_K, "            SKSayacTakvimi(CountdownSchedule(deadline: bitis)) { an in\n                let kalan = bitis?.timeIntervalSince(SKTrainZaman.simdi(an.date))\n",
     "            Group {\n                let kalan = bitis?.timeIntervalSince(SKTrainZaman.simdi(Date()))\n", "C"),
    # X347b ikinci tur — M rakam · K kasa · B bilinmeyen bitiş
    ("M70 çip kademe adı yerelli büyür («ANCİENT»)", USTBAR, "let kademe = Text(verbatim: SKOrsMetin.kademeAdi(d.tier).buyukHarf(.kod))",
     "let kademe = Text(SKOrsMetin.kademeAdi(d.tier))", "K"),
    ("M71 çip sayacı orantılı rakam", USTBAR, "                    .monospacedDigit()   // X347b: rakamlar sabit genişlik — Inter'de m:ss saniyeden saniyeye oynamaz\n", "", "M"),
    ("M72 Founder satırı orantılı rakam", KURUCU, "                                .monospacedDigit()   // X347b: sayaç rakamı sabit genişlik (kardeş leaf mono)\n", "", "M"),
    ("M73 bilinmeyen bitişte takvim yine uyanır", KADANS, "            if durur { return nil }\n", "", "B"),
    ("M74 geçen süre yaprağı niyetsiz (saniyelik söylenmez)", C + "SK/Train/SKP12Parcalari.swift", "CountdownSchedule(deadline: nil, saniyelik: true)", "CountdownSchedule(deadline: nil)", "B"),
    ("M75 geri sayım yaprağına saniyelik eklenir (1 Hz)", MASA, "SKSayacTakvimi(.countdown(deadline: kilit)) { an in", "SKSayacTakvimi(CountdownSchedule(deadline: nil, saniyelik: true)) { an in", "B"),
    ("M76 P05 kilit tuşu sayacı orantılı rakam", C + "SK/Train/SKP05Parcalari.swift", "                    .monospacedDigit()   // X347b: tuş etiketindeki sayaç rakamı sabit genişlik\n", "", "M"),
    # X347b denetim tur 14 — B2 kimlik geçişi · C yaprakta gövde işlevi · K değişkenle akan ad
    ("M77 takvim kimliği bitişe bağlı değil (bitiş sonradan gelince donar)", KADANS, "            .id(takvim.kimlik)\n", "", "B"),
    ("M81 kimlik yalnız bilinen/bilinmeyen (değerden değere geçişte eski yineleyici)", KADANS, ".id(takvim.kimlik)", ".id(takvim.deadline == nil)", "B"),
    ("M82 Arcade masasının anlık takvimi kimliksiz (yeni turda vurgu eski anda)", MASA, "                .id(kilit)   // X347b", "                // X347b", "B"),
    ("M83 P08 anlık takvimi kimliksiz (yeni funding anında eski anlar)", P08, "            .id(g.funding.sonrakiMs)   // X347b", "            // X347b", "B"),
    ("M84 yaprak gövdeyi noktalı çağrıyla kurar (`self.`)", AKIS,
     "            SKSayacTakvimi(CountdownSchedule(deadline: bitis)) { an in\n                SKOlcekCubugu(",
     "            SKSayacTakvimi(CountdownSchedule(deadline: bitis)) { an in\n                self.okumaTuslari(k)\n                SKOlcekCubugu(", "C"),
    ("M85 geri sayım takvimi değişkenle doğrudan TimelineView", GUNLUK, "SKSayacTakvimi(.countdown(deadline: resetDeadline))", "TimelineView(gunTakvimi)", "B"),
    ("M78 geri sayım takvimi doğrudan TimelineView (kimlik geçişi yok)", GUNLUK, "SKSayacTakvimi(.countdown(deadline: resetDeadline))", "TimelineView(.countdown(deadline: resetDeadline))", "B"),
    ("M79 yaprak kart gövdesini işlevle çağırır", AKIS,
     "            SKSayacTakvimi(CountdownSchedule(deadline: bitis)) { an in\n                SKOlcekCubugu(",
     "            SKSayacTakvimi(CountdownSchedule(deadline: bitis)) { an in\n                okumaTuslari(k)\n                SKOlcekCubugu(", "C"),
    ("M80 kademe adı değişkenden akar, yerelli büyür", USTBAR, "let kademe = Text(verbatim: SKOrsMetin.kademeAdi(d.tier).buyukHarf(.kod))",
     "let kademeAdi = SKOrsMetin.kademeAdi(d.tier)\n            let kademe = Text(verbatim: kademeAdi)", "K"),
    ("KONTROL yorum satırı", ISTEMCI, "enum SKM3Bicim {", "// kontrol\nenum SKM3Bicim {", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X347_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=900)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x347-mut-") as d:
        kopya = Path(d)
        shutil.copytree(KOK / "CryptoHighway", kopya / "CryptoHighway",
                        ignore=shutil.ignore_patterns("*.xcassets", "*.png", "*.json", "*.ttf", "*.otf", "*.mp3", "*.wav", "*.m4a", "*.mp4", "*.strings", "*.stringsdict"))
        k, c = kos(kopya)
        print(f"M0 temiz kopya exit={k}  {c.splitlines()[-1][:110] if c else ''}")
        if k != 0:
            print(c)
            return 1
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            p = kopya / dosya
            t = p.read_text(encoding="utf-8")
            if t.count(eski) != 1:
                print(f"🔴 {ad}: çapa {t.count(eski)} kez ({dosya})")
                continue
            p.write_text(t.replace(eski, yeni, 1), encoding="utf-8")
            k, c = kos(kopya)
            p.write_text(t, encoding="utf-8")
            if beklenen is None:
                ok = k == 0
                son = c.splitlines()[-1][:100] if c else ""
            else:
                isabet = [l for l in c.splitlines() if l.strip().startswith(beklenen + " ")]
                ok = k != 0 and bool(isabet)
                son = (isabet[0] if isabet else (c.splitlines()[-1] if c else ""))[:120]
            tamam += ok
            print(f"{'✅' if ok else '🔴'} {ad} → exit={k} {('(' + beklenen + ')') if beklenen else '(kontrol)'} {son}")
    print(f"TOPLAM {tamam}/{len(MUTANTLAR)}")
    return 0 if tamam == len(MUTANTLAR) else 1


raise SystemExit(main())
