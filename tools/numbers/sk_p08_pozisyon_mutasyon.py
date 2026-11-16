#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — `sk_p08_pozisyon_guard` gerçekten görüyor mu (P08-PLAN §3 I-P08a)

Her mutant bir kuralı bozar (seçenek · hesap · gövde · OPEN kapısı · ara hâl · ritim · perp grafik · sözlük · rozet ·
saf çekirdek · DTO) ve YALNIZ bu nöbetle ölmek zorundadır. Kaynak ağacın GEÇİCİ kopyası (`sk_train_mutasyon.kopya`
+ probe + fikstür + istek envanteri) bozulur, nöbet `SK_TRAIN_KOK=<kopya>` ile koşar. Depoya YAZILMAZ. (Nöbet
değildir: kuyruğu `raise SystemExit`.)
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from sk_train_mutasyon import kopya  # noqa: E402

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/sk_p08_pozisyon_guard.py"
EKLER = ("tools/numbers/sk_p08_pozisyon_probe.swift", "tools/numbers/sk_p08_pozisyon_fikstur.json",
         "tools/numbers/istek_seli_envanter.tsv")
T = "CryptoHighway/SK/Train/"
KAL, PAR, MOD = T + "Kalip/SKKalipTasfiye.swift", T + "SKP08Parcalari.swift", T + "SKTrainModelleri.swift"
SRV, GRF = T + "SKTrainServisi.swift", T + "SKTrainGrafigi.swift"
PYS = "CryptoHighway/SK/Servis/SKPiyasaServisi.swift"
EN, TR = "CryptoHighway/Localization/en.lproj/Localizable.strings", "CryptoHighway/Localization/tr.lproj/Localizable.strings"
ENV = "tools/numbers/istek_seli_envanter.tsv"

