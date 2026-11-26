"""
`grafik_cevrimdisi_guard` mutasyon sınavı (Blok 258 · KARAR 97).

Kaynağı GEÇİCİ bir kopyaya alır (çalışma ağacına yazmaz — eşzamanlı düzenleme
kaybı dersi), her mutasyonu tek tek uygular ve nöbetin KIRMIZI döndüğünü
ölçer. Önce mutasyonsuz kopyada YEŞİL olmalı. Çapa kaynakta yoksa mutasyon
"KURULAMADI" sayılır ve sınav kırmızıdır.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/grafik_cevrimdisi_guard.py"

MUTASYONLAR = [
    ("M1 başlık iz kodu yine tek başına", "CryptoHighway/SK/Terminal/SKTerminalKoku.swift",
     # #518: 7f5936dcd (#469) başlık durum satırları sarar (`sarar:`) ve girinti 16'ya indi → çapa bugünkü satır.
     '                SKYuzeyDurumu(metin: AppLocale.t("sk.terminal.grafik.canliYok", value: "OFFLINE · no live data"), sarar: sarar)\n',
     ""),
    ("M2 başlık grafiğin son noktasını okumaz", "CryptoHighway/SK/Terminal/SKTerminalKoku.swift",
     # #518: X135 `.sonIslem` dalı aynı satırı taşıyor (çapa 2 kez) → OFFLINE dalının KARAR 97 yorumuyla tekil.
     "} else if let n = SKGrafikSonNokta.ortak.oku(sembol) {\n                // KARAR 97: WS tiki yoksa",
     "} else if let n = Optional<SKGrafikSonNokta.Nokta>.none {\n                // KARAR 97: WS tiki yoksa"),
    ("M3 katman yine yalnız «canlı fiyat yok»", "CryptoHighway/SK/Terminal/SKFiyatGrafigi.swift",
     # X249: OFFLINE satırı önce başlığın tikinden (`tikten`), yoksa grafiğin noktasından.
     "if mumVar, let n = SKGrafikSonNokta.tikten(tik, yasMs: yasMs, simdi: simdi) ?? SKGrafikSonNokta.ortak.oku(sembol) { return SKGrafikSonNokta.cevrimdisiSatiri(n, simdi: simdi) }", ""),
    ("M4 katman satırı yaşı düşürür", "CryptoHighway/SK/Terminal/SKFiyatGrafigi.swift",
     '''        AppLocale.t("sk.terminal.grafik.sonGorulen",
                    SKSanalDolar.fiyat(n.fiyat, dil: AppLocale.paraDili),
                    SKGecenSure.kisa(simdi.timeIntervalSince1970 - n.an, dil: AppLocale.paraDili))''',
     '''        AppLocale.t("sk.terminal.grafik.sonGorulen",
                    SKSanalDolar.fiyat(n.fiyat, dil: AppLocale.paraDili), "")'''),
    ("M5 sunucu mumu son nokta yazılmaz", "CryptoHighway/SK/Terminal/SKFiyatGrafigi.swift",
     # #518: X231 (bb5be7753) yazım iki yola ayrıldı; Arena `.alan` yolu `else if` dalında kaldı.
     "            } else if let son = yeni.last { SKGrafikSonNokta.ortak.yaz(sembol, fiyat: son.close, an: son.closeTime) }\n",
     "            }\n"),
    # #518: Terminal `.mum` yolu (X150 `sonGorulen`) — eski G3 deseni bu yolu görmüyordu (mutant YAŞIYORDU); desen genişledi.
    ("M5b Terminal mum yolunda son nokta yazılmaz", "CryptoHighway/SK/Terminal/SKFiyatGrafigi.swift",
     "                    SKGrafikSonNokta.ortak.yaz(sembol, fiyat: g.fiyat, an: g.an)\n", ""),
    ("M6 canlı tik son nokta yazılmaz", "CryptoHighway/SK/Terminal/SKFiyatGrafigi.swift",
     "        SKGrafikSonNokta.ortak.yaz(sembol, fiyat: fiyat, an: simdi)\n", ""),
    ("M7 grafik OFFLINE'da solmaz", "CryptoHighway/SK/Terminal/SKFiyatGrafigi.swift",
     "tintHex: cevrimdisi ? SKGrafikCanlilikKatmani.solukRenk : SKTemaHex.veri,", "tintHex: SKTemaHex.veri,"),
    ("M8 soluk renk alfa olur (etiket parlak kalır)", "CryptoHighway/SK/Terminal/SKFiyatGrafigi.swift",
     '"#" + TemaYonetici.karisim(TemaYonetici.palet.zemin, String(SKTemaHex.veri.dropFirst()), oran: solukGorunurluk)',
     'TradingChart.rgba(hex: SKTemaHex.veri, alpha: solukGorunurluk)'),
    ("M10 grafik saniyelik okuyucuya girer", "CryptoHighway/SK/Terminal/SKFiyatGrafigi.swift",
     "            TradingChart(candles: mumlar,", "            SKTerminalBeslemeOkuyucu(sembol: sembol) { _, _, _ in TradingChart(candles: mumlar,"),
    ("M11 Classic grafik noktası yine canlı yazılır", "CryptoHighway/ViewModel/MarketViewModel.swift",
     "                    self.lastPrice = lastCandle.close\n",
     "                    self.lastPrice = lastCandle.close\n"
     "                    PriceStore.shared.manualUpdate(symbol: self.symbol + \"USDT\", price: lastCandle.close)\n"),
    ("M12 Arcade donuk iz işaretsiz", "CryptoHighway/SK/Ekranlar/Arcade/SKTurMasasi.swift",
     ".opacity(havuz.live ? 1 : SKGrafikCanlilikKatmani.solukGorunurluk)", ""),
    ("M13 TR satırı yaşı düşürür", "CryptoHighway/Localization/tr.lproj/Localizable.strings",
     '"sk.terminal.grafik.sonGorulen" = "ÇEVRİMDIŞI · son görülen %@ · %@ önce";',
     '"sk.terminal.grafik.sonGorulen" = "ÇEVRİMDIŞI · son görülen %@";'),
    # M14 (onay 21 · DENETIM-TR-ONAY-21-2026-10-15.md §B, ters kural): onaylı satır deftere
    # geri yazılır → kırmızı. Defterin son (onay 21) yorum satırının ARDINA satır eklenir.
    ("M14 onaylı satır deftere geri yazılır", "tools/i18n/grafik258_onaysiz_tr.txt",
     "satır geri dönerse 🔴.\n",
     "satır geri dönerse 🔴.\n"
     "sk.terminal.sonGorulenOnce            # \"son görülen %@ · %@ önce\"\n"),
    # M15: onaylı TR metni biçimi bozmadan değişir (iki %@ + «önce» kalır) → yalnız bayt sabiti yakalar.
    ("M15 onaylı TR metni sessizce değişir", "CryptoHighway/Localization/tr.lproj/Localizable.strings",
     '"sk.terminal.sonGorulenOnce" = "son görülen %@ · %@ önce";',
     '"sk.terminal.sonGorulenOnce" = "en son %@ · %@ önce";'),
]


def kos(kok: Path) -> int:
    return subprocess.run([sys.executable, str(NOBET)], env={**os.environ, "SK_GRAFIK258_KOK": str(kok)},
                          stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL).returncode


def main() -> int:
    with tempfile.TemporaryDirectory() as g:
        gecici = Path(g)
        shutil.copytree(KOK / "CryptoHighway", gecici / "CryptoHighway",
                        ignore=shutil.ignore_patterns("*.xcassets", "*.png", "*.json", "*.ttf", "*.otf"))
        shutil.copytree(KOK / "tools" / "i18n", gecici / "tools" / "i18n")
        if kos(gecici) != 0:
            print("🔴 MUTASYON SINAVI: mutasyonsuz kopya kırmızı — sınav geçersiz")
            return 1
        oldu, kalan = 0, []
        for ad, rel, eski, yeni in MUTASYONLAR:
            p = gecici / rel
            asil = p.read_text(encoding="utf-8")
            if asil.count(eski) != 1:
                kalan.append(f"{ad}: KURULAMADI (çapa {asil.count(eski)} kez)")
                continue
            p.write_text(asil.replace(eski, yeni), encoding="utf-8")
            try:
                if kos(gecici) == 1:
                    oldu += 1
                else:
                    kalan.append(f"{ad}: YAŞADI (nöbet yeşil kaldı)")
            finally:
                p.write_text(asil, encoding="utf-8")
        if kalan:
            print(f"🔴 MUTASYON {oldu}/{len(MUTASYONLAR)}:")
            for k in kalan:
                print(f"   ✕ {k}")
            return 1
        print(f"✅ MUTASYON {oldu}/{len(MUTASYONLAR)}: her mutasyon grafik_cevrimdisi_guard'ı kırmızıya düşürdü")
        return 0


# Mutasyon betiği nöbet DEĞİLDİR: keşif deseni tek parça yazılmaz
# (emsal `odul_seridi_mutasyon.py`). Elle koşum:
#   python3 tools/numbers/grafik_cevrimdisi_mutasyon.py
if __name__ == '__main__':
    _kod = main()
    sys.exit(_kod)
