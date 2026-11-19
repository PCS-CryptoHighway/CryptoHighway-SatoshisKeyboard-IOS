#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — `x381_grafik_on_yukleme_guard.py` (X381, 2026-11-19)

  M1  ömür aralığın tamamı (60 sn)                         → D
  M2  ömür sınırı dışarıda (`<`)                            → D
  M3  piyasa karşılaştırması yok                            → D
  M4  eksi yaş geçerli                                      → D
  M5  `al` geçerli görevi bırakır (iptal edilen tüketir)    → A
  M6  `al` geçerliliğe bakmadan verir · M6b geçersiz tutulan kalır · M6c `birak` bırakmaz → A
  M7  `baslat` her çağrıda yeni istek atar                  → B
  M8  `baslat` başka mum sayısı ister                       → B
  M9  `baslat` oturumsuz ağa çıkar                          → B
  M10 Classic kabukta da başlar                             → B
  M11 açılış ön yüklemeyi bekler · M11b erken dinleme çağrılmaz → B
  M11c tik saati kurulmaz · M11d fiyat deposu kurulmaz      → E
  M12 `yukle` hatada kendi isteğine düşmez (`try`)          → Y
  M13 `yukle` iptali yoklamaz · M13b okuyan bırakır · M13c · M13d düzeltme doğunca bırakmaz → Y
  M14 `yukle` kendi isteğini atmaz (ön yükleme yoksa boş)   → Y

Dosyalar GERÇEKTEN değiştirilir ve her koşudan sonra bayt bayt geri konur. Koşarken dosya düzenlenmez; alarmla kesilmez.
"""
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
U = KOK / "CryptoHighway"
NOBET = KOK / "tools/numbers/x381_grafik_on_yukleme_guard.py"
GRAFIK = U / "SK/Terminal/SKFiyatGrafigi.swift"
KOORDINATOR = U / "Coordinators/AppCoordinator.swift"
BESLEME = U / "SK/Terminal/SKTerminalBesleme.swift"
KORUNAN = [GRAFIK, KOORDINATOR, BESLEME]

GECERLI = "istenen == tutulan && yasSn.isFinite && yasSn >= 0 && yasSn <= onYuklemeOmruSn"
KAPI = "                    guard SKKabukSecimi.ortak.mod == .sk else { return }\n"
BASLAT = "                    SKGrafikOnYukleme.baslat(sembol: SKTerminalDurumu.ortak.sembol)\n"
KENDI = '                    ham = try await SKPiyasaServisi.ortak.klines(sembol: sembol, aralik: "1m", limit: SKFiyatGrafikSunum.mumSayisi)'

MUT = [
    ("M1 ömür 60 sn", GRAFIK, "static let onYuklemeOmruSn: Double = aralikSn / 2", "static let onYuklemeOmruSn: Double = aralikSn", "D"),
    ("M2 sınır dışarıda", GRAFIK, GECERLI, GECERLI.replace("yasSn <= onYuklemeOmruSn", "yasSn < onYuklemeOmruSn"), "D"),
    ("M3 piyasa bakılmaz", GRAFIK, GECERLI, GECERLI.replace("istenen == tutulan && ", ""), "D"),
    ("M4 eksi yaş geçerli", GRAFIK, GECERLI, GECERLI.replace("yasSn >= 0 && ", ""), "D"),
    ("M5 `al` geçerliyi bırakır (okuyan tüketir)", GRAFIK, "        guard let t = tutulan else { return nil }\n        let yas",
     "        guard let t = tutulan else { return nil }\n        tutulan = nil\n        let yas", "A"),
    ("M6 geçerlilik yok", GRAFIK,
     "guard SKFiyatGrafikSunum.onYuklemeGecerli(istenen: sembol, tutulan: t.sembol, yasSn: yas) else {",
     "guard yas == yas else {", "A"),
    ("M6b geçersiz tutulan kalır", GRAFIK, "            tutulan = nil\n            return nil\n", "            return nil\n", "A"),
    ("M6c birak bırakmaz", GRAFIK, "static func birak() { tutulan = nil }", "static func birak() {}", "A"),
    ("M7 her çağrıda istek", GRAFIK, "guard tutulan == nil, Auth.auth().currentUser != nil,", "guard Auth.auth().currentUser != nil,", "B"),
    ("M8 başka mum sayısı", GRAFIK,
     '            try await SKPiyasaServisi.ortak.klines(sembol: sembol, aralik: "1m", limit: SKFiyatGrafikSunum.mumSayisi)',
     '            try await SKPiyasaServisi.ortak.klines(sembol: sembol, aralik: "1m", limit: SKFiyatGrafikSunum.gorunurMum)', "B"),
    ("M9 oturumsuz istek", GRAFIK, "guard tutulan == nil, Auth.auth().currentUser != nil, APIConfig.adres != nil",
     "guard tutulan == nil, APIConfig.adres != nil", "B"),
    ("M10 Classic'te de", KOORDINATOR, KAPI, "", "B"),
    ("M11 açılış bekler", KOORDINATOR, BASLAT, BASLAT + "                    _ = try? await SKGrafikOnYukleme.al(sembol: SKTerminalDurumu.ortak.sembol)?.value\n", "B"),
    ("M11b erken dinleme çağrılmaz", KOORDINATOR, "                    SKTerminalBesleme.erkenDinle()\n", "", "B"),
    ("M11c tik saati kurulmaz", BESLEME, "        _ = PriceStore.shared\n        _ = SKTerminalBeslemeSaati.ortak\n", "        _ = PriceStore.shared\n", "E"),
    ("M11d fiyat deposu kurulmaz", BESLEME, "        _ = PriceStore.shared\n        _ = SKTerminalBeslemeSaati.ortak\n", "        _ = SKTerminalBeslemeSaati.ortak\n", "E"),
    ("M12 hatada düşmez", GRAFIK, "hazir = try? await on.value", "hazir = try await on.value", "Y"),
    ("M13 iptal yoklanmaz", GRAFIK, "                    try Task.checkCancellation()\n                }\n",
     "                }\n", "Y"),
    ("M13b okuyan bırakır", GRAFIK, "                    try Task.checkCancellation()\n                }\n",
     "                    try Task.checkCancellation()\n                    SKGrafikOnYukleme.birak()\n                }\n", "Y"),
    ("M13c düzeltme bırakmaz", GRAFIK, ".onChange(of: duzeltme) { _, d in if d != nil { SKGrafikOnYukleme.birak() } }",
     ".onChange(of: duzeltme) { _, d in if d != nil { } }", "Y"),
    ("M13d düzeltme düşünce bırakır (doğunca değil)", GRAFIK, ".onChange(of: duzeltme) { _, d in if d != nil { SKGrafikOnYukleme.birak() } }",
     ".onChange(of: duzeltme) { _, d in if d == nil { SKGrafikOnYukleme.birak() } }", "Y"),
    ("M14 kendi isteği yok", GRAFIK, KENDI, "                    ham = []", "Y"),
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
    print(f"{'✅' if tamam else '🔴'} X381 GRAFİK ÖN YÜKLEME MUTASYON {sum(sonuc)}/{len(sonuc)} · geri yüklemede nöbet "
          f"{'YEŞİL' if rc == 0 else 'KIRMIZI'}")
    return 0 if tamam else 1


if __name__ == "__main__":
    raise SystemExit(main())