MUTANTLAR = [
    # ── T1 seçenek ──
    ("T1a gömülü teminat listesi", PAR, "SKSegmentSecici(ogeler: teminatlar.map", "SKSegmentSecici(ogeler: [50, 100, 250].map"),
    ("T1b varsayılan gömülü", KAL, "l = kaldirac ?? k.kaldiracVarsayilan, m = teminat ?? k.teminatVarsayilan\n        let o = onizleme",
     "l = kaldirac ?? 25, m = teminat ?? k.teminatVarsayilan\n        let o = onizleme"),
    ("T1c yön listesi gömülü", PAR, "SKSegmentSecici(ogeler: SKTrainTasfiyeYonu.allCases.map",
     "SKSegmentSecici(ogeler: [SKTrainTasfiyeYonu.long].map"),
    ("T1d teminat sabiti okunmaz", KAL, 'let tl = metin("TEMINATLAR").flatMap(SKP08Saf.teminatlar)', 'let tl = Optional([50, 100, 250])'),
    # ── T2 hesap ──
    ("T2a K/Z istemcide", PAR, "let kz = canliVar ? g.kzNetP1x.map(SKTrainPara.dolar) : nil",
     "let kz = canliVar ? g.markFiyat.map { ($0 - g.giris) * g.adet } : nil"),
    ("T2b tasfiye formülü", KAL, "c.append(SKFiyatCizgisi(id: \"train.liq\", fiyat: g.tasfiyeFiyati,",
     "c.append(SKFiyatCizgisi(id: \"train.liq\", fiyat: g.giris * (1 - 1 / Double(g.kaldirac)),"),
    ("T2c bant istemcide", PAR, "Capsule().fill(SKP08Sunum.renk(bant))",
     "Capsule().fill((mesafeAtr ?? 0) < 1 ? Color.rdlZarar : Color.rdlVeri)"),
    ("T2d ücret istemcide", PAR, "deger: canliVar ? g.ucretP1x.map { SKP08Sunum.ucret(p1x: $0, dil: dil) } ?? \"—\" : \"—\",",
     "deger: canliVar ? g.markFiyat.map { SKSanalDolar.metin($0 * g.adet / 1000, dil: dil) } ?? \"—\" : \"—\","),
    ("T2e yüzde elle", PAR, "SKSayi.bps(p * 100, dil: dil, hane: 2...2)", "SKSayi.sayi(p, hane: 2, dil: dil) + \"%\""),
    # ── T3 gövde ──
    ("T3a açılış gövdesi anahtarı", PAR, '"teminat": .sayi(Double(teminat))]', '"margin": .sayi(Double(teminat))]'),
    ("T3b kapat gövdesi", PAR, '{ ["islem": .metin("kapat")] }', '{ ["islem": .metin("close")] }'),
    ("T3c kaldıraç gövdesi", PAR, '["islem": .metin("kaldirac"), "kaldirac": .sayi(Double(l))]', '["kaldirac": .sayi(Double(l))]'),
    ("T3d OPEN gövdesiz", KAL, "let h = await baglam.turAc(SKP08Saf.acilisGovdesi(yon: y, kaldirac: l, teminat: m))",
     "let h = await baglam.turAc([:])"),
    # ── T4 kapı ──
    ("T4a OPEN kapısız", PAR, "acik: bekleme == nil && !mesgul,", "acik: !mesgul,"),
    ("T4b sebepsiz", PAR, "sebep: Self.sebep(bekleme),", "sebep: nil,"),
    ("T4c bayat önizleme", KAL, "let o = onizleme.flatMap { SKP08Saf.eslesir($0, yon: y, kaldirac: l, teminat: m) ? $0 : nil }",
     "let o = onizleme"),
    ("T4d RED gönderilir", KAL, "guard !mesgul, SKP08Saf.kaldiracGonderilir(kaldiracOnizleme, hedef: l, simdiki: g.kaldirac) else {",
     "guard !mesgul, l != g.kaldirac else {"),
    # ── T5 ara hâl ──
    ("T5a tasfiyede kilit yok", PAR, "let kilitli = mesgul || ara == .tasfiyeEdiliyor", "let kilitli = mesgul"),
    ("T5b LIQUIDATING yok", PAR, '? AppLocale.t("sk.train.tasfiye.tasfiyeEdiliyor", value: "LIQUIDATING…")',
     '? AppLocale.t("sk.train.p08.kapat", value: "CLOSE POSITION")'),
    ("T5c funding beklemesi yok", PAR, "if ara == .fundingBekliyor {\n                Text(verbatim: AppLocale.t(\"sk.train.tasfiye.fundingBekliyor\"",
     "if ara == nil, false {\n                Text(verbatim: AppLocale.t(\"sk.train.tasfiye.fundingBekliyor\""),
    ("T5d cihaz saati", PAR, "let simdiMs = SKTrainZaman.simdi(max(an.date, Date())).timeIntervalSince1970 * 1_000",
     "let simdiMs = max(an.date, Date()).timeIntervalSince1970 * 1_000"),
    ("T5e saat başı OFFLINE der", SRV, '        case (409, "MARKET_OFFLINE") where ayrinti(mesaj, "neden") == "SAAT_OTURUYOR": return .saatOturuyor\n', ""),
    # 578: P14 (S-P14-2a) genel satırın önüne `GOSTERGE_YOK` dalını ekledi — çapa tazelendi, mutant aynı sırayı bozar.
    ("T5f genel OFFLINE önce", SRV,
     '        case (409, "MARKET_OFFLINE") where ayrinti(mesaj, "neden") == "SAAT_OTURUYOR": return .saatOturuyor\n'
     '        case (409, "MARKET_OFFLINE") where ayrinti(mesaj, "neden") == "FUNDING_BEKLIYOR": return .fundingBekliyor\n'
     '        // P14 (S-P14-2a): START anında günlük kapanışlar yetmedi — canlı fiyat VAR, gösterge yok (pilot :560).\n'
     '        case (409, "MARKET_OFFLINE") where ayrinti(mesaj, "neden") == "GOSTERGE_YOK": return .gostergeYok\n'
     '        case (409, "MARKET_OFFLINE"): return .fiyatYok\n',
     '        case (409, "MARKET_OFFLINE"): return .fiyatYok\n'
     '        case (409, "MARKET_OFFLINE") where ayrinti(mesaj, "neden") == "SAAT_OTURUYOR": return .saatOturuyor\n'
     '        case (409, "MARKET_OFFLINE") where ayrinti(mesaj, "neden") == "FUNDING_BEKLIYOR": return .fundingBekliyor\n'
     '        case (409, "MARKET_OFFLINE") where ayrinti(mesaj, "neden") == "GOSTERGE_YOK": return .gostergeYok\n'),
    ("T5g saat beklemesi süresiz", KAL, "try? await Task.sleep(for: .seconds(SKP08Saf.saatOturmaSn))\n            saatOturuyor = false",
     "try? await Task.sleep(for: .seconds(SKP08Saf.saatOturmaSn))"),
    ("T5h CLOSE meşgul değil", PAR, "                                   yukleniyor: mesgul, bas: kapat)", "                                   bas: kapat)"),
    ("T5i kaydırıcı OFFLINE açık", PAR, "adim: kaldiracAraligi.adim, acik: !kilitli && canliVar,", "adim: kaldiracAraligi.adim, acik: true,"),
    # ── T6 ritim ──
    ("K1a sayaç sabit saniyelik (554)", PAR, "SKSayacTakvimi(CountdownSchedule(deadline: Date(timeIntervalSince1970: g.funding.sonrakiMs / 1_000))) { an in",
     "SKSayacTakvimi(CountdownSchedule(deadline: nil)) { an in"),
    ("K1b tazeleme animasyonlu (554)", KAL, "            .transaction { t in t.animation = nil }\n", ""),
    ("T6a tazeleme arka planda", KAL, "TazelemeAnahtari(tur: tur.id, etkin: gorunur && onde && baglam.okumaHatasi == nil)",
     "TazelemeAnahtari(tur: tur.id, etkin: true)"),
    ("T6b kaydırıcı sınırsız", KAL, "let bekle = deneme == 0 ? SKP08Saf.kaydiriciOnizlemeSn : max(",
     "let bekle = deneme == 0 ? 0.01 : max("),
    ("T6c ertelemesiz", KAL, "        try? await Task.sleep(for: Self.onizlemeErtelemesi)\n", ""),
    ("T6d öne dönüşte okunmaz", KAL, "            // §3 ders 5: arka plandan dönünce yeniden okunur (K/Z · mesafe · funding).\n            baglam.yenidenSor()\n",
     "            // §3 ders 5: arka plandan dönünce yeniden okunur (K/Z · mesafe · funding).\n"),
    ("T6e envanter satırı yok", ENV, "SK/Train/Kalip/SKKalipTasfiye.swift\t2\t", "SK/Train/Kalip/SKKalipTasfiye.swift\t1\t"),
    ("T6f aynı değer yeniden", KAL, "if let l = kaldiracTaslak, l != sorulan {", "if let l = kaldiracTaslak {"),
    # ── T7 grafik ──
    ("T7a P08 spot grafik", KAL, "kaynak: .perpMark(canli: g?.markFiyat))", "kaynak: .spot)"),
    ("T7b varsayılan perp", GRF, "    var kaynak: Kaynak = .spot\n", "    var kaynak: Kaynak = .perpMark(canli: nil)\n"),
    ("T7c perp spot tiki alır", GRF, "guard !kaynak.perp, gorunur, yukluAnahtar == anahtar,", "guard gorunur, yukluAnahtar == anahtar,"),
    ("T7d perp spot uçtan", GRF, "? try await SKPiyasaServisi.ortak.markKlines(sembol: sembol, aralik: aralik, limit: mumSayisi)",
     "? try await SKPiyasaServisi.ortak.klines(sembol: sembol, aralik: aralik, limit: mumSayisi)"),
    ("T7e perp spot son noktaya", GRF, "if !kaynak.perp { SKGrafikSonNokta.ortak.yaz(sembol, fiyat: fiyat, an: simdi) }",
     "SKGrafikSonNokta.ortak.yaz(sembol, fiyat: fiyat, an: simdi)"),
    ("T7f mark ucu yolu", PYS, 'Endpoint(path: "/market/mark-klines", method: .GET', 'Endpoint(path: "/market/klines", method: .GET'),
    ("T7g LIQ düz", KAL, 'stil: .kesik, baslik: liq))', 'stil: .duz, baslik: liq))'),
    # ── T8 sözlük ──
    ("T8a EN farklı", EN, '"sk.train.p08.kapat" = "CLOSE POSITION";', '"sk.train.p08.kapat" = "CLOSE";'),
    ("T8b TR eksik", TR, '"sk.train.p08.tasfiyeye" = "LİKİDASYONA";\n', ""),
    ("T8d ayna anahtarı ikinci kez", EN, '"sk.train.p08.yok" = "NONE";\n', '"sk.train.p08.yok" = "NONE";\n"sk.train.p08.red" = "x";\n'),
    ("T8e ayna anahtarı yok", EN, '"sk.train.tasfiye.uyari" = "Liquidation is under one hourly range away.";\n', ""),
    ("T8c Onay notu yok", TR, "TR Onay 208 ✅", "TR onay ✅"),
    # ── T9 rozet ──
    ("T9a rozet bildirilmez", KAL, ".preference(key: SKKalipCanliDurumu.self,\n                    value: SKP08Saf.canli(pozisyon: pozisyon,",
     ".preference(key: SKKalipCanliDurumu.self,\n                    value: Optional<SKBeslemeDurumu>.none ?? SKP08Saf.canli(pozisyon: pozisyon,"),
    # KARAR 97 Ek 1 · X252
    ("X252a rozet şeritten ayrı önizleme", KAL, "eslesen: SKTasfiyeKurulumu(baglam.ders.sabitler).flatMap { eslesenOnizleme($0) },",
     "eslesen: onizleme,"),
    ("X252e pozisyonda okuma düşüşü yutulur", PAR, "g.canliVar && !okumaDustu ? .canli", "g.canliVar ? .canli"),
    ("X252f şerit okuma düşüşünde canlı renk", KAL, "$0.canliVar && baglam.okumaHatasi == nil ? $0.sonIslem : nil", "$0.canliVar ? $0.sonIslem : nil"),
    ("X252b okuma hatası yutulur", KAL, "onizlemeOkunamadi: onizlemeHatasi != nil, istenebilir:", "onizlemeOkunamadi: false, istenebilir:"),
    # ── iniş d1 ──
    ("D1a rozet önizlemeden canlı", PAR, "        if eslesen?.canli != nil { return .sonIslem }\n",
     "        if eslesen?.canli != nil { return .canli }\n"),
    ("X252c çevrimdışı bağlanıyor sayılır", PAR, "        if eslesen != nil || onizlemeOkunamadi || !istenebilir { return .cevrimdisi }\n",
     "        if eslesen != nil || !istenebilir { return .cevrimdisi }\n"),
    ("X252d perp canlısız önizleme bağlanıyor", PAR, "        if eslesen != nil || onizlemeOkunamadi || !istenebilir { return .cevrimdisi }\n",
     "        if onizlemeOkunamadi || !istenebilir { return .cevrimdisi }\n"),
    ("D1b şerit eşleşmeyen önizleme", KAL, "let son = g == nil ? eslesen?.canli?.sonIslem : canliSon", "let son = g == nil ? onizleme?.canli?.sonIslem : canliSon"),
    ("D1c anlık görüntü canlı renkte", KAL, "foregroundStyle(canliSon == nil ? Color.rdlSoluk : Color.rdlVeri)", "foregroundStyle(son == nil ? Color.rdlSoluk : Color.rdlVeri)"),
    ("Z1a çözülemeyen durumda kutu", KAL, "(535a H).\n                    SKKalipIskeleti()\n", "(535a H).\n                    kutu(k, karar: karar)\n"),
    ("Z3a OFFLINE genel metin", KAL, "let karar = kararHatasi.map { (metin: Self.hataMetni($0), renk: Self.hataRengi($0)) }",
     "let karar = kararHatasi.map { (metin: $0.metin, renk: Self.hataRengi($0)) }"),
    ("K1c CLOSE cevabı tuşun altında (554)", PAR, "                notSatiri\n                if let karar {\n                    SKYuzeyDurumu(metin: karar.metin, renk: karar.renk)\n                }\n",
     "                notSatiri\n"),
    ("Z3b OFFLINE'da CLOSE açık", PAR, "renk: .rdlMetin, acik: !kilitli && canliVar,", "renk: .rdlMetin, acik: !kilitli,"),
    ("Z4a LONG literal", PAR, 'case .long: return AppLocale.t("sk.terminal.long", value: "LONG")', 'case .long: return "LONG"'),
    ("Z5a mesafe aritmetiği", PAR, "Text(verbatim: m.map { SKP08Sunum.yuzde($0.yuzde, dil: dil) } ?? \"—\")",
     "Text(verbatim: m.map { SKP08Sunum.yuzde($0.yuzde * 2, dil: dil) } ?? \"—\")"),
    ("Z5b ATR aritmetiği", PAR, "SKTasfiyeGostergesi(mesafeAtr: m?.atr, bant:", "SKTasfiyeGostergesi(mesafeAtr: m.map { $0.atr ?? 0 + 1 }, bant:"),
    # ── D saf + DTO ──
    ("D1 gösterge kırpmaz", PAR, "return Swift.max(0.02, Swift.min(1, mesafe / olcek))", "return mesafe / olcek"),
    ("D2 kapı sırası", PAR, "        if saatOturuyor { return .saatOturuyor }\n        if o.bakiyeYeter != true { return .yetersiz }\n",
     "        if o.bakiyeYeter != true { return .yetersiz }\n        if saatOturuyor { return .saatOturuyor }\n"),
    ("D3 funding anı eşitlikte", PAR, "simdiMs.isFinite, simdiMs >= g.funding.sonrakiMs { return .fundingBekliyor }",
     "simdiMs.isFinite, simdiMs > g.funding.sonrakiMs { return .fundingBekliyor }"),
    ("D4 tasfiye önceliği", PAR, "        if g.tasfiyeBekliyor == true { return .tasfiyeEdiliyor }\n", ""),
    ("D5 bayat not", PAR, "guard let o, let taslak, o.istenen == taslak else { return nil }", "guard let o, taslak != nil else { return nil }"),
    ("D6 kaldıraç kırpmaz", PAR, "return min + Swift.min(n, (max - min) / adim) * adim", "return Swift.min(max, min + n * adim)"),
    ("D7 yarım canlı", MOD, "markFiyat != nil && sonIslem != nil && mesafe != nil && uyari != nil", "markFiyat != nil"),
    ("D8 bozuk satır yutulur", MOD, "            guard let s = SKTrainTasfiyeFundingSatiri(x) else { return nil }\n            satirlar.append(s)",
     "            if let s = SKTrainTasfiyeFundingSatiri(x) { satirlar.append(s) }"),
    ("D9 kesirli kaldıraç", MOD, "        func tam(_ x: SKHamJSON) -> Int? { x.sayi.flatMap { Int(exactly: $0) } }\n        func mantik(_ x: SKHamJSON) -> Bool? {\n            if case .mantik(let b) = x { return b }\n            return nil\n        }\n        let f = h[\"funding\"]",
     "        func tam(_ x: SKHamJSON) -> Int? { x.sayi.map { Int($0) } }\n        func mantik(_ x: SKHamJSON) -> Bool? {\n            if case .mantik(let b) = x { return b }\n            return nil\n        }\n        let f = h[\"funding\"]"),
    ("D10 kalıp denetlenmez", MOD, 'guard case .metin("tasfiye") = h["kalip"], case .metin(let dal) = h["dal"] else { return nil }',
     'guard case .metin(let dal) = h["dal"] else { return nil }'),
    ("D11 RED kısıldıyı ezmez", PAR, "        if o.red == true { return .reddedildi }\n        if o.kisildi { return .kisildi(o.kaldirac) }\n",
     "        if o.kisildi { return .kisildi(o.kaldirac) }\n        if o.red == true { return .reddedildi }\n"),
    ("D12 RED kapısı yok", PAR, "        if o.red == true { return .reddedildi }\n        if saatOturuyor { return .saatOturuyor }\n",
     "        if saatOturuyor { return .saatOturuyor }\n"),
    ("D13 seçim eşleşmesi yön", PAR, "o.secim.yon == yon && o.secim.kaldirac == kaldirac", "o.secim.kaldirac == kaldirac"),
    # ── T10 bağ ──
    ("T10a görünür alan eksik", MOD, "    let esikAtr: EsikAtr\n", ""),
    ("T10b görünür fazla alan", MOD, "    let ucretP1x: Int?\n    /// Mark", "    let ucretP1x: Int?\n    let ucretTeminatYuzde: Double?\n    /// Mark"),
    ("T10c açılış alanı adı", MOD, "        let bakiyeYeter: Bool?\n", "        let bakiyeYetiyor: Bool?\n"),
    ("T10d kaldıraç alanı adı", MOD, "        let ekTeminatP1x: Int\n", "        let bakiyedenP1x: Int\n"),
    ("T10e funding satırı eksik", MOD, "    let kaynak: String\n\n    init?(_ h: SKHamJSON) {\n        guard let a = h[\"anMs\"]", "\n    init?(_ h: SKHamJSON) {\n        guard let a = h[\"anMs\"]"),
    ("T10f kart bitis yok", MOD, "    let bitis: String?\n", ""),
    ("T10g kart bitis sonra", "CryptoHighway/SK/Train/SKDersKarti.swift",
     "        if let b = kart.bitis {\n            return b == \"pozisyon\"\n                ? AppLocale.t(\"sk.train.kart.bitis.pozisyon\", value: \"ENDS WHEN YOU CLOSE AFTER A LEVERAGE CHANGE\") : nil\n        }\n",
     ""),
    # ── T11 · ⓘ ikinci katman (I-P08c) ──
    ("T11a YENİ POZİSYON ⓘ yok", PAR, "                SKBilgiDugmesi(kimlik: SKP08Sunum.bilgiKimligi, canli: bilgiCanli,\n"
     "                               canliBasligi: bilgiCanli.isEmpty ? nil : SKP08Sunum.simdiAcarsan)\n", ""),
    ("T11b pozisyon başlığı ⓘ yok", PAR, "                    SKBilgiDugmesi(kimlik: SKP08Sunum.bilgiKimligi, canli: bilgiCanli)\n", ""),
    ("T11c «IF YOU OPEN NOW» boşken de", PAR, "canliBasligi: bilgiCanli.isEmpty ? nil : SKP08Sunum.simdiAcarsan)",
     "canliBasligi: SKP08Sunum.simdiAcarsan)"),
    ("T11d canlısız uydurma satır", PAR, "        guard o.canli != nil, let f = o.tasfiyeFiyati, simdiAcarsan != nil else { return [] }\n",
     "        let f = o.tasfiyeFiyati ?? 0\n"),
    ("T11n başlık anahtarı kapısız (K-A)", PAR, "        guard o.canli != nil, let f = o.tasfiyeFiyati, simdiAcarsan != nil else { return [] }\n",
     "        guard o.canli != nil, let f = o.tasfiyeFiyati else { return [] }\n"),
    ("T11e istemci açılış ücreti/teminat oranı", PAR,
     "                                  deger: ucret(p1x: fo, dil: dil)))\n",
     "                                  deger: ucret(p1x: fo, dil: dil) + \" · \" + yuzde(Double(fo) / o.secim.teminat, dil: dil)))\n"),
    ("T11f istemci «1/L - m» sonucu", PAR, "        return SKCanliDeger(etiket: etiket, deger: d)\n",
     "        return SKCanliDeger(etiket: etiket, deger: d + oran(1 / Double(l) - mmr, dil: dil))\n"),
    ("T11g gömülü MMR", KAL, 'mmr = sabitler["MMR"]?.deger.sayi.flatMap { $0 > 0 && $0 < 1 ? $0 : nil }', "mmr = 0.004"),
    ("T11h 1x LONG'da formül (çizgi yok)", PAR, 'guard let mmr, liq > 0, let etiket = katalogda("sk.train.p08.seninki") else { return nil }',
     'guard let mmr, let etiket = katalogda("sk.train.p08.seninki") else { return nil }'),
    ("T11o SENİNKİ EN varsayılanıyla (K-A)", PAR, 'guard let mmr, liq > 0, let etiket = katalogda("sk.train.p08.seninki") else { return nil }',
     'guard let mmr, liq > 0 else { return nil }\n        let etiket = AppLocale.t("sk.train.p08.seninki", value: "YOURS")'),
    ("T11p katalogda EN'i geçirir", PAR, "        return v == anahtar || v.isEmpty ? nil : v\n", "        return v\n"),
    ("T11q pozisyon OFFLINE'da LIVE VALUES (Z3)", PAR, "        guard canliVar else { return [] }\n", ""),
    ("T11r sıra pilot değil (Z1)", PAR,
     "        // İniş d1 Z1: pilot `sheetHTML` :309-312 sırası — önce SENİNKİ, sonra ücret formülü.\n",
     "        if let fo = o.acilisUcretiP1x { s.append(SKCanliDeger(etiket: ucretEtiketi, deger: ucretFormulu(buyuklukP1x: o.buyuklukP1x, fee: fee, ucretP1x: fo, dil: dil))) }\n"),
    ("T11s iki ⓘ VO'da aynı (Z2)", "CryptoHighway/SK/Bilgi/SKBilgiDugmesi.swift",
     "canliBasligi.map { AppLocale.t($0.anahtar, value: $0.ingilizce) }", "Optional<String>.none"),
    ("T11i kutu satırları bayat önizlemeden", KAL, "bilgiCanli: o.map { SKP08Sunum.ikinciKatman(acilis: $0,",
     "bilgiCanli: onizleme.map { SKP08Sunum.ikinciKatman(acilis: $0,"),
    ("T11j ⓘ ders sayfası değil", PAR, 'static let bilgiKimligi = "train.ders.p08"', 'static let bilgiKimligi = "terminal.margin"'),
    ("T11k sayfa başlığı istekten değil", "CryptoHighway/SK/Bilgi/SKBilgiSayfasi.swift",
     'bolumBasligi(canliBasligi?.ingilizce ?? "LIVE VALUES", canliBasligi?.anahtar ?? "sk.bilgi.canli")',
     'bolumBasligi("LIVE VALUES", "sk.bilgi.canli")'),
    # T11l eski hâli («anahtar iOS'ta doğar»: `seninki`yi TR'ye ekliyordu) bayatladı — anahtar S-P08 ile Server aynasına
    # girdi, iOS'ta da var; ekleme ilk satırı değiştirmediği için nöbet yeşil kalıyordu (102/103, orkestra KARAR 11-06).
    # Aynı kural (K-A: iOS baytı = Server aynası) şimdi gerçek kaymayı yakalar: TR baytı aynadan ayrılır.
    ("T11l TR baytı Server aynasından ayrışır (K-A)", TR, '"sk.train.p08.seninki" = "SENİNKİ";\n',
     '"sk.train.p08.seninki" = "SENİN";\n'),
    ("T11m formül işareti yerinde hesap", PAR, '        let i = yon == .long ? "-" : "+"\n', '        let i = yon == .long ? "-" : "+"\n        let _ = giris * (1 - 1 / Double(l))\n'),
    # ── T12 kaydırıcı dikey kaydırmayı yutmaz (P10 KUYRUK K1) ──
    ("T12a pan dikeyde de başlar", PAR, "return SKP08Saf.yatayBaskin(dx: Double(h.x), dy: Double(h.y))", "return true"),
    ("T12b yatay baskın hep doğru", PAR, "        return abs(dx) > abs(dy)\n", "        return true\n"),
    ("T12c başlama kapısı bağlı değil", PAR, "        pan.delegate = context.coordinator\n", ""),
    ("T12d SwiftUI sürükleme geri gelir", PAR, ".overlay(SKYatayHareketYakalayici(",
     ".simultaneousGesture(DragGesture().onChanged { _ in }).overlay(SKYatayHareketYakalayici("),
    ("T12e dokunuş yolu yok", PAR,
     "        v.addGestureRecognizer(UITapGestureRecognizer(target: context.coordinator, action: #selector(Koordinator.tap(_:))))\n", ""),
    ("T12f dokunuş karar vermez", PAR, "                    degisiyor(l)\n                    birakildi(l)\n                }))",
     "                    degisiyor(l)\n                }))"),
    # ── K19 VoiceOver adı/değeri çağırandan ──
    ("T12g bileşen kendi adını söyler", PAR, ".accessibilityLabel(Text(verbatim: erisimEtiketi))",
     '.accessibilityLabel(Text(verbatim: AppLocale.t("sk.train.p08.kaldirac", value: "LEVERAGE")))'),
    ("T12h bileşen kendi değerini biçimler", PAR, ".accessibilityValue(Text(verbatim: erisimDegeri))",
     ".accessibilityValue(Text(verbatim: SKP08Sunum.kaldirac(deger, dil: AppLocale.paraDili)))"),
    ("T12i P08 pozisyon değeri taslağı izlemez", PAR,
     "erisimDegeri: SKP08Sunum.kaldirac(kaldiracTaslak ?? g.kaldirac, dil: AppLocale.paraDili),",
     "erisimDegeri: SKP08Sunum.kaldirac(g.kaldirac, dil: AppLocale.paraDili),"),
]


