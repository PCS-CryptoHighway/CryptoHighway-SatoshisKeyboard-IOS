#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — `x381_son_fiyat_guard.py` (X381 · sk-orkestra #400, 2026-11-19)

  M1  damga yok sayılır (her çerçeve geliş anı)             → D
  M2  ileri damga geliş anını aşar                           → D
  M3  okunamayan damga geliş anı sayılır                     → D
  M4  yaş eksiye düşer · M4b damgasız kayıt 0 yaşında        → D
  M5  eski damga yeni kaydı ezer                             → D
  M6  `USDT` eki temizlenmez                                 → D
  M7  soket `asOf`u okumaz · M7b defter yayından sonra yazılır · M7c defter hiç yazılmaz · M7d anahtar büyütülmez → R
  M8  tik saati «şimdi» yazar · M8b geri sarar · M8c akış nabzı «şimdi» → S
  M9  tik saati tohumlanmaz · M9b çerçeve işlenmez           → S
  M11 soket eski satıra döner (null damga anahtarı siler) · M11c ISO metin okunmaz → A · M11b `.some` yazımı düşer → R (davranışça eşdeğer) (denetim 3 Ş1)
  M10 depo anı geliş anı · M10b depo tohumlanmaz · M10c / M10d çerçevenin fiyatı yazılır · M10e an ayrı okumadan → P

