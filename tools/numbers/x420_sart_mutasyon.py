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
  E5 söz hep basılır · E6 fiyat ilk mumdan · E7 çizim boyu ölçülmez · E8 söz boyu ölçeksiz · E9 etiket payı ayrı sayı → S6b
  C1 ekler düşülmez (salınır) · C2 toplanmazken de dolgu · C3 eksik aşağı yuvarlanır → S3b
  C4 toplanmazken de fazla · C5 aşağı yuvarlanır · C6 fazla = bütün üst güvenli alan · C6b pay baştan eklenir (baş açıkken
  kayık) · C6c pay sınırsız büyür                                      → S3a
  C7 dolgu içerikte yok · C7b içerikte üst boşluk (bant geri gelir) · C8 paylar sayılır · C9 dokunuştan sonra da yazılır
  C10 hedef baş + üst güvenli alan · C11 ölçü gelince boşluk hesaplanmaz · C12 kanal fazlayı katmaz · C13 fazla kanala
  yazılmaz · C14 fazla 0'a geri yazılır (klavyede baş sıçrar) · C15 şerit oranı elle yazılır · C16 kayabilir durum → S3c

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
    ("E5 söz hep basılır", GRAFIK, "                        if let val: Double = v.as(Double.self),\n                           !SKGrafikEksenIsaretleri.fiyatEtiketiOrter(", "                        if let val: Double = v.as(Double.self),\n                           SKGrafikEksenIsaretleri.fiyatEtiketiOrter(", "S6b"),
    ("E6 fiyat ilk mumdan", GRAFIK, "fiyat: items.last?.close, aralik:", "fiyat: items.first?.close, aralik:", "S6b"),
    ("E7 çizim boyu ölçülmez", GRAFIK, "                        if abs(h - cizimAlaniBoyu) >= 1 { cizimAlaniBoyu = h }\n", "", "S6b"),
    ("E8 söz boyu ölçeksiz", GRAFIK, "    @ScaledMetric(relativeTo: .caption2) private var eksenSozBoyu: CGFloat = 13\n", "    private let eksenSozBoyu: CGFloat = 13\n", "S6b"),
    ("E9 etiket payı ayrı sayı", GRAFIK, "            .padding(.vertical, PriceLineChart.fiyatEtiketiDikeyPayi)\n", "            .padding(.vertical, 6)\n", "S6b"),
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
    ("C1 ekler düşülmez", PIYASA, "(bas - (icerik - ekler - pencere)).rounded(.up)", "(bas - (icerik - pencere)).rounded(.up)", "S3b"),
    ("C2 toplanmazken de dolgu", PIYASA, "guard toplanir, bas > 0, icerik > 0, pencere > 0, ekler >= 0 else { return 0 }", "guard bas > 0, icerik > 0, pencere > 0, ekler >= 0 else { return 0 }", "S3b"),
    ("C3 eksik aşağı yuvarlanır", PIYASA, "(bas - (icerik - ekler - pencere)).rounded(.up)", "(bas - (icerik - ekler - pencere)).rounded(.down)", "S3b"),
    ("C4 toplanmazken de fazla", PIYASA, "        guard toplanir, ust.isFinite, ust > 0, seritDolu.isFinite,", "        guard ust.isFinite, ust > 0, seritDolu.isFinite,", "S3a"),
    ("C5 fazla aşağı yuvarlanır", PIYASA, "        return (ust * (1 - seritDolu)).rounded(.up)\n", "        return (ust * (1 - seritDolu)).rounded(.down)\n", "S3a"),
    ("C6 fazla = bütün üst güvenli alan", PIYASA, "        return (ust * (1 - seritDolu)).rounded(.up)\n", "        return ust.rounded(.up)\n", "S3a"),
    ("C6b pay baştan eklenir", PIYASA, "        return min(fazla, max(0, ofset - (bas - fazla)))\n", "        return min(fazla, max(0, ofset))\n", "S3a"),
    ("C6c pay sınırsız", PIYASA, "        return min(fazla, max(0, ofset - (bas - fazla)))\n", "        return max(0, ofset - (bas - fazla))\n", "S3a"),
    ("C7 dolgu içerikte yok", PIYASA, "                if piyasaToplanmaDolgusu > 0 { Color.clear.frame(height: piyasaToplanmaDolgusu) }\n", "", "S3c"),
    ("C7b içerikte üst boşluk", PIYASA, "                if basUzanir { Color.clear.frame(height: piyasaBasBoyu) }\n",
     "                if basUzanir { Color.clear.frame(height: piyasaBasBoyu) }\n                if acilistaBasToplanir { Color.clear.frame(height: 61) }\n", "S3c"),
    ("C8 paylar sayılır", PIYASA, "Olcu(icerik: g.contentSize.height, pencere:",
     "Olcu(icerik: g.contentSize.height + g.contentInsets.top + g.contentInsets.bottom, pencere:", "S3c"),
    ("C9 dokunuştan sonra da yazılır", PIYASA, "            guard !dokunuldu else { return }\n            let d = Market.toplanmaDolgusu", "            let d = Market.toplanmaDolgusu", "S3c"),
    ("C10 hedef baş + üst güvenli alan", PIYASA, "konum.scrollTo(y: h.boy)", "konum.scrollTo(y: h.boy + olcu.ust)", "S3c"),
    ("C11 ölçü gelince boşluk yok", PIYASA, "                    olcu = yeni\n                    bosluklariYaz()\n", "                    olcu = yeni\n", "S3c"),
    ("C16 kayabilir ölçüden türemez (baş büyüyünce bayat kalır)", PIYASA, "        private var kayabilir: Bool { boy > 0 && olcu.icerik - olcu.pencere >= boy - 1 }\n", "        @State private var kayabilir = true\n", "S3c"),
    ("C12 kanal fazlayı katmaz", PIYASA, "ham + Market.toplanmaFazlasi(ofset: ham, bas: bas, fazla: fazla)), Self.tavan)", "ham), Self.tavan)", "S3c"),
    ("C13 fazla kanala yazılmaz", PIYASA, "            kayma.toplanma(bas: boy, fazla: Market.toplanmaBasFazlasi(toplanir: toplanir, ust: olcu.ust, seritDolu: SKSaatSeridiOlcusu.dolu))\n", "", "S3c"),
    ("C14 fazla 0'a geri yazılır", PIYASA, "        guard bas > 0, fazla > 0, abs(bas - self.bas) >= 1", "        guard abs(bas - self.bas) >= 1", "S3c"),
    ("C15 şerit oranı elle", KABUK, "static var dolu: CGFloat { CGFloat(SKSaatSeridi.dolu) }", "static var dolu: CGFloat { 0.8 }", "S3c"),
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
