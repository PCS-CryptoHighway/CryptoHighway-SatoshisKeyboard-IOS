#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — I-P14a iskelet nöbeti (`sk_p14_gosterge_guard`) gerçekten görüyor mu

Her mutant bir kuralı bozar ya da eski hâli geri getirir; nöbet onunla ölmek zorundadır (çıkış 1). `CryptoHighway/`
altındaki Swift dosyalarının GEÇİCİ kopyası bozulur, nöbet `SK_P14_KOK=<kopya>` ile koşar. Depoya YAZILMAZ.
(Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.)
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/sk_p14_gosterge_guard.py"
PAR = "CryptoHighway/SK/Train/SKP14Parcalari.swift"
P14G = "CryptoHighway/SK/Train/Kalip/SKKalipZamanaYaymaP14.swift"
YAY = "CryptoHighway/SK/Train/Kalip/SKKalipZamanaYayma.swift"
P06 = "CryptoHighway/SK/Train/SKP06Parcalari.swift"
SRV = "CryptoHighway/SK/Train/SKTrainServisi.swift"
MOD = "CryptoHighway/SK/Train/SKTrainModelleri.swift"
PIY = "CryptoHighway/SK/Bilesen/SKPiyasaParcalari.swift"
KRT = "CryptoHighway/SK/Train/SKDersKarti.swift"
KKR = "CryptoHighway/SK/Train/SKKalipKarnesi.swift"
P06K = "CryptoHighway/SK/Train/SKP06Karnesi.swift"
P14K = "CryptoHighway/SK/Train/SKP14Karnesi.swift"
KOSU = "CryptoHighway/SK/Train/SKP14Kosu.swift"

# #414: G3 sıra mutantının iki bloğu (eklenti metni değişmez, yalnız yeri).
X136_EK_M = ("        // KARAR 169 (#136): akış canlı, sembol sessiz ve önizleme sağlamsa «son işlem»; gerçek kopmada aşağıdaki OFFLINE.\n"
             '        if durum == .sonIslem, SKTerminalTazelik.kilitSonIslem(durumSonIslem: true, veriTamam: !onizlemeCevrimdisi(sembol)) { return AppLocale.t("sk.train.yayma.sonIslem", value: "LAST TRADE: START waits for a fresh price.") }\n')
X136_OFF_M = '        if durum != .canli || onizlemeCevrimdisi(sembol) { return AppLocale.t("sk.train.yayma.cevrimdisi", value: "OFFLINE: no live price, START waits.") }\n'

