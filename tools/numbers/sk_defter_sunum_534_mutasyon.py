#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — `sk_defter_sunum_534_guard` (DAVRANIŞ) gerçekten görüyor mu (Blok 534-d6 T/K)

İniş denetimlerinin karşı-örnekleri — 534-d4 A1–A16 (`DENETIM-INIS-534-d4-2026-10-29.md` §2) ve 534-d5 B1–B28
(`DENETIM-INIS-534-d5-2026-10-29.md` §2) — SAF SUNUM KATMANINA ve View kapısına uyarlanır; her biri YALNIZ davranış
nöbetiyle (swiftc fikstür + K kapısı) ölmek zorundadır (`sk_train_guard` burada koşmaz: alt dize nöbeti olmadan da
anlam kanıtlanıyor mu?). Saf katman dışındaki sınıflar (A3 oynatıcı sabiti · A4/A5 geri sayım · A12 karne birimi ·
B13 oynatıcı süresi) `sk_train_mutasyon`dadır (orada iki nöbet birlikte koşar) — burada ADIYLA anılır, sayılmaz.

B14 (tablo + kod birlikte: fikstür beklentisi + Swift aynı anda değişir) tasarım sınırıdır: davranış nöbeti tek başına
göremez (NOT); `sk_train_mutasyon`da ROL tablosu yakalar. Burada koşulur ve «kaçtı (beklenen)» diye yazılır.
Blok 534-d7: fikstüre üçüncü P02 turu (`p02-net-ayrik-en`, F) girdiğinden B14'ün iki satırlık fikstür değişikliği artık
o turu kapsamıyor → B14 ÖLÜR («öldü (beklenmiyordu)»); NOT etiketi tasarım sınırını anlatmak için kalır.
Blok 534-d8: denetçinin d7 kaçanları Y1 Y2 Y3 Y4 Y5 Y9 Y16 (+ kendi Y1b Y1c Y2b Y4b) — dize-duyarlı `yorumsuz`, satır başı +
tam bir bulunuş `blok`, dolum/funding KANON, çağıran tam satır çapası; hepsi davranış nöbetiyle ölür.
Blok 534-d7 K1: View gövdesi nöbetteki KANON metnine çivili (V1–V11 · K1 ölür); bilerek değişiklik KANON'u da
günceller (tablo + kod birlikte = NOT sınıfı; nöbet dosyası kopyalanmadığından burada koşulamaz, adıyla anılır).

Kaynak ağacın GEÇİCİ kopyası (`sk_train_mutasyon.kopya`) bozulur, nöbet `SK_TRAIN_KOK=<kopya>` ile koşar. Depoya YAZILMAZ.
(Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.)
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from sk_train_mutasyon import D, DS, TD, kopya  # noqa: E402

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/sk_defter_sunum_534_guard.py"
FIK = "tools/numbers/sk_defter_sunum_534_fikstur.json"
OYN = "CryptoHighway/SK/Train/SKDersOynatici.swift"
YENI = "CryptoHighway/SK/Train/SKDefterSuzgec.swift"  # Y9: mutantın yarattığı yeni dosya (sonra silinir)
sys.path.insert(0, str(KOK / "tools/numbers"))
import sk_defter_sunum_534_guard as G  # noqa: E402  (Y1 yemi: KANON metni)

KANON_SKDEFTER = G.KANON["struct SKDefter: View"].strip()

P01ATR = '"ATR $" + SKSayi.sayi(atr, hane: 0, dil: dil), rol: .veri, sayisal: true),\n            SKDefterParca(metin: soz.t("sk.train.p01.sure"'
P02ATR = '"ATR $" + SKSayi.sayi(atr, hane: 0, dil: dil), rol: .veri, sayisal: true),\n            ], sag: [\n                SKDefterParca(metin: neden'
KACAN_CAGRI = "        satirlar += p05KacirmaSatirlari(g.sonuc, kararSuresiMs: kararSuresiMs, kacirma: rozet.kacirma, sozluk: soz)\n"

