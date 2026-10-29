#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — `sk_train_guard` gerçekten görüyor mu (TI-0, 2026-10-08)

Kaynak ağacın GEÇİCİ kopyası (`CryptoHighway/SK` + router + FeatureGate +
iki `Localizable.strings`) tek tek bozulur, nöbet `SK_TRAIN_KOK=<kopya>` ile
koşar: her mutant KIRMIZI (çıkış 1) olmalı, bozulmamış kopya YEŞİL. Depoya
YAZILMAZ. (Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.)
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/sk_train_guard.py"
T = "CryptoHighway/SK/Train/"
K = T + "Kalip/SKKalipTpSlTur.swift"
C = T + "Kalip/SKKalipCagri.swift"
B = T + "Kalip/SKKalipBolge.swift"
CS = T + "Kalip/SKTrainCanliSatirlari.swift"
KK = T + "SKKalipKarnesi.swift"
KR = T + "SKKarne.swift"
D = T + "SKDefter.swift"
SY = T + "Kalip/SKKalipSinyal.swift"
OY = T + "SKDersOynatici.swift"
SI = "CryptoHighway/SK/Servis/SKM3Istemci.swift"
TD = T + "SKTurDurumu.swift"

# (ad, dosya, eski, yeni) — her biri tek bir yasayı bozar.
MUTANTLAR = [
    ("T1-hesap", T + "SKTrainModelleri.swift",
     "    let siradakiTur: String?\n",
     "    let siradakiTur: String?\n    var fark: Int { bakiyeP1x - baslangicP1x }\n"),
    ("T2-odeme", T + "SKTrainKoku.swift", "import SwiftUI\n", "import SwiftUI\nimport StoreKit\n"),
    ("T3-ray", "CryptoHighway/SK/Kabuk/SKDunya.swift",
     '.init(ad: "PROGRESS",    hedef: .yol(.trainIlerleme)),',
     '.init(ad: "PROGRESS",    hedef: .henuzYok("content line")),'),
    ("T4-bilgi", T + "SKTrainKoku.swift", 'bilgi: "train.page"', 'bilgi: "train.yok"'),
    ("T4-anahtar", T + "SKDersListesi.swift", '"sk.cip.lessons"', '"sk.train.elle"'),
    ("T5-doktrin", T + "SKDersListesi.swift", 'baslik: "LESSONS"', 'baslik: "LESSONS · LOCKED"'),
    ("T6-tek-ev", T + "SKTrainKoku.swift", "import SwiftUI\n", 'import SwiftUI\nprivate let ham = "/sk/train/home"\n'),
    ("T7-kalip", T + "SKTrainModelleri.swift", 'case zamanaYayma = "zamana-yayma"', 'case zamanaYayma = "zamana"'),
    ("T7-tip", T + "Kalip/SKKalipCagri.swift", "static let kalip: SKTrainKalip = .cagri", "static let kalip: SKTrainKalip = .bolge"),
    ("T8-uc", T + "SKTrainServisi.swift", 'try await al("/ilerleme")', 'try await al("/ilerlemeler")'),
    ("T8-idem", T + "SKTrainServisi.swift", 'basliklar: ["Idempotency-Key": anahtar]', "basliklar: [:]"),
    ("T9-dto", T + "SKTrainModelleri.swift", "    let kaynakIzleri: [String]\n", "    let kaynakIzi: [String]\n"),
    ("T9-eksik", T + "SKTrainModelleri.swift", "    let kapatan: SKTrainKapatan?\n", ""),
    # TI-Y: null'lu `/sinyaller` gerçekten çözülür (T10 swiftc fikstürü).
    ("T10-risk-zorunlu", T + "SKTrainModelleri.swift", "    let risk: Risk?\n", "    let risk: Risk\n"),
    ("T10-gereken-zorunlu", T + "SKTrainModelleri.swift", "        let gereken: Int?\n", "        let gereken: Int\n"),
    ("T10-sure-zorunlu", T + "SKTrainModelleri.swift",
     "    /// Bu dersteki kişisel süre (`n ≥ gereken` olunca); öncesi `nil`.\n    let kisiselSure: SKTrainKisiselSureDTO?\n",
     "    /// Bu dersteki kişisel süre (`n ≥ gereken` olunca); öncesi `nil`.\n    let kisiselSure: SKTrainKisiselSureDTO\n"),
    ("R1-router", "CryptoHighway/Routing/MainFlowRouter.swift",
     "case .skTrainIlerleme: SKTrainIlerleme()", "case .skTrainIlerleme: EmptyView()"),
    ("R1-ray-koku", "CryptoHighway/SK/Ekranlar/SKRayKoku.swift",
     "case .trainUstalik:    return AnyView(SKYollar(cipa: SKYollar.ustalikCipasi))",
     "case .trainUstalik:    return AnyView(SKYollar())"),
    ("R2-kapi", "CryptoHighway/SK/Kabuk/SKKapiDurumu.swift",
     "        if !FeatureGate.trainSurfaceEnabled { k.insert(.train) }\n", ""),
    ("R3-kok", "CryptoHighway/SK/Kabuk/SKDunyaKoku.swift", "            SKTrainKoku()\n", "            EmptyView()\n"),
    # TI-1: kök doldu, tablo satırı silindi → iskelet GERİ konursa tabloda yok = KIRMIZI.
    ("R4-geri-iskelet", T + "SKTrainKoku.swift", "        .skM3KokZemini()\n",
     "        .skM3KokZemini()\n        .overlay { SKTrainKokIskeleti(dilAnahtari: \"sk.cip.train\", baslik: \"X\", bilgi: nil, durum: .bos) }\n"),
    ("R4-yeni-iskelet", T + "Kalip/SKKalipTasfiye.swift", "SKKalipIskeleti()", "SKKalipIskeleti()\n        let _ = SKTrainKokIskeleti(dilAnahtari: \"sk.cip.train\", baslik: \"X\", bilgi: nil, durum: .bos)"),
    # TI-3a (Blok 527): iskelet geri gelirse mandalda yok = KIRMIZI.
    ("R4-tpsl-iskelet", T + "Kalip/SKKalipTpSlTur.swift", "case nil: SKTpSlKipYok()", "case nil: SKKalipIskeleti()"),
    # T12 · görüldü + oturum (Blok 527)
    ("T12-ritim-kapisiz", T + "SKDersOynatici.swift", "            guard gorunur && onde else { return }\n", ""),
    ("T12-ritim-etkin", T + "SKDersOynatici.swift", "etkin: gorunur && onde)", "etkin: onde)"),
    ("T12-gorunmez", T + "SKDersOynatici.swift", ".onDisappear { gorunur = false }", ".onDisappear { }"),
    ("T12-scenephase", T + "SKDersOynatici.swift", "    @State private var gorunur = false\n",
     "    @State private var gorunur = false\n    @Environment(\\.scenePhase) private var sahne\n"),
    ("T12-resign", T + "SKDersOynatici.swift", "UIApplication.willResignActiveNotification", "UIApplication.didEnterBackgroundNotification"),
    ("T12-auth", T + "SKDersOynatici.swift", "publisher(for: .AuthStateDidChange)", "publisher(for: .NSCalendarDayChanged)"),
    ("T12-uid", T + "SKDersOynatici.swift", ".task(id: uid) { await durum.yukle() }", ".task { await durum.yukle() }"),
    ("T12-kendi-istek", T + "Kalip/SKKalipTpSlTur.swift", "    private func p01Ac(", "    private func yokla() async { _ = try? await SKTrainServisi.ortak.sinyaller() }\n\n    private func p01Ac("),
    ("T12-atr-govde", T + "Kalip/SKKalipTpSlTur.swift", '"slAtr": .sayi(izgara.degerler[slSira ?? izgara.varsayilan]),',
     '"slAtr": .sayi(izgara.degerler[slSira ?? izgara.varsayilan]),\n            "atr": .sayi(1),'),
    ("T12-secim-kalir", T + "Kalip/SKKalipTpSlTur.swift", "            tpSira = nil\n            slSira = nil\n", ""),
    # T13 · ön plan: scenePhase yerine bildirim (Blok 527 ölçümü)
    ("T13-sinyal-scenephase", T + "Kalip/SKKalipSinyal.swift", "    @State private var gorunur = false\n",
     "    @State private var gorunur = false\n    @Environment(\\.scenePhase) private var sahne\n"),
    ("T13-sinyal-dongu", T + "Kalip/SKKalipSinyal.swift", "while !Task.isCancelled, gorunur && onde {", "while !Task.isCancelled {"),
    ("T13-sinyal-gorev", T + "Kalip/SKKalipSinyal.swift", ".task(id: gorunur && onde) { await dongu() }", ".task(id: onde) { await dongu() }"),
    ("T13-sinyal-gorunmez", T + "Kalip/SKKalipSinyal.swift", ".onDisappear { gorunur = false }", ".onDisappear { }"),
    ("T13-sinyal-resign", T + "Kalip/SKKalipSinyal.swift", "UIApplication.willResignActiveNotification", "UIApplication.didEnterBackgroundNotification"),
    ("T13-yollar-gorunmez", T + "SKYollar.swift", "if gorunur { Task { await veri.yukle() } }", "Task { await veri.yukle() }"),
    ("T13-ilerleme-scenephase", T + "SKTrainIlerleme.swift", "        .onDisappear { gorunur = false }\n",
     "        .onDisappear { gorunur = false }\n        .onChange(of: scenePhase) { _, _ in }\n"),
    ("T13-ilerleme-gorunmez", T + "SKTrainIlerleme.swift", ".onAppear { gorunur = true }", ".onAppear { }"),
    # T9/T14 · TP/SL çizgileri + P01 önizleme (Blok 527 ← Server 528)
    ("T9-onizleme-alan", T + "SKTrainModelleri.swift", "    let secenekler: Secenekler?\n", ""),
    ("T9-gorunur-alan", T + "SKTrainModelleri.swift", "    let pencereBitisMs: Double?\n", "    let pencereBitis: Double?\n"),
    ("T8-onizleme-ucu", T + "SKTrainServisi.swift", 'al("/sefer/\\(seferId)/onizleme"', 'al("/sefer/\\(seferId)/onizlemeler"'),
    ("T14-ikinci-cagri", K, "    private func p01Ac(_ izgara: Izgara) async {\n        guard !mesgul else { return }\n",
     "    private func p01Ac(_ izgara: Izgara) async {\n        guard !mesgul else { return }\n        _ = try? await SKTrainServisi.ortak.onizleme(seferId: baglam.sefer.id, tpAtr: 1, slAtr: 1)\n"),
    ("T14-dongu-kapisiz", K, "while !Task.isCancelled, onizlemeEtkin {", "while !Task.isCancelled {"),
    ("T14-gorev-kapisiz", K, "etkin: onizlemeEtkin)) { await onizlemeDongusu() }", "etkin: true)) { await onizlemeDongusu() }"),
    ("T14-kapi-onde", K, "        return gorunur && onde\n    }", "        return gorunur\n    }"),
    ("T14-kapi-tur", K, "guard case .p01? = kip, surenTur == nil, baglam.sefer.durum == .acik", "guard case .p01? = kip, baglam.sefer.durum == .acik"),
    ("T14-resign", K, "UIApplication.willResignActiveNotification", "UIApplication.didEnterBackgroundNotification"),
    ("T14-tus-istek", K, "            kararHatasi = nil\n            eylem()\n",
     "            kararHatasi = nil\n            eylem()\n            Task { await onizlemeDongusu() }\n"),
    ("T14-cizgi-hesap", K, 'c.append(SKFiyatCizgisi(id: "train.tp", fiyat: f, renkHex: SKTemaHex.veri, stil: .kesik, baslik: "TP"))\n        }\n        if let f = o.secenekler?.sl',
     'c.append(SKFiyatCizgisi(id: "train.tp", fiyat: f * tpKat, renkHex: SKTemaHex.veri, stil: .kesik, baslik: "TP"))\n        }\n        if let f = o.secenekler?.sl'),
    ("T14-plan-kosulsuz", K, "if Self.ayniKat(o.tpAtr, izgara.degerler[tpSira ?? izgara.varsayilan], adim: adim),",
     "if true || Self.ayniKat(o.tpAtr == 0 ? 0 : 0, 0, adim: adim),"),
    ("T14-429-seyrelme", K, "case .sinirli: deneme = 0", "case .sinirli: deneme += 1"),
    ("T14-429-sinifsiz", T + "SKTrainServisi.swift", "        case (429, _): return .sinirli\n", ""),
    ("T14-flag-hesap", K, "                if let bitis = Self.an(SKTrainTpSlGorunurDurumu(t.gorunurDurum)?.pencereBitisMs) {",
     "                if let bitis = Self.an(i[\"flagT\"].sayi) {"),
    # T15 · P03 çağrı (Blok 530)
    ("R4-cagri-iskelet", C, "            if !bitenler.isEmpty {", "            SKKalipIskeleti()\n            if !bitenler.isEmpty {"),
    ("T15-servis", C, "    private func karar(_ t: SKTrainTurDTO, _ secim: String) async {\n        guard !mesgul else { return }\n",
     "    private func karar(_ t: SKTrainTurDTO, _ secim: String) async {\n        guard !mesgul else { return }\n        _ = SKTrainServisi.istenebilir\n"),
    ("T15-tur-ac", C, "        mesgul = true\n        kararHatasi = await baglam.kararVer(", "        mesgul = true\n        _ = await baglam.turAc([:])\n        kararHatasi = await baglam.kararVer("),
    ("T15-govde", C, 'baglam.kararVer(t.id, ["secim": .metin(secim)])', 'baglam.kararVer(t.id, ["secim": .metin(secim), "giris": .sayi(1)])'),
    ("T15-secim-ad", C, 'private static let bekle = "BEKLE"', 'private static let bekle = "WAIT"'),
    ("T15-saat-hesap", C, "let bitis = Self.an(gorunur(t).sonKararMs)",
     'let bitis = Self.an(t.karar["acildiMs"]?.sayi).map { $0.addingTimeInterval(baglam.ders.sabitler["CALL_S"]?.deger.sayi ?? 60) }'),
    # 530-d1 TERSİNE: yerel saatle tuş kilidi artık 🔴 (cihaz saati sunucuyla hizalı değil).
    ("T15-tus-yerel-kilit", C, "        let sunucuKapadi = kapananTur == t.id\n",
     "        let sunucuKapadi = kapananTur == t.id || (bitis.map { SKTrainZaman.simdi(Date()) >= $0 } ?? false)\n"),
    ("T15-tus-acik-saat", C, "boy: .esnek(asgariYukseklik: 44), acik: !mesgul) {\n                            Task { await karar(t, Self.bekle) }",
     "boy: .esnek(asgariYukseklik: 44), acik: !mesgul && (bitis?.timeIntervalSinceNow ?? 0) > 0) {\n                            Task { await karar(t, Self.bekle) }"),
    ("T15-kapandi-yerel", C, "                aralikSatirlari(t, dil)\n                if sunucuKapadi {",
     "                aralikSatirlari(t, dil)\n                if bitis == nil { SKYuzeyDurumu(metin: SKTrainHatasi.pencereKapali.metin, renk: .rdlSoluk) }\n                if sunucuKapadi {"),
    ("T15-409-unutulur", C, "        if kararHatasi == .pencereKapali { kapananTur = t.id }\n", ""),
    ("T15-izliyor-hatada", C, "            if let h = baglam.okumaHatasi {", "            if let h = baglam.okumaHatasi, false {"),
    ("T15-elle-ritim-yok", T + "SKDersOynatici.swift", "yenidenSor: { ritim += 1 })", "yenidenSor: { Task { await d.tazele() } })"),
    ("T15-okuma-dusmez", T + "SKDersOynatici.swift", "            okumaHatasi = nil\n            return true", "            return true"),
    ("T15-yon-short", C, 'guard let y = t.karar["yon"]?.sayi, y != 0 else { return nil }', 'let y = t.karar["yon"]?.sayi ?? -1'),
    ("T15-puan-uydurma", C, 'puanMumu: g["puanMumu"]?.sayi', 'puanMumu: 5'),
    ("T15-karsi-hesap", C, 'let karsi = s["karsiOlgu"]?.nesneDegeri?.p1x("netP1x")', 'let karsi = s.p1x("netP1x").map { -$0 }'),
    ("T15-cizgi-hesap", C, 'fiyat: ust, renkHex: SKTemaHex.soluk', 'fiyat: ust * 1.001, renkHex: SKTemaHex.soluk'),
    ("T15-oturum", C, "            mesgul = false\n            kararHatasi = nil\n", "            mesgul = false\n"),
    ("T15-sunucuacar", T + "SKKalipGorunumu.swift", "        kart.sunucuAcar\n", "        kart.sunucuAcar || kart.kalip == .bolge\n"),
    ("T15-sunucuacar-kalip-adi", T + "SKKalipGorunumu.swift", "        kart.sunucuAcar\n", "        kart.kalip == .cagri\n"),
    ("T15-ritim", T + "SKDersOynatici.swift", "SKKalipKaydi.sunucuAcar(kart) {", "SKKalipKaydi.sunucuAcar(kart) || true {"),
    # Blok 532 · ders kartı `sunucuAcar` + P03 şeridi `turYeri`
    ("T9-sunucuacar-eksik", T + "SKTrainModelleri.swift", "    let sunucuAcar: Bool\n", ""),
    ("T9-turyeri-alan", T + "SKTrainModelleri.swift", "    let yer: Int\n", "    let yer: Int\n    let boyu: Int\n"),
    ("T15-serit-sira", T + "SKTurDurumu.swift", 'n = cagri.map { "\\($0.yer)" } ?? "—"', 'n = cagri.map { "\\($0.yer)" } ?? "\\(tur?.sira ?? 0)"'),
    ("T15-serit-kalip-yok", T + "SKTurDurumu.swift", "        guard kalip == .cagri else { return nil }\n", "        guard tur?.kalip == .cagri else { return nil }\n"),
    ("T15-serit-ham-okumaz", T + "SKTurDurumu.swift", 'SKTrainTurYeri($0.gorunurDurum?["turYeri"])', 'SKTrainTurYeri(.sayi(Double($0.sira)))'),
    ("T15-turyeri-sifir", T + "SKTrainModelleri.swift", "t >= 1, y >= 1, t == t.rounded()", "t >= 0, y >= 0, t == t.rounded()"),
    ("T15-oynatici-kalip-gecmez", T + "SKDersOynatici.swift", "kalip: ders.kart.kalip, tur:", "kalip: .cagri, tur:"),
    # T16 · P04 bölge (Blok 531 ← Server 532)
    ("R4-bolge-iskelet", B, "                    hataSatiri\n", "                    hataSatiri\n                    SKKalipIskeleti()\n"),
    ("T16-servis", B, "    private func ciz(_ t: Taslak) async {\n", "    private func yokla() async { _ = try? await SKTrainServisi.ortak.home() }\n\n    private func ciz(_ t: Taslak) async {\n"),
    ("T16-karar-ver", B, "        cizimHatasi = await baglam.turAc(", "        _ = await baglam.kararVer(\"x\", [:])\n        cizimHatasi = await baglam.turAc("),
    ("T16-govde-fazla", B, '"dokunus": .mantik(dokunus)])])', '"dokunus": .mantik(dokunus)]), "atr": .sayi(1)])'),
    ("T16-govde-ad", B, '"dokunus": .mantik(dokunus)', '"tap": .mantik(dokunus)'),
    ("T16-fiyat-uydurma", B, "            guard let son = await cevirici.fiyat(t.son), son > 0 else { return }\n", "            let son = a + Double(t.son - t.bas)\n"),
    ("T16-cevirici-bagsiz", "CryptoHighway/NewComponents/Crypto/TradingChart.swift", "        cevirici?.coordinator = context.coordinator\n", ""),
    ("T16-grafik-cevirisiz", B, "cizgiler: cizgiler, cevirici: cevirici)", "cizgiler: cizgiler)"),
    ("T16-gorunur-okumaz", B, "SKTrainBolgeGorunurDurumu($0.gorunurDurum)", "SKTrainBolgeGorunurDurumu($0.sonuc)"),
    ("T16-alan-eksik", T + "SKTrainModelleri.swift", "        let touchT: Double?\n", ""),
    ("T16-alan-fazla", T + "SKTrainModelleri.swift", "        let closes: Int?\n", "        let closes: Int?\n        let wAtr: Double?\n"),
    ("T16-durum-eksik", T + "SKTrainModelleri.swift", "    case wait, eval, held, broken, flat, expired\n", "    case wait, eval, held, broken, flat\n"),
    ("T16-taraf-ad", T + "SKTrainModelleri.swift", "    case S, R\n", "    case S, R, N\n"),
    ("T16-ret-ad", T + "SKTrainModelleri.swift", "    case MAXZ, FIYATI_KAPSIYOR, FIYATA_YAKIN, TUR_DOLU\n", "    case MAXZ, FIYATI_KAPSIYOR, FIYATA_YAKIN\n"),
    ("T16-saat-hesap", B, "                kalanSure(Self.an(z.bitisMs))\n", "                kalanSure(Self.an(z.lockT + 86_400_000))\n"),
    ("T16-expire", B, "    private static let dokunusPayi: CGFloat = 6\n", "    private static let dokunusPayi: CGFloat = 6\n    private static let EXPIRE = 86_400_000.0\n"),
    ("T16-bitis-okunmaz", T + "SKTrainModelleri.swift", '            bitisMs = h["bitisMs"].sayi\n', '            bitisMs = nil\n'),
    ("T16-puan-uydurma", B, 'let k = baglam.ders.sabitler["K"]?.deger.sayi', "let k = Optional(6.0)"),
    ("T16-neden-okunmaz", T + "SKTrainServisi.swift", 'return ayrinti(mesaj, "neden").flatMap(SKTrainBolgeReddi.init(rawValue:)).map { .bolgeReddi(neden: $0, esik: nil) } ?? .gecersizKarar', "return .gecersizKarar"),
    ("T16-ret-anahtar", T + "SKTrainServisi.swift", 'case .bolgeReddi(.TUR_DOLU, _): return ("sk.train.p04.ret.TUR_DOLU"', 'case .bolgeReddi(.TUR_DOLU, _): return ("sk.train.hata.INVALID_DECISION"'),
    ("T16-esik-uydurma", T + "SKTrainServisi.swift", 'esik: ders.sabitler["MINGAP"]?.deger.sayi)', "esik: 0.25)"),
    ("T16-dersle-yok", T + "SKDersOynatici.swift", "SKTrainHatasi.sinifla(error).dersle(ders)", "SKTrainHatasi.sinifla(error)"),
    ("T16-renk-eski", T + "SKTurDurumu.swift", "hata?.kararReddi == true ? .rdlZarar", "hata == .gecersizKarar ? .rdlZarar"),
    ("T16-ses-eski", T + "SKDersOynatici.swift", "if h.kararReddi {", "if h == .gecersizKarar {"),
    ("T16-izliyor-hatada", B, "        if let h = baglam.okumaHatasi {", "        if let h = baglam.okumaHatasi, false {"),
    ("T16-oturum", B, "            cizimHatasi = nil\n            gonderilen = nil\n", "            gonderilen = nil\n"),
    # Blok 531-d1 · denetim D1 (ScrollView kaydırması) · D2 (asılı taslak)
    ("T16-jest-alcak", B, "        .highPriorityGesture(\n", "        .gesture(\n"),
    ("T16-jest-esanli", B, "        .highPriorityGesture(\n", "        .simultaneousGesture(\n"),
    ("T16-taslak-state", B, "    @GestureState private var taslak: Taslak?\n", "    @State private var taslak: Taslak?\n"),
    ("T16-taslak-elle", B, "                    gonderilen = t\n", "                    gonderilen = t\n                    taslak = t\n"),
    ("T16-taslak-updating-yok", B, ".updating($taslak) { d, durum, _ in", ".onChanged { d in"),
    ("T16-gonderilen-asili", B, "        defer {\n            mesgul = false\n            gonderilen = nil\n", "        defer {\n            mesgul = false\n"),
    ("T16-bant-gonderilmez", B, "if let t = taslak ?? gonderilen {", "if let t = taslak {"),
    ("T16-karne-yok", T + "SKKarne.swift", "                        SKBolgeKarnesi(tur: tur)\n", ""),
    ("T16-karne-kaynak", B, 'tur.sonuc?["bolgeler"]?.dizi', 'tur.gorunurDurum?["bolgeler"]?.dizi'),
    ("T16-cizgi-hesap", B, "fiyat: alt, renkHex: renk", "fiyat: alt * 0.999, renkHex: renk"),
    # T17 · canlı satırlar (Blok 534-d)
    ("T17-hesap-basabas", CS, "SKSayi.sayi(b.p, hane: 2, dil: dil)", "SKSayi.sayi(b.p * 100, hane: 2, dil: dil)"),
    ("T17-hesap-cagri", K, "basaBas: (p.basaBas.d, p.basaBas.p, p.basaBas.x))\n                }",
     "basaBas: (p.basaBas.d, p.basaBas.p - 1, p.basaBas.x))\n                }"),
    ("T17-hesap-bolge", B, "deger: SKSanalDolar.fiyat(z.tutmaEsigi, dil: dil))", "deger: SKSanalDolar.fiyat(z.tutmaEsigi * 1.001, dil: dil))"),
    ("T17-offline-sonuc", CS, "                }\n            } else {\n                SKTrainCanliYok()\n            }\n", "                }\n            }\n"),
    ("T17-offline-gecikme", CS, 'SKTrainPara.metin(s.ucretP1x)), deger: "")\n            } else {\n                SKTrainCanliYok()\n            }',
     'SKTrainPara.metin(s.ucretP1x)), deger: "")\n            }'),
    ("T17-offline-bolge", B, "            } else if gorunur?.canli == nil {\n                SKTrainCanliYok()\n            }", "            }"),
    ("T17-offline-kapi", K, "if g.canli == nil || g.canli?.acik != nil {", "if g.canli?.acik != nil {"),
    ("T17-offline-anahtar", CS, 'dilAnahtari: "sk.terminal.grafik.canliYok"', 'dilAnahtari: "sk.terminal.grafik.canli"'),
    ("T17-anahtar-degisti", CS, '"sk.train.p01.rrNet"', '"sk.train.p01.rr"'),
    ("T17-away-sabit", B, 'if let away = baglam.ders.sabitler["AWAY"]?.deger.sayi {', "if let away = Optional(0.5) {"),
    # T18 · karne bölümü (Blok 534-e)
    ("T18-hesap-ortalama", KK, 'deger: KB.pnl(k.n("aw"))', 'deger: KB.pnl(k.n("aw").map { $0 * 2 })'),
    ("T18-hesap-defter", D, "SKSayi.sayi(rr, hane: 2, dil: dil)", "SKSayi.sayi(a / b, hane: 2, dil: dil)"),
    ("T18-karne-yerel", KR, "let k = gecerliKarne {", "let k = Optional([String: SKHamJSON]()) {"),
    ("T18-anahtar-degisti", KK, '"sk.train.p05.kovalama"', '"sk.train.p05.yakin"'),
    ("T18-alan-p01", KK, 'k.n("atrAvg")', 'k.n("atrOrt")'),
    ("T18-alan-p05", KK, 'k.n("past")', 'k.n("gecmis")'),
    ("T18-alan-p03", KK, 'b.n("karsiOlguNetP1x")', 'b.n("karsiNetP1x")'),
    ("T18-defter-alan", D, 's["rrG"]', 's["rr"]'),
    ("T18-birak-cizgi", K, 'if g.faz == "birak", let f = g.iz?.decP {', 'if g.faz == "birak", let f = g.giris {'),
    ("T18-kisa-sutun", KK, '"sk.train.etiket.brutKisa"', '"sk.train.etiket.brut"'),
    ("T18-boyut-ham-tpsl", K, "deger: giris.adetMetni)", "deger: giris.adet)"),
    ("T18-boyut-ham-cagri", C, "deger: d.adetMetni)", "deger: d.adet)"),
    # T19 · iniş denetimi §5 karşı örnekleri (8, Fable 10-29: hepsi T17/T18'den kaçmıştı) + D1/D2 (Blok 534-d1)
    ("T19-ks1-tekli-eksi", KK, 'deger: KB.pnl(k.n("aw"))', 'deger: KB.pnl(k.n("aw").map { -$0 })'),
    ("T19-ks2-abs", KK, 'deger: KB.pnl(k.n("aw"))', 'deger: KB.pnl(k.n("aw").map(abs))'),
    ("T19-ks3-brut-net-alani", CS, "deger: SKTrainPara.pnl(a.brutP1x)", "deger: SKTrainPara.pnl(a.netP1x)"),
    ("T19-ks4-acik-nil", K, "SKTrainCanliSonucSatirlari(acik: g.canli?.acik)", "SKTrainCanliSonucSatirlari(acik: nil)"),
    ("T19-ks5-p04-birim", B, "SKSanalDolar.fiyat(u.fiyat, dil: dil)", "SKSanalDolar.fiyat(u.atr, dil: dil)"),
    ("T19-ks6-p02-sl-tp", SY, "SKSanalDolar.fiyat(gi.sl, dil: dil)", "SKSanalDolar.fiyat(gi.tp, dil: dil)"),
    ("T19-ks7-rounded", KK, 'deger: KB.pnl(k.n("aw"))', 'deger: KB.pnl(k.n("aw").map { $0.rounded() })'),
    ("T19-ks8-kovalama-amber", CS, ".foregroundStyle(s.chase ? Color.rdlAmber : Color.rdlMetin)", ".foregroundStyle(Color.rdlMetin)"),
    ("T19-kovalama-amber-satir", CS, "degerRengi: s.chase ? .rdlAmber : .rdlMetin)", "degerRengi: .rdlMetin)"),
    ("T19-gecikme-alan", CS, "deger: SKSayi.carpan(s.stopATR, dil: dil)", "deger: SKSayi.carpan(s.stopIsaretteAtr, dil: dil)"),
    ("T19-bolge-alan", B, "deger: SKSanalDolar.fiyat(z.kirilmaKapanisi, dil: dil))", "deger: SKSanalDolar.fiyat(z.tutmaEsigi, dil: dil))"),
    ("T19-d1-p05-yok", D, "            if let p05 = SKP05DefterSatiri(sonuc: tur.sonuc, turSuresi: turSuresi) {\n                p05\n            }\n", ""),
    ("T19-d1-p02-yok", D, "            if tur.kalip == .sinyalSeferi, let p02 = SKP02DefterSatiri(sonuc: tur.sonuc) {\n                p02\n            }\n", ""),
    ("T19-d1-p05-alan", D, 's["stopATR"]', 's["stopAtr"]'),
    ("T19-d1-p02-alan", D, 's["riskYuzde"]', 's["risk"]'),
    ("T19-d1-p05-hesap", D, "SKSayi.carpan(stopATR, dil: dil, hane: 1...1)", "SKSayi.carpan(stopATR - 1, dil: dil, hane: 1...1)"),
    ("T19-d1-p02-yuvarla", D, "SKSayi.sayi(riskYuzde, hane: 1, dil: dil)", "SKSayi.sayi(riskYuzde.rounded(), hane: 1, dil: dil)"),
    ("T19-d1-anahtar", D, '"sk.train.p05.biraktin"', '"sk.train.p05.birak"'),
    ("T19-d2-olay-yok", B, "if let olay = z.olay?.metin(baglam.ders.sonucCumleleri) {", "if let olay = z.olay?.metin([:]) {"),
    ("T19-d2-birak-alan", K, 'let a = g.canli?.birakSonrasiAtr {', 'let a = g.canli?.fiyat {'),
    # T19 · yeniden iniş denetimi §5 karşı örnekleri Y1–Y9 (Fable 10-29: 8'i kaçmıştı) + D3′ (Blok 534-d2).
    # Demet çapa = aynı dosyada sırayla birden çok değişiklik (karşılıklı takas).
    ("T19-y1-sabit-olay", B, "Text(verbatim: olay)", 'Text(verbatim: "S1 held: price moved 1 ATR away.")'),
    ("T19-y2-p02-atr-risk", D, '"ATR $" + SKSayi.sayi(atr, hane: 0, dil: dil)) // pilot `CK.fmt(x.atr,0)`',
     '"ATR $" + SKSayi.sayi(riskYuzde, hane: 0, dil: dil)) // pilot `CK.fmt(x.atr,0)`'),
    ("T19-p01-atr-rr", D, '"ATR $" + SKSayi.sayi(atr, hane: 0, dil: dil)) // pilot `CK.fmt(r.atr,0)`',
     '"ATR $" + SKSayi.sayi(rr, hane: 0, dil: dil)) // pilot `CK.fmt(r.atr,0)`'),
    ("T19-p01-tp-sl-takas", D, ('"TP/SL " + SKSayi.sayi(a,', '"/" + SKSayi.sayi(b,'), ('"TP/SL " + SKSayi.sayi(b,', '"/" + SKSayi.sayi(a,')),
    ("T19-y3-anahtar-takas", D, ('"sk.train.p05.gecikmeKisa", value: "DELAY")', '"sk.train.p05.son", value: "end") + " "'),
     ('"sk.train.p05.son", value: "DELAY")', '"sk.train.p05.gecikmeKisa", value: "end") + " "')),
    ("T19-y4-yuzde-silindi", D, "                Text(verbatim: pctMetni(dil))\n                    .rdlYazi(.satirMetni)\n                    .monospacedDigit()\n                    .foregroundStyle(Color.rdlVeri)\n                    .skTekSatir()\n", ""),
    ("T19-y5-stop-atr", D, '"STOP " + SKSayi.carpan(stopATR,', '"STOP " + SKSayi.carpan(atr,'),
    ("T19-y6-encok-son-takas", D, ("SKSayi.sayi(a, hane: 2, dil: dil)", "SKSayi.carpan(e, dil: dil, hane: 2...2)"),
     ("SKSayi.sayi(e, hane: 2, dil: dil)", "SKSayi.carpan(a, dil: dil, hane: 2...2)")),
    ("T19-y7-birak-renk", K, "degerRengi: skParaYonRengi(a))", "degerRengi: .rdlMetin)"),
    ("T19-y8-p02-yon-renk", D, ".foregroundStyle(long ? Color.rdlVeri : Color.rdlZarar)", ".foregroundStyle(long ? Color.rdlZarar : Color.rdlVeri)"),
    ("T19-y9-enter-pass", D, 'R = mode == "enter" ? s["R"]?.sayi : nil', 'R = mode == "pass" ? s["R"]?.sayi : nil'),
    ("T19-d3-isaret-otesi-alan", D, "SKSayi.carpan(pastATR,", "SKSayi.carpan(stopATR,"),
    ("T19-d3-isaret-otesi-renk", D, '+ " ATR", degerRengi: .rdlVeri)', '+ " ATR", degerRengi: .rdlAmber)'),
    ("T19-d3-mum-alan", D, "SKSayi.sayi(Double(delayC), hane: 0, dil: dil), delayC)", "SKSayi.sayi(delayS, hane: 0, dil: dil), delayC)"),
    ("T19-d3-mum-cogul-sayisi", D, "SKSayi.sayi(Double(delayC), hane: 0, dil: dil), delayC)", "SKSayi.sayi(Double(delayC), hane: 0, dil: dil), 1)"),
    ("T19-d3-mum-tekil-kip", D, 'AppLocale.plural("sk.train.p05.mum", SKSayi.sayi(Double(delayC), hane: 0, dil: dil), delayC)',
     '"\\(delayC) " + AppLocale.t("sk.train.p05.mum", value: "candles")'),
    ("T19-d3-neden-renk", D, ".foregroundStyle(SKTrainPara.renk(netP1x))", '.foregroundStyle(neden == "TP" ? Color.rdlVurgu : Color.rdlZarar)'),
    ("T19-d3-r-yok-satir", D, "?? Color.rdlSoluk)\n", ")\n"),
    # Blok 534-d3 · orkestra K2: P05 yön · neden · başa baş + P01 SÜRE.
    ("T19-k2-yon-ters", D, 'Text(verbatim: long ? "▲" : "▼")', 'Text(verbatim: long ? "▼" : "▲")'),
    ("T19-k2-yon-alan", D, "long = dir > 0", "long = dir < 0"),
    ("T19-k2-neden-takas", D, 'case .target: return AppLocale.t("sk.train.p05.sebep.target"', 'case .target: return AppLocale.t("sk.train.p05.sebep.stop"'),
    ("T19-k2-neden-kume", D, "case target, stop, time,", "case target, stop, timeout,"),
    ("T19-k2-neden-alan", D, 's["reason"]?.metinDegeri, turSuresi: turSuresi)', 's["mode"]?.metinDegeri, turSuresi: turSuresi)'),
    ("T19-k2-neden-rol", D, "Text(verbatim: metin) // pilot kart başı", "Text(verbatim: metin.lowercased()) // pilot kart başı"),
    ("T19-k2-neden-renk", D, "                .rdlYazi(.etiket)\n                .foregroundStyle(Color.rdlSoluk)",
     "                .rdlYazi(.etiket)\n                .foregroundStyle(Color.rdlMetin)"),
    ("T19-k2-neden-sure-uydurma", D, "guard let turSuresi else { return nil }", 'let turSuresi = turSuresi ?? "2:00:00"'),
    ("T19-k2-sure-sabiti", T + "SKDersOynatici.swift", 'ders.sabitler["ROUND_MS"]', 'ders.sabitler["FLAG_MS"]'),
    ("T19-k2-basabas-mod", D, 'if mode == "enter", let bd = s["basaBas"]', 'if mode == "pass", let bd = s["basaBas"]'),
    ("T19-k2-basabas-yok", D, "deger: SKTrainPlanSatirlari.basaBasMetni(b), degerRengi: .rdlVeri)", "deger: \"—\", degerRengi: .rdlVeri)"),
    ("T19-k2-p01-sure-alan", D, 'sureS = s["sureS"]?.sayi', 'sureS = s["delayS"]?.sayi'),
    ("T19-k2-p01-sure-yok", D, '(sureS.map(SKM3Bicim.gecen) ?? "—")', '"—"'),
    # Blok 534-d4 · K2-1: kaçırılan tur nedeni back · expired.
    ("T19-k21-kume", D, "case target, stop, time, back, expired }", "case target, stop, time }"),
    ("T19-k21-mod", D, 's["mode"]?.metinDegeri == "missed"', 's["mode"]?.metinDegeri == "pass"'),
    ("T19-k21-takas", D, 'case .back: return AppLocale.t("sk.train.p05.sebep.back"', 'case .back: return AppLocale.t("sk.train.p05.sebep.stop"'),
    ("T19-k21-sure-sabiti", T + "SKDersOynatici.swift", 'ders.sabitler["FLAG_MS"]', 'ders.sabitler["ROUND_MS"]'),
    ("T19-k21-sure-uydurma", D, "guard let kararSuresi else { return nil }", 'let kararSuresi = kararSuresi ?? "15:00"'),
    ("T19-k21-satir-yok", D, "            if let kacan = SKP05KacirmaSatiri(sonuc: tur.sonuc, kararSuresi: kararSuresi, kacirma: rozet.kacirma) {\n                kacan\n            }\n", ""),
    # Blok 534-d4 · N1 sınıfı — iniş denetimi 534-d3 §2'nin kaçan dokuz karşı-örneği (Z1–Z9) + sınıf eşleri.
    ("T19-n1-z1-pct-pastATR", D, 'pct = s["pct"]?.sayi', 'pct = s["pastATR"]?.sayi'),
    ("T19-n1-z2-delayC-delayS", D, 'let delayC = s["delayC"]?.sayi', 'let delayC = s["delayS"]?.sayi'),
    ("T19-n1-z3-demet-takas", D, "(delayS, Int(delayC), stopATR, pastATR, atr)", "(delayS, Int(delayC), pastATR, stopATR, atr)"),
    ("T19-n1-z4-mum-renk", D, "delayC))\n                    .rdlYazi(.satirMetni)\n                    .monospacedDigit()\n                    .foregroundStyle(Color.rdlMetin)",
     "delayC))\n                    .rdlYazi(.satirMetni)\n                    .monospacedDigit()\n                    .foregroundStyle(Color.rdlAmber)"),
    ("T19-n1-z5-ok-renk", D, 'düz metin\n                    .rdlYazi(.satirMetni)\n                    .foregroundStyle(Color.rdlMetin)',
     'düz metin\n                    .rdlYazi(.satirMetni)\n                    .foregroundStyle(long ? Color.rdlVeri : Color.rdlZarar)'),
    ("T19-n1-z6-time-delayS", D, '"time %@"), turSuresi).buyukHarf(.dil)', '"time %@"), SKM3Bicim.gecen(delayS)).buyukHarf(.dil)'),
    ("T19-n1-z7-p01-sure-renk", D, 'satir r soluk`\n                .rdlYazi(.satirMetni)\n                .monospacedDigit()\n                .foregroundStyle(Color.rdlSoluk)',
     'satir r soluk`\n                .rdlYazi(.satirMetni)\n                .monospacedDigit()\n                .foregroundStyle(Color.rdlVeri)'),
    ("T19-n1-z8-stop-hane", D, "SKSayi.carpan(stopATR, dil: dil, hane: 1...1)", "SKSayi.carpan(stopATR, dil: dil, hane: 3...3)"),
    ("T19-n1-z9-atr-dal", D, "atr >= 100 ? 0 : 2", "atr >= 100 ? 2 : 0"),
    ("T19-n1-z9b-atr-esik", D, "atr >= 100 ? 0 : 2", "atr > 100 ? 0 : 2"),
    ("T19-n1-p01-anahtar", D, 'let rr = s["rrG"]?.sayi', 'let rr = s["rrN"]?.sayi'),
    ("T19-n1-p01-demet", D, "(self.a, self.b, self.rr, self.res, self.atr) = (a, b, rr, res, atr)",
     "(self.a, self.b, self.rr, self.res, self.atr) = (b, a, rr, res, atr)"),
    ("T19-n1-p02-anahtar", D, 'let atr = s["atr"]?.sayi, let neden = s["neden"]', 'let atr = s["riskYuzde"]?.sayi, let neden = s["neden"]'),
    ("T19-n1-p02-demet", D, "(self.yon, self.riskYuzde, self.atr, self.neden, self.netP1x) = (yon, risk, atr, neden, Int(net))",
     "(self.yon, self.riskYuzde, self.atr, self.neden, self.netP1x) = (yon, atr, risk, neden, Int(net))"),
    ("T19-n1-p01-atr-hane", D, "SKSayi.sayi(atr, hane: 0, dil: dil)) ", "SKSayi.sayi(atr, hane: 2, dil: dil)) "),
    ("T19-n1-p05-pastATR-hane", D, "SKSayi.carpan(pastATR, dil: dil, hane: 1...1)", "SKSayi.carpan(pastATR, dil: dil, hane: 2...2)"),
    ("T19-n1-expired-karar", D, '"no decision in %@"), kararSuresi)', '"no decision in %@"), turSuresi ?? kararSuresi)'),
    ("T19-n1-p05-gecikme-renk", D, '+ " " + SKM3Bicim.gecen(delayS))\n                    .rdlYazi(.satirMetni)\n                    .monospacedDigit()\n                    .foregroundStyle(Color.rdlMetin)',
     '+ " " + SKM3Bicim.gecen(delayS))\n                    .rdlYazi(.satirMetni)\n                    .monospacedDigit()\n                    .foregroundStyle(Color.rdlSoluk)'),
    # Blok 534-d4 · R2: geçen süre aşağı.
    ("T19-r2-yukari", "CryptoHighway/SK/Servis/SKM3Istemci.swift", "sure(saniye.rounded(.down))", "sure(saniye.rounded(.up))"),
    ("T19-r2-defter-sure", D, "SKM3Bicim.gecen(delayS)", "SKM3Bicim.sure(delayS)"),
    ("T19-r2-karne-sure", KK, 'k.n("delay").map(SKM3Bicim.gecen)', 'k.n("delay").map(SKM3Bicim.sure)'),
    ("T19-r2-canli-sure", CS, "SKM3Bicim.gecen(s.delayS)", "SKM3Bicim.sure(s.delayS)"),
    # Blok 534-d5 C1: kaçırılan tur satırı ok + neden; çapa yeni gövdeye taşındı (aynı yasa: neden ortak bileşenle).
    ("T19-k21-ayri-bilesen", D, "                SKP05NedenSatiri(metin: neden)\n            } else {",
     "                Text(verbatim: neden).foregroundStyle(Color.rdlZarar)\n            } else {"),

    # ─── Blok 534-d5 · N1-s: denetçinin 534-d4 karşı-örnekleri (A1–A16, 9 kaçan dahil) — `DENETIM-INIS-534-d4` §2 ───
    ("N1s-A1-kacirma-ders", D,
     'guard let s = sonuc, s["ders"]?.metinDegeri == "P05", s["mode"]?.metinDegeri == "missed",',
     'guard let s = sonuc, s["ders"]?.metinDegeri == "P02", s["mode"]?.metinDegeri == "missed",'),
    ("N1s-A2-neden-ham-takas", D, "private enum Neden: String { case target, stop, time, back, expired }",
     'private enum Neden: String { case target, stop, time, back = "expired", expired = "back" }'),
    ("N1s-A3-oynatici-sabit-takas", OY,
     ('turSuresi: ders.sabitler["ROUND_MS"]', 'kararSuresi: ders.sabitler["FLAG_MS"]'),
     ('turSuresi: ders.sabitler["FLAG_MS"]', 'kararSuresi: ders.sabitler["ROUND_MS"]')),
    ("N1s-A4-geri-sayim-yuvarlama", SI, "let s = max(0, Int(saniye.rounded(.up)))",
     "let s = max(0, Int(saniye.rounded(.toNearestOrAwayFromZero)))"),
    ("N1s-A5-geri-sayim-gecen", TD, "Text(verbatim: SKM3Bicim.sure(kalan))", "Text(verbatim: SKM3Bicim.gecen(kalan))"),
    ("N1s-A6-p02-risk-renk", D,
     'Text(verbatim: dil == .tr ? "%" + g : g + "%")\n                    .rdlYazi(.satirMetni)\n                    .monospacedDigit()\n                    .foregroundStyle(Color.rdlMetin)',
     'Text(verbatim: dil == .tr ? "%" + g : g + "%")\n                    .rdlYazi(.satirMetni)\n                    .monospacedDigit()\n                    .foregroundStyle(Color.rdlAmber)'),
    ("N1s-A7-p02-atr-hane", D,
     'Text(verbatim: "ATR $" + SKSayi.sayi(atr, hane: 0, dil: dil)) // pilot `CK.fmt(x.atr,0)`',
     'Text(verbatim: "ATR $" + SKSayi.sayi(atr, hane: 2, dil: dil)) // pilot `CK.fmt(x.atr,0)`'),
    ("N1s-A8-pct-pastATR-bosluk", D, 'pct = s["pct"]?.sayi', 'pct = s[ "pastATR" ]?.sayi'),
    ("N1s-A9-basabas-demet", D, 'basaBas = (bd, bp, s["basaBas"]?["x"].sayi)', 'basaBas = (bp, bd, s["basaBas"]?["x"].sayi)'),
    ("N1s-A10-neden-aile", D, "            Text(verbatim: metin) // pilot kart başı `.lab` (büyük harf, soluk)\n                .rdlYazi(.etiket)",
     "            Text(verbatim: metin) // pilot kart başı `.lab` (büyük harf, soluk)\n                .rdlYazi(.satirMetni)"),
    ("N1s-A11-back-kucuk", D, 'case .back: return AppLocale.t("sk.train.p05.sebep.back", value: "back at start").buyukHarf(.dil)',
     'case .back: return AppLocale.t("sk.train.p05.sebep.back", value: "back at start")'),
    ("N1s-A12-karne-sure-birim", KR, 'case "sure":  return SKM3Bicim.gecen(n / 1000)', 'case "sure":  return SKM3Bicim.gecen(n)'),
    ("N1s-A13-defter-ust-takas", D, "SKDefterTuru(tur: tur, turSuresi: turSuresi, kararSuresi: kararSuresi)",
     "SKDefterTuru(tur: tur, turSuresi: kararSuresi, kararSuresi: turSuresi)"),
    ("N1s-A14-kacirma-mod-genis", D, 's["mode"]?.metinDegeri == "missed",', 's["mode"]?.metinDegeri != "enter",'),
    ("N1s-A15-p01-sure-carpan", D, "(sureS.map(SKM3Bicim.gecen) ?? \"—\")", "(sureS.map { SKM3Bicim.gecen($0 * 60) } ?? \"—\")"),
    ("N1s-A16-dir-th", D, 'let dir = s["dir"]?.sayi else { return nil }', 'let dir = s["th"]?.sayi else { return nil }'),
    # ─── N1-s kendi sınıf mutantları (her tablo ≥ 2) ───
    # (1) renk tablosu
    ("N1s-renk-p02-neden", D, "Text(verbatim: neden)\n                    .rdlYazi(.satirMetni)\n                    .foregroundStyle(SKTrainPara.renk(netP1x))",
     "Text(verbatim: neden)\n                    .rdlYazi(.satirMetni)\n                    .foregroundStyle(Color.rdlMetin)"),
    ("N1s-renk-tablosuz-parca", D, "                Spacer(minLength: 0)\n                Text(verbatim: neden)",
     "                Text(verbatim: yon)\n                    .foregroundStyle(Color.rdlMetin)\n                Spacer(minLength: 0)\n                Text(verbatim: neden)"),
    ("N1s-renk-baslik-sembol", D, 'Text(verbatim: tur.sembol + " · " + SKTrainZaman.aralik(tur.aralik))\n                    .rdlYazi(.etiket)\n                    .foregroundStyle(Color.rdlSoluk)',
     'Text(verbatim: tur.sembol + " · " + SKTrainZaman.aralik(tur.aralik))\n                    .rdlYazi(.etiket)\n                    .foregroundStyle(Color.rdlMetin)'),
    ("N1s-renk-kacan-ok", D, '            Text(verbatim: long ? "▲" : "▼") // pilot `oklar(r.dir)` (:358 · :635)\n                .rdlYazi(.satirMetni)\n                .foregroundStyle(Color.rdlMetin)',
     '            Text(verbatim: long ? "▲" : "▼") // pilot `oklar(r.dir)` (:358 · :635)\n                .rdlYazi(.satirMetni)\n                .foregroundStyle(Color.rdlVeri)'),
    # (1) hane tablosu
    ("N1s-hane-p02-risk", D, "let g = SKSayi.sayi(riskYuzde, hane: 1, dil: dil)", "let g = SKSayi.sayi(riskYuzde, hane: 2, dil: dil)"),
    ("N1s-hane-p05-mum", D, "SKSayi.sayi(Double(delayC), hane: 0, dil: dil)", "SKSayi.sayi(Double(delayC), hane: 1, dil: dil)"),
    ("N1s-hane-p01-rr", D, '"R:R " + SKSayi.sayi(rr, hane: 2, dil: dil)', '"R:R " + SKSayi.sayi(rr, hane: 1, dil: dil)'),
    # Z · tur başlığı rozeti (pilot :635 · P01:667)
    ("N1s-Z-yesil-renk", D, '(AppLocale.t("sk.train.p05.yesil", value: "GREEN"), Color.rdlVeri)',
     '(AppLocale.t("sk.train.p05.yesil", value: "GREEN"), Color.rdlVurgu)'),
    ("N1s-Z-rozet-ders", D, 'if ders == "P05", let mode = s?["mode"]?.metinDegeri {', 'if ders == "P02", let mode = s?["mode"]?.metinDegeri {'),
    ("N1s-Z-kacirma-dusuk", D, "kacirma = (tur.durum.metin, tur.durum.renk)", "kacirma = nil"),
    ("N1s-Z-kacirma-gecmez", D, "kararSuresi: kararSuresi, kacirma: rozet.kacirma)", "kararSuresi: kararSuresi, kacirma: nil)"),
    ("N1s-Z-p01-renk-takas", D, 'renk = res == "TP" ? Color.rdlVeri : Color.rdlZarar', 'renk = res == "SL" ? Color.rdlVeri : Color.rdlZarar'),
    ("N1s-Z-yesil-kirmizi-kapi", D, "if net >= 0 {", "if net > 0 {"),
    # C1 · kaçırılan turda yön oku
    ("N1s-C1-ok-ters", D, "        long = dir > 0\n        self.kacirma = kacirma", "        long = dir < 0\n        self.kacirma = kacirma"),
    ("N1s-C1-ok-yok", D, '            Text(verbatim: long ? "▲" : "▼") // pilot `oklar(r.dir)` (:358 · :635)\n                .rdlYazi(.satirMetni)\n                .foregroundStyle(Color.rdlMetin)\n                .skTekSatir()\n            if let k = kacirma {',
     '            if let k = kacirma {'),
    # (3) ders kapısı tablosu
    ("N1s-kapi-p01", D, 'guard let s = sonuc, s["ders"]?.metinDegeri == "P01",', 'guard let s = sonuc, s["ders"]?.metinDegeri == "P05",'),
    ("N1s-kapi-p02-kalip", D, "if tur.kalip == .sinyalSeferi, let p02 = SKP02DefterSatiri(sonuc: tur.sonuc) {",
     "if let p02 = SKP02DefterSatiri(sonuc: tur.sonuc) {"),
    ("N1s-kapi-kacan-mod", D, 's["mode"]?.metinDegeri == "missed",\n              let dir', 's["mode"]?.metinDegeri == "pass",\n              let dir'),
    # (4) ayrıştırıcı körlüğü (boşluk / self'siz / etiketli demet)
    ("N1s-ayr-bosluk-stop", D, 'let stopATR = s["stopATR"]?.sayi', 'let stopATR = s [ "pastATR" ]?.sayi'),
    ("N1s-ayr-selfsiz-demet", D, '(after, endATR) = mode == "pass" ? (s["after"]?.sayi, s["endATR"]?.sayi)',
     '(after, endATR) = mode == "pass" ? (s["endATR"]?.sayi, s["after"]?.sayi)'),
    ("N1s-ayr-p02-etiketli-demet", D, 'basaBas = (bd, bp, s["basaBas"]?["atrKati"].sayi)', 'basaBas = (bp, bd, s["basaBas"]?["atrKati"].sayi)'),
    # (2) süre kaynakları tablosu
    ("N1s-sure-p05-gecis", D, "SKP05DefterSatiri(sonuc: tur.sonuc, turSuresi: turSuresi)", "SKP05DefterSatiri(sonuc: tur.sonuc, turSuresi: kararSuresi)"),
    ("N1s-sure-round-flag", OY, 'turSuresi: ders.sabitler["ROUND_MS"]', 'turSuresi: ders.sabitler["FLAG_MS"]'),
    ("N1s-sure-p01-yukari", D, "(sureS.map(SKM3Bicim.gecen) ?? \"—\")", "(sureS.map(SKM3Bicim.sure) ?? \"—\")"),
    # (5) ms→sn tablosu
    ("N1s-ms-karne-60", KR, 'case "sure":  return SKM3Bicim.gecen(n / 1000)', 'case "sure":  return SKM3Bicim.gecen(n / 60)'),
    ("N1s-ms-canli-fazla-bolme", CS, "SKM3Bicim.gecen(s.delayS)", "SKM3Bicim.gecen(s.delayS / 1000)"),
    ("N1s-ms-karne-kaynak", KK, 'k.n("delay").map(SKM3Bicim.gecen)', 'k.n("delayMs").map(SKM3Bicim.gecen)'),
]