MUTANTLAR = [
    # ── G1 · kip ──
    ("M1 P06 anahtarı varken de P14", PAR, " && p06Kurulum.isDisjoint(with: anahtarlar)", ""),
    ("M2 ayırt edicilerden biri yeter", PAR, "ayirtEdici.isSubset(of: anahtarlar)", "!ayirtEdici.isDisjoint(with: anahtarlar)"),
    ("M3 ayırt edici küme eksik (ADIMLAR)", PAR, '"BASLANGICLAR", "ADIMLAR"]', '"BASLANGICLAR"]'),
    ("M4 P06 kurulum kümesi eksik (KUR_MUM_N)", PAR, '["PARCALAR", "KUR_MUM_IV", "KUR_MUM_N"]', '["PARCALAR", "KUR_MUM_IV"]'),
    ("M5 saf blok paket türü", PAR, "enum SKP14Kip {\n", "enum SKP14Kip {\n    typealias R = SKTrainDersSabitiDTO\n"),
    # ── G2 · eski build ──
    ("M6 P06 kurulumu KUR_MUM_N'i zorunlu okumaz", YAY, ', let kn = tam("KUR_MUM_N")', ""),
    ("M7 iskelet dalı söküldü", YAY, "        } else {\n            SKKalipIskeleti()\n        }\n", "        }\n"),
    # ── G3 · dağıtım + P06 diff 0 ──
    ("M8 P14 kipi sorulmaz (eski)", YAY,
     "        if let p14 = SKP14Kurulumu(baglam.ders.sabitler) {\n            SKKalipZamanaYaymaP14(baglam: baglam, kurulum: p14)\n        } else if let k",
     "        if let k"),
    ("M9 P06 dalında bayt değişti", YAY, 'value: "SLICE %1$@ / %2$@"', 'value: "SLICE %1$@ of %2$@"'),
    ("M10 P06 önizleme ritmi değişti", YAY, "static let onizlemeAraligi: TimeInterval = 15", "static let onizlemeAraligi: TimeInterval = 10"),
    # X347: sayaç ortak geri sayım biçiminde — adlı istisna dar kalır (yalnız iki ifade + VoiceOver etiketi).
    ("M10b P06 sayacı eski biçime döner (5 dk – 1 sa bandında donan saniye)", YAY, "Text(verbatim: kalanMs > 0 ? SKM3Bicim.geriSayim(kalanMs / 1_000)",
     "Text(verbatim: kalanMs > 0 ? SKIkiPlanSunum.sure(kalanMs)"),
    ("M10c P06 sayacının VoiceOver etiketi söküldü", YAY, "                            .accessibilityLabel(kalanMs > 0 ? SKM3Bicim.geriSayimSesli(kalanMs / 1_000)\n",
     "                            .accessibilityLabel(kalanMs > 0 ? SKM3Bicim.geriSayim(kalanMs / 1_000)\n"),
    ("M10d X347 istisnasının yanında başka bayt değişti (sayaç rengi)", YAY, ".foregroundStyle(SKTrainRolSunum.geriSayimRengi(kalan: kalanMs / 1_000)).skTekSatir()",
     ".foregroundStyle(Color.rdlAmber).skTekSatir()"),
    # X347b: parça geçişinde takvim kimliği (tek satır istisna).
    ("M10e P06 takvim kimliği söküldü (parça geçişinde eski hedef, saniye ≤ 60 sn donar)", YAY,
     "                .id(sayac.hedefMs)   // X347b: parça geçişinde hedef değişir — takvim yeni hedefle kurulur (eski yineleyici 60 sn adımda kalmaz)\n", ""),
    ("M10f kimlik satırının yanında başka bayt değişti (kimlik yanlış değere)", YAY, ".id(sayac.hedefMs)", ".id(sayac.etiket)"),
    # ── G4 · renk ──
    ("M11 pahalı zarar rengi (pilot kırmızısı)", PAR, "static func renk(_ b: SKP14Kip.Bolge?) -> Color { b == .ucuz ? .rdlVeri : .rdlSoluk }",
     "static func renk(_ b: SKP14Kip.Bolge?) -> Color { b == .ucuz ? .rdlVeri : b == .pahali ? .rdlZarar : .rdlSoluk }"),
    ("M12 şeride amber", PAR, "Capsule().fill(Color.rdlSoluk.opacity(0.25))", "Capsule().fill(Color.rdlAmber.opacity(0.25))"),
    # ── G5 · sunucudan ──
    ("M13 istemci pay eğrisini okur", P14G, "    @State private var onizleme: SKTrainP14OnizlemeDTO?\n",
     "    @State private var onizleme: SKTrainP14OnizlemeDTO?\n    var egri: String? { kurulum.semboller.isEmpty ? nil : \"HIZ_EGRISI\" }\n"),
    ("M14 istemci puan hesaplar", PAR, "static func ibre(_ puan: Double) -> Double { min(max(puan / 100, 0), 1) }",
     "static func ibre(_ puan: Double) -> Double { min(max(log(puan) / 100, 0), 1) }"),
    ("M15 ibre sunucu puanından değil", PAR, "if let p = gosterge?.puan {", "if let p = Optional(Double(alimBolgesi)) {"),
    # ── G6 · seçim ──
    ("M16 SEÇİM varsayılanlı", P14G, "@State private var secim: SKP14Plan?", "@State private var secim: SKP14Plan? = .flat"),
    ("M17 SEÇİM segmenti varsayılan gösterir", P14G, "secili: secim, acik: !suruyor) { sec(.secim($0)) }", "secili: secim ?? .paced, acik: !suruyor) { sec(.secim($0)) }"),
    # ── G7 · kare 3 saf ──
    ("M18 DEĞER beslemesiz yazılır", PAR, "simdi: usd(canli(a.deger))", "simdi: usd(a.deger)"),
    ("M19 NET beslemesiz yazılır", PAR, "parcali: pnl(canli(b.net))", "parcali: pnl(b.net)"),
    ("M20 tabloda gömülü söz", PAR, "            .init(etiket: e.kalan, simdi: usd(a.kalan)",
     '            .init(etiket: AppLocale.t("sk.train.ikiplan.nakit", value: "CASH"), simdi: usd(a.kalan)'),
    ("M21 not ham değeri kaydı", PAR, 'nakitTukendi = "dry"', 'nakitTukendi = "empty"'),
    ("M22 not varken pay yazılır", PAR, "        if let not { return notEtiketi(not) }\n", ""),
    ("M23 not satırı metin rengi", PAR, "not == nil && pay != nil ? .rdlMetin : .rdlSoluk", "pay != nil ? .rdlMetin : .rdlSoluk"),
    # ── G8 · tablo başlığı ──
    ("M24 varsayılan başlık P06 dışı", P06, "SKIkiPlan.allCases.map { Baslik(ad: $0.ad, renk: $0.renk) }",
     "SKIkiPlan.allCases.map { Baslik(ad: $0.ad, renk: .rdlMetin) }"),
    ("M25 başlık satırı sabit (eski)", P06, "Text(verbatim: b.ad).rdlYazi(.rozet).foregroundStyle(b.renk)",
     "Text(verbatim: b.ad).rdlYazi(.rozet).foregroundStyle(Color.rdlVeri)"),
    ("M26 P06 tablosunda başka bayt", P06, "struct SKIkiPlanTablosu: View {", "struct SKIkiPlanTablosu: View { // ."),
    ("M27 P06 çağrısı başlık geçirir", YAY, "SKIkiPlanTablosu(satirlar: SKIkiPlanSunum.satirlar(",
     "SKIkiPlanTablosu(basliklar: [], satirlar: SKIkiPlanSunum.satirlar("),
    ("M28 P06 karnesi başlık geçirir", P06K, "SKIkiPlanTablosu(satirlar: k.ust.map(Self.tabloSatiri),",
     "SKIkiPlanTablosu(basliklar: [], satirlar: k.ust.map(Self.tabloSatiri),"),
    ("M29 P14 başlığı gömülü", P14G, "allCases.map { .init(ad: $0.ad, renk: $0.renk) }",
     'allCases.map { .init(ad: "FLAT", renk: $0.renk) }'),
    ("M30 P14 rolleri ters", P14G, "case .paced: return .rdlVeri", "case .paced: return SKIkiPlan.karsilastirmaRengi"),
    # ── G9 · bağlama (statik) ──
    ("M31 P06 önizlemesini sorar", P14G, "SKTrainServisi.ortak.p14Onizleme(seferId: baglam.sefer.id, plan: secilenPlan)",
     "SKTrainServisi.ortak.zamanaYaymaOnizleme(seferId: baglam.sefer.id, sembol: \"\", tutar: 0, parca: 0, aralik: \"\")"),
    ("M32 servis sorguyu elle kurar", SRV, "SKTrainP14Istek.onizlemeSorgusu(plan).map", "[(ad: \"sembol\", deger: plan.sembol)].map"),
    ("M33 gövde elle kurulur", P14G, "kararHatasi = await baglam.turAc(SKTrainP14Istek.turKarari(secilenPlan, secim: secim.rawValue))",
     "kararHatasi = await baglam.turAc([\"secim\": .metin(secim.rawValue)])"),
    ("M34 eşleşmeyen önizleme kullanılır", P14G, "let o = onizleme.flatMap { $0.plan == p ? $0 : nil }", "let o = onizleme"),
    ("M35 gösterge kilidi yok", P14G, "if o.gosterge == nil {", "if false {"),
    ("M42 ara hâl 1: yükleniyor «gösterge yok» der", P14G, 'guard let o else { return "—" }',
     'guard let o else { return AppLocale.t("sk.train.p14.gostergeYok", value: "No gauge") }'),
    ("M43 ara hâl 3: önizleme hatası OFFLINE değil", P14G, "if durum != .canli || onizlemeHatali || ", "if durum != .canli || "),
    ("M44 ara hâl 3: hata bayrağı kurulmaz", P14G, "                onizlemeHatali = true\n", ""),
    ("M45 eski sıra: gösterge OFFLINE'dan önce", P14G,
     "        if durum != .canli || onizlemeHatali",
     "        if o?.gosterge == nil { return \"x\" }\n        if durum != .canli || onizlemeHatali"),
    # ── G9 · S-P14-2b satırları ──
    ("M49 ücret istemcide tutar × oran", P14G, "SKIkiPlanKarneSunum.eksi($0.ucret.duz, dil)",
     "SKIkiPlanKarneSunum.eksi(Double($0.plan.tutar) * $0.ucretOrani, dil)"),
    ("M50 şerit payı yanlış başlangıçtan", PAR, 'case "catch": pay = g.pay.catch', 'case "catch": pay = g.pay.gentle'),
    ("M51 şerit seçili başlangıcı almaz", P14G, "baslangic: p.baslangic)", "baslangic: nil)"),
    # ── G11 · kart adımı ──
    ("M52 kart adım alanı zorunlu", MOD, "    let adim: SKTrainAdimDTO?\n", "    let adim: SKTrainAdimDTO\n"),
    ("M53 kart adım dalı yok (P14'te SLICE)", KRT, "        if let a = kart.adim {", "        if let a = Optional<SKTrainAdimDTO>.none {"),
    ("M54 kart 1d anahtarı yayma'ya kayar", KRT, 'case "1d": return AppLocale.plural("sk.train.kart.adim.1d", p, a.sayi)',
     'case "1d": return AppLocale.plural("sk.train.kart.yayma.1d", p, a.sayi)'),
    # ── G12 · kare 3/4 (statik) ──
    ("M55 payHucresi ×100 geri", PAR, "SKSayi.yuzdeIsaretsiz($0, dil: dil, hane: 0...1)", "SKSayi.yuzdeIsaretsiz($0 * 100, dil: dil, hane: 0...1)"),
    ("M56 adaptör P1X'i dolara çevirmez", PAR, "kalan: SKTrainPara.dolar(s.kalanP1x)", "kalan: Double(s.kalanP1x)"),
    ("M57 varMi P14'ü saymaz", KKR, '"P12", "P14", ', '"P12", '),
    ("M58 P14 karnesi çağrılmaz", KKR,
     '        case "P14": SKP14Karnesi(karne: karne, ucretOrani: ucretOrani, sablonlar: sablonlar, seferAcik: seferAcik)\n', ""),
    # ── G12 · kare 4 (I-P14b) ──
    ("M60 karne UCUZ ADIM sözü düşer", P14K, '"sk.train.p14.karne.ucuzAdim"', '"sk.train.ikiplan.genislik"'),
    ("M61 karne VOID notu (not[]) çizilmez", P14K, "k.notSatirlari.compactMap { $0.metin(sablonlar) } + ", ""),
    ("M62 karne cümleyi ikinci kez çizer", P14K, "k.notSatirlari.compactMap", "k.cumleSatirlari.compactMap"),
    ("M63 önde plan defter dışından", P14K, "let onde = k.defterFarki.onde.flatMap", "let onde = k.plan.onde.flatMap"),
    ("M64 karne farkı istemcide", P14K, "let f = k.defterFarki.farkP1x",
     "let f = k.plan.planlar.paced.netP1x - k.plan.planlar.flat.netP1x + 0 * k.defterFarki.farkP1x"),
    # ── G13 · kare 3 (I-P14b) ──
    ("M65 sayaç: tur bitti sayılmaz", KOSU, "        if turBitisMs != nil { return .tamam }\n", ""),
    ("M66 sayaç: adım anı 0'da değil", KOSU, "return kalan > 0 ? .siradaki(kalan) : .adimAni", "return kalan >= 0 ? .siradaki(kalan) : .adimAni"),
    ("M67 sayaç: bitiş anı yok", KOSU, "return kalan > 0 ? .bitis(kalan) : .bitisAni", "return .bitis(kalan)"),
    # X35: OFFLINE satırı sunucunun anından (`cevrimdisiSatirMs`), defter «kayıt» ve sayacı sunucunun alanlarından.
    ("M68 OFFLINE satırı anı beklemez", KOSU, "return simdiMs >= Double(an)", "return true"),
    ("M68b OFFLINE satırı canlıyken de", KOSU, "guard let an = cevrimdisiSatirMs, !canliVar else { return false }",
     "guard let an = cevrimdisiSatirMs else { return false }"),
    ("M68c OFFLINE anı yokken de (tur bitti)", KOSU, "guard let an = cevrimdisiSatirMs, !canliVar else { return false }",
     "let an = cevrimdisiSatirMs ?? 0\n        guard !canliVar else { return false }"),
    ("M68d OFFLINE satırı yine sayaç evresinden", KOSU,
     "SKP14KosuSaf.cevrimdisiSatiri(cevrimdisiSatirMs: g.cevrimdisiSatirMs, simdiMs: simdiMs, canliVar: canliVar)",
     "SKP14KosuSaf.cevrimdisiSatiri(cevrimdisiSatirMs: g.siradakiAdimMs, simdiMs: simdiMs, canliVar: canliVar)"),
    ("M68e OFFLINE satırının takvimi yok", KOSU, "SKSayacTakvimi(CountdownSchedule(deadline: Date(timeIntervalSince1970: TimeInterval(an) / 1_000))) { t in",
     "SKSayacTakvimi(CountdownSchedule(deadline: nil)) { t in"),
    ("M68f kayıt etiketi istemci yorumu", KOSU, "if s.kayit { parca.append(", 'if s.kaynak.hasPrefix("aggTrade") { parca.append('),
    ("M68g defter sayacı istemci sayar", KOSU, "SKSayi.sayi(Double(g.defterSayaci.adim), hane: 0, dil: dil)",
     "SKSayi.sayi(Double(g.adimlar.count), hane: 0, dil: dil)"),
    ("M68h defter VOID sayacı istemci sayar", KOSU, "SKSayi.sayi(Double(g.defterSayaci.void), hane: 0, dil: dil)",
     "SKSayi.sayi(Double(g.adimlar.filter { SKP14Not(ham: $0.not) == .void }.count), hane: 0, dil: dil)"),
    ("M68i model `kayit` okumaz", MOD, "        let kayit: Bool\n    }\n    /// X35: pilot :603", "        var kayit: Bool { false }\n    }\n    /// X35: pilot :603", True),
    ("M68j model OFFLINE anını okumaz", MOD, "    let cevrimdisiSatirMs: Int?\n    let fark: Double?", "    var cevrimdisiSatirMs: Int? { nil }\n    let fark: Double?", True),
    ("M69 defter VOID sözü P06'nın", KOSU, '"sk.train.p14.defter.void", value: "VOID · no record")',
     '"sk.train.durum.void", value: "VOID · NO DATA")'),
    ("M70 PICK rozeti P06 YOUR PICK", KOSU, '"sk.train.p14.secimRozet", value: "PICK"', '"sk.train.ikiplan.secimin", value: "YOUR PICK"'),
    ("M71 fark canlı kapısız", KOSU, "Text(verbatim: canliVar ? g.fark.map", "Text(verbatim: true ? g.fark.map"),
    ("M72 kare 3'e gidilmez", P14G, "if let t = baglam.tur, suruyor, let g = SKTrainP14GorunurDurumu(t.gorunurDurum.map { .nesne($0) }) {",
     "if let t = baglam.tur, false, let g = SKTrainP14GorunurDurumu(t.gorunurDurum.map { .nesne($0) }) {"),
    ("M73 kare 2 P06 OFFLINE sözü geri", P14G, '"sk.train.p14.kur.cevrimdisi", value: "OFFLINE: no live price, START is locked."',
     '"sk.train.yayma.cevrimdisi", value: "OFFLINE: no live price, START waits."'),
    ("M74 gösterge yok nedeni ayrılmaz", SRV,
     '        case (409, "MARKET_OFFLINE") where ayrinti(mesaj, "neden") == "GOSTERGE_YOK": return .gostergeYok\n', ""),
    ("M75 defter payı ×100", KOSU, "SKP14Defter.payHucresi(pay: s.pay,", "SKP14Defter.payHucresi(pay: s.pay * 100,"),
    ("M76 LEAVE dışında zarar rengi (gösterge)", KOSU, "SKP14GostergeSeridi(baslik:", "Color.rdlZarar.frame(width: 0)\n            SKP14GostergeSeridi(baslik:"),
    ("M77 P06 tablosu PICK sütununu geçirir", "CryptoHighway/SK/Train/Kalip/SKKalipZamanaYayma.swift",
     "secim: SKIkiPlan(rawValue: g.plan.secim))", "secim: SKIkiPlan(rawValue: g.plan.secim), secimSutunu: 0)"),
    ("M79 karne P06 «tutar» satırı", P14K, '"sk.train.p14.karne.nakitBitis", value:', '"sk.train.ikiplan.tutarBitis", value:'),
    ("M80 defter kayıt etiketi düşer", KOSU, '"sk.train.p14.defter.kayit"', '"sk.train.p14.defter.adim"'),
    # #414: G3 sırayı denetler — eklenti (yorum + satır, metni aynı) OFFLINE satırının ARKASINA taşınınca kırmızı.
    ("M136 #136 «son işlem» eklentisi OFFLINE satırının arkasına taşınır", YAY,
     X136_EK_M + X136_OFF_M, X136_OFF_M + X136_EK_M),
    ("M78 P06 tablo eki değişir", P06, "SKRozet(metin: rozet, renk: .rdlAmber)", "SKRozet(metin: rozet, renk: .rdlVeri)"),
    # ── G12 · kare 3/4 sözleşme probu (tam koşu) ──
    ("M59 defter payı tamsayı (Server yüzdesi çözülmez)", MOD, "        let pay: Double\n        let aP1x: Int", "        let pay: Int\n        let aP1x: Int", True),
    ("M60 P14 kip ayırıcısı sorulmaz", MOD, 'from: veri), d.kip == "p14" else { return nil }', "from: veri) else { return nil }", True),
    ("M62 P14 karne kip ayırıcısı sorulmaz", MOD, 'from: veri), d.plan.kip == "p14" else { return nil }', "from: veri) else { return nil }", True),
    ("M61 karne VOID sayacı yanlış alandan", MOD, "    let ucuzAdim: Int\n    let voidAdim: Int\n    let cumle: [SKHamJSON]",
     "    let ucuzAdim: Int\n    let kayittanAdim: Int\n    let cumle: [SKHamJSON]", True),
    # X44 · üretim biçimli kayıt satırı (Server df31ef5d `uretim-kayittan`) T9 probunda görünmeli
    ("M81 üretici kural fikstürünün kaynaklarını yok sayar", "tools/numbers/sk_p14_sozlesme_zod.ts",
     "[ornek(t + 500, g.fiyatlar[k], g.kaynaklar?.[k] ?? undefined)]", "[ornek(t + 500, g.fiyatlar[k])]", True),
    ("M82 probe üretim satırını kayıtlı saymaz", "tools/numbers/sk_p14_t9_probe.swift",
     '$0.kaynak.hasPrefix("gecmis-aggTrades:") && $0.kayit }.count', '$0.kaynak.hasPrefix("gecmis-aggTrades:") && !$0.kayit }.count', True),
    # ── G10 · kilit sebebi kesilmez ──
    ("M46 birincil tuş sebebi tek satıra döner", PIY, "                .lineLimit(2)\n                .fixedSize(horizontal: false, vertical: true)\n        }\n        }\n    }\n}\n\n/// İkincil",
     "                .skTekSatir()\n        }\n        }\n    }\n}\n\n/// İkincil"),
    ("M47 sebep tek satır sınırı", PIY, "                .lineLimit(2)\n", "                .lineLimit(1)\n", False, 2),
    ("M48 sebep yeniden etiket rolü", PIY, "            Text(verbatim: sebep)\n                .rdlYazi(.satirMetni)",
     "            Text(verbatim: sebep)\n                .rdlYazi(.etiket)", False, 2),
    # ── G9 · sözleşme probu (tam koşu) ──
    ("M36 sorguda P06 `parca`", MOD, '("baslangic", p.baslangic)]', '("baslangic", p.baslangic), ("parca", "7")]', True),
    ("M37 gövdede SEÇİM yok", MOD, ', "secim": .metin(secim)]', "]", True),
    ("M38 gösterge zorunlu (ara hâl 2 çözülmez)", MOD, "    let gosterge: SKTrainP14GostergeDTO?\n    let canli: [String: Canli?]", "    let gosterge: SKTrainP14GostergeDTO\n    let canli: [String: Canli?]", True),
    ("M39 gövdede istemci günleri", MOD, ', "secim": .metin(secim)]', ', "secim": .metin(secim), "gunler": .dizi([])]', True),
]


