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
DAVRANIS = KOK / "tools/numbers/sk_defter_sunum_534_guard.py"
T = "CryptoHighway/SK/Train/"
K = T + "Kalip/SKKalipTpSlTur.swift"
C = T + "Kalip/SKKalipCagri.swift"
B = T + "Kalip/SKKalipBolge.swift"
CS = T + "Kalip/SKTrainCanliSatirlari.swift"
KK = T + "SKKalipKarnesi.swift"
KR = T + "SKKarne.swift"
D = T + "SKDefter.swift"
DS = T + "SKDefterSunum.swift"  # Blok 534-d6 S: defter satırlarının saf sunum katmanı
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
    ("T14-resign", K, "UIApplication.willResignActiveNotification)) { _ in\n            onde = false", "UIApplication.didEnterBackgroundNotification)) { _ in\n            onde = false"),
    # X56 (52456dcf) ikinci willResignActive dinleyicisi (olay izi) ekledi; çapa `onde = false` dinleyicisine daraltıldı.
    ("T14-tus-istek", K, "            kararHatasi = nil\n            eylem()\n",
     "            kararHatasi = nil\n            eylem()\n            Task { await onizlemeDongusu() }\n"),
    # Blok 535-a: çizgi saf rol tablosundan (`R.seviyeCizgisi`) — hesap mutantı aynı yerde.
    ("T14-cizgi-hesap", K, 'c.append(R.seviyeCizgisi(.tp, f))\n        }\n        if let f = o.secenekler?.sl',
     'c.append(R.seviyeCizgisi(.tp, f * tpKat))\n        }\n        if let f = o.secenekler?.sl'),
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
    # #432 karar A (530-d1'in yerine): tuş kapısı sayaçtan; kapı düşerse ya da kapı dışında ikinci saat kıyası doğarsa 🔴.
    ("T15-sayac-kapisi-duser", C, "        let pencereKapali = kapananTur == t.id || sayaciBitenTur == t.id\n            || Self.pencereKapandi(bitis: bitis, simdi: SKTrainZaman.simdi(Date()))\n",
     "        let pencereKapali = kapananTur == t.id\n"),
    ("T15-ikinci-saat-kiyasi", C, "        let pencereKapali = kapananTur == t.id || sayaciBitenTur == t.id\n",
     "        let pencereKapali = kapananTur == t.id || (bitis.map { SKTrainZaman.simdi(Date()) > $0 } ?? false)\n"),
    ("T15-tus-acik-saat", C, "boy: .esnek(asgariYukseklik: 44), acik: !mesgul, basisHaptigi: false) {\n                        Task { await karar(t, Self.bekle) }",
     "boy: .esnek(asgariYukseklik: 44), acik: !mesgul && (bitis?.timeIntervalSinceNow ?? 0) > 0, basisHaptigi: false) {\n                        Task { await karar(t, Self.bekle) }"),
    ("T15-kapandi-yerel", C, "            kararAniSatirlari(t, dil, pencereKapali: pencereKapali)\n            if pencereKapali {",
     "            kararAniSatirlari(t, dil, pencereKapali: pencereKapali)\n            if bitis == nil { SKYuzeyDurumu(metin: SKTrainHatasi.pencereKapali.metin, renk: .rdlSoluk) }\n            if pencereKapali {"),
    ("T15-409-unutulur", C, "        if kararHatasi == .pencereKapali { kapananTur = t.id }\n", ""),
    ("T15-izliyor-hatada", C, "            if baglam.okumaHatasi == nil {", "            if true {"),
    ("T15-elle-ritim-yok", T + "SKDersOynatici.swift", "yenidenSor: { ritim += 1 })", "yenidenSor: { Task { await d.tazele() } })"),
    ("T15-okuma-dusmez", T + "SKDersOynatici.swift", "            okumaHatasi = nil\n            return true", "            return true"),
    ("T15-yon-short", C, 'guard let y = t.karar["yon"]?.sayi, y != 0 else { return nil }', 'let y = t.karar["yon"]?.sayi ?? -1'),
    ("T15-puan-uydurma", C, 'puanMumu: g["puanMumu"]?.sayi', 'puanMumu: 5'),
    ("T15-karsi-hesap", C, 'let karsi = s["karsiOlgu"]?.nesneDegeri?.p1x("netP1x")', 'let karsi = s.p1x("netP1x").map { -$0 }'),
    ("T15-cizgi-hesap", C, 'fiyat: ust, renkHex: SKTemaHex.veri', 'fiyat: ust * 1.001, renkHex: SKTemaHex.veri'),  # Blok 544: aralık çizgisi veri (KARAR 145)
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
    ("T16-grafik-cevirisiz", B, "bantlar: bantlar, cevirici: cevirici, noktalar: degmeNoktalari)",
     "bantlar: bantlar, noktalar: degmeNoktalari)"),  # Blok 544: SKTrainGrafigi
    ("T16-gorunur-okumaz", B, ("SKTrainBolgeGorunurDurumu($0.gorunurDurum)",) * 2,
     ("SKTrainBolgeGorunurDurumu($0.sonuc)",) * 2),  # iki okuma yeri: ikisi de söküldüğünde düşer
    ("T16-alan-eksik", T + "SKTrainModelleri.swift", "        let touchT: Double?\n", ""),
    ("T16-alan-fazla", T + "SKTrainModelleri.swift", "        let closes: Int?\n", "        let closes: Int?\n        let wAtr: Double?\n"),
    ("T16-durum-eksik", T + "SKTrainModelleri.swift", "    case wait, eval, held, broken, flat, expired, void\n", "    case wait, eval, held, broken, flat, void\n"),
    ("T16-taraf-ad", T + "SKTrainModelleri.swift", "    case S, R\n", "    case S, R, N\n"),
    ("T16-ret-ad", T + "SKTrainModelleri.swift", "    case MAXZ, FIYATI_KAPSIYOR, FIYATA_YAKIN, TUR_DOLU\n", "    case MAXZ, FIYATI_KAPSIYOR, FIYATA_YAKIN\n"),
    ("T16-saat-hesap", B, "                kalanSure(Self.an(z.bitisMs))\n", "                kalanSure(Self.an(z.lockT + 86_400_000))\n"),
    ("T16-expire", B, "    private static let dokunusPayi: CGFloat = 6\n", "    private static let dokunusPayi: CGFloat = 6\n    private static let EXPIRE = 86_400_000.0\n"),
    ("T16-bitis-okunmaz", T + "SKTrainModelleri.swift", '            bitisMs = h["bitisMs"].sayi\n', '            bitisMs = nil\n'),
    ("T16-puan-uydurma", B, 'let k = baglam.ders.sabitler["K"]?.deger.sayi', "let k = Optional(6.0)"),
    ("T16-neden-okunmaz", T + "SKTrainServisi.swift", 'if let b = ayrinti(mesaj, "neden").flatMap(SKTrainBolgeReddi.init(rawValue:)).map({ SKTrainHatasi.bolgeReddi(neden: $0, esik: nil) }) {', "if let b = Optional<SKTrainHatasi>.none {"),
    ("T16-ret-anahtar", T + "SKTrainServisi.swift", 'case .bolgeReddi(.TUR_DOLU, _): return ("sk.train.p04.ret.TUR_DOLU"', 'case .bolgeReddi(.TUR_DOLU, _): return ("sk.train.hata.INVALID_DECISION"'),
    ("T16-esik-uydurma", T + "SKTrainServisi.swift", 'esik: ders.sabitler["MINGAP"]?.deger.sayi)', "esik: 0.25)"),
    ("T16-dersle-yok", T + "SKDersOynatici.swift", "SKTrainHatasi.sinifla(error).dersle(ders)", "SKTrainHatasi.sinifla(error)"),
    ("T16-renk-eski", T + "SKTurDurumu.swift", "hata?.kararReddi == true ? .rdlZarar", "hata == .gecersizKarar ? .rdlZarar"),
    ("T16-ses-eski", T + "SKDersOynatici.swift", "if h.kararReddi {", "if h == .gecersizKarar {"),
    ("T16-izliyor-hatada", B, "if baglam.okumaHatasi == nil, acikBolgeler", "if acikBolgeler"),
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
    # Blok 534-d6 S: `basaBasMetni` saf katmanda (`SKDefterSunum`), canlı satır onu çağırır — çapa oraya taşındı, aynı yasa.
    ("T17-hesap-basabas", DS, "SKSayi.sayi(b.p, hane: 2, dil: dil)", "SKSayi.sayi(b.p * 100, hane: 2, dil: dil)"),
    ("T17-hesap-cagri", K, "basaBas: (p.basaBas.d, p.basaBas.p, p.basaBas.x))\n                }",
     "basaBas: (p.basaBas.d, p.basaBas.p - 1, p.basaBas.x))\n                }"),
    ("T17-hesap-bolge", B, "deger: SKSanalDolar.fiyat(z.tutmaEsigi, dil: dil))", "deger: SKSanalDolar.fiyat(z.tutmaEsigi * 1.001, dil: dil))"),
    ("T17-offline-sonuc", CS, "                }\n            } else {\n                SKTrainCanliYok()\n            }\n", "                }\n            }\n"),
    ("T17-offline-gecikme", CS, 'degerRengi: SKUcretSatiri.renk(s.ucretP1x))\n            } else {\n                SKTrainCanliYok()\n            }',
     'degerRengi: SKUcretSatiri.renk(s.ucretP1x))\n            }'),
    ("T17-offline-bolge", B, "            } else if gorunur?.canli == nil {\n                SKTrainCanliYok()\n            }", "            }"),
    ("T17-offline-kapi", K, "if g.canli == nil || g.canli?.acik != nil {", "if g.canli?.acik != nil {"),
    ("T17-offline-anahtar", CS, 'dilAnahtari: "sk.terminal.grafik.canliYok"', 'dilAnahtari: "sk.terminal.grafik.canli"'),
    ("T17-anahtar-degisti", CS, '"sk.train.p01.rrNet"', '"sk.train.p01.rr"'),
    ("T17-away-sabit", B, 'if let away = baglam.ders.sabitler["AWAY"]?.deger.sayi {', "if let away = Optional(0.5) {"),
    # T18 · karne bölümü (Blok 534-e)
    ("T18-hesap-ortalama", KK, 'deger: KB.pnl(k.n("aw"))', 'deger: KB.pnl(k.n("aw").map { $0 * 2 })'),
    ('T18-hesap-defter', DS, 'SKSayi.sayi(rrG, hane: 2, dil: dil)',
     'SKSayi.sayi(a / b, hane: 2, dil: dil)'),
    ("T18-karne-yerel", KR, "let k = gecerliKarne {", "let k = Optional([String: SKHamJSON]()) {"),
    ("T18-anahtar-degisti", KK, '"sk.train.p05.kovalama"', '"sk.train.p05.yakin"'),
    ("T18-alan-p01", KK, 'k.n("atrAvg")', 'k.n("atrOrt")'),
    ("T18-alan-p05", KK, 'k.n("past")', 'k.n("gecmis")'),
    ("T18-alan-p03", KK, 'b.n("karsiOlguNetP1x")', 'b.n("karsiNetP1x")'),
    ('T18-defter-alan', DS, 'let rrG = s["rrG"]?.sayi',
     'let rrG = s["rr"]?.sayi'),
    ("T18-birak-cizgi", K, "birak: g.iz?.decP,", "birak: g.giris,"),
    ("T18-kisa-sutun", KK, '"sk.train.etiket.brutKisa"', '"sk.train.etiket.brut"'),
    ("T18-boyut-ham-tpsl", K, "deger: giris.adetMetni)", "deger: giris.adet)"),
    ("T18-boyut-ham-cagri", C, "deger: d.adetMetni)", "deger: d.adet)"),
    # T19 · iniş denetimi §5 karşı örnekleri (8, Fable 10-29: hepsi T17/T18'den kaçmıştı) + D1/D2 (Blok 534-d1)
    ("T19-ks1-tekli-eksi", KK, 'deger: KB.pnl(k.n("aw"))', 'deger: KB.pnl(k.n("aw").map { -$0 })'),
    ("T19-ks2-abs", KK, 'deger: KB.pnl(k.n("aw"))', 'deger: KB.pnl(k.n("aw").map(abs))'),
    ("T19-ks3-brut-net-alani", CS, "deger: SKTrainPara.pnl(a.brutP1x)", "deger: SKTrainPara.pnl(a.netP1x)"),
    ("T19-ks4-acik-nil", K, "SKTrainCanliSonucSatirlari(acik: g.canli?.acik)", "SKTrainCanliSonucSatirlari(acik: nil)"),
    ("T19-ks5-p04-birim", B, "SKSayi.fark(u.fiyat, referans: z.y0, dil: dil)", "SKSayi.fark(u.atr, referans: z.y0, dil: dil)"),
    ("T19-ks6-p02-sl-tp", SY, "SKSanalDolar.fiyat(gi.sl, dil: dil)", "SKSanalDolar.fiyat(gi.tp, dil: dil)"),
    ("T19-ks7-rounded", KK, 'deger: KB.pnl(k.n("aw"))', 'deger: KB.pnl(k.n("aw").map { $0.rounded() })'),
    ("T19-ks8-kovalama-amber", CS, ".foregroundStyle(s.chase ? Color.rdlAmber : Color.rdlMetin)", ".foregroundStyle(Color.rdlMetin)"),
    ("T19-kovalama-amber-satir", CS, "degerRengi: s.chase ? .rdlAmber : .rdlMetin)", "degerRengi: .rdlMetin)"),
    ("T19-gecikme-alan", CS, "deger: SKSayi.carpan(s.stopATR, dil: dil)", "deger: SKSayi.carpan(s.stopIsaretteAtr, dil: dil)"),
    ("T19-bolge-alan", B, "deger: SKSanalDolar.fiyat(z.kirilmaKapanisi, dil: dil))", "deger: SKSanalDolar.fiyat(z.tutmaEsigi, dil: dil))"),
    ('T19-d1-p05-yok', DS, '        satirlar += p05Satirlari(g.sonuc, turSuresiMs: turSuresiMs, sozluk: soz)\n',
     ''),
    ('T19-d1-p02-yok', DS, '        if g.kalip == .sinyalSeferi {\n            satirlar += p02Satirlari(g.sonuc, sozluk: soz)\n        }\n',
     ''),
    ('T19-d1-p05-alan', DS, 's["stopATR"]',
     's["stopAtr"]'),
    ('T19-d1-p02-alan', DS, 's["riskYuzde"]',
     's["risk"]'),
    ('T19-d1-p05-hesap', DS, 'SKSayi.carpan(stopATR, dil: dil, hane: 1...1)',
     'SKSayi.carpan(stopATR - 1, dil: dil, hane: 1...1)'),
    ('T19-d1-p02-yuvarla', DS, 'SKSayi.sayi(riskYuzde, hane: 1, dil: dil)',
     'SKSayi.sayi(riskYuzde.rounded(), hane: 1, dil: dil)'),
    ('T19-d1-anahtar', DS, '"sk.train.p05.biraktin"',
     '"sk.train.p05.birak"'),
    ("T19-d2-olay-yok", B, "if let olay = z.olay?.metin(baglam.ders.sonucCumleleri) {", "if let olay = z.olay?.metin([:]) {"),
    ("T19-d2-birak-alan", K, 'let a = g.canli?.birakSonrasiAtr {', 'let a = g.canli?.fiyat {'),
    # T19 · yeniden iniş denetimi §5 karşı örnekleri Y1–Y9 (Fable 10-29: 8'i kaçmıştı) + D3′ (Blok 534-d2).
    # Demet çapa = aynı dosyada sırayla birden çok değişiklik (karşılıklı takas).
    ("T19-y1-sabit-olay", B, "Text(verbatim: olay)", 'Text(verbatim: "S1 held: price moved 1 ATR away.")'),
    ('T19-y2-p02-atr-risk', DS, '"ATR $" + SKSayi.sayi(atr, hane: 0, dil: dil), rol: .veri, sayisal: true),\n            ], sag: [\n                SKDefterParca(metin: neden',
     '"ATR $" + SKSayi.sayi(riskYuzde, hane: 0, dil: dil), rol: .veri, sayisal: true),\n            ], sag: [\n                SKDefterParca(metin: neden'),
    ('T19-p01-atr-rr', DS, '"ATR $" + SKSayi.sayi(atr, hane: 0, dil: dil), rol: .veri, sayisal: true),\n            SKDefterParca(metin: soz.t("sk.train.p01.sure"',
     '"ATR $" + SKSayi.sayi(rrG, hane: 0, dil: dil), rol: .veri, sayisal: true),\n            SKDefterParca(metin: soz.t("sk.train.p01.sure"'),
    ('T19-p01-tp-sl-takas', DS, ('"TP/SL " + SKSayi.sayi(a,', '"/" + SKSayi.sayi(b,'),
     ('"TP/SL " + SKSayi.sayi(b,', '"/" + SKSayi.sayi(a,')),
    ('T19-y3-anahtar-takas', DS, ('"sk.train.p05.gecikmeKisa", "DELAY")', '"sk.train.p05.son", "end") + " "'),
     ('"sk.train.p05.son", "DELAY")', '"sk.train.p05.gecikmeKisa", "end") + " "')),
    ('T19-y4-yuzde-silindi', DS, '            SKDefterParca(metin: s["pct"]?.sayi.map { yuzde(SKSayi.sayi($0, hane: 0, dil: dil), dil: dil) } ?? "—", rol: .veri, sayisal: true),\n',
     ''),
    ('T19-y5-stop-atr', DS, '"STOP " + SKSayi.carpan(stopATR,',
     '"STOP " + SKSayi.carpan(atr,'),
    ('T19-y6-encok-son-takas', DS, ('SKSayi.sayi(after, hane: 2...2, dil: dil, isaretli: true)', 'SKSayi.sayi(endATR, hane: 2...2, dil: dil, isaretli: true) + "x ATR"'),
     ('SKSayi.sayi(endATR, hane: 2...2, dil: dil, isaretli: true)', 'SKSayi.sayi(after, hane: 2...2, dil: dil, isaretli: true) + "x ATR"')),
    ("T19-y7-birak-renk", K, "degerRengi: skParaYonRengi(a))", "degerRengi: .rdlMetin)"),
    ('T19-y8-p02-yon-renk', DS, 'rol: long ? .veri : .zarar',
     'rol: long ? .zarar : .veri'),
    ('T19-y9-enter-pass', DS, 'if mode == "pass" {\n            sag.append(SKDefterParca(metin: soz.t("sk.train.p05.biraktin"',
     'if mode == "enter" {\n            sag.append(SKDefterParca(metin: soz.t("sk.train.p05.biraktin"'),
    ('T19-d3-isaret-otesi-alan', DS, 'SKSayi.carpan(pastATR,',
     'SKSayi.carpan(stopATR,'),
    ('T19-d3-isaret-otesi-renk', DS, 'deger: SKSayi.carpan(pastATR, dil: dil, hane: 1...1) + " ATR", rol: .veri))',
     'deger: SKSayi.carpan(pastATR, dil: dil, hane: 1...1) + " ATR", rol: .amber))'),
    ('T19-d3-mum-alan', DS, 'SKSayi.sayi(Double(mum), hane: 0, dil: dil), mum)',
     'SKSayi.sayi(delayS, hane: 0, dil: dil), mum)'),
    ('T19-d3-mum-cogul-sayisi', DS, 'SKSayi.sayi(Double(mum), hane: 0, dil: dil), mum)',
     'SKSayi.sayi(Double(mum), hane: 0, dil: dil), 1)'),
    ('T19-d3-mum-tekil-kip', DS, 'soz.cogul("sk.train.p05.mum", SKSayi.sayi(Double(mum), hane: 0, dil: dil), mum)',
     'SKSayi.sayi(Double(mum), hane: 0, dil: dil) + " " + soz.t("sk.train.p05.mum", "candles")'),
    ('T19-d3-neden-renk', DS, 'rol: seviyeRolu(cikis: neden) ?? yonRolu(SKTrainPara.dolar(Int(netP1x)))',
     'rol: seviyeRolu(cikis: neden) ?? .veri'),
    ('T19-d3-r-yok-satir', DS, 'rol: R.map(yonRolu) ?? .soluk, sayisal: true))',
     'rol: R.map(yonRolu) ?? .veri, sayisal: true))'),
    # Blok 534-d3 · orkestra K2: P05 yön · neden · başa baş + P01 SÜRE.
    ('T19-k2-yon-ters', DS, 'dir > 0 ? "▲" : "▼"',
     'dir > 0 ? "▼" : "▲"'),
    ('T19-k2-yon-alan', DS, 'SKDefterParca(metin: ok(dir), rol: .govde),\n            SKDefterParca(metin: soz.t("sk.train.p05.gecikmeKisa"',
     'SKDefterParca(metin: ok(-dir), rol: .govde),\n            SKDefterParca(metin: soz.t("sk.train.p05.gecikmeKisa"'),
    ('T19-k2-neden-takas', DS, 'case .target: return soz.buyukHarf(soz.t("sk.train.p05.sebep.target"',
     'case .target: return soz.buyukHarf(soz.t("sk.train.p05.sebep.stop"'),
    ('T19-k2-neden-kume', DS, 'case target, stop, time,',
     'case target, stop, timeout,'),
    ('T19-k2-neden-alan', DS, 'nedenMetni(s["reason"]?.metinDegeri, turSuresiMs: turSuresiMs',
     'nedenMetni(s["mode"]?.metinDegeri, turSuresiMs: turSuresiMs'),
    ('T19-k2-neden-rol', DS, '.sutunlar(sol: [], sag: [SKDefterParca(metin: metin, rol: .etiket)])',
     '.sutunlar(sol: [], sag: [SKDefterParca(metin: metin.lowercased(), rol: .etiket)])'),
    ('T19-k2-neden-renk', DS, '.sutunlar(sol: [], sag: [SKDefterParca(metin: metin, rol: .etiket)])',
     '.sutunlar(sol: [], sag: [SKDefterParca(metin: metin, rol: .govde)])'),
    ('T19-k2-neden-sure-uydurma', DS, 'guard let ms = turSuresiMs else { return nil }',
     'let ms = turSuresiMs ?? 7_200_000'),
    ("T19-k2-sure-sabiti", T + "SKDersOynatici.swift", 'ders.sabitler["ROUND_MS"]', 'ders.sabitler["FLAG_MS"]'),
    ('T19-k2-basabas-mod', DS, 'if mode == "enter", let bd = s["basaBas"]',
     'if mode == "pass", let bd = s["basaBas"]'),
    ('T19-k2-basabas-yok', DS, 'deger: basaBasMetni((bd, bp, s["basaBas"]?["x"].sayi), dil: dil), rol: .veri)',
     'deger: "—", rol: .veri)'),
    ('T19-k2-p01-sure-alan', DS, 'let sureS = s["sureS"]?.sayi',
     'let sureS = s["t1"]?.sayi'),
    ('T19-k2-p01-sure-yok', DS, '(sureS.map(SKM3Bicim.gecen) ?? "—")',
     '"—"'),
    # Blok 534-d4 · K2-1: kaçırılan tur nedeni back · expired.
    ('T19-k21-kume', DS, 'case target, stop, time, back, expired }',
     'case target, stop, time }'),
    ('T19-k21-mod', DS, 's["mode"]?.metinDegeri == "missed"',
     's["mode"]?.metinDegeri == "pass"'),
    ('T19-k21-takas', DS, 'case .back: return soz.buyukHarf(soz.t("sk.train.p05.sebep.back"',
     'case .back: return soz.buyukHarf(soz.t("sk.train.p05.sebep.stop"'),
    ("T19-k21-sure-sabiti", T + "SKDersOynatici.swift", 'ders.sabitler["FLAG_MS"]', 'ders.sabitler["ROUND_MS"]'),
    ('T19-k21-sure-uydurma', DS, 'guard let ms = kararSuresiMs else { return nil }',
     'let ms = kararSuresiMs ?? 900_000'),
    ('T19-k21-satir-yok', DS, '        satirlar += p05KacirmaSatirlari(g.sonuc, kararSuresiMs: kararSuresiMs, kacirma: rozet.kacirma, sozluk: soz)\n',
     ''),
    # Blok 534-d4 · N1 sınıfı — iniş denetimi 534-d3 §2'nin kaçan dokuz karşı-örneği (Z1–Z9) + sınıf eşleri.
    ('T19-n1-z1-pct-pastATR', DS, 's["pct"]?.sayi.map',
     's["pastATR"]?.sayi.map'),
    ('T19-n1-z2-delayC-delayS', DS, 'let delayC = s["delayC"]?.sayi',
     'let delayC = s["delayS"]?.sayi'),
    ('T19-n1-z3-demet-takas', DS, ('let stopATR = s["stopATR"]?.sayi,', 'let pastATR = s["pastATR"]?.sayi,'),
     ('let stopATR = s["pastATR"]?.sayi,', 'let pastATR = s["stopATR"]?.sayi,')),
    ('T19-n1-z4-mum-renk', DS, 'SKSayi.sayi(Double(mum), hane: 0, dil: dil), mum), rol: .govde',
     'SKSayi.sayi(Double(mum), hane: 0, dil: dil), mum), rol: .amber'),
    ('T19-n1-z5-ok-renk', DS, 'SKDefterParca(metin: ok(dir), rol: .govde),\n            SKDefterParca(metin: soz.t("sk.train.p05.gecikmeKisa"',
     'SKDefterParca(metin: ok(dir), rol: dir > 0 ? .veri : .zarar),\n            SKDefterParca(metin: soz.t("sk.train.p05.gecikmeKisa"'),
    ('T19-n1-z6-time-delayS', DS, '"time %@").replacingOccurrences(of: "%@", with: SKM3Bicim.gecen(ms / 1000))',
     '"time %@").replacingOccurrences(of: "%@", with: SKM3Bicim.gecen(ms))'),
    ('T19-n1-z7-p01-sure-renk', DS, '(sureS.map(SKM3Bicim.gecen) ?? "—"), rol: .soluk',
     '(sureS.map(SKM3Bicim.gecen) ?? "—"), rol: .veri'),
    ('T19-n1-z8-stop-hane', DS, 'SKSayi.carpan(stopATR, dil: dil, hane: 1...1)',
     'SKSayi.carpan(stopATR, dil: dil, hane: 3...3)'),
    ('T19-n1-z9-atr-dal', DS, 'atr >= 100 ? 0 : 2',
     'atr >= 100 ? 2 : 0'),
    ('T19-n1-z9b-atr-esik', DS, 'atr >= 100 ? 0 : 2',
     'atr > 100 ? 0 : 2'),
    ('T19-n1-p01-anahtar', DS, 'let rrG = s["rrG"]?.sayi',
     'let rrG = s["rrN"]?.sayi'),
    ('T19-n1-p01-demet', DS, 'let a = s["a"]?.sayi, let b = s["b"]?.sayi',
     'let a = s["b"]?.sayi, let b = s["a"]?.sayi'),
    ('T19-n1-p02-anahtar', DS, 'let atr = s["atr"]?.sayi, let neden = s["neden"]',
     'let atr = s["riskYuzde"]?.sayi, let neden = s["neden"]'),
    ('T19-n1-p02-demet', DS, 'let riskYuzde = s["riskYuzde"]?.sayi,\n              let atr = s["atr"]?.sayi',
     'let riskYuzde = s["atr"]?.sayi,\n              let atr = s["riskYuzde"]?.sayi'),
    ('T19-n1-p01-atr-hane', DS, '"ATR $" + SKSayi.sayi(atr, hane: 0, dil: dil), rol: .veri, sayisal: true),\n            SKDefterParca(metin: soz.t("sk.train.p01.sure"',
     '"ATR $" + SKSayi.sayi(atr, hane: 2, dil: dil), rol: .veri, sayisal: true),\n            SKDefterParca(metin: soz.t("sk.train.p01.sure"'),
    ('T19-n1-p05-pastATR-hane', DS, 'SKSayi.carpan(pastATR, dil: dil, hane: 1...1)',
     'SKSayi.carpan(pastATR, dil: dil, hane: 2...2)'),
    ('T19-n1-expired-karar', DS, 'guard let ms = kararSuresiMs else { return nil }',
     'guard let ms = turSuresiMs ?? kararSuresiMs else { return nil }'),
    ('T19-n1-p05-gecikme-renk', DS, '+ " " + SKM3Bicim.gecen(delayS), rol: .govde',
     '+ " " + SKM3Bicim.gecen(delayS), rol: .soluk'),
    # Blok 534-d4 · R2: geçen süre aşağı.
    ("T19-r2-yukari", "CryptoHighway/SK/Servis/SKM3Istemci.swift", "sure(saniye.rounded(.down))", "sure(saniye.rounded(.up))"),
    ('T19-r2-defter-sure', DS, 'SKM3Bicim.gecen(delayS)',
     'SKM3Bicim.sure(delayS)'),
    ("T19-r2-karne-sure", KK, 'k.n("delay").map(SKM3Bicim.gecen)', 'k.n("delay").map(SKM3Bicim.sure)'),
    ("T19-r2-canli-sure", CS, "SKM3Bicim.gecen(s.delayS)", "SKM3Bicim.sure(s.delayS)"),
    # Blok 534-d5 C1: kaçırılan tur satırı ok + neden; çapa yeni gövdeye taşındı (aynı yasa: neden ortak bileşenle).
    ('T19-k21-ayri-bilesen', DS, 'sag.append(SKDefterParca(metin: neden, rol: .etiket))',
     'sag.append(SKDefterParca(metin: neden, rol: .zarar))'),

    # ─── Blok 534-d5 · N1-s: denetçinin 534-d4 karşı-örnekleri (A1–A16, 9 kaçan dahil) — `DENETIM-INIS-534-d4` §2 ───
    ('N1s-A1-kacirma-ders', DS, 'guard let s = sonuc, s["ders"]?.metinDegeri == "P05", s["mode"]?.metinDegeri == "missed"',
     'guard let s = sonuc, s["ders"]?.metinDegeri == "P02", s["mode"]?.metinDegeri == "missed"'),
    ('N1s-A2-neden-ham-takas', DS, 'enum Neden: String { case target, stop, time, back, expired }',
     'enum Neden: String { case target, stop, time, back = "expired", expired = "back" }'),
    ("N1s-A3-oynatici-sabit-takas", OY,
     ('turSuresiMs: ders.sabitler["ROUND_MS"]', 'kararSuresiMs: ders.sabitler["FLAG_MS"]'),
     ('turSuresiMs: ders.sabitler["FLAG_MS"]', 'kararSuresiMs: ders.sabitler["ROUND_MS"]')),
    ("N1s-A4-geri-sayim-yuvarlama", SI, "let s = max(0, Int(saniye.rounded(.up)))",
     "let s = max(0, Int(saniye.rounded(.toNearestOrAwayFromZero)))"),
    ("N1s-A5-geri-sayim-gecen", TD, "Text(verbatim: SKM3Bicim.kalan(bitis, simdi: SKTrainZaman.simdi(ctx.date)))", "Text(verbatim: SKM3Bicim.gecen(kalan))"),
    ('N1s-A6-p02-risk-renk', DS, 'SKDefterParca(metin: Self.yuzde(SKSayi.sayi(riskYuzde, hane: 1, dil: dil), dil: dil), rol: .govde',
     'SKDefterParca(metin: Self.yuzde(SKSayi.sayi(riskYuzde, hane: 1, dil: dil), dil: dil), rol: .amber'),
    ('N1s-A7-p02-atr-hane', DS, '"ATR $" + SKSayi.sayi(atr, hane: 0, dil: dil), rol: .veri, sayisal: true),\n            ], sag: [\n                SKDefterParca(metin: neden',
     '"ATR $" + SKSayi.sayi(atr, hane: 2, dil: dil), rol: .veri, sayisal: true),\n            ], sag: [\n                SKDefterParca(metin: neden'),
    ('N1s-A8-pct-pastATR-bosluk', DS, 's["pct"]?.sayi.map',
     's[ "pastATR" ]?.sayi.map'),
    ('N1s-A9-basabas-demet', DS, 'basaBasMetni((bd, bp, s["basaBas"]?["x"].sayi), dil: dil)',
     'basaBasMetni((bp, bd, s["basaBas"]?["x"].sayi), dil: dil)'),
    ('N1s-A10-neden-aile', DS, '.sutunlar(sol: [], sag: [SKDefterParca(metin: metin, rol: .etiket)])',
     '.sutunlar(sol: [], sag: [SKDefterParca(metin: metin, rol: .soluk)])'),
    ('N1s-A11-back-kucuk', DS, 'case .back: return soz.buyukHarf(soz.t("sk.train.p05.sebep.back", "back at start"))',
     'case .back: return soz.t("sk.train.p05.sebep.back", "back at start")'),
    ("N1s-A12-karne-sure-birim", KR, 'sure: { SKM3Bicim.gecen($0 / 1000) }', 'sure: { SKM3Bicim.gecen($0) }'),
    ('N1s-A13-defter-ust-takas', D, 'SKDefterTuru(tur: tur, turSuresiMs: turSuresiMs, kararSuresiMs: kararSuresiMs)',
     'SKDefterTuru(tur: tur, turSuresiMs: kararSuresiMs, kararSuresiMs: turSuresiMs)'),
    ('N1s-A14-kacirma-mod-genis', DS, 's["mode"]?.metinDegeri == "missed" else { return [] }',
     's["mode"]?.metinDegeri != "enter" else { return [] }'),
    ("N1s-A15-p01-sure-carpan", DS, "(sureS.map(SKM3Bicim.gecen) ?? \"—\")", "(sureS.map { SKM3Bicim.gecen($0 * 60) } ?? \"—\")"),
    ('N1s-A16-dir-th', DS, 'let atr = s["atr"]?.sayi, let dir = s["dir"]?.sayi else { return [] }',
     'let atr = s["atr"]?.sayi, let dir = s["th"]?.sayi else { return [] }'),
    # ─── N1-s kendi sınıf mutantları (her tablo ≥ 2) ───
    # (1) renk tablosu
    ('N1s-renk-p02-neden', DS, 'rol: seviyeRolu(cikis: neden) ?? yonRolu(SKTrainPara.dolar(Int(netP1x)))',
     'rol: .govde'),
    ('N1s-renk-tablosuz-parca', DS, '            ], sag: [\n                SKDefterParca(metin: neden,',
     '                SKDefterParca(metin: yon, rol: .govde),\n            ], sag: [\n                SKDefterParca(metin: neden,'),
    ('N1s-renk-baslik-sembol', DS, 'SKDefterParca(metin: sembolMetni(g, dil: soz.dil), rol: .etiket)',
     'SKDefterParca(metin: sembolMetni(g, dil: soz.dil), rol: .govde)'),
    ('N1s-renk-kacan-ok', DS, 'sol.append(SKDefterParca(metin: ok(dir), rol: .govde))',
     'sol.append(SKDefterParca(metin: ok(dir), rol: .veri))'),
    # (1) hane tablosu
    ('N1s-hane-p02-risk', DS, 'SKSayi.sayi(riskYuzde, hane: 1, dil: dil)',
     'SKSayi.sayi(riskYuzde, hane: 2, dil: dil)'),
    ('N1s-hane-p05-mum', DS, 'SKSayi.sayi(Double(mum), hane: 0, dil: dil)',
     'SKSayi.sayi(Double(mum), hane: 1, dil: dil)'),
    ('N1s-hane-p01-rr', DS, '"R:R " + SKSayi.sayi(rrG, hane: 2, dil: dil)',
     '"R:R " + SKSayi.sayi(rrG, hane: 1, dil: dil)'),
    # Z · tur başlığı rozeti (pilot :635 · P01:667)
    ('N1s-Z-yesil-renk', DS, 'rozet(soz.t("sk.train.p05.yesil", "GREEN"), .veri)',
     'rozet(soz.t("sk.train.p05.yesil", "GREEN"), .vurgu)'),
    ('N1s-Z-rozet-ders', DS, 'if ders == "P05", let mode = g.sonuc?["mode"]?.metinDegeri {',
     'if ders == "P02", let mode = g.sonuc?["mode"]?.metinDegeri {'),
    ('N1s-Z-kacirma-dusuk', DS, 'rozet(soz.t("sk.train.p05.kararYok", "NO DECISION"), .soluk), durumRozeti)',
     'rozet(soz.t("sk.train.p05.kararYok", "NO DECISION"), .soluk), nil)'),
    ('N1s-Z-kacirma-gecmez', DS, 'kacirma: rozet.kacirma, sozluk: soz)',
     'kacirma: nil, sozluk: soz)'),
    ('N1s-Z-p01-renk-takas', DS, 'seviyeRolu(cikis: res) ?? .zarar), nil)',
     'seviyeRolu(cikis: res == "TP" ? "SL" : "TP") ?? .zarar), nil)'),
    ('N1s-Z-yesil-kirmizi-kapi', DS, 'dolar(net)) >= 0 ? rozet(',  # X198: yön basılan net'ten
     'dolar(net)) > 0 ? rozet('),
    # C1 · kaçırılan turda yön oku
    ('N1s-C1-ok-ters', DS, 'sol.append(SKDefterParca(metin: ok(dir), rol: .govde))',
     'sol.append(SKDefterParca(metin: ok(-dir), rol: .govde))'),
    ('N1s-C1-ok-yok', DS, '        if let dir = s["dir"]?.sayi {\n            sol.append(SKDefterParca(metin: ok(dir), rol: .govde))\n        }\n',
     ''),
    # (3) ders kapısı tablosu
    ('N1s-kapi-p01', DS, 'guard let s = sonuc, s["ders"]?.metinDegeri == "P01",',
     'guard let s = sonuc, s["ders"]?.metinDegeri == "P05",'),
    ('N1s-kapi-p02-kalip', DS, '        if g.kalip == .sinyalSeferi {\n            satirlar += p02Satirlari(g.sonuc, sozluk: soz)\n        }\n',
     '        satirlar += p02Satirlari(g.sonuc, sozluk: soz)\n'),
    ('N1s-kapi-kacan-mod', DS, 's["ders"]?.metinDegeri == "P05", s["mode"]?.metinDegeri == "missed" else { return [] }',
     's["ders"]?.metinDegeri == "P05" else { return [] }'),
    # (4) ayrıştırıcı körlüğü (boşluk / self'siz / etiketli demet)
    ('N1s-ayr-bosluk-stop', DS, 'let stopATR = s["stopATR"]?.sayi',
     'let stopATR = s [ "pastATR" ]?.sayi'),
    ('N1s-ayr-selfsiz-demet', DS, 'let after = s["after"]?.sayi, let endATR = s["endATR"]?.sayi',
     'let after = s["endATR"]?.sayi, let endATR = s["after"]?.sayi'),
    ('N1s-ayr-p02-etiketli-demet', DS, 'basaBasMetni((hareket, yuzde, s["basaBas"]?["atrKati"].sayi), dil: dil)',
     'basaBasMetni((yuzde, hareket, s["basaBas"]?["atrKati"].sayi), dil: dil)'),
    # (2) süre kaynakları tablosu
    ('N1s-sure-p05-gecis', DS, 'satirlar += p05Satirlari(g.sonuc, turSuresiMs: turSuresiMs, sozluk: soz)',
     'satirlar += p05Satirlari(g.sonuc, turSuresiMs: kararSuresiMs, sozluk: soz)'),
    ("N1s-sure-round-flag", OY, 'turSuresiMs: ders.sabitler["ROUND_MS"]', 'turSuresiMs: ders.sabitler["FLAG_MS"]'),
    ('N1s-sure-p01-yukari', DS, '(sureS.map(SKM3Bicim.gecen) ?? "—")',
     '(sureS.map(SKM3Bicim.sure) ?? "—")'),
    # (5) ms→sn tablosu
    ("N1s-ms-karne-60", KR, 'sure: { SKM3Bicim.gecen($0 / 1000) }', 'sure: { SKM3Bicim.gecen($0 / 60) }'),
    ("N1s-ms-canli-fazla-bolme", CS, "SKM3Bicim.gecen(s.delayS)", "SKM3Bicim.gecen(s.delayS / 1000)"),
    ("N1s-ms-karne-kaynak", KK, 'k.n("delay").map(SKM3Bicim.gecen)', 'k.n("delayMs").map(SKM3Bicim.gecen)'),
    # T20 · P07 kapanış K1: likidite kart süresi `turSuresi` → `sk.train.kart.birTur`
    ("T20-kart-birTur-anahtar", T + "SKDersKarti.swift", 'AppLocale.t("sk.train.kart.birTur", value: "ONE ROUND ~%@ MIN")',
     'AppLocale.t("sk.train.kart.sure", value: "ONE ROUND ~%@ MIN")'),
    ("T20-kart-birTur-literal", T + "SKDersKarti.swift", "SKSayi.sayi(Double(t.yaklasikDk), hane: 0, dil: AppLocale.paraDili)",
     "SKSayi.sayi(1, hane: 0, dil: AppLocale.paraDili)"),
    ("T20-kart-dal-sirasi", T + "SKDersKarti.swift", "        if let t = kart.turSuresi {", "        if kart.sure == nil, let t = kart.turSuresi {"),
    # S-P04k (KUYRUK P09 K8): P04 kartı `bolge` → `sk.train.kart.bolge` (çoğul `enCok`); dal atlanırsa «1 ROUND» geri gelir
    ("T20-bolge-dal-yok", T + "SKDersKarti.swift", "        if let b = kart.bolge {", "        if false, let b = kart.bolge {"),
    ("T20-bolge-anahtar", T + "SKDersKarti.swift", 'AppLocale.plural("sk.train.kart.bolge", SKTrainZaman.aralik(b.aralik),',
     'AppLocale.plural("sk.train.kart.sure", SKTrainZaman.aralik(b.aralik),'),
    ("T20-bolge-cogul-sayi", T + "SKDersKarti.swift", "SKSayi.sayi(Double(b.enCok), hane: 0, dil: AppLocale.paraDili), b.enCok)",
     "SKSayi.sayi(Double(b.enCok), hane: 0, dil: AppLocale.paraDili), 1)"),
    ("T20-bolge-dto", T + "SKTrainModelleri.swift", "    let bolge: SKTrainBolgeKartDTO?\n", "    var bolge: SKTrainBolgeKartDTO? { nil }\n"),
    ("T20-kart-dto-alan-yok", T + "SKTrainModelleri.swift", "    let turSuresi: SKTrainTurSuresiDTO?\n", ""),
    # I-P09a-1 · P09 sözleşmesi (T7 ad · T9 DTO + iç nesne · T10 P09 probe: çözüm + sinifla)
    # I-P09c: `case rejim`den sonra `.bilinmeyen` geldi — çapa `}`e değil, iki vakaya bağlı.
    ("P09-T7-vaka-yok", T + "SKTrainModelleri.swift", "    case tasfiye\n    case rejim\n", "    case tasfiye\n"),
    ("P09-T9-kart-okuma-yok", T + "SKTrainModelleri.swift", "    let okuma: SKTrainOkumaDTO?\n", ""),
    ("P09-T9-okuma-ic-alan", T + "SKTrainModelleri.swift", "        let yonPayi: Double\n", "        let yonPayiX: Double\n"),
    ("P09-T9-onizleme-sizma", T + "SKTrainModelleri.swift", "    let kalanMum: Int?\n", "    let kalanMum: Int?\n    let yukseklikAtr: Double?\n"),
    ("P09-T10-box-changed-ag-hatasi", T + "SKTrainServisi.swift", '        case (409, "BOX_CHANGED"):', '        case (409, "BOX_CHANGED_X"):'),
    ("P09-T10-neden-yutuldu", T + "SKTrainServisi.swift", '.kutuDegisti(neden: ayrinti(mesaj, "neden").flatMap(SKTrainKutuDegistiNedeni.init(rawValue:)))',
     '.kutuDegisti(neden: nil)'),
    ("P09-T10-space-sayi-yok", T + "SKTrainServisi.swift", 'kalanMum: sayiAyrinti(mesaj, "kalanMum")', "kalanMum: nil"),
    ("P09-T10-konum-yutuldu", T + "SKTrainModelleri.swift", 'konum = Konum(h["konum"]); sonKonum', 'konum = nil; sonKonum'),
    ("P09-T10-bar-15m-1h-takas", T + "SKTrainModelleri.swift", '        case dk15 = "15m"\n        case sa1 = "1h"', '        case dk15 = "1h"\n        case sa1 = "15m"'),
    ("P09-T9-ret-tur-dolu-yok", T + "SKTrainModelleri.swift", "    case MAXO, SPACE, HAZIR_DEGIL, TUR_DOLU\n}", "    case MAXO, SPACE, HAZIR_DEGIL\n}"),
    ("P09-T10-tur-dolu-p04-satiri", T + "SKTrainServisi.swift", "if ders.kart.kalip == .rejim, case .bolgeReddi(.TUR_DOLU, _)", "if ders.kart.kalip == .bolge, case .bolgeReddi(.TUR_DOLU, _)"),
    # I-P09b d1 · Server 274d8ebe `sayac.serbest` (T9 iç nesne `sayac` + T10 probe)
    ("P09-T9-sayac-serbest-yok", T + "SKTrainModelleri.swift", "        var serbest: Int? = nil\n    }", "    }"),
    ("P09-T10-serbest-yutuldu", T + "SKTrainModelleri.swift", 'serbest: tam(h["sayac"]["serbest"]))', "serbest: nil)"),
    # Onay 212 aynasıyla anahtar Server'da doğdu (29f958f2): «bekleyen» senaryosu yerine TR ayna satırının düşmesi.
    ("P09-T4-ayna-satiri-duser", "CryptoHighway/Localization/tr.lproj/Localizable.strings", '"sk.train.durum.suresiDoldu" = "SÜRESİ DOLDU";\n', ""),
    ("P09-T10-yarim-liste", T + "SKTrainModelleri.swift", "            guard let o = Okuma(x) else { return nil }\n", "            guard let o = Okuma(x) else { continue }\n"),
    # I-P18a-0 · P18 ad çifti (T7 `akis`)
    ("P18-T7-vaka-yok", T + "SKTrainModelleri.swift", "    case kabulRet = \"kabul-ret\"\n    case akis\n", "    case kabulRet = \"kabul-ret\"\n"),
    # I-P17a-0 · P17 ad çifti (T7 `kabul-ret`)
    ("P17-T7-vaka-yok", T + "SKTrainModelleri.swift", "    case itki\n    case kabulRet = \"kabul-ret\"\n", "    case itki\n"),
    # I-P17a: kalıp doldu (R4 satırı silindi) — iskelete geri dönen gövde kayıtsız iskelet sayılır.
    ("P17-R4-iskelete-donus", T + "Kalip/SKKalipKabulRet.swift", "        VStack(alignment: .leading, spacing: normalizeHeight(12)) {\n            fiyatSatiri\n",
     "        SKKalipIskeleti()\n        VStack(alignment: .leading, spacing: normalizeHeight(12)) {\n            fiyatSatiri\n"),
    # I-P16a-0 · P16 ad çifti (T7 `itki`; plan P16 §3 satır 117, d1 K8)
    ("P16-T7-vaka-yok", T + "SKTrainModelleri.swift", "    case sikisma\n    case itki\n", "    case sikisma\n"),
    # I-P16a: kalıp doldu (R4 satırı silindi) — iskelete geri dönen gövde kayıtsız iskelet sayılır.
    ("P16-R4-iskelete-donus", T + "Kalip/SKKalipItki.swift", "        VStack(alignment: .leading, spacing: normalizeHeight(12)) {\n            baslikSatiri\n",
     "        SKKalipIskeleti()\n        VStack(alignment: .leading, spacing: normalizeHeight(12)) {\n            baslikSatiri\n"),
    # I-P15a-0 · P15 ad çifti (T7 `sikisma`) + `cagri` ders kapısı (T7c, P15-PLAN K5)
    ("P15-T7-vaka-yok", T + "SKTrainModelleri.swift", "    case ikili\n    case sikisma\n", "    case ikili\n"),
    ("P15-T7c-kapi-acik", T + "Kalip/SKKalipCagri.swift", 'static func oynanirMi(dersId: String) -> Bool { dersId == "P03" }',
     "static func oynanirMi(dersId: String) -> Bool { true }"),
    ("P15-T7c-govde-kapisiz", T + "Kalip/SKKalipCagri.swift", "        if Self.oynanirMi(dersId: baglam.ders.id) {\n            p03Govdesi",
     "        if true {\n            p03Govdesi"),
    ("P15-R4-kapi-disinda-iskelet", T + "Kalip/SKKalipCagri.swift", "        } else {\n            SKKalipIskeleti()\n        }\n    }",
     "        } else {\n            SKKalipIskeleti()\n        }\n    }\n\n    private var yedek: some View { SKKalipIskeleti() }"),
    ("P15-T7c-yanlis-ders", T + "Kalip/SKKalipCagri.swift", 'static func oynanirMi(dersId: String) -> Bool { dersId == "P03" }',
     'static func oynanirMi(dersId: String) -> Bool { dersId != "P15" }'),
    # I-P10a-1 · P10 sözleşmesi (T7 ad · T9 DTO + iç nesne + sayım · T10 P10 probe: çözüm + sinifla + SÖZLEŞME Zod)
    ("P10-T7-vaka-yok", T + "SKTrainModelleri.swift", "    case rejim\n    case ikili\n", "    case rejim\n"),
    ("P10-T9-kart-tahmin-yok", T + "SKTrainModelleri.swift", "    let tahmin: SKTrainTahminDTO?\n", ""),
    ("P10-T9-tahmin-ic-alan", T + "SKTrainModelleri.swift", "        let fark: Double?\n        let eksikSeri", "        let farkX: Double?\n        let eksikSeri"),
    ("P10-T9-onizleme-sizma", T + "SKTrainModelleri.swift", "    let neden: SKTrainIkiliKilitNedeni?\n", "    let neden: SKTrainIkiliKilitNedeni?\n    let ort: Double?\n"),
    ("P10-T9-bolge-sirasi", T + "SKTrainModelleri.swift", "    case BIRLIKTE, GEVSEK, TERS\n", "    case BIRLIKTE, TERS, GEVSEK\n"),
    ("P10-T10-pencere-eski-ag-hatasi", T + "SKTrainServisi.swift", '        case (409, "PENCERE_ESKI"): return .pencereEski\n', ""),
    ("P10-T10-pencere-eski-kirmizi", T + "SKTrainServisi.swift", "case .gecersizKarar, .bolgeReddi, .kabulRetReddi, .rejimReddi, .ikiliReddi: return true",
     "case .gecersizKarar, .bolgeReddi, .kabulRetReddi, .rejimReddi, .ikiliReddi, .pencereEski: return true"),
    ("P10-T10-ret-yutuldu", T + "SKTrainServisi.swift", ".map { .ikiliReddi(neden: $0) } ?? .gecersizKarar", ".map { _ in .gecersizKarar } ?? .gecersizKarar"),
    ("P10-T10-tur-dolu-p04-satiri", T + "SKTrainServisi.swift", "if ders.kart.kalip == .ikili, case .bolgeReddi(.TUR_DOLU, _)", "if ders.kart.kalip == .tasfiye, case .bolgeReddi(.TUR_DOLU, _)"),
    ("P10-T10-sozlesme-usdt", T + "SKTrainModelleri.swift", 'sembol.hasSuffix("USDT") && sembol.count > 4 ? String(sembol.dropLast(4)) : sembol', "sembol"),
    ("P10-T10-sozlesme-ondalik", T + "SKTrainModelleri.swift", '"tahminAdim": .sayi(Double(tahminAdim))', '"tahminAdim": .sayi(Double(tahminAdim) * 0.05)'),
    ("P10-T10-yarim-liste", T + "SKTrainModelleri.swift", "            guard let t = Tahmin(x) else { return nil }\n", "            guard let t = Tahmin(x) else { continue }\n"),
    # I-P11a-1 · P11 sözleşmesi (T9 DTO · T10 P11 probe: çözüm + SÖZLEŞME Zod, Server S-P11-1)
    ("P11-T9-kart-mumSecimi-yok", T + "SKTrainModelleri.swift", "    let mumSecimi: SKTrainMumSecimiDTO?\n", ""),
    ("P11-T9-gorunur-iv-yok", T + "SKTrainModelleri.swift", "    let iv: String?\n    /// S-P11-1: biletin", "    /// S-P11-1: biletin"),
    ("P11-T9-onizleme-sizma", T + "SKTrainModelleri.swift", "    let esik: Esik?\n", "    let esik: Esik?\n    let tpAtr: Double?\n"),
    ("P11-T10-esik-x-zorunlu", T + "SKTrainModelleri.swift", "        let p: Double\n        let x: Double?\n    }\n    /// «Aynı ücret", "        let p: Double\n        let x: Double\n    }\n    /// «Aynı ücret"),
    ("P11-T10-iv-okunmaz", T + "SKTrainModelleri.swift", '        if case .metin(let v)? = h["iv"] { iv = v } else { iv = nil }', '        iv = nil'),
    ("P11-T10-sozlesme-sorgu-adi", T + "SKTrainModelleri.swift", '[("iv", iv), ("slAtr", String(slAtr))]', '[("aralik", iv), ("slAtr", String(slAtr))]'),
    ("P11-T10-sozlesme-tpAtr", T + "SKTrainModelleri.swift", '["iv": .metin(iv), "slAtr": .sayi(slAtr)]', '["iv": .metin(iv), "slAtr": .sayi(slAtr), "tpAtr": .sayi(slAtr * 2)]'),
    ("P11-T10-sozlesme-mum-adi", T + "SKTrainModelleri.swift", '[("iv", iv), ("slAtr", String(slAtr))]', '[("iv", iv.uppercased()), ("slAtr", String(slAtr))]'),
    # I-P12a-1 · P12 sözleşmesi (T9 DTO · T10 P12 probe: çözüm + SÖZLEŞME Zod, Server S-P12-1)
    ("P12-T9-ilerleme-kayipAynasi-yok", T + "SKTrainModelleri.swift", "    let kayipAynasi: SKTrainKayipAynasiDTO?\n", ""),
    ("P12-T9-ayna-hwVoid-yok", T + "SKTrainModelleri.swift", "    let hwVoid: Int\n", ""),
    ("P12-T9-ayna-puan-sizma", T + "SKTrainModelleri.swift", "    let seferId: String\n}", "    let seferId: String\n    let puan: Int?\n}"),
    ("P12-T9-gorunur-kapatIstegi-yok", T + "SKTrainModelleri.swift", "    let kapatIstegiMs: Int?\n", ""),
    ("P12-T10-kapatIstegi-okunmaz", T + "SKTrainModelleri.swift", '        kapatIstegiMs = h["kapatIstegiMs"]?.sayi.map { Int($0) }', '        kapatIstegiMs = nil'),
    ("P12-T10-oran-zorunlu", T + "SKTrainModelleri.swift", "    let oran: Double?\n    let h: Int\n", "    let oran: Double\n    let h: Int\n"),
    ("P12-T10-hw-tamsayi", T + "SKTrainModelleri.swift", "    let hw: Double?\n", "    let hw: Int?\n"),
    # I-P15a-1 · P15 sözleşmesi (T9 DTO · T10 P15 probe: çözüm + SÖZLEŞME Zod, Server S-P15-1m e7bd0c42)
    ("P15-T9-sefer-p15Izleme-yok", T + "SKTrainModelleri.swift", "    let p15Izleme: SKTrainP15Izleme?\n", ""),
    ("P15-T9-rozet-sikisan-yok", T + "SKTrainModelleri.swift", "    let sikisanUsd: Double?\n", ""),
    ("P15-T9-cagri-turId", T + "SKTrainModelleri.swift", "        let kirilimMumMs: Int\n", "        let turId: String\n"),
    ("P15-T9-karne-void-ucret-yok", T + "SKTrainModelleri.swift", "    struct VoidSatiri: Decodable, Equatable {\n        let n: Int\n        let ucretP1x: Int\n",
     "    struct VoidSatiri: Decodable, Equatable {\n        let n: Int\n"),
    ("P15-T10-rozet-dolar-anahtari", T + "SKTrainModelleri.swift", 'case sikisanUsd = "sikisan$"', 'case sikisanUsd = "sikisan"'),
    ("P15-T10-bumum-short-anahtari", T + "SKTrainModelleri.swift", 'case shortUsd = "short$"', 'case shortUsd = "shortUsd"'),
    ("P15-T10-taker-tamsayi", T + "SKTrainModelleri.swift", "    let takerPayi: Double?\n\n    private enum CodingKeys: String, CodingKey {\n        case sembol, mumMs",
     "    let takerPayi: Int?\n\n    private enum CodingKeys: String, CodingKey {\n        case sembol, mumMs"),
    ("P15-T10-turYeri-okunmaz", T + "SKTrainModelleri.swift", "        turYeri = SKTrainTurYeri(try c.decodeIfPresent(SKHamJSON.self, forKey: .turYeri))", "        turYeri = nil"),
    ("P15-T10-istek-rozet-sizma", T + "SKTrainModelleri.swift", 'case .GIT, .TERS, .GEC: return ["secim": .metin(secim.rawValue)]',
     'case .GIT, .TERS, .GEC: return ["secim": .metin(secim.rawValue), "takerPayi": .sayi(0.5)]'),
    ("P15-T10-istek-YOK-gider", T + "SKTrainModelleri.swift", ("case .GIT, .TERS, .GEC: return", "case .YOK, .bilinmeyen: return nil"),
     ("case .GIT, .TERS, .GEC, .YOK: return", "case .bilinmeyen: return nil")),
    # I-ayna-231 · P16 kart `itki` (T9 DTO, Server S-P16-M 1883898b)
    ("P16-T9-kart-itki-yok", T + "SKTrainModelleri.swift", "    let itki: SKTrainItkiDTO?\n", ""),
    # I-P12a-1b'' · P12 kart `aynaYeri` (T9 DTO, Server S-P12-3m 26248b2c)
    ("P12-T9-kart-aynaYeri-yok", T + "SKTrainModelleri.swift", "    let aynaYeri: String?\n", ""),
    ("P12-T9-kart-aynaYeri-sizma", T + "SKTrainModelleri.swift", "    let aynaYeri: String?\n", "    let aynaYeri: String?\n    let aynaSatiri: String?\n"),
    # I-X20a · P15 kart `akisKapsam` (T9 DTO + T10 hâl, Server X20 0fcf8e6b)
    ("P15-T9-kart-akisKapsam-yok", T + "SKTrainModelleri.swift", "    let akisKapsam: SKTrainKartAkisKapsami?\n", ""),
    ("P15-T9-kart-akisKapsam-sizma", T + "SKTrainModelleri.swift", "    let olcum: SKTrainAkisKapsami?\n}\n", "    let olcum: SKTrainAkisKapsami?\n    let satir: String?\n}\n"),
    ("P15-T10-kart-okunamadi-satirsiz", T + "SKTrainModelleri.swift", "guard let o = k.olcum else { return .okunamadi }", "guard let o = k.olcum else { return nil }"),
    ("P15-T10-kart-kismi-tam", T + "SKTrainModelleri.swift", "return o.tam ? .tam : .kismi", "return .tam"),
    ("P16-T9-kart-itki-sizma", T + "SKTrainModelleri.swift", "    let itki: SKTrainItkiDTO?\n", "    let itki: SKTrainItkiDTO?\n    let itkiSayisi: Int?\n"),
    # I-P16a-1 · P16 sözleşmesi (T9 DTO · T10 P16 probe: çözüm + SÖZLEŞME Zod, Server S-P16-1m 14701c0c)
    ('P16-T9-sefer-p16Izleme-yok', T + "SKTrainModelleri.swift", '    let p16Izleme: [SKTrainP16IzlemeSatiri]?\n', ''),
    ('P16-T9-olcu-govde-yok', T + "SKTrainModelleri.swift", '    let aralikBirim: Double\n    let hacimKati: Double\n    let govdeYuzdesi: Double\n', '    let aralikBirim: Double\n    let hacimKati: Double\n'),
    ('P16-T9-karne-iska-yok', T + "SKTrainModelleri.swift", '        let isabet: Int\n        let iska: Int\n', '        let isabet: Int\n'),
    ('P16-T9-piyasa-bekleyen-yok', T + "SKTrainModelleri.swift", '        let bekleyen: Int\n', ''),
    ('P16-T10-sonItki-yol-zorunlu', T + "SKTrainModelleri.swift", '    let mumMs: Int\n    let yon: Int\n    let yol: SKTrainItkiYolu?\n', '    let mumMs: Int\n    let yon: Int\n    let yol: SKTrainItkiYolu\n'),
    ('P16-T10-govde-tamsayi', T + "SKTrainModelleri.swift", '    let hacimKati: Double\n    let govdeYuzdesi: Double\n', '    let hacimKati: Double\n    let govdeYuzdesi: Int\n'),
    ('P16-T10-kayit-okunmaz', T + "SKTrainModelleri.swift", '        kayitBekleniyor = try c.decode(Bool.self, forKey: .kayitBekleniyor)', '        kayitBekleniyor = false'),
    ('P16-T10-kazandi-zorunlu', T + "SKTrainModelleri.swift", '        kazandi = try c.decodeIfPresent(Bool.self, forKey: .kazandi)', '        kazandi = try c.decode(Bool.self, forKey: .kazandi)'),
    ('P16-T10-yolKisa-uydurulur', T + "SKTrainModelleri.swift", '        case .DOGRUDAN: return "sk.train.p16.yolKisa.DOGRUDAN"', '        case .DOGRUDAN: return "sk.train.p16.yol.DOGRUDAN"'),
    ('P16-T10-istek-sizma', T + "SKTrainModelleri.swift", 'return ["yol": .metin(yol.rawValue)]', 'return ["yol": .metin(yol.rawValue), "yon": .sayi(1)]'),
    # I-P17a-1 · P17 sözleşmesi (T9 DTO + sayım · T10 P17 probe: çözüm + SÖZLEŞME Zod, Server S-P17-1 48c3889e)
    ('P17-T9-bolge-turns-sizar', T + "SKTrainModelleri.swift", '        let okuma: SKTrainKabulRetOkumasi\n', '        let turns: Int = 0\n        let okuma: SKTrainKabulRetOkumasi\n'),
    ('P17-T9-olcu-ziyaret-yok', T + "SKTrainModelleri.swift", '    let govde4: Int\n    let ziyaret: Int\n', '    let govde4: Int\n'),
    ('P17-T9-sayac-serbest-yok', T + "SKTrainModelleri.swift", '        let serbest: Int\n    }\n\n    let bolgeler: [Bolge]\n    let kayitBekleniyor: Bool\n', '    }\n\n    let bolgeler: [Bolge]\n    let kayitBekleniyor: Bool\n'),
    ('P17-T9-taslak-ret-yok', T + "SKTrainModelleri.swift", '        let dAtr: Double\n        let ret: SKTrainKabulRetReddi?\n', '        let dAtr: Double\n        var ret: SKTrainKabulRetReddi? { nil }\n'),
    # X59 (Server 0b407d15): tur karnesi `sureSatiri` — çözüm düşerse P17 probu (SURESI_DOLDU vakası) kırmızı.
    ('P17-T10-sureSatiri-cozulmez', T + "SKTrainModelleri.swift", '        sureSatiri = (try? c.decodeIfPresent(SKHamJSON.self, forKey: .sureSatiri)).flatMap { $0 }.flatMap(SKCumleSatiri.init)\n', '        sureSatiri = nil\n'),
    ('P17-T9-ret-ziyaret-eksik', T + "SKTrainModelleri.swift", '{ [.MAXZ, .FIYATI_KAPSIYOR, .FIYATA_YAKIN, .TUR_DOLU, .ZIYARET_YOK] }', '{ [.MAXZ, .FIYATI_KAPSIYOR, .FIYATA_YAKIN, .TUR_DOLU] }'),
    ('P17-T9-kilit-neden-sira', T + "SKTrainModelleri.swift", '    case MAXZ, TUR_DOLU, HAZIR_DEGIL, OFFLINE\n', '    case TUR_DOLU, MAXZ, HAZIR_DEGIL, OFFLINE\n'),
    ('P17-T10-fitil-zorunlu', T + "SKTrainModelleri.swift", '    let fitil: Double?\n', '    let fitil: Double\n'),
    ('P17-T10-dogru-okunmaz', T + "SKTrainModelleri.swift", '            dogru = try c.decodeIfPresent(Bool.self, forKey: .dogru)', '            dogru = nil'),
    ('P17-T10-kayit-okunmaz', T + "SKTrainModelleri.swift", '        kayitBekleniyor = try c.decode(Bool.self, forKey: .kayitBekleniyor)\n        sayac', '        kayitBekleniyor = false\n        sayac'),
    ('P17-T10-okuma-sozu-uydurulur', T + "SKTrainModelleri.swift", '        case .KABUL: return "sk.train.p17.okuma.KABUL"', '        case .KABUL: return "sk.train.p17.kabul"'),
    ('P17-T10-istek-ol-sizar', T + "SKTrainModelleri.swift", '"okuma": .metin(okuma.rawValue)]', '"okuma": .metin(okuma.rawValue), "ol": .nesne([:])]'),
    ('P17-T10-sorgu-adi-yanlis', T + "SKTrainModelleri.swift", '("dokunus", dokunus ? "1" : "0")]', '("tap", dokunus ? "1" : "0")]'),
    ('P17-T10-tek-bolge-hepsini-duser', T + "SKTrainModelleri.swift", 'bolgeler = try c.decode([SKHamJSON].self, forKey: .bolgeler).compactMap { (h: SKHamJSON) -> Bolge? in skP17Coz(h) }', 'bolgeler = try c.decode([Bolge].self, forKey: .bolgeler)'),
    ('P17-T10-cumle-yarim', T + "SKTrainModelleri.swift", '    return satirlar.count == ham.count ? satirlar : nil\n}\n\n/// P17 isteklerinin', '    return satirlar\n}\n\n/// P17 isteklerinin'),
    # I-P18a-1 · P18 sözleşmesi (T9 DTO · T10 P18 probe: çözüm + SÖZLEŞME Zod, Server S-P18-1m 27ef9b23)
    ('P18-T9-sefer-p18Izleme-yok', T + "SKTrainModelleri.swift", '    let p18Izleme: [SKTrainP18IzlemeSatiri]?\n', ''),
    ('P18-T9-kart-akis-yok', T + "SKTrainModelleri.swift", '    let akis: SKTrainAkisKartDTO?\n', ''),
    ('P18-T9-olcu-satilan-yok', T + "SKTrainModelleri.swift", '    let alinan: Double\n    let satilan: Double\n', '    let alinan: Double\n'),
    ('P18-T9-karne-void-offline-yok', T + "SKTrainModelleri.swift", '        let nodata: Int\n        let offline: Int\n', '        let nodata: Int\n'),
    ('P18-T9-deneme-tavan-yok', T + "SKTrainModelleri.swift", '        let n: Int\n        let tavan: Int\n', '        let n: Int\n'),
    ('P18-T10-atr-zorunlu', T + "SKTrainModelleri.swift", '    let sembol: String\n    let atr: Double?\n', '    let sembol: String\n    let atr: Double\n'),
    ('P18-T10-kesik-hukum-sanilir', T + "SKTrainModelleri.swift", 'if let k = try? SKTrainAkisKesik(from: decoder), k.kesik {', 'if let k = try? SKTrainAkisKesik(from: decoder), !k.kesik {'),
    ('P18-T10-kazandi-zorunlu', T + "SKTrainModelleri.swift", '            kazandi = try c.decodeIfPresent(Bool.self, forKey: .kazandi)\n            secim = try c.decode(Secim.self, forKey: .secim)\n            piyasa', '            kazandi = try c.decode(Bool.self, forKey: .kazandi)\n            secim = try c.decode(Secim.self, forKey: .secim)\n            piyasa'),
    ('P18-T10-okuma-adi-uydurulur', T + "SKTrainModelleri.swift", 'case .H: return "sk.train.p18.okuma.H"', 'case .H: return "sk.train.p18.okumaKisa.H"'),
    ('P18-T10-istek-W-sizar', T + "SKTrainModelleri.swift", 'return ["islem": .metin("kart"), "sym": .metin(sym)]', 'return ["islem": .metin("kart"), "sym": .metin(sym), "W": .sayi(0)]'),
    ('P18-T10-sembol-kapisi-yok', T + "SKTrainModelleri.swift", '        guard (2...20).contains(sym.count), sym.allSatisfy({ ("A"..."Z").contains($0) || ("0"..."9").contains($0) }) else { return nil }\n', ''),
    # X223 · X224 ayna: `p18Izleme[].pencere` (T9 DTO alan alan · T10 P18 probe: dolu/null/alan yok/pX null/eksik alt alan).
    ('X224-T9-pencere-yok', T + "SKTrainModelleri.swift", '    let pencere: SKTrainAkisOlusanPenceresi?\n', ''),
    ('X224-T10-pencere-zorunlu', T + "SKTrainModelleri.swift", '    let pencere: SKTrainAkisOlusanPenceresi?\n', '    let pencere: SKTrainAkisOlusanPenceresi\n'),
    ('X224-T9-hacim-yok', T + "SKTrainModelleri.swift", '    let satilan: Double\n    let hacim: Double\n', '    let satilan: Double\n'),
    ('X224-T10-pX-zorunlu', T + "SKTrainModelleri.swift", '    let dX: Double\n    let pX: Double?\n    let alinan', '    let dX: Double\n    let pX: Double\n    let alinan'),
    # X58 N2 · eşzamanlı istek (400 INVALID_DECISION + neden ESZAMANLI): kendi vakası, öteki çözümlerden önce; P04 · P17 · P18
    # `dersle`den aynen geçer (T10 P09 probe fikstürü `eszamanli`, Server'ın gerçek gövdesi); kendi satırı; karar reddi değil.
    ('X58-eszamanli-genele-duser', T + "SKTrainServisi.swift", '        case (400, "INVALID_DECISION") where ayrinti(mesaj, "neden") == "ESZAMANLI": return .eszamanli\n', ''),
    ('X58-eszamanli-satiri-genel', T + "SKTrainServisi.swift", 'case .eszamanli:     return ("sk.train.hata.ESZAMANLI"', 'case .eszamanli:     return ("sk.train.hata.INVALID_DECISION"'),
    ('X58-eszamanli-karar-reddi', T + "SKTrainServisi.swift", 'case .gecersizKarar, .bolgeReddi, .kabulRetReddi, .rejimReddi, .ikiliReddi: return true', 'case .gecersizKarar, .eszamanli, .bolgeReddi, .kabulRetReddi, .rejimReddi, .ikiliReddi: return true'),
    ('X58-eszamanli-p17e-cevrilir', T + "SKTrainServisi.swift", '        if ders.kart.kalip == .rejim, case .bolgeReddi(.TUR_DOLU, _) = self {', '        if ders.kart.kalip == .kabulRet, self == .eszamanli { return .gecersizKarar }\n        if ders.kart.kalip == .rejim, case .bolgeReddi(.TUR_DOLU, _) = self {'),
]


