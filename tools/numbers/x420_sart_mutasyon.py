#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — `x420_sart_guard.py` (X420 şartlı tur, #259, 2026-11-19)

  A1 sınırda da alt alta · A2 ölçüsüzken alt alta                      → S1a
  A3 kopya kısıtlı · A4 kopya görünür · A5 kopya orantılı rakam · A6 satır eni ölçülmez
  A7 kopya canlı yüzdeyi ölçer · A8 kopya canlı fiyatı ölçer · A9 `LivePriceText` ölçü kipinde canlı basar → S1b
  A10 alt alta dizilimde mühür üst satırda · A11 fiyat tek satıra sıkışır (`lineLimit`) → S1c
  B1 kapasite 9 (AX1'de beş söz) · B2 sayım baştan (son işaret sözsüz) · B3 ölçek yok sayılır · B4 gün + saat dar sayılır → S2a
  B5 ölçek okunmaz · B6 her işaret sözlü · B7 söz doğal eninde değil  → S2b
  C1 ekler düşülmez (salınır) · C2 toplanmazken de dolgu · C3 eksik aşağı yuvarlanır → S3b
  C4 toplanmazken de üst pay · C5 aşağı yuvarlanır · C6 üst pay yok    → S3a
  C7 dolgu / C7b üst pay içerikte yok · C8 paylar sayılır · C9 dokunuştan sonra da yazılır · C10 hedef yalnız baş
  C11 ölçü gelince boşluk hesaplanmaz · C12 kayabilir üst payı saymaz · C13 dolgu üst payı ek saymaz → S3c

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
KORUNAN = [SATIR, CANLI, EKSEN, GRAFIK, PIYASA]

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
    ("B7 söz doğal eninde değil", GRAFIK, "Text(verbatim: xLabelFormat.format(d)).fixedSize() }", "Text(verbatim: xLabelFormat.format(d)) }", "S2b"),
    ("C1 ekler düşülmez", PIYASA, "(bas - (icerik - ekler - pencere)).rounded(.up)", "(bas - (icerik - pencere)).rounded(.up)", "S3b"),
    ("C2 toplanmazken de dolgu", PIYASA, "guard toplanir, bas > 0, icerik > 0, pencere > 0, ekler >= 0 else { return 0 }", "guard bas > 0, icerik > 0, pencere > 0, ekler >= 0 else { return 0 }", "S3b"),
    ("C3 eksik aşağı yuvarlanır", PIYASA, "(bas - (icerik - ekler - pencere)).rounded(.up)", "(bas - (icerik - ekler - pencere)).rounded(.down)", "S3b"),
    ("C4 toplanmazken de üst pay", PIYASA, "        guard toplanir, ust.isFinite, ust > 0 else { return 0 }\n", "        guard ust.isFinite, ust > 0 else { return 0 }\n", "S3a"),
    ("C5 üst pay aşağı yuvarlanır", PIYASA, "        return ust.rounded(.up)\n", "        return ust.rounded(.down)\n", "S3a"),
    ("C6 üst pay yok", PIYASA, "        return ust.rounded(.up)\n", "        return 0\n", "S3a"),
    ("C7 dolgu içerikte yok", PIYASA, "                if piyasaToplanmaDolgusu > 0 { Color.clear.frame(height: piyasaToplanmaDolgusu) }\n", "", "S3c"),
    ("C7b üst pay içerikte yok", PIYASA, "                if piyasaToplanmaUstPayi > 0 { Color.clear.frame(height: piyasaToplanmaUstPayi) }\n", "", "S3c"),
    ("C8 paylar sayılır", PIYASA, "Olcu(icerik: g.contentSize.height, pencere:",
     "Olcu(icerik: g.contentSize.height + g.contentInsets.top + g.contentInsets.bottom, pencere:", "S3c"),
    ("C9 dokunuştan sonra da yazılır", PIYASA, "            guard !dokunuldu else { return }\n            let d = Market.toplanmaDolgusu", "            let d = Market.toplanmaDolgusu", "S3c"),
    ("C10 hedef yalnız baş (saatin altında kalır)", PIYASA, "konum.scrollTo(y: h.boy + h.ustPay)", "konum.scrollTo(y: h.boy)", "S3c"),
    ("C11 ölçü gelince boşluk yok", PIYASA, "                    olcu = yeni\n                    bosluklariYaz()\n", "                    olcu = yeni\n", "S3c"),
    ("C12 kayabilir üst payı saymaz", PIYASA, ">= boy + ustPay - 1", ">= boy - 1", "S3c"),
    ("C13 dolgu üst payı ek saymaz", PIYASA, "ekler: ustPay + dolgu)", "ekler: dolgu)", "S3c"),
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