def kos(td: Path, probe: bool = False) -> int:
    env = {**os.environ, "SK_P14_KOK": str(td)}
    if not probe:
        env["SK_P14_PROBESIZ"] = "1"
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env).returncode


def main() -> int:
    kotu = 0
    with tempfile.TemporaryDirectory() as t:
        td = Path(t)
        for p in (KOK / "CryptoHighway").rglob("*.swift"):
            h = td / p.relative_to(KOK)
            h.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(p, h)
        # X44: nöbetin probu + üreticisi de kopyada (M81/M82 onları bozar; nöbet kopyadakini okur).
        for arac in ("tools/numbers/sk_p14_t9_probe.swift", "tools/numbers/sk_p14_sozlesme_zod.ts"):
            (td / arac).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(KOK / arac, td / arac)
        r = kos(td, probe=True)
        print(f"{'✅' if r == 0 else '🔴'} kontrol (bozulmamış kopya, probe dahil) → çıkış {r}")
        kotu += r != 0
        for ad, dosya, eski, yeni, *bayrak in MUTANTLAR:
            p = td / dosya
            asil = p.read_text(encoding="utf-8")
            beklenen = bayrak[1] if len(bayrak) > 1 else 1
            if asil.count(eski) != beklenen:
                print(f"🔴 {ad}: ÇAPA {asil.count(eski)} ({beklenen} olmalı)")
                kotu += 1
                continue
            try:
                p.write_text(asil.replace(eski, yeni, 1), encoding="utf-8")
                r = kos(td, probe=bool(bayrak and bayrak[0]))
            finally:
                p.write_text(asil, encoding="utf-8")
            print(f"{'✅' if r == 1 else '🔴'} {ad} → çıkış {r}")
            kotu += r != 1
        # ── G1 · Server ders dosyası (geçici Server kökü `CHW_SERVER`, yalnız p14.json; probe kapalı) ──
        import json
        sys.path.insert(0, str(KOK / "tools/ortak"))
        from sunucu_kok import ortak_kok  # noqa: E402
        kaynak = ortak_kok("ev") / "src/content/sk/train/dersler/p14.json"
        ders = json.loads(kaynak.read_text(encoding="utf-8"))
        for ad, bozan in (("M40 Server p14.json'da P06 PARCALAR", lambda d: d["sabitler"].update(PARCALAR=d["sabitler"]["ADIMLAR"])),
                          ("M41 Server p14.json'da MIN_DOLUM yok", lambda d: d["sabitler"].pop("MIN_DOLUM"))):
            with tempfile.TemporaryDirectory() as srv:
                hedef = Path(srv) / "src/content/sk/train/dersler/p14.json"
                hedef.parent.mkdir(parents=True)
                d = json.loads(json.dumps(ders))
                bozan(d)
                hedef.write_text(json.dumps(d), encoding="utf-8")
                env = {k: v for k, v in os.environ.items() if k != "SK_SUNUCU_WORKTREE"}
                env.update(SK_P14_KOK=str(td), SK_P14_PROBESIZ="1", CHW_SERVER=srv)
                r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env).returncode
            print(f"{'✅' if r == 1 else '🔴'} {ad} → çıkış {r}")
            kotu += r != 1
    toplam = len(MUTANTLAR) + 3
    print(f"{'✅' if kotu == 0 else '🔴'} MUTASYON {toplam - kotu}/{toplam}")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(main())