# (ad, dosya, eski, yeni, beklenen) — beklenen: "olur" (ölmeli) · "NOT" (tasarım sınırı, kaçması beklenir).
MUTANTLAR = [
    # ─── 534-d5 B sınıfı (sekiz tek taraflı kaçan + B7/B13/B15/B16/B23/B25/B27/B28) ───
    ("B1-yeni-bilesen-ad", D,
     ("            ForEach(Array(tur.dolumlar.enumerated()), id: \\.offset) { _, d in", "/// Dolum: `BUY"),
     ("            if let ek = SKKacirmaEkSatiri(sonuc: tur.sonuc) {\n                ek\n            }\n"
      "            ForEach(Array(tur.dolumlar.enumerated()), id: \\.offset) { _, d in",
      'private struct SKKacirmaEkSatiri: View {\n    let metin: String\n\n    init?(sonuc: [String: SKHamJSON]?) {\n'
      '        guard let s = sonuc, s["ders"]?.metinDegeri == "P02" else { return nil }\n'
      '        metin = AppLocale.t("sk.train.p05.sebep.back", value: "back at start")\n    }\n\n'
      '    var body: some View {\n        Text(verbatim: metin)\n            .rdlYazi(.etiket)\n            .foregroundStyle(Color.rdlAmber)\n    }\n}\n\n'
      '/// Dolum: `BUY'), "olur"),
    ("B2-skp-ad-failable-degil", D,
     ("            ForEach(Array(tur.dolumlar.enumerated()), id: \\.offset) { _, d in", "/// Dolum: `BUY"),
     ("            SKP05EkSatiri(sonuc: tur.sonuc)\n            ForEach(Array(tur.dolumlar.enumerated()), id: \\.offset) { _, d in",
      'private struct SKP05EkSatiri: View {\n    let s: [String: SKHamJSON]?\n\n    init(sonuc: [String: SKHamJSON]?) {\n        s = sonuc\n    }\n\n'
      '    var body: some View {\n        Text(verbatim: AppLocale.t("sk.train.p05.sebep.back", value: "back at start"))\n'
      '            .rdlYazi(.etiket)\n            .foregroundStyle(Color.rdlAmber)\n    }\n}\n\n/// Dolum: `BUY'), "olur"),
    ("B3-parantezli-okuma", DS, 'let pastATR = s["pastATR"]?.sayi', 'let pastATR = (s["stopATR"])?.sayi', "olur"),
    ("B4-flatmap-okuma", DS, 'let stopATR = s["stopATR"]?.sayi', 'let stopATR = s["pastATR"].flatMap { $0.sayi }', "olur"),
    ("B5-ad-takasi", DS, 'let stopATR = s["stopATR"]?.sayi,\n              let pastATR = s["pastATR"]?.sayi,',
     'let pastATR = s["stopATR"]?.sayi,\n              let stopATR = s["pastATR"]?.sayi,', "olur"),
    ("B6-sksayi-kullanilmaz-p02", DS,
     "SKDefterParca(metin: Self.yuzde(SKSayi.sayi(riskYuzde, hane: 1, dil: dil), dil: dil), rol: .govde",
     'SKDefterParca(metin: { let _ = SKSayi.sayi(riskYuzde, hane: 1, dil: dil); return Self.yuzde(String(format: "%.2f", riskYuzde), dil: dil) }(), rol: .govde', "olur"),
    ("B7-sure-skm3-kullanilmaz-p01", DS, '(sureS.map(SKM3Bicim.gecen) ?? "—")',
     '(sureS.map { let _ = SKM3Bicim.gecen($0); return String(Int($0)) + "s" } ?? "—")', "olur"),
    ("B8-rozet-kalip-dali", DS,
     '        if ders == "P01", g.durum == .kapandi, let res = g.sonuc?["res"]?.metinDegeri, res == "TP" || res == "SL" {',
     '        if g.kalip == .sinyalSeferi, g.durum == .kapandi {\n'
     '            return (rozet(soz.t("sk.train.p05.kararYok", "NO DECISION"), .soluk), nil)\n        }\n'
     '        if ders == "P01", g.durum == .kapandi, let res = g.sonuc?["res"]?.metinDegeri, res == "TP" || res == "SL" {', "olur"),
    ("B9-kacirma-kapisi-genis", DS, 's["mode"]?.metinDegeri == "missed" else { return [] }',
     '(s["mode"]?.metinDegeri == "missed" || s["mode"]?.metinDegeri == "pass") else { return [] }', "olur"),
    # B14: kod + fikstürün HER P02 satırı (TR «ATR $33», EN «ATR $7») birlikte → davranış nöbeti tek başına göremez (NOT).
    ("B14-tablo-kod-birlikte-p02-atr-amber", (DS, FIK, FIK),
     (P02ATR, '{"m": "ATR $33", "r": "veri", "n": true}', '{"m": "ATR $7", "r": "veri", "n": true}'),
     (P02ATR.replace("rol: .veri", "rol: .amber"), '{"m": "ATR $33", "r": "amber", "n": true}', '{"m": "ATR $7", "r": "amber", "n": true}'), "NOT"),
    ("B15-rozet-p01-renk-degiskene", DS, 'seviyeRolu(cikis: res) ?? .zarar), nil)',
     '{ let tp: SKDefterRol = res == "TP" ? .zarar : .amber; return tp }()), nil)', "olur"),
    ("B16-p05-atr-renk-degiskene", DS, '"ATR $" + SKSayi.sayi(atr, hane: atr >= 100 ? 0 : 2, dil: dil), rol: .veri',
     '"ATR $" + SKSayi.sayi(atr, hane: atr >= 100 ? 0 : 2, dil: dil), rol: { let veri: SKDefterRol = .amber; return veri }()', "olur"),
    ("B23-p01-atr-fiyat", DS, P01ATR, P01ATR.replace("SKSayi.sayi(atr, hane: 0, dil: dil)", "SKSayi.fiyatSayisi(atr, dil: dil)"), "olur"),
    ("B25-baslik-net-govde", DS, "rol: yonRolu(usd), sayisal: true))", "rol: .govde, sayisal: true))", "olur"),
    ("B27-tur-suresi-gecis", DS, "satirlar += p05Satirlari(g.sonuc, turSuresiMs: turSuresiMs, sozluk: soz)",
     "satirlar += p05Satirlari(g.sonuc, turSuresiMs: turSuresiMs ?? kararSuresiMs, sozluk: soz)", "olur"),
    ("B28-kacirma-rozeti-basliga", DS, (KACAN_CAGRI, "        sag.append(rozet)\n"),
     (KACAN_CAGRI.replace("kacirma: rozet.kacirma", "kacirma: nil"),
      "        sag.append(rozet)\n        if g.durum == .kacirildiHata || g.durum == .kacirildiGecerli {\n"
      "            sag.append(SKDefterParca(metin: soz.t(g.durum.metinAnahtari.0, g.durum.metinAnahtari.1), rol: .soluk, bicim: .rozet))\n        }\n"), "olur"),
    # ─── 534-d4 A sınıfı (saf katmanda olanlar; A3 · A4 · A5 · A12 `sk_train_mutasyon`da) ───
    ("A1-kacirma-ders", DS, 'guard let s = sonuc, s["ders"]?.metinDegeri == "P05", s["mode"]?.metinDegeri == "missed"',
     'guard let s = sonuc, s["ders"]?.metinDegeri == "P02", s["mode"]?.metinDegeri == "missed"', "olur"),
    ("A2-neden-ham-takas", DS, "enum Neden: String { case target, stop, time, back, expired }",
     'enum Neden: String { case target, stop, time, back = "expired", expired = "back" }', "olur"),
    ("A6-p02-risk-renk", DS, "SKDefterParca(metin: Self.yuzde(SKSayi.sayi(riskYuzde, hane: 1, dil: dil), dil: dil), rol: .govde",
     "SKDefterParca(metin: Self.yuzde(SKSayi.sayi(riskYuzde, hane: 1, dil: dil), dil: dil), rol: .amber", "olur"),
    ("A7-p02-atr-hane", DS, P02ATR, P02ATR.replace("hane: 0", "hane: 2"), "olur"),
    ("A8-pct-pastATR-bosluk", DS, 's["pct"]?.sayi.map', 's[ "pastATR" ]?.sayi.map', "olur"),
    ("A9-basabas-demet", DS, 'basaBasMetni((bd, bp, s["basaBas"]?["x"].sayi), dil: dil)', 'basaBasMetni((bp, bd, s["basaBas"]?["x"].sayi), dil: dil)', "olur"),
    ("A10-neden-aile", DS, ".sutunlar(sol: [], sag: [SKDefterParca(metin: metin, rol: .etiket)])",
     ".sutunlar(sol: [], sag: [SKDefterParca(metin: metin, rol: .soluk)])", "olur"),
    ("A11-back-kucuk", DS, 'case .back: return soz.buyukHarf(soz.t("sk.train.p05.sebep.back", "back at start"))',
     'case .back: return soz.t("sk.train.p05.sebep.back", "back at start")', "olur"),
    ("A13-defter-ust-takas", D, "SKDefterSunum.tur(SKDefterTurGirdisi(tur, grafikAraligi: grafikAraligi), turSuresiMs: turSuresiMs, kararSuresiMs: kararSuresiMs,",
     "SKDefterSunum.tur(SKDefterTurGirdisi(tur, grafikAraligi: grafikAraligi), turSuresiMs: kararSuresiMs, kararSuresiMs: turSuresiMs,", "olur"),
    ("A14-kacirma-mod-genis", DS, 's["mode"]?.metinDegeri == "missed" else { return [] }', 's["mode"]?.metinDegeri != "enter" else { return [] }', "olur"),
    ("A15-p01-sure-carpan", DS, '(sureS.map(SKM3Bicim.gecen) ?? "—")', '(sureS.map { SKM3Bicim.gecen($0 * 60) } ?? "—")', "olur"),
    ("A16-dir-th", DS, 'let atr = s["atr"]?.sayi, let dir = s["dir"]?.sayi else { return [] }',
     'let atr = s["atr"]?.sayi, let dir = s["th"]?.sayi else { return [] }', "olur"),
    # ─── saf katman kendi sınıfı: rol → renk tablosu (K), sözlük, C1′ ───
    ("K-rol-renk-tablosu-takas", "CryptoHighway/SK/Train/SKTrainRolGorunumu.swift", "        case .veri: return .rdlVeri\n        case .zarar: return .rdlZarar",
     "        case .veri: return .rdlZarar\n        case .zarar: return .rdlVeri", "olur"),
    ("K-view-kendi-rengi", D, "SKKotasyonSatiri(etiket: etiket, deger: deger, degerRengi: rol.renk)",
     "SKKotasyonSatiri(etiket: etiket, deger: deger, degerRengi: deger.hasPrefix(\"-\") ? Color.rdlZarar : rol.renk)", "olur"),
    ("K-sozluk-buyuk-harf-kod", D, "buyukHarf: { $0.buyukHarf(.dil) })", "buyukHarf: { $0.buyukHarf(.kod) })", "olur"),
    ("C1p-dirsiz-satir-duser", DS, "return sol.isEmpty && sag.isEmpty ? [] : [.sutunlar(sol: sol, sag: sag)]",
     "return sol.count < 2 ? [] : [.sutunlar(sol: sol, sag: sag)]", "olur"),
    ("T-sifir-net-kirmizi", DS, "dolar(net)) >= 0 ? rozet(", "dolar(net)) > 0 ? rozet(", "olur"),  # X198: yön basılan net'ten
    ("T-p01-acik-kilitli-dusuk", DS, 'if g.karar["ders"]?.metinDegeri == "P01", g.durum == .acik {',
     'if g.karar["ders"]?.metinDegeri == "P01", g.durum == .bekliyor {', "olur"),
    # ─── Blok 534-d7 K1: denetçinin d6 View karşı-örnekleri (`DENETIM-INIS-534-d6` §2; hepsi tek taraflı Swift) ───
    ("V1-dropFirst", D, "sozluk: .uygulama)\n", "sozluk: .uygulama).dropFirst()\n", "olur"),
    ("V2-parca-lowercased", D, "let yazi = Text(verbatim: parca.metin)", "let yazi = Text(verbatim: parca.metin.lowercased())", "olur"),
    ("V3-zarar-suzer", D, "ForEach(Array(sol.enumerated()), id: \\.offset) { _, p in SKDefterParcaGorunumu(parca: p, sarar: sarar) }",
     "ForEach(Array(sol.enumerated()), id: \\.offset) { _, p in if p.rol != .zarar { SKDefterParcaGorunumu(parca: p, sarar: sarar) } }", "olur"),
    ("V4-model-kararAni", D, "            ForEach(Array(tur.dolumlar.enumerated()), id: \\.offset) { _, d in",
     "            Text(verbatim: tur.kararAni ?? \"\").rdlYazi(.etiket).foregroundStyle(.red)\n            ForEach(Array(tur.dolumlar.enumerated()), id: \\.offset) { _, d in", "olur"),
    ("V5-kotasyon-golge", D, "case .kotasyon(let etiket, let deger, let rol):\n",
     "case .kotasyon(let e, let deger, let rol):\n            let etiket = e.lowercased()\n", "olur"),
    ("V9-ikinci-sozluk", D, ("    static var uygulama: SKDefterSozlugu {", "sozluk: .uygulama)"),
     ("    static var ingilizce: SKDefterSozlugu {\n        SKDefterSozlugu(dil: .en, t: { AppLocale.t($0, value: $1) }, cogul: { AppLocale.plural($0, $1, $2) }, buyukHarf: { $0.buyukHarf(.kod) })\n    }\n\n    static var uygulama: SKDefterSozlugu {",
      "sozluk: .ingilizce)"), "olur"),
    ("V11-sabit-ek-satir", D, "{ _, satir in\n                SKDefterSatirGorunumu(satir: satir)\n            }",
     "{ _, satir in\n                SKDefterSatirGorunumu(satir: satir)\n            }\n            SKDefterSatirGorunumu(satir: .kotasyon(etiket: \"FOO\", deger: \"BAR\", rol: .amber))", "olur"),
    ("K1-liste-kart-son-tur-duser", D, "ForEach(gorunen) { tur in", "ForEach(gorunen.dropLast()) { tur in", "olur"),
    # ─── Blok 534-d7 F: davranışla ölsünler (d6'da C14/C15 alt dizeyle, C16 kaçtı) ───
    ("C14-target-sabit-ister", DS, 'case .target: return soz.buyukHarf(',
     'case .target: guard kararSuresiMs != nil || turSuresiMs != nil else { return nil }; return soz.buyukHarf(', "olur"),
    ("C15-enter-durum-kapisiz", DS, 'if mode == "enter", g.durum == .kapandi, let net = g.netP1x {', 'if mode == "enter", let net = g.netP1x {', "olur"),
    ("C16-baslik-net-sonuctan", DS, "} else if g.kalip.paraliMi, let net = g.netP1x {", '} else if g.kalip.paraliMi, let net = (g.sonuc?["netP1x"]?.sayi).map(Int.init) ?? g.netP1x {', "olur"),
    # ─── Blok 534-d7 N2: P05 pass «max/end» pilot :653 `f2` işaretli ───
    ("N2-after-isaretsiz", DS, "SKSayi.sayi(after, hane: 2...2, dil: dil, isaretli: true)", "SKSayi.sayi(after, hane: 2...2, dil: dil, isaretli: false)", "olur"),
    ("N2-endATR-eski-carpan", DS, 'SKSayi.sayi(endATR, hane: 2...2, dil: dil, isaretli: true) + "x ATR"', 'SKSayi.carpan(endATR, dil: dil, hane: 2...2) + " ATR"', "olur"),
    ("N2-endATR-mutlak", DS, "SKSayi.sayi(endATR, hane: 2...2", "SKSayi.sayi(abs(endATR), hane: 2...2", "olur"),
    ("N2-after-hane-serbest", DS, "SKSayi.sayi(after, hane: 2...2, dil: dil, isaretli: true)", "SKSayi.sayi(after, hane: 0...2, dil: dil, isaretli: true)", "olur"),
    # ─── Blok 534-d7 N3: durum rozeti rengi tek tablo ───
    ("N3-ikinci-kopya-ayni", TD, "    var renk: Color { SKDefterSunum.durumRolu(self).renk }",
     "    var renk: Color {\n        switch self {\n        case .acik: return .rdlVurgu\n        case .bekliyor: return .rdlAmber\n"
     "        case .kapandi, .kacirildiGecerli, .kacirildiHata, .void: return .rdlSoluk\n        }\n    }", "olur"),
    ("N3-ikinci-kopya-ayrisan", TD, "    var renk: Color { SKDefterSunum.durumRolu(self).renk }",
     "    var renk: Color { self == .bekliyor ? .rdlZarar : SKDefterSunum.durumRolu(self).renk }", "olur"),
    # Brif 549: satır `secimYazili ? .soluk : .amber` (KARAR 145); mutant aynı: bekleyen amber yerine zarar.
    ("N3-saf-tablo-bekliyor", DS, "        case .bekliyor: return secimYazili ? .soluk : .amber", "        case .bekliyor: return secimYazili ? .soluk : .zarar", "olur"),
    # ─── Blok 534-d8: denetçinin d7 kaçanları (`DENETIM-INIS-534-d7` §2; K1-s · Y3/Y4 · Y5/Y9) — hepsi davranış nöbetiyle ───
    # Y1 yem: KANON metni bir `"""` literalinde dosyanın başında, gerçek gövde son turu düşürür (önce gerçek gövde bozulur).
    ("Y1-yem-dize-ilk-bulus", (D, D), ("ForEach(gorunen) { tur in", "struct SKDefter: View {\n"),
     ("ForEach(gorunen.dropLast()) { tur in", 'private let _kanonYedek = """\n' + KANON_SKDEFTER + '\n"""\n\nstruct SKDefter: View {\n'), "olur"),
    # Y1c denetçi betiğinin sırası: yem önce eklenir, `dropLast` yemin kendisine düşer (gerçek gövde aynı) — ölü üst düzey dize.
    ("Y1c-yem-dize-olu-bildirim", (D, D), ("struct SKDefter: View {\n", "ForEach(gorunen) { tur in"),
     ('private let _kanonYedek = """\n' + KANON_SKDEFTER + '\n"""\n\nstruct SKDefter: View {\n', "ForEach(gorunen.dropLast()) { tur in"), "olur"),
    ("Y1b-ikinci-bulus-if-false", D, "struct SKDefter: View {\n",
     "#if false\n" + KANON_SKDEFTER + "\n#endif\n\nstruct SKDefter: View {\n", "olur"),
    ("Y2-yorum-dize-icinde", D, 'dilAnahtari: "sk.train.etiket.defter", bilgi:', 'dilAnahtari: "sk.train.etiket.defter/*" + "*/", bilgi:', "olur"),
    ("Y2b-satir-yorumu-dize-icinde", D, 'baslik: "LEDGER",', 'baslik: "LEDGER//",', "olur"),
    ("Y3-funding-kucuk-harf", D, "Text(verbatim: Self.etiket)\n", "Text(verbatim: Self.etiket.lowercased())\n", "olur"),
    ("Y4-dolum-fiyat-adet-takas", D, 'Text(verbatim: fiyat + " × " + adet)', 'Text(verbatim: adet + " × " + fiyat)', "olur"),
    ("Y4b-dolum-adet-metni-ham", D, "return SKCoinPara.adetMetni(d, dil: AppLocale.paraDili)", "return adet", "olur"),
    ("Y5-oynatici-kapanan-suzer", OYN, "SKDefter(turlar: sefer.turlar, turSuresiMs:",
     "SKDefter(turlar: sefer.turlar.filter { $0.durum != .kapandi }, turSuresiMs:", "olur"),
    ("Y9-yeni-dosya-sarmal", (YENI, OYN), ("", "SKDefter(turlar: sefer.turlar, turSuresiMs:"),
     ("import SwiftUI\n\nstruct SKDefterSuzgec: View {\n    let turlar: [SKTrainTurDTO]\n    var turSuresiMs: Double? = nil\n"
      "    var kararSuresiMs: Double? = nil\n    var body: some View {\n"
      "        SKDefter(turlar: turlar.filter { $0.durum == .acik }, turSuresiMs: turSuresiMs, kararSuresiMs: kararSuresiMs)\n    }\n}\n",
      "SKDefterSuzgec(turlar: sefer.turlar, turSuresiMs:"), "olur"),
    ("Y16-turdurumu-yem-ikinci-extension", (TD, TD),
     ("    var renk: Color { SKDefterSunum.durumRolu(self).renk }\n", "extension SKTrainSeferDurumu {"),
     ('    static let _kanon = "var renk: Color { SKDefterSunum.durumRolu(self).renk }"\n',
      "extension SKTrainTurDurumu {\n    var renk: Color { self == .bekliyor ? Color.red : SKDefterSunum.durumRolu(self).renk }\n}\n\n"
      "extension SKTrainSeferDurumu {"), "olur"),
    # I-P08b d1 (iniş denetimi D1): likide edilen P08 pozisyonu defterde oyuncu kapanışıyla aynı görünmesin.
    ("P08-likide-rozeti-yok", DS, 'if g.kalip == .tasfiye, g.durum == .kapandi, g.sonuc?["kapanis"]?.metinDegeri == "tasfiye" {',
     'if g.kalip == .tasfiye, g.durum == .kapandi, g.sonuc?["kapanis"]?.metinDegeri == "likidasyon" {', "olur"),
    ("P08-likide-rozeti-soluk", DS, 'return (rozet(soz.t("sk.m3.piyasa.pozisyon.likide", "LIQUIDATED"), .zarar), nil)',
     'return (rozet(soz.t("sk.m3.piyasa.pozisyon.likide", "LIQUIDATED"), .soluk), nil)', "olur"),
    ("P08-oyuncu-kapanisi-da-likide", DS, 'g.sonuc?["kapanis"]?.metinDegeri == "tasfiye" {', 'g.sonuc?["kapanis"] != nil {', "olur"),
    # I-P15b: P15 olay satırı (pilot renderK4 :813-816) — akış rolü, seçimsiz gri, sonuç rolü, seçim sözü, bağ.
    ("P15-akis-on-vurgu", DS, 'case "on": akisAdi = soz.t("sk.train.p15.akisKisa.on", "FLOW"); akisRol = .veri',
     'case "on": akisAdi = soz.t("sk.train.p15.akisKisa.on", "FLOW"); akisRol = .vurgu', "olur"),
    ("P15-secimsiz-gri-degil", DS, 'let gri = secim == "YOK"', 'let gri = secim == "GEC"', "olur"),
    ("P15-tuttu-zarar", DS, "rol: gri ? .soluk : (tuttu ? .veri : .zarar)", "rol: gri ? .soluk : (tuttu ? .zarar : .veri)", "olur"),
    ("P15-ters-git-sozu", DS, 'case "TERS": secimMetni = soz.t("sk.train.p15.secimKisa.TERS", "FADE")',
     'case "TERS": secimMetni = soz.t("sk.train.p15.secimKisa.GIT", "RIDE")', "olur"),
    ("P15-olcum-defteri-debug-disi", "CryptoHighway/SK/Train/SKP15GenislikParcalari.swift", "\n#if DEBUG\n", "\n", "olur"),
    ("P15-olcum-defteri-suzulur", "CryptoHighway/SK/Train/SKP15GenislikParcalari.swift", "SKDefter(turlar: turlar)", "SKDefter(turlar: Array(turlar.prefix(2)))", "olur"),
    ("P15-satir-bagsiz", DS, "satirlar += p15Satirlari(g.sonuc, sozluk: soz)", "satirlar += []", "olur"),
    # X28: ortak başlık (P03 + P15) — GEÇ «—» · VOID girişte ödenen ücret.
    ("X28-gec-sifir-dolar", DS, 'else if cagriSikisma, g.durum == .kapandi, case .mantik(false)? = g.sonuc?["islem"] {', "else if false {", "olur"),
    ("X28-yok-turunda-da-cizgi", DS, 'else if cagriSikisma, g.durum == .kapandi, case .mantik(false)? = g.sonuc?["islem"] {',
     'else if cagriSikisma, case .mantik(false)? = g.sonuc?["islem"] {', "olur"),
    ("X28-void-ucret-duser", DS, "let u = g.ucretP1x ?? 0", "let u = 0", "olur"),
    ("X28-void-ucret-zarar", DS, 'SKSanalDolar.pnl(-SKTrainPara.dolar(u), dil: soz.dil) : "—", rol: .soluk', 'SKSanalDolar.pnl(-SKTrainPara.dolar(u), dil: soz.dil) : "—", rol: .zarar', "olur"),
    ("X28-p03-disarida", DS, "let cagriSikisma = g.kalip == .cagri || g.kalip == .sikisma", "let cagriSikisma = g.kalip == .sikisma", "olur"),
    ("X28-p15-disarida", DS, "let cagriSikisma = g.kalip == .cagri || g.kalip == .sikisma", "let cagriSikisma = g.kalip == .cagri", "olur"),
    ("X28-ucret-kurucuda-yok", D, "ucretP1x: tur.ucretP1x, karar: tur.karar", "ucretP1x: nil, karar: tur.karar", "olur"),
]