def kopya(td: Path) -> None:
    shutil.copytree(KOK / "CryptoHighway/SK", td / "CryptoHighway/SK")
    for rel in ("Routing/MainFlowRouter.swift", "Utils/FeatureGate.swift", "NewComponents/Crypto/TradingChart.swift",
                "Localization/en.lproj/Localizable.strings", "Localization/tr.lproj/Localizable.strings"):
        (td / "CryptoHighway" / rel).parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(KOK / "CryptoHighway" / rel, td / "CryptoHighway" / rel)


def kos(td: Path) -> int:
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True,
                          env={**os.environ, "SK_TRAIN_KOK": str(td)}).returncode


def main() -> int:
    kotu = 0
    with tempfile.TemporaryDirectory() as t:
        td = Path(t)
        kopya(td)
        r = kos(td)
        print(f"{'✅' if r == 0 else '🔴'} kontrol (bozulmamış kopya) → çıkış {r}")
        kotu += r != 0
        for ad, dosya, eski, yeni in MUTANTLAR:
            p = td / dosya
            asil = p.read_text(encoding="utf-8")
            ciftler = list(zip(eski, yeni)) if isinstance(eski, tuple) else [(eski, yeni)]
            bozuk = asil
            for e, y in ciftler:
                if e not in bozuk:
                    bozuk = None
                    break
                bozuk = bozuk.replace(e, y, 1)
            if bozuk is None:
                print(f"🔴 {ad}: ÇAPA YOK")
                kotu += 1
                continue
            p.write_text(bozuk, encoding="utf-8")
            r = kos(td)
            p.write_text(asil, encoding="utf-8")
            print(f"{'✅' if r == 1 else '🔴'} {ad} → çıkış {r}")
            kotu += r != 1
    print(f"{'✅' if kotu == 0 else '🔴'} MUTASYON {len(MUTANTLAR) + 1 - kotu}/{len(MUTANTLAR) + 1}")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(main())