def kopya(td: Path) -> None:
    shutil.copytree(KOK / "CryptoHighway/SK", td / "CryptoHighway/SK")
    for rel in ("Routing/MainFlowRouter.swift", "Utils/FeatureGate.swift", "NewComponents/Crypto/TradingChart.swift",
                "Localization/en.lproj/Localizable.strings", "Localization/tr.lproj/Localizable.strings",
                # Blok 534-d6 T: davranış sınavı (swiftc) çekirdeği + stringsdict (çoğul) da kopyada.
                "Localization/en.lproj/Localizable.stringsdict", "Localization/tr.lproj/Localizable.stringsdict",
                "Extensions&Enums/SymbolFormatting.swift", "Utils/BuyukHarf.swift",
                # Blok 539 D1: rol renk = hex nöbeti `rdlVurgu` ↔ `palet.vurgu`yu okur.
                "Extensions&Enums/Color.swift", "Fonts/inter/Inter_18pt-Bold.ttf"):
        (td / "CryptoHighway" / rel).parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(KOK / "CryptoHighway" / rel, td / "CryptoHighway" / rel)


def kos(td: Path) -> int:
    """Blok 534-d6: önce alt dize nöbeti (`sk_train_guard`, hızlı); o yeşilse DAVRANIŞ nöbeti (`sk_defter_sunum_534_guard`,
    swiftc fikstür). Mutant ikisinden birinde kırmızıysa ölüdür — anlam artık davranışla kanıtlanır."""
    env = {**os.environ, "SK_TRAIN_KOK": str(td)}
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env).returncode
    if r != 0:
        return r
    return subprocess.run([sys.executable, str(DAVRANIS)], capture_output=True, text=True, env=env).returncode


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
