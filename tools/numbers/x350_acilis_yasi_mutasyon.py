#!/usr/bin/env python3
"""X350 AÇILIŞIN YAŞI + X353 SEMBOL GEÇİŞİ — mutasyon koşusu (2026-11-16) · tools/numbers/x350_acilis_yasi_guard.py

Nöbetin okuduğu Swift ağacının GEÇİCİ kopyası bozulur; nöbet `SK_X350_KOK=<kopya>` ile koşar ve beklenen yasayla
KIRMIZI olmalı. D / G mutantları SAF kaynağı bozar: kırmızı metin çapasından değil, swiftc altında KOŞAN vakadan gelir.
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
NOBET = KOK / "tools/numbers/x350_acilis_yasi_guard.py"
SAF = "CryptoHighway/NewComponents/Crypto/SK24SaatDegisim.swift"
DEPO = "CryptoHighway/ViewModel/MarketVM/PriceStore.swift"
YOKLAMA = "CryptoHighway/Service/RealTime/PriceTickService.swift"
MVM = "CryptoHighway/ViewModel/MarketViewModel.swift"

MUTANTLAR = [
    # D — defter davranışı (swiftc'de koşar)
    ("M1 alansız okuma açılışı siler (X350'nin ilk kusuru)", SAF,
     "guard let acilis, let pencereBasi, acilis.isFinite, acilis > 0, pencereBasi.isFinite, pencereBasi > 0 else { return false }",
     "guard let acilis, let pencereBasi, acilis.isFinite, acilis > 0, pencereBasi.isFinite, pencereBasi > 0 else { fiyatlar[sembol] = nil; kayitlar[sembol] = nil; return true }", "D"),
    ("M2 aynı pencere başı yaşı tazeler (bayat kayıt hep taze görünür)", SAF, "pencereBasi <= var_.pencereBasi { return false }", "pencereBasi < var_.pencereBasi { return false }", "D"),
    ("M3 eski pencere başı yazar (yarışan yanıt)", SAF, "        if let var_ = kayitlar[sembol], pencereBasi <= var_.pencereBasi { return false }\n", "", "D"),
    ("M4 yaş sınırı yok: açılış süresiz tutulur (denetim tur 10 § 1)", SAF, "where simdi - kayit.gorulme > Self.yasSiniriSn { giden.append(sembol) }",
     "where simdi - kayit.gorulme > .infinity { giden.append(sembol) }", "D"),
    ("M5 yaş sınırı tek tur", SAF, "static let yasSiniriSn: TimeInterval = 2 * sunucuTazelemeSn", "static let yasSiniriSn: TimeInterval = sunucuTazelemeSn", "D"),
    ("M6 tazeleme eşiği keyfî (300 sn)", SAF, "static let sunucuTazelemeSn: TimeInterval = 60", "static let sunucuTazelemeSn: TimeInterval = 300", "A"),
    ("M7 yaş sınırı keyfî sayı (aynı değer, türetme yok)", SAF, "static let yasSiniriSn: TimeInterval = 2 * sunucuTazelemeSn", "static let yasSiniriSn: TimeInterval = 120", "A"),
    ("M8 bırakılan sembol okuma istemez", SAF, "            birakilanlar.insert(sembol)\n", "", "D"),
    ("M9 geri gelen sembol bırakılanlarda kalır", SAF, "        birakilanlar.remove(sembol)\n", "", "D"),
    ("M10 kaydı olmayan sembol tazelenmeli değil", SAF, "yas(sembol, simdi: simdi).map { $0 > Self.sunucuTazelemeSn } ?? true", "yas(sembol, simdi: simdi).map { $0 > Self.sunucuTazelemeSn } ?? false", "D"),
    ("M11 bırakılan açılışın fiyatı kalır", SAF, "            kayitlar[sembol] = nil\n            fiyatlar[sembol] = nil\n", "            kayitlar[sembol] = nil\n", "D"),
    ("M12 defter hep okuma ister (istek seli)", SAF, "kayitlar.values.contains { simdi - $0.gorulme > Self.sunucuTazelemeSn }", "!kayitlar.isEmpty", "D"),
    ("M13 tazeleme eşiği yaşı saymaz (hiç yeniden okutmaz)", SAF, "yas(sembol, simdi: simdi).map { $0 > Self.sunucuTazelemeSn } ?? true", "yas(sembol, simdi: simdi).map { _ in false } ?? true", "D"),
    ("M14 yarım alan yazılır", SAF, "guard let acilis, let pencereBasi, acilis.isFinite, acilis > 0, pencereBasi.isFinite, pencereBasi > 0 else { return false }",
     "guard let acilis, acilis.isFinite, acilis > 0 else { return false }\n        let pencereBasi = pencereBasi ?? 1", "D"),
    # G — sembol geçişi davranışı (swiftc'de koşar)
    ("M15 geçiş geçersiz fiyatı süzmez", SAF, "let fiyat = depoFiyati.flatMap { $0.isFinite && $0 > 0 ? $0 : nil } ?? 0", "let fiyat = depoFiyati ?? 0", "G"),
    ("M16 geçiş geçersiz açılışı süzmez", SAF, "let referans = depoAcilisi.flatMap { $0.isFinite && $0 > 0 ? $0 : nil }", "let referans = depoAcilisi", "G"),
    ("M17 açılış varken depo yüzdesi alınır", SAF, "let depodan = referans == nil ? depoYuzdesi.flatMap { $0.isFinite ? $0 : nil } : nil",
     "let depodan = depoYuzdesi.flatMap { $0.isFinite ? $0 : nil }", "G"),
    ("M18 NaN depo yüzdesi alınır", SAF, "let depodan = referans == nil ? depoYuzdesi.flatMap { $0.isFinite ? $0 : nil } : nil", "let depodan = referans == nil ? depoYuzdesi : nil", "G"),
    ("M19 geçiş hep «bilinen»", SAF, "var bilinen: Bool { SK24SaatDegisim.bilinen(referans: referans, canli: fiyat, gelenYuzdeVar: depodanYuzde != nil) }", "var bilinen: Bool { true }", "G"),
    ("M20 geçiş fiyat yokken eski bir fiyat uydurur (X353 kusuru)", SAF, "let fiyat = depoFiyati.flatMap { $0.isFinite && $0 > 0 ? $0 : nil } ?? 0",
     "let fiyat = depoFiyati.flatMap { $0.isFinite && $0 > 0 ? $0 : nil } ?? 64901", "G"),
    # B — bağ: uygulama saf tipleri kullanıyor
    ("M21 depo açılışı defter dışı sözlükte tutar (yaşsız)", DEPO, "    var gun24Acilis: [String: Double] { acilisDefteri.fiyatlar }\n",
     "    private(set) var gun24Acilis: [String: Double] = [:]\n", "B"),
    ("M22 okumada bayat açılış bırakılmaz", DEPO, "var degisti = yaslananlariBirak(simdi: simdi, next: &next)", "var degisti = false", "B"),
    ("M23 bırakılan açılışın yüzdesi kalır", DEPO, "        for sembol in giden where next[sembol] != nil { next[sembol]?.changePercent = sonGelenYuzde[sembol] }\n", "", "B"),
    ("M24 yaş denetimi her saniye yayınlar (HIZ)", DEPO, "        if yaslananlariBirak(simdi: simdi, next: &next) {\n            tickers = next",
     "        _ = yaslananlariBirak(simdi: simdi, next: &next)\n        do {\n            tickers = next", "B"),
    ("M25 son gelen yüzde saklanmaz", DEPO, "            sonGelenYuzde[g.symbol] = g.pct\n", "", "B"),
    ("M26 yaş yoklaması sıklık kapısız (saniyede bir istek)", YOKLAMA, ",\n              simdi - sonYuzdeOkumaAn >= Double(yuzdeKadansi) * interval else { return }", " else { return }", "B"),
    ("M27 yaş yoklaması uçan okumayı beklemez", YOKLAMA, "guard yuzdeCancellable == nil, !acilisYenidenOkumaBekliyor,", "guard !acilisYenidenOkumaBekliyor,", "B"),
    ("M28 stopPolling yeniden okuma bayrağını bırakmaz", YOKLAMA, "        buOkumaYeniden = false   // X350", "        // X350", "B"),
    ("M29 okuma anı yazılmaz", YOKLAMA, "        sonYuzdeOkumaAn = Date().timeIntervalSince1970\n", "", "B"),
    ("M30 yoklama depoya sormaz", YOKLAMA, "guard PriceStore.shared.acilisYasiniDenetle(simdi: simdi) else { return }", "guard PriceStore.shared.acilisTazelenmeli(\"BTC\", simdi: simdi) else { return }", "B"),
    ("M31 model yaşı 1 sn saatinde yoklamaz", MVM, "                self?.acilisYasiniYokla()\n", "", "B"),
    ("M32 model ekran kapalıyken de yoklar", MVM, "        guard isStarted || yoklamaGorunurlugu.acik else { return }\n        PriceTickService.shared.acilislariYokla()", "        PriceTickService.shared.acilislariYokla()", "B"),
    ("M33 start açılışların yaşını denetlemez", MVM, "        PriceTickService.shared.acilislariYokla()\n        // X346 + X353:", "        // X346 + X353:", "B"),
    ("M34 yaş fiyat tikinde yoklanır (HIZ)", MVM, "                self.applyTickToCandles(price: price)\n                self.tazelikYaz()\n",
     "                self.applyTickToCandles(price: price)\n                self.tazelikYaz()\n                self.acilisYasiniYokla()\n", "B"),
    ("M35 semboleGec saf işlevin fiyatını uygulamaz", MVM, "if lastPrice != g.fiyat { lastPrice = g.fiyat }",
     "if let f = depo.tickers[yeni]?.price, lastPrice != f { lastPrice = f }", "B"),
    ("M36 semboleGec saf işlevi çağırmaz", MVM, "let g = SK24SaatDegisim.sembolGecisi(depoFiyati: depo.tickers[yeni]?.price, depoAcilisi: depo.gun24Acilis[yeni],",
     "let g = SK24SaatDegisim.sembolGecisi(depoFiyati: lastPrice, depoAcilisi: depo.gun24Acilis[yeni],", "B"),
    ("M37 model bırakılan açılışı bırakmaz (1 sn)", MVM, "        PriceTickService.shared.acilislariYokla()\n        bayatAcilisiBirak()\n", "        PriceTickService.shared.acilislariYokla()\n", "B"),
    ("KONTROL yorum satırı", SAF, "/// Depodaki Binance 24 sa açılışlarının defteri.", "/// Depodaki Binance 24 sa açılışlarının defteri (kontrol).", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X350_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=600)
    return p.returncode, p.stdout.strip()


def yalniz_swift(dizin: str, adlar: list[str]) -> list[str]:
    return [a for a in adlar if not os.path.isdir(os.path.join(dizin, a)) and not a.endswith(".swift")]


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x350-mut-") as d:
        kopya = Path(d)
        shutil.copytree(KOK / "CryptoHighway", kopya / "CryptoHighway", ignore=yalniz_swift)
        k, c = kos(kopya)
        print(f"M0 temiz kopya exit={k}  {c.splitlines()[-1][:110] if c else ''}")
        if k != 0:
            print(c)
            return 1
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            p = kopya / dosya
            t = p.read_text(encoding="utf-8")
            if eski not in t:
                print(f"🔴 {ad}: çapa yok ({dosya})")
                continue
            p.write_text(t.replace(eski, yeni, 1), encoding="utf-8")
            k, c = kos(kopya)
            p.write_text(t, encoding="utf-8")
            son = c.splitlines()[-1][:100] if c else ""
            ok = (k == 0) if beklenen is None else (k != 0 and any(l.strip().startswith(beklenen + " ") for l in c.splitlines()))
            tamam += ok
            print(f"{'✅' if ok else '🔴'} {ad} → exit={k} {('(' + beklenen + ')') if beklenen else '(kontrol)'} {son}")
    print(f"TOPLAM {tamam}/{len(MUTANTLAR)}")
    return 0 if tamam == len(MUTANTLAR) else 1


if __name__ == "__main__":
    raise SystemExit(main())
