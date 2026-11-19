#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — `x420_sart_guard.py` (X420 şartlı tur, #259, 2026-11-19)

  A1 sınırda da alt alta · A2 ölçüsüzken alt alta                      → S1a
  A3 kopya kısıtlı · A4 kopya görünür · A5 kopya orantılı rakam · A6 satır eni ölçülmez
  A7 kopya canlı yüzdeyi ölçer · A8 kopya canlı fiyatı ölçer · A9 `LivePriceText` ölçü kipinde canlı basar → S1b
  A10 alt alta dizilimde mühür üst satırda · A11 fiyat tek satıra sıkışır (`lineLimit`) → S1c
  B1 kapasite 9 (AX1'de beş söz) · B2 sayım baştan (son işaret sözsüz) · B3 ölçek yok sayılır · B4 gün + saat dar sayılır → S2a
  B5 ölçek okunmaz · B6 her işarete söz payı · B7 sözsüz çentik uzun · B8 sözsüz işaret çentiksiz → S2b
  D1 söz sağdan taşar (sola çekilmez) · D2 boşluk yok · D3 soldan taşar → S4a
  D4 yer tutucu görünür (Swift Charts yine basar / düşürür) · D5 yer tutucu enli · D6 görünen söz yok · D7 söz doğal eninde
  değil · D8 yeri kuraldan değil · D9 en yalnız çizim alanı (Y ekseni payı sayılmaz) · D10 söz sıkışınca küçülür → S4b
  F1 basamak yok · F2 L'de de basamak · F3 son basamak tabanda kalır (L tabanına inmez) · F4 artan sıra → S5a
  F5 şerit doğrudan kayar · F6 basamak sayılmaz (hep kayar) · F7 son basamak denenmez · F8 oran sabit 1 · F9 başka içerik → S5b
  E1 hiç örtmez · E2 sınırda da örter · E3 yalnız söz boyu sayılır · E4 ölçüsüzken örter → S6a
  E5 söz hep basılır · E6 fiyat ilk mumdan · E7 çizim boyu ölçülmez · E8 söz boyu ölçeksiz · E9 etiket payı ayrı sayı ·
  E10 kurala sözün satır boyu girer (denetim 4 b geri gelir) · E11 mürekkep boyu ölçeksiz · E12 örtülen söz ters → S6b
  G1 bantta ölçü kopyası yok (etiket sağdan taşar) · G2 kopya canlı fiyat · G3 kopya orantılı rakam · G4 kopya kısıtlı ·
  G5 kopya boylu (söz satırı büyür) · G6 kopya görünür · G7 kopya yalnız örtülmeyen sözde → S7a
  G8 etiketin iç payı kopyadan ayrı · G9 çizim ayrı tanımdan · G10 etiket küçülür · G11 kopya ince punto → S7b
  C1 pay bütün üst güvenli alan · C2 toplanmazken de pay · C3 pay aşağı yuvarlanır · C4 tepe boşluğu tavanı yok → S3a
  C5 asgari payı saymaz · C6 toplanmazken de asgari · C7 asgari aşağı yuvarlanır · C8 asgari pencereyi saymaz → S3b
  C9 içerik asgari boyu almaz · C10 içerikte üst boşluk (bant geri gelir) · C11 sonda ölçüme bağlı dolgu · C12 başın kanalı
  pay ekler (1:1 değil) · C13 hedef yalnız baş · C14 komut tek atım (yoklanmaz) · C15 dokunuştan sonra da yineler ·
  C16 ofsete bakmadan kaydırır · C17 asgari boy duruma taşınır (olayla yazılır) · C18 asgari klavyeye bakar · C19 asgarinin
  payı 0 · C20 şerit oranı elle · C21 animasyonlu · C22 kurala bakmaz · C23 asgari tetikte yok · C24 kanal gözlenir · C25 asgari kuralın sayısı ayrışır → S3c

Dosyalar GERÇEKTEN değiştirilir ve her koşudan sonra bayt bayt geri konur. Koşarken dosya düzenlenmez; alarmla kesilmez.
"""
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
U = KOK / "CryptoHighway"
NOBET = KOK / "tools/numbers/x420_sart_guard.py"
SATIR = U / "Components/CryptoMarket/CoinAction.swift"
CANLI = U / "Components/Common/LivePriceText.swift"
EKSEN = U / "NewComponents/Crypto/SKGrafikEksenIsaretleri.swift"
GRAFIK = U / "Components/CryptoMarket/CandleStickGraph.swift"
PIYASA = U / "View/Main/Market/Market.swift"
KABUK = U / "SK/Kabuk/SKKabuk.swift"
USTBAR = U / "SK/Kabuk/SKUstBar.swift"
KORUNAN = [SATIR, CANLI, EKSEN, GRAFIK, PIYASA, KABUK, USTBAR]

ALT = ("                    HStack {\n                        fiyat(olcu: false)\n                        Spacer()\n                        muhur\n                    }\n")
UST = ("                    HStack {\n                        adVeYuzde(olcu: false)\n                        Spacer()\n                    }\n")
CANLI_OLCU = 'Text(olcu ? CoinValue.olcuDizgesi("$\\(formattedPrice(price, dil: AppLocale.paraDili))") : "$\\(formattedPrice(price, dil: AppLocale.paraDili))")'

KOPYA = '                                    GrafikFiyatEtiketi(symbol: symbol, olcu: true)\n                                        .monospacedDigit()\n                                        .fixedSize()\n                                        .frame(height: 0)\n                                        .hidden()\n                                        .accessibilityHidden(true)\n'

MUT = [
    ("A1 sınırda da alt alta", SATIR, "        return dogal > en\n", "        return dogal >= en\n", "S1a"),
    ("A2 ölçüsüzken alt alta", SATIR, "        guard dogal > 0, en > 0 else { return false }\n", "        guard dogal > 0 else { return false }\n", "S1a"),
    ("A3 kopya kısıtlı", SATIR, "                .fixedSize()\n                .hidden()\n", "                .hidden()\n", "S1b"),
    ("A4 kopya görünür", SATIR, "                .fixedSize()\n                .hidden()\n", "                .fixedSize()\n", "S1b"),
    ("A5 kopya orantılı rakam", SATIR, "                .monospacedDigit()\n                .fixedSize()\n", "                .fixedSize()\n", "S1b"),
    ("A6 satır eni ölçülmez", SATIR, "        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { satirEni = $0 }\n", "", "S1b"),
    ("A7 kopya canlı yüzde", SATIR, "Text(olcu ? CoinValue.olcuDizgesi(pnl) : pnl)", "Text(pnl)", "S1b"),
    ("A8 kopya canlı fiyat", SATIR, "weight: .regular), olcu: olcu)", "weight: .regular))", "S1b"),
    ("A9 ölçü kipi canlı basar", CANLI, CANLI_OLCU, 'Text("$\\(formattedPrice(price, dil: AppLocale.paraDili))")', "S1b"),
    ("A10 mühür üst satırda", SATIR, UST + ALT, UST.replace("Spacer()\n", "Spacer()\n                        muhur\n") + ALT.replace("                        Spacer()\n                        muhur\n", "                        Spacer()\n"), "S1c"),
    ("A11 fiyat sıkışır", SATIR, "weight: .regular), olcu: olcu)\n", "weight: .regular), olcu: olcu)\n                    .lineLimit(1)\n", "S1c"),
    ("B1 kapasite 9", EKSEN, "    static let sozKapasitesi = 6.5\n", "    static let sozKapasitesi = 9.0\n", "S2a"),
    ("B2 sayım baştan", EKSEN, "(anlar.count - 1 - $0.offset) % k == 0", "$0.offset % k == 0", "S2a"),
    ("B3 ölçek yok sayılır", EKSEN, "(Double(sayi) / Double(k)).rounded(.up) * yaziOlcegi > kapasite", "(Double(sayi) / Double(k)).rounded(.up) > kapasite", "S2a"),
    ("B4 gün + saat dar sayılır", EKSEN, "let kapasite = sozKapasitesi * Double(sinir(cozunurluk)) / Double(enCok)", "let kapasite = sozKapasitesi", "S2a"),
    ("B5 ölçek okunmaz", GRAFIK, "yaziOlcegi: Double(eksenYaziOlcegi))", "yaziOlcegi: 1)", "S2b"),
    ("B6 her işaret sözlü", GRAFIK, "if let d: Date = v.as(Date.self), sozlu.contains(d) {", "if let d: Date = v.as(Date.self) {", "S2b"),
    ("B7 sözsüz çentik uzun (sözün içinden geçer)", GRAFIK, "AxisTick(length: Self.sozsuzCentik).foregroundStyle(Color.rdlMetin)", "AxisTick().foregroundStyle(Color.rdlMetin)", "S2b"),
    ("B8 sözsüz işaret çentiksiz", GRAFIK, "                            AxisTick(length: Self.sozsuzCentik).foregroundStyle(Color.rdlMetin)\n", "", "S2b"),
    ("F1 basamak yok", USTBAR, "        return [taban * (2 + oran) / 3, taban * (1 + 2 * oran) / 3, taban * oran]\n", "        return []\n", "S5a"),
    ("F2 L'de de basamak", USTBAR, "guard taban > 0, oran.isFinite, oran > 0, oran < 1 else { return [] }", "guard taban > 0, oran.isFinite, oran > 0 else { return [] }", "S5a"),
    ("F3 son basamak tabanda kalır", USTBAR, "taban * (1 + 2 * oran) / 3, taban * oran]", "taban * (1 + 2 * oran) / 3, taban]", "S5a"),
    ("F4 artan sıra", USTBAR, "return [taban * (2 + oran) / 3, taban * (1 + 2 * oran) / 3, taban * oran]", "return [taban * oran, taban * (1 + 2 * oran) / 3, taban * (2 + oran) / 3]", "S5a"),
    ("F5 şerit doğrudan kayar", USTBAR, "              SKBuyukYaziMerdiveni(basamaklar: Self.buyukYaziBasamaklari(taban: SKMetinSozlesmesi.asgariOlcek, oran: rozetGlifOrani)) {\n                veriSeridi\n              } tasarsa: {\n",
     "              SKBuyukYaziMerdiveni(basamaklar: []) {\n                veriSeridi\n              } tasarsa: {\n", "S5b"),
    ("F6 basamak sayılmaz", USTBAR, "            if basamaklar.count == 3 {\n", "            if basamaklar.count == 4 {\n", "S5b"),
    ("F7 son basamak denenmez", USTBAR, "                icerik().environment(\\.skYaziOlcegi, basamaklar[2])\n            }\n", "            }\n", "S5b"),
    ("F8 oran sabit 1", USTBAR, "SKMetinSozlesmesi.asgariOlcek, oran: rozetGlifOrani)) {", "SKMetinSozlesmesi.asgariOlcek, oran: 1)) {", "S5b"),
    ("F9 başka içerik", USTBAR, "oran: rozetGlifOrani)) {\n                veriSeridi\n", "oran: rozetGlifOrani)) {\n                rehberCipi\n", "S5b"),
    ("E1 hiç örtmez", EKSEN, "        return abs(deger - fiyat) / aralik * cizimBoyu < (sozBoyu + etiketBoyu) / 2\n", "        return false\n", "S6a"),
    ("E2 sınırda da örter", EKSEN, "aralik * cizimBoyu < (sozBoyu + etiketBoyu) / 2", "aralik * cizimBoyu <= (sozBoyu + etiketBoyu) / 2", "S6a"),
    ("E3 yalnız söz boyu", EKSEN, "aralik * cizimBoyu < (sozBoyu + etiketBoyu) / 2", "aralik * cizimBoyu < sozBoyu / 2", "S6a"),
    ("E4 ölçüsüzken örter", EKSEN, "aralik > 0, cizimBoyu.isFinite, cizimBoyu > 0,", "aralik > 0, cizimBoyu.isFinite,", "S6a"),
    ("E5 söz hep basılır", GRAFIK, "                                    if !ortulu {\n", "                                    if true {\n", "S6b"),
    ("E6 fiyat ilk mumdan", GRAFIK, "fiyat: items.last?.close, aralik:", "fiyat: items.first?.close, aralik:", "S6b"),
    ("E7 çizim boyu ölçülmez", GRAFIK, "                        if abs(h - cizimAlaniBoyu) >= 1 { cizimAlaniBoyu = h }\n", "", "S6b"),
    ("E8 söz boyu ölçeksiz", GRAFIK, "    @ScaledMetric(relativeTo: .caption2) private var eksenSozBoyu: CGFloat = 13\n", "    private let eksenSozBoyu: CGFloat = 13\n", "S6b"),
    ("E9 etiket payı ayrı sayı", GRAFIK, "        .padding(.vertical, PriceLineChart.fiyatEtiketiDikeyPayi)\n", "        .padding(.vertical, 6)\n", "S6b"),
    ("E10 kurala satır boyu", GRAFIK, "sozBoyu: Double(eksenSozMurekkebi),", "sozBoyu: Double(eksenSozBoyu),", "S6b"),
    ("E11 mürekkep ölçeksiz", GRAFIK, "    @ScaledMetric(relativeTo: .caption2) private var eksenSozMurekkebi: CGFloat = 10\n", "    private let eksenSozMurekkebi: CGFloat = 10\n", "S6b"),
    ("E12 örtülen söz ters", GRAFIK, "                                    if !ortulu {\n", "                                    if ortulu {\n", "S6b"),
    ("G1 bantta kopya yok", GRAFIK, KOPYA, "", "S7a"),
    ("G2 kopya canlı fiyat", GRAFIK, "GrafikFiyatEtiketi(symbol: symbol, olcu: true)\n", "GrafikFiyatEtiketi(symbol: symbol, olcu: false)\n", "S7a"),
    ("G3 kopya orantılı rakam", GRAFIK, "olcu: true)\n                                        .monospacedDigit()\n", "olcu: true)\n", "S7a"),
    ("G4 kopya kısıtlı", GRAFIK, "                                        .fixedSize()\n                                        .frame(height: 0)\n", "                                        .frame(height: 0)\n", "S7a"),
    ("G5 kopya boylu", GRAFIK, "                                        .frame(height: 0)\n", "", "S7a"),
    ("G6 kopya görünür", GRAFIK, "                                        .frame(height: 0)\n                                        .hidden()\n", "                                        .frame(height: 0)\n", "S7a"),
    ("G7 kopya yalnız örtülmeyen sözde", GRAFIK, KOPYA + "                                    if !ortulu {\n", "                                    if !ortulu {\n" + KOPYA, "S7a"),
    ("G8 etiket iç payı ayrı", GRAFIK, "        .padding(.horizontal, PriceLineChart.fiyatEtiketiYatayPayi)\n", "        .padding(.horizontal, olcu ? 4 : 12)\n", "S7b"),
    ("G9 çizim ayrı tanımdan", GRAFIK, "            GrafikFiyatEtiketi(symbol: symbol, olcu: false)\n", "            LivePriceText(symbol: symbol, font: .caption2.bold(), forcedColor: Color.rdlMetin).padding(.horizontal, 4)\n", "S7b"),
    ("G10 etiket küçülür", GRAFIK, "            olcu: olcu\n        )\n", "            olcu: olcu\n        )\n        .minimumScaleFactor(0.5)\n", "S7b"),
    ("G11 kopya ince punto", GRAFIK, "            font: .caption2.bold(),\n", "            font: olcu ? .caption2 : .caption2.bold(),\n", "S7b"),
    ("D1 söz sağdan taşar", EKSEN, "        return max(0, min(isaret + bosluk, en - soz))\n", "        return max(0, isaret + bosluk)\n", "S4a"),
    ("D2 boşluk yok", EKSEN, "    static let sozBoslugu = 4.0\n", "    static let sozBoslugu = 0.0\n", "S4a"),
    ("D3 soldan taşar", EKSEN, "        return max(0, min(isaret + bosluk, en - soz))\n", "        return min(isaret + bosluk, en - soz)\n", "S4a"),
    ("D4 yer tutucu görünür", GRAFIK, ".fixedSize().hidden().frame(width: 0) }", ".fixedSize().frame(width: 0) }", "S4b"),
    ("D5 yer tutucu enli", GRAFIK, ".fixedSize().hidden().frame(width: 0) }", ".fixedSize().hidden() }", "S4b"),
    ("D6 görünen söz yok", GRAFIK, "                .chartBackground { proxy in\n                    eksenSozleri(proxy: proxy, sozluler: sozluSirali, xLabelFormat: xLabelFormat)\n                }\n", "", "S4b"),
    ("D7 söz doğal eninde değil", GRAFIK, "                                    .foregroundStyle(Color.rdlMetin)\n                                    .fixedSize()\n", "                                    .foregroundStyle(Color.rdlMetin)\n", "S4b"),
    ("D8 yeri kuraldan değil", GRAFIK, "-CGFloat(SKGrafikEksenIsaretleri.sozSolu(isaret: Double(alan.minX + x), soz: Double(s.width), en: Double(en)))", "-(alan.minX + x + 4)", "S4b"),
    ("D9 en yalnız çizim alanı", GRAFIK, "                let en: CGFloat = geo.size.width\n", "                let en: CGFloat = alan.maxX\n", "S4b"),
    ("D10 söz küçülür", GRAFIK, "                                    .foregroundStyle(Color.rdlMetin)\n                                    .fixedSize()\n", "                                    .foregroundStyle(Color.rdlMetin)\n                                    .minimumScaleFactor(0.5)\n                                    .fixedSize()\n", "S4b"),
    ("C1 pay bütün üst güvenli alan", PIYASA, "return min((ust * (1 - seritDolu)).rounded(.up), tepeBoslugu.rounded(.down))", "return min(ust.rounded(.up), tepeBoslugu.rounded(.down))", "S3a"),
    ("C2 toplanmazken de pay", PIYASA, "guard toplanir, ust.isFinite, ust > 0, seritDolu.isFinite,", "guard ust.isFinite, ust > 0, seritDolu.isFinite,", "S3a"),
    ("C3 pay aşağı yuvarlanır", PIYASA, "return min((ust * (1 - seritDolu)).rounded(.up), tepeBoslugu.rounded(.down))", "return min((ust * (1 - seritDolu)).rounded(.down), tepeBoslugu.rounded(.down))", "S3a"),
    ("C4 tepe boşluğu tavanı yok", PIYASA, "return min((ust * (1 - seritDolu)).rounded(.up), tepeBoslugu.rounded(.down))", "return (ust * (1 - seritDolu)).rounded(.up)", "S3a"),
    ("C5 asgari payı saymaz", PIYASA, "        return (pencere + bas + pay).rounded(.up)\n", "        return (pencere + bas).rounded(.up)\n", "S3b"),
    ("C6 toplanmazken de asgari", PIYASA, "guard toplanir, bas > 0, pencere > 0, pay >= 0,", "guard bas > 0, pencere > 0, pay >= 0,", "S3b"),
    ("C7 asgari aşağı yuvarlanır", PIYASA, "        return (pencere + bas + pay).rounded(.up)\n", "        return (pencere + bas + pay).rounded(.down)\n", "S3b"),
    ("C8 asgari pencereyi saymaz", PIYASA, "        return (pencere + bas + pay).rounded(.up)\n", "        return (bas + pay).rounded(.up)\n", "S3b"),
    ("C25 asgari kuralın sayısı ayrışır (180 → 250)", PIYASA, "bosluk: normalizeHeight(6), asgariGrafik: normalizeHeight(180))\n        return Self.toplanmaAsgariIcerik", "bosluk: normalizeHeight(6), asgariGrafik: normalizeHeight(250))\n        return Self.toplanmaAsgariIcerik", "S3c"),
    ("C9 içerik asgari boyu almaz", PIYASA, "            .frame(minHeight: piyasaAsgariIcerik > 0 ? piyasaAsgariIcerik : nil, alignment: .top)", "            ", "S3c"),
    ("C10 içerikte üst boşluk", PIYASA, "                if basUzanir { Color.clear.frame(height: piyasaBasBoyu) }\n",
     "                if basUzanir { Color.clear.frame(height: piyasaBasBoyu) }\n                if acilistaBasToplanir { Color.clear.frame(height: 61) }\n", "S3c"),
    ("C11 sonda ölçüme bağlı dolgu", PIYASA, "            .coordinateSpace(.named(Self.icerikAlani))\n", "            .padding(.bottom, toplanmaDolgusu)\n            .coordinateSpace(.named(Self.icerikAlani))\n", "S3c"),
    ("C12 başın kanalı pay ekler", PIYASA, "        let yeni = min(max(Self.taban, ham), Self.tavan)\n", "        let yeni = min(max(Self.taban, ham + 13), Self.tavan)\n", "S3c"),
    ("C13 hedef yalnız baş", PIYASA, "            boy + Market.toplanmaHedefPayi(toplanir: toplanir, ust: ust, seritDolu: SKSaatSeridiOlcusu.dolu, tepeBoslugu: tepeBoslugu)\n", "            boy\n", "S3c"),
    ("C14 komut tek atım", PIYASA, "                    for _ in 0..<Self.yoklamaSayisi {\n", "                    for _ in 0..<1 {\n", "S3c"),
    ("C15 dokunuştan sonra da yineler", PIYASA, "                        if Task.isCancelled || dokunuldu { return }\n", "                        if Task.isCancelled { return }\n", "S3c"),
    ("C16 ofsete bakmadan kaydırır", PIYASA, "                        if kayma.ofset < h - 1 { konum.scrollTo(y: h) }\n", "                        konum.scrollTo(y: h)\n", "S3c"),
    ("C17 asgari boy duruma taşınır", PIYASA, "    private var piyasaAsgariIcerik: CGFloat {\n", "    @State private var piyasaAsgariIcerikDurumu: CGFloat = 0\n    private var piyasaAsgariIcerik: CGFloat {\n", "S3c"),
    ("C18 asgari klavyeye bakar", PIYASA, "        guard basUzanir, kademe >= Self.sonKademe else { return 0 }\n        let kural =", "        guard basUzanir, keyboard.height == 0, kademe >= Self.sonKademe else { return 0 }\n        let kural =", "S3c"),
    ("C19 asgarinin payı 0", PIYASA, "bas: piyasaBasBoyu, pay: normalizeHeight(32), pencere: piyasaPencereBoyu)", "bas: piyasaBasBoyu, pay: 0, pencere: piyasaPencereBoyu)", "S3c"),
    ("C20 şerit oranı elle", KABUK, "static var dolu: CGFloat { CGFloat(SKSaatSeridi.dolu) }", "static var dolu: CGFloat { 0.8 }", "S3c"),
    ("C21 animasyonlu", PIYASA, "if kayma.ofset < h - 1 { konum.scrollTo(y: h) }", "if kayma.ofset < h - 1 { withAnimation { konum.scrollTo(y: h) } }", "S3c"),
    ("C22 kurala bakmaz", PIYASA, "                    guard toplanir, boy > 0 else { return }\n", "                    guard boy > 0 else { return }\n", "S3c"),
    ("C23 asgari tetikte yok", PIYASA, ".task(id: Tetik(toplanir: toplanir, boy: boy, ust: ust, asgari: asgariIcerik)) {", ".task(id: Tetik(toplanir: toplanir, boy: boy, ust: ust, asgari: 0)) {", "S3c"),
    ("C24 kanal gözlenir", PIYASA, "        /// Gözlenmez (yayını gövdeye gelmez): yalnız yoklamada okunur.\n        let kayma: PiyasaBasKaymasi\n", "        @ObservedObject var kayma: PiyasaBasKaymasi\n", "S3c"),
]


def kos():
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=str(KOK), timeout=900)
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
            if t.count(eski) != 1:
                print(f"✕ {ad}: çıpa tek değil ({t.count(eski)}) — sınav bayat")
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
    print(f"{'✅' if tamam else '🔴'} X420 ŞART MUTASYON {sum(sonuc)}/{len(sonuc)} · geri yüklemede nöbet "
          f"{'YEŞİL' if rc == 0 else 'KIRMIZI'}")
    return 0 if tamam else 1


if __name__ == "__main__":
    raise SystemExit(main())