def kos(td: Path) -> int:
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True,
                          env={**os.environ, "SK_TRAIN_KOK": str(td)}).returncode


def main() -> int:
    kotu = 0
    with tempfile.TemporaryDirectory() as t:
        td = Path(t)
        kopya(td)
        for rel in EKLER:
            (td / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(KOK / rel, td / rel)
        r = kos(td)
        print(f"{'✅' if r == 0 else '🔴'} kontrol (bozulmamış kopya) → çıkış {r}")
        kotu += r != 0
        for ad, dosya, eski, yeni in MUTANTLAR:
            p = td / dosya
            asil = p.read_text(encoding="utf-8")
            if asil.count(eski) != 1:
                print(f"🔴 {ad}: ÇAPA {asil.count(eski)} (1 olmalı)")
                kotu += 1
                continue
            try:
                p.write_text(asil.replace(eski, yeni, 1), encoding="utf-8")
                r = kos(td)
            finally:
                p.write_text(asil, encoding="utf-8")
            print(f"{'✅' if r == 1 else '🔴'} {ad} → çıkış {r}")
            kotu += r != 1
    print(f"{'✅' if kotu == 0 else '🔴'} MUTASYON {len(MUTANTLAR) + 1 - kotu}/{len(MUTANTLAR) + 1}")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(main())
