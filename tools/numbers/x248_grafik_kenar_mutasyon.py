#!/usr/bin/env python3
"""X248 + X249 GRAFİK KENAR · SESSİZ COİN TAZELİK — mutasyon koşusu (2026-11-14) · tools/numbers/x248_grafik_kenar_guard.py

`CryptoHighway` Swift dosyalarının GEÇİCİ kopyası bozulur; nöbet `SK_X248_KOK=<kopya>` ile koşar ve beklenen yasayla
KIRMIZI (V1 için ÖLÇÜLEMEDİ) olmalı. KONTROL'ler yeşil kalır. Depoya YAZILMAZ. Bu dosya nöbet değildir: kuyruğu
`raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x248_grafik_kenar_guard.py"
G = "CryptoHighway/NewComponents/Crypto/TradingChart.swift"
F = "CryptoHighway/SK/Terminal/SKFiyatGrafigi.swift"
T = "CryptoHighway/SK/Train/SKTrainGrafigi.swift"
P = "CryptoHighway/SK/Terminal/SKPazarListesi.swift"
K = "CryptoHighway/SK/Terminal/SKTerminalKoku.swift"

YUKLEME = ("            lightweightCharts.applyOptions(options: LCChartOptions(timeScale: LCTimeScaleOpts(\n"
           "                tickMarkFormatter: .javaScript(SKEksenJS.tamEtiket))))\n")
SON_TIK = ("            if let tik, let yasMs {\n                return AppLocale.t(\"sk.terminal.sonGorulen\", "
           "SKSanalDolar.fiyat(tik.price, dil: dil), yasMs / 1000)\n            }\n")
CEV_TIK = ("SKGrafikSonNokta.tikten(tik, yasMs: yasMs, simdi: simdi) ?? SKGrafikSonNokta.ortak.oku(sembol)",
           "SKGrafikSonNokta.ortak.oku(sembol)")
SOLUK = "sonDegerSolukHex: sonIslem && !cevrimdisi ? SKGrafikCanlilikKatmani.solukRenk : nil)"
# X272: Terminal de Train'in saf kuralını çağırır.
F_SOLUK = ("sonDegerSolukHex: SKTrainGrafikSunum.sonDegerSoluk(sonIslem: sonIslem, cevrimdisi: cevrimdisi,\n"
           "                                                                            perp: false, canliMark: nil,\n"
           "                                                                            canliTikUygulandi: canliTikUygulandi)\n"
           "                             ? SKGrafikCanlilikKatmani.solukRenk : nil)")

MUTANTLAR = [
    # E1 · fiyat ekseni tam etiket
    ("M1 entireTextOnly false", G, "            entireTextOnly: true\n", "            entireTextOnly: false\n", "E1"),
    ("M2 entireTextOnly yok", G, ",\n            entireTextOnly: true\n", "\n", "E1"),
    # E2 · zaman ekseni kurulumu
    ("M3 yüklemede kurulmaz", G, YUKLEME, "", "E2"),
    ("M4 her güncellemede de kurulur", G, "        // X249 (S9b): yalnız hâl değişince",
     "        uiView.applyOptions(options: LCChartOptions(timeScale: LCTimeScaleOpts(tickMarkFormatter: .javaScript(SKEksenJS.tamEtiket))))\n"
     "        // X249 (S9b): yalnız hâl değişince", "E2"),
    # J1 · davranış (jsc)
    ("M5 sol pay yok sayılır", G, "l<-1||", "l<-100||", "J1"),
    ("M6 ölçek (3x) unutulur", G, "r>this.canvas.width/k+1", "r>this.canvas.width+1", "J1"),
    ("M7 her hizadaki metin süzülür", G, "if(this.textAlign==='center')", "if(true)", "J1"),
    ("M8 iki kez sarar", G, "if(!C.skTamEtiket)", "if(true)", "J1"),
    ("M9 biçimleyici boş dize döner", G, "return function(){return null;};})()", "return function(){return '';};})()", "J1"),
    ("M10 boş biçimleyici sayı yazar", G, "return function(){return '';};})()\"", "return function(p){return String(p);};})()\"", "J1"),
    ("M11 sağ kenar sınaması yok", G, "if(l<-1||r>this.canvas.width/k+1)return;", "if(l<-1)return;", "J1"),
    # E3 · boş seride eksen
    ("M12 eksen boşaltılmaz", G, "                    coordinator.eksenBosalt()\n", "", "E3"),
    ("M13 eksen unutulmaz", G, "            eksen = nil\n            eksenBos = true\n", "            eksenBos = true\n", "E3"),
    ("M14 eksenBos sıfırlanmaz", G, "            cizilenGizle = eksenGizle\n            eksenBos = false\n",
     "            cizilenGizle = eksenGizle\n", "E3"),
    ("M15 boş biçimleyici yerine normal", G, "priceFormatter: .javaScript(SKEksenJS.bosBicimleyici)",
     "priceFormatter: .javaScript(SKEksenJS.bicimleyici(hane: 2, dil: dil))", "E3"),
    # K1 · sessizde yükleniyor
    ("M16 sessiz dal mumsuz da girilir", F, "        if durum == .sonIslem, mumVar {", "        if durum == .sonIslem {", "K1"),
    # K2 · tek kaynak
    ("M17 sessiz satır grafiğin noktasını okur", F, SON_TIK, "", "K2"),
    ("M18 çevrimdışı satır grafiğin noktasını okur", F, CEV_TIK[0], CEV_TIK[1], "K2"),
    ("M18b tikten yaşı kesirli yazar", F, "an: simdi.timeIntervalSince1970 - Double(yasMs / 1000))", "an: simdi.timeIntervalSince1970 - Double(yasMs) / 1000)", "K2"),
    # 7f5936dcd (#469): LAST TRADE dalı `fiyatDurumu(…, sarar:)` işlevine taşındı (girinti 12/16); kural aynı
    ("M19 başlık önce grafiği okur", K, "            if tik != nil, let yasMs {\n                SKYuzeyDurumu(metin: AppLocale.t(\"sk.terminal.sonGorulenKisa\"",
     "            if let n = SKGrafikSonNokta.ortak.oku(sembol) { SKYuzeyDurumu(metin: SKGrafikSonNokta.baslikSatiri(n), sarar: sarar) }\n"
     "            if tik != nil, let yasMs {\n                SKYuzeyDurumu(metin: AppLocale.t(\"sk.terminal.sonGorulenKisa\"", "K2"),
    # K3 · soluk son değer
    ("M20 Terminal soluk renk vermez", F, F_SOLUK, "sonDegerSolukHex: nil)", "K3"),
    # X267
    ("M20b Train perp canlısız canlı renk", T, "        return sonIslem || !canliTikUygulandi || (perp && canliMark == nil)\n",
     "        return sonIslem || !canliTikUygulandi\n", "K3"),
    ("M20c Train eski sessiz-yalnız çağrı", T, "sonDegerSolukHex: SKTrainGrafikSunum.sonDegerSoluk(sonIslem: sonIslem, cevrimdisi: cevrimdisi,\n"
     "                                                                            perp: kaynak.perp, canliMark: kaynak.canliMark,\n"
     "                                                                            canliTikUygulandi: canliTikUygulandi)\n"
     "                             ? SKGrafikCanlilikKatmani.solukRenk : nil)", SOLUK, "K3"),
    ("M21 Train sessiz bağı yok", T, ", sonIslem: $sonIslem)", ")", "K3"),
    ("M22 katman her tikte yazar", F, "            .onChange(of: durum == .sonIslem, initial: true) { _, v in\n",
     "            .onChange(of: tik?.price, initial: true) { _, _ in let v = durum == .sonIslem\n", "K3"),
    ("M23 LIVE'da da çizgiye dokunur", G, "            if uygulananSonDeger != nil { sonDegerCizgisiniTasi() }\n",
     "            sonDegerCizgisiniTasi()\n", "K3"),
    ("M24 parametre yok", G, "    var sonDegerSolukHex: String? = nil\n", "    var sonDegerSolukRengi: String? = nil\n", "K3"),
    # C1 · çip adı yerinde
    ("M25 ad tazelik yazısına geçer", P, "                        Text(ad)\n",
     "                        Text(sonGorulen ? AppLocale.t(\"sk.terminal.sonGorulenKisa\", (yasMs ?? 0) / 1000)\n"
     "                                        : ad)\n", "C1"),
    ("M26 yaş genişliğe girer", P, "                                .frame(width: 0, alignment: .trailing)\n", "", "C1"),
    # P1 · perf
    ("M27 şeride saniyelik saat", P, "import SwiftUI\n",
     "import SwiftUI\nlet x248Saat = Timer.publish(every: 1, on: .main, in: .common)\n", "P1"),
    ("M28 grafiğe TimelineView", F, "    var body: some View {\n        grafik\n",
     "    var body: some View {\n        TimelineView(.periodic(from: .now, by: 1)) { _ in EmptyView() }\n        grafik\n", "P1"),
    # V1
    ("M29 grafik dosyası yok", G, None, None, "V1"),
    ("M30 tamEtiket sabiti yok", G, "    static let tamEtiket = ", "    static let tamEtiketJS = ", "V1"),
]

KONTROLLER = [
    ("K1 yorumda Timer", P, "import SwiftUI\n", "import SwiftUI\n// eski: Timer.publish(every: 1) yoktu\n"),
    ("K2 yorumda kurulumda tamEtiket", G, "        options.localization = LocalizationOptions(locale: SKEksenJS.yerel(dil))\n",
     "        options.localization = LocalizationOptions(locale: SKEksenJS.yerel(dil))\n        // tamEtiket burada DEĞİL (WKErrorDomain 5)\n"),
]


def kos(kok: Path) -> int:
    env = dict(os.environ, SK_X248_KOK=str(kok))
    return subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True, text=True, timeout=300).returncode


def kopya(hedef: Path) -> None:
    for p in (KOK / "CryptoHighway").rglob("*.swift"):
        q = hedef / p.relative_to(KOK)
        q.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(p, q)


def bozul(kok: Path, dosya: str, eski, yeni) -> bool:
    p = kok / dosya
    if eski is None:
        p.unlink()
        return True
    s = p.read_text(encoding="utf-8")
    if s.count(eski) != 1:
        return False
    p.write_text(s.replace(eski, yeni), encoding="utf-8")
    return True


def main() -> int:
    ok, toplam = 0, len(MUTANTLAR) + len(KONTROLLER) + 1
    with tempfile.TemporaryDirectory(prefix="x248-mut-") as t:
        temiz = Path(t) / "temiz"
        kopya(temiz)
        rc = kos(temiz)
        print(f"  {'✓' if rc == 0 else '✕'} K0 temiz kopya yeşil (rc={rc})", flush=True)
        ok += rc == 0
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            d = Path(t) / ad.split()[0]
            shutil.copytree(temiz, d)
            if not bozul(d, dosya, eski, yeni):
                print(f"  ✕ {ad}: çapa bulunamadı", flush=True)
                continue
            rc = kos(d)
            istenen = 2 if beklenen == "V1" else 1
            print(f"  {'✓' if rc == istenen else '✕'} {ad} → {beklenen} (rc={rc}, beklenen {istenen})", flush=True)
            ok += rc == istenen
            shutil.rmtree(d, ignore_errors=True)
        for ad, dosya, eski, yeni in KONTROLLER:
            d = Path(t) / ad.split()[0]
            shutil.copytree(temiz, d)
            if not bozul(d, dosya, eski, yeni):
                print(f"  ✕ {ad}: çapa bulunamadı", flush=True)
                continue
            rc = kos(d)
            print(f"  {'✓' if rc == 0 else '✕'} {ad} yeşil kalır (rc={rc})", flush=True)
            ok += rc == 0
            shutil.rmtree(d, ignore_errors=True)
    print(f"MUTASYON {ok}/{toplam}")
    return 0 if ok == toplam else 1


if __name__ == "__main__":
    raise SystemExit(main())