Dosyalar GERÇEKTEN değiştirilir ve her koşudan sonra bayt bayt geri konur. Koşarken dosya düzenlenmez; alarmla kesilmez.
"""
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
U = KOK / "CryptoHighway"
NOBET = KOK / "tools/numbers/x381_son_fiyat_guard.py"
DEFTER = U / "SK/Cekirdek/SKSonFiyatDefteri.swift"
SOKET = U / "Service/RealTime/RealTimeService.swift"
BESLEME = U / "SK/Terminal/SKTerminalBesleme.swift"
DEPO = U / "ViewModel/MarketVM/PriceStore.swift"
KORUNAN = [DEFTER, SOKET, BESLEME, DEPO]

YAZ = ("                        SKSonFiyatDefteri.ortak.yaz(fiyatlar: buyuk, asOfMs: asOf,\n"
       "                                                    gelisMs: Date().timeIntervalSince1970 * 1000)\n")
YAYIN = "                        marketPriceUpdates.send(prices)\n"

MUT = [
    ("M1 damga yok sayılır", DEFTER, "        guard asOfVar else { return gelisMs }\n", "        guard !asOfVar, asOfVar else { return gelisMs }\n", "D"),
    ("M2 ileri damga aşar", DEFTER, "        return min(a, gelisMs)\n", "        return a\n", "D"),
    ("M3 okunamayan damga geliş anı", DEFTER, "        guard let a = asOfMs, a.isFinite, a > 0 else { return 0 }\n",
     "        guard let a = asOfMs, a.isFinite, a > 0 else { return gelisMs }\n", "D"),
    ("M4 yaş eksiye düşer", DEFTER, "        guard y > 0 else { return 0 }\n", "", "D"),
    ("M4b damgasız kayıt 0 yaşında", DEFTER, "        guard anMs.isFinite, anMs > 0, simdiMs.isFinite else { return Int.max }\n",
     "        guard anMs.isFinite, anMs > 0, simdiMs.isFinite else { return 0 }\n", "D"),
    ("M5 eski damga ezer", DEFTER, "            if let eski = kayitlar[s], eski.anMs > an { continue }\n", "", "D"),
    ("M6 USDT temizlenmez", DEFTER, '            .replacingOccurrences(of: "USDT", with: "")\n', "", "D"),
    ("M7 soket asOf okumaz", SOKET, '                        if let ham = payload["asOf"] as? [String: Any] {\n',
     '                        if let ham = payload["asOfYok"] as? [String: Any] {\n', "R"),
    ("M7d defter anahtarı büyütülmez", SOKET, "buyuk[key.buyukHarf(.kod)] = value", "buyuk[key] = value", "R"),
    ("M7b defter yayından sonra", SOKET, YAZ + YAYIN, YAYIN + YAZ, "R"),
    ("M7c defter yazılmaz", SOKET, YAZ, "", "R"),
    ("M8 tik saati şimdi", BESLEME, "            sonTik[s] = max(sonTik[s] ?? an, an)\n", "            sonTik[s] = simdi\n", "S"),
    ("M8b geri sarar", BESLEME, "            sonTik[s] = max(sonTik[s] ?? an, an)\n", "            sonTik[s] = an\n", "S"),
    ("M8c akış nabzı şimdi", BESLEME, "            sonAkisMesaji = max(sonAkisMesaji ?? an, an)\n", "            sonAkisMesaji = simdi\n", "S"),
    ("M9 tik saati tohumlanmaz", BESLEME, "        isle(Array(SKSonFiyatDefteri.ortak.hepsi().keys))\n", "", "S"),
    ("M9b çerçeve işlenmez", BESLEME, "MainActor.assumeIsolated { self?.isle(fiyatlar.keys.map { $0 }) }", "_ = (self, fiyatlar)", "S"),
    ("M10 depo anı geliş anı", DEPO, "                    let simdi = min(gelis, kayit.map { $0.anMs / 1000 } ?? gelis)\n",
     "                    let simdi = gelis\n", "P"),
    ("M10c depo çerçevenin fiyatını yazar (an defterden)", DEPO, "                    let price = kayit?.fiyat ?? price   // çerçevenin fiyatını gölgeler: aşağısı yalnız kaydın fiyatını görür\n", "", "P"),
    ("M10d kaydın fiyatı yazımdan SONRA okunur", DEPO, "                    let kayit = SKSonFiyatDefteri.ortak.oku(base)\n                    let price = kayit?.fiyat ?? price   // çerçevenin fiyatını gölgeler: aşağısı yalnız kaydın fiyatını görür\n                    let simdi = min(gelis, kayit.map { $0.anMs / 1000 } ?? gelis)\n",
     "                    let kayit = SKSonFiyatDefteri.ortak.oku(base)\n                    let simdi = min(gelis, kayit.map { $0.anMs / 1000 } ?? gelis)\n", "P"),
    ("M10e an ayrı okumadan (iki okuma arasında kayıt değişebilir)", DEPO, "let simdi = min(gelis, kayit.map { $0.anMs / 1000 } ?? gelis)",
     "let simdi = min(gelis, SKSonFiyatDefteri.ortak.oku(base).map { $0.anMs / 1000 } ?? gelis)", "P"),
    ("M11 soket eski satıra döner (null anahtarı siler)", SOKET, "asOf[key.buyukHarf(.kod)] = .some(SKSonFiyatDefteri.damgaMs(value))",
     "asOf[key.buyukHarf(.kod)] = (value as? NSNumber)?.doubleValue", "A"),
    # M11b davranışça EŞDEĞER (işlevin `Double?` dönüşü `.some`a yükselir; anahtar kalır) — yalnız yazım kuralı R yakalar:
    # açık `.some` yazımı, satır optional zincire döndüğünde anahtarı sessizce silmesin diye zorunlu.
    ("M11b `.some` yazımı düşer", SOKET, "asOf[key.buyukHarf(.kod)] = .some(SKSonFiyatDefteri.damgaMs(value))",
     "asOf[key.buyukHarf(.kod)] = SKSonFiyatDefteri.damgaMs(value)", "R"),
    ("M11c ISO metin damga okunmaz", DEFTER, "        guard let s = ham as? String else { return nil }\n",
     "        guard let s = ham as? String, s.isEmpty else { return nil }\n", "A"),
    ("M10b depo tohumlanmaz", DEPO, "        if !tohum.isEmpty { isle(tohum) }\n", "", "P"),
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
    print(f"{'✅' if tamam else '🔴'} X381 SON FİYAT MUTASYON {sum(sonuc)}/{len(sonuc)} · geri yüklemede nöbet "
          f"{'YEŞİL' if rc == 0 else 'KIRMIZI'}")
    return 0 if tamam else 1


if __name__ == "__main__":
    raise SystemExit(main())