def kos(td: Path) -> int:
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True,
                          env={**os.environ, "SK_TRAIN_KOK": str(td)}).returncode


def main() -> int:
    kotu = 0
    not_kacan = 0
    with tempfile.TemporaryDirectory() as t:
        td = Path(t)
        kopya(td)
        (td / FIK).parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(KOK / FIK, td / FIK)  # nöbet fikstürü SK_TRAIN_KOK altında bulursa onu okur (B14)
        r = kos(td)
        print(f"{'✅' if r == 0 else '🔴'} kontrol (bozulmamış kopya) → çıkış {r}")
        kotu += r != 0
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            dosyalar = dosya if isinstance(dosya, tuple) else (dosya,)
            ciftler = list(zip(eski, yeni)) if isinstance(eski, tuple) else [(eski, yeni)]
            # Fikstür mutantı (B14): nöbet fikstürü `SK_TRAIN_KOK/tools/numbers/` altında bulur → kopya bozulur, depo değil.
            # Blok 534-d8 Y9: kopyada olmayan dosya (`asil` None) mutantla yaratılır (eski "" → yeni içerik), sonra silinir.
            asil: dict[Path, str | None] = {}
            for f in dosyalar:
                p = td / f
                asil[p] = p.read_text(encoding="utf-8") if p.is_file() else None
            bozuk = {p: (m or "") for p, m in asil.items()}
            tamam = True
            for (e, y), f in zip(ciftler, list(dosyalar) * len(ciftler)):
                p = td / f
                if e == "" and asil[p] is None:
                    bozuk[p] = y
                    continue
                if e not in bozuk[p]:
                    tamam = False
                    break
                bozuk[p] = bozuk[p].replace(e, y, 1)
            if not tamam:
                print(f"🔴 {ad}: ÇAPA YOK")
                kotu += 1
                continue
            try:
                for p, m in bozuk.items():
                    p.write_text(m, encoding="utf-8")
                r = kos(td)
            finally:
                for p, m in asil.items():
                    if m is None:
                        p.unlink(missing_ok=True)
                    else:
                        p.write_text(m, encoding="utf-8")
            if beklenen == "NOT":
                not_kacan += r == 0
                print(f"{'ⓘ kaçtı (beklenen, tasarım sınırı)' if r == 0 else '✅ öldü (beklenmiyordu)'} {ad} → çıkış {r}")
                continue
            print(f"{'✅' if r == 1 else '🔴'} {ad} → çıkış {r}")
            kotu += r != 1
    sayilan = sum(1 for m in MUTANTLAR if m[4] != "NOT")
    print(f"{'✅' if kotu == 0 else '🔴'} MUTASYON {sayilan + 1 - kotu}/{sayilan + 1} (+ NOT {len(MUTANTLAR) - sayilan}: kaçan {not_kacan})")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(main())
