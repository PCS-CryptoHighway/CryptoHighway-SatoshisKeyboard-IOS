#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — X420 şartlı tur (#259, alfa denetimi 2026-11-19): AX1 Piyasa'da üç kusur

Kareler `TF-2017-kanit/x420-ax1/sart/` (önce / sonra, TR + EN, AX1 + L).

  S1 FİYAT SATIRI — EN AX1'de alt bloktaki «BTC … $63,350.20 VIRTUAL $» satırı sığmıyor, fiyat «$63,350....» diye
     kesiliyordu (kök `CoinAction.swift`: tek `HStack`, sığma ölçümü yok). Kural: satırın DOĞAL eni (gizli, kısıtsız kopya;
     rakamlar temsilî «0», eş genişlikli) satırın enini aşıyorsa fiyat + mühür adın ALTINA iner.
       S1a kural (swiftc): `CoinAction.altAlta` KOŞAR — aşarsa alt alta; sığarsa (sınır dahil) ve ölçü 0 iken tek satır.
       S1b ölçü kopyası: `tekSatir(olcu: true)` + `.monospacedDigit()` + `.fixedSize()` + `.hidden()` + `onGeometryChange`
           → `dogalEn`; satırın eni → `satirEni`. Kopyada yüzde ve fiyat `olcuDizgesi`nden (tick'te ölçüm yok); çizim canlı.
       S1c alt alta dizilimde fiyat ve mühür AYNI satırda (canlı fiyat mühürsüz basılmaz); kesme / küçültme yok.
  S2 SAAT EKSENİ — AX1'de eksen sözü «18:…» diye kısalıyordu (tabanda da). İşaretler aynen; SÖZ seyrelir.
       S2a kural (swiftc, `SKGrafikEksenIsaretleri.swift` KOŞAR): `sozAdimi` L'de 1 (her işaret sözlü), AX1'de (1,667) beş
           işarette 2 (üç söz), AX5'te 3; gün + saat sözünde dört işarette 2; ölçek okunamıyorsa 1. `sozluler` son işareti
           hep sözlü bırakır, sırayı korur.
       S2b bağ: grafik ölçeği `@ScaledMetric(relativeTo: .caption)` ile okur, söz yalnız sözlü işarette basılır;
           işaretler (`AxisMarks(values: ticks)`) seyrelmez.
  S4 EN YENİ AN HEP SÖZLÜ (denetim 2 şart 4) — Swift Charts sağ kenardan taşan sözü hiç basmıyordu (EN AX1 «20:10 · 20:14»,
     20:18 sözsüz; L'de beşinci işaret sözsüz) ve doğal enindeki sözü komşu işaretin payında kırpıyordu.
       S4a kural (swiftc, `SKGrafikEksenIsaretleri.sozSolu` KOŞAR): söz işaretin 4 pt sağında; grafiğin sağ kenarını aşacaksa
           sağ kenarı grafiğin kenarına oturur (sola çekilir), sol kenardan da taşmaz; ölçü yoksa işaretin yanı.
       S4b bağ: `chartXAxis`teki söz yalnız YER TUTAR (gizli, eni 0 → taşamaz, Swift Charts düşüremez); görünen sözleri
           grafik `chartBackground`da kendi basar (`eksenSozleri`): `sozluler`in HER anı için, doğal eninde (`.fixedSize()`),
           yeri `sozSolu`ndan (işaret = çizim alanının solu + `proxy.position(forX:)`, en = grafiğin bütün eni).
  S3 TOPLANMIŞ BAŞIN ARTIĞI — toplanmış açılışta skor satırı saatin altında yarım görünüyordu (baş `baş` kadar kayınca alt
     kenarı saat şeridinin eriyen payında kalır; içerik de o kadar kaymaya yetmiyordu). Denetim 2 şart 3: ilk onarımın
     içeriğe koyduğu üst güvenli alan boyundaki boşluk baş AÇIKKEN skorla «Süre» arasında 61 pt bant bırakıyordu → içerikte
     boşluk YOK; toplanan boyutlarda baş, toplanmanın son `fazla` pt'sinde `fazla` kadar önden gider.
       S3a fazla (swiftc, `Market.toplanmaBasFazlasi` + `toplanmaFazlasi` KOŞAR): `fazla` = üst güvenli alan × (1 − şeridin
           örten oranı), yukarı yuvarlı (61 · 0,8 → 13); toplanmıyorsa, ölçü yoksa 0. Kanala eklenen pay: baş AÇIKKEN (ofset 0)
           0, `baş − fazla`ya dek 0 (1:1), `baş`ta ve sonrasında `fazla`, arada sürekli; eksi ofsette (çekip yenileme) 0.
       S3b dolgu (swiftc, `Market.toplanmaDolgusu` KOŞAR): içerik başın boyu kadar kaymaya yetmiyorsa eksik kadar (TR ölçümü
           202 / 563 / 374 → 13; EN 202 / 517 / 342 → 27); dolgu dahil ölçümde aynı sayı (sabit nokta); yetiyorsa,
           toplanmıyorsa, ölçü yoksa 0.
       S3c bağ: başın payından sonra içerikte BOŞLUK YOK (aralık çipleri hemen gelir), dolgu içeriğin sonunda; toplayıcı
           «kayabilir»i içerik − pencere ile ölçer (paylar sayılmaz), hedef `baş`, dolguyu oyuncu dokunana dek yazar; fazlayı
           başın kanalına (`PiyasaBasKaymasi.toplanma`) şeridin oranından (`SKSaatSeridiOlcusu.dolu` ← `SKSaatSeridi.dolu`)
           yazar, kanal ofsete `toplanmaFazlasi`nı katar. Baş efekti aynen (solma / gizleme yok: X400 KARARI,
           `x400_piyasa_dokunus_guard` K).
  S6 FİYAT ETİKETİ Y EKSENİ SÖZÜNÜ ÖRTMEZ (denetim 2; L'de de var) — güncel fiyat etiketi hizasındaki sözü yarım örtüyordu.
       S6a kural (swiftc, `SKGrafikEksenIsaretleri.fiyatEtiketiOrter` KOŞAR): iki kutunun dikey mesafesi yarı boylarının
           toplamından küçükse örter (sınırda örtmez); uzak söz, ölçüsüz çizim alanı, fiyat yok → örtmez.
       S6b bağ: Y ekseninde söz yalnız örtülmüyorsa basılır (ızgara + çentik her işarette); fiyat = son kapanış (etiketin
           çizgisi), aralık = Y ölçeği, çizim alanının boyu ölçülür (`chartPlotStyle`, ≥ 1 pt), söz boyu `.caption2` ile
           ölçekli, etiketin boyu = söz + iki dikey iç pay (etiketin kendi payıyla AYNI sabit).
  S5 ÜST ÇUBUK ŞERİDİ BÜYÜK YAZIDA SIĞAR (denetim 2; tabanda da var) — AX1'de veri şeridi merdivenin tabanında da sığmıyor,
     kayan dala düşüyordu: «5.089 gol…» sağ solmanın altında kesik, «İLK GÜN» ekran dışında.
       S5a kural (swiftc, `SKUstBar.buyukYaziBasamaklari` KOŞAR): yazı büyükken (oran < 1) tabanın altında üç basamak, azalan,
           sonuncusu L'deki taban (`taban × oran`); L'de (oran ≥ 1) ve ölçü yokken basamak yok.
       S5b bağ: basamaklar `SKSigmaMerdiveni`nin `tasarsa` dalında, kayan şeritten ÖNCE denenir (`SKBuyukYaziMerdiveni`:
           üç basamak + `tasarsa()`; basamak yoksa doğrudan `tasarsa()`), içerik aynı `veriSeridi` (çip gizlenmez), oran
           rolün tasarım ÷ ölçekli puntosu (`rozetGlifOrani`), taban `SKMetinSozlesmesi.asgariOlcek`.
  V1 VAKUM — dosyalar okunur, swiftc koşar; okunamayan = 🔴.

Koşum: python3 tools/numbers/x420_sart_guard.py · Mutasyon: `x420_sart_mutasyon.py`.
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
U = KOK / "CryptoHighway"
SATIR = U / "Components/CryptoMarket/CoinAction.swift"
CANLI = U / "Components/Common/LivePriceText.swift"
EKSEN = U / "NewComponents/Crypto/SKGrafikEksenIsaretleri.swift"
GRAFIK = U / "Components/CryptoMarket/CandleStickGraph.swift"
PIYASA = U / "View/Main/Market/Market.swift"
KABUK = U / "SK/Kabuk/SKKabuk.swift"
USTBAR = U / "SK/Kabuk/SKUstBar.swift"
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"

# (dogal, en, beklenen)
ALT_ALTA = [(371, 370, True), (370, 370, False), (300, 370, False), (0, 370, False), (371, 0, False), (370.5, 370, True)]
# (işaret sayısı, çözünürlük, ölçek ifadesi, beklenen adım)
SOZ_ADIMI = [(5, "dakika", "1.0", 1), (5, "dakika", "1.17", 1), (5, "dakika", "1.25", 1), (5, "dakika", "1.34", 2),
             (5, "dakika", "20.0 / 12.0", 2), (5, "dakika", "2.0", 2), (5, "dakika", "28.0 / 12.0", 3), (4, "gunSaat", "1.0", 1),
             (4, "gunSaat", "20.0 / 12.0", 2), (4, "gunSaat", "1.5", 2), (5, "dakika", "1.3", 1), (1, "dakika", "3.0", 1), (0, "dakika", "3.0", 1), (5, "dakika", "Double.nan", 1),
             (5, "dakika", "0.8", 1), (3, "saniye", "20.0 / 12.0", 1), (5, "ay", "50.0", 5)]
# (işaret, söz, en, beklenen ×10)
SOZ_SOLU = [(100, 40, 360, 1040), (300, 40, 360, 3040), (330, 40, 360, 3200), (355, 40, 360, 3200), (316, 40, 360, 3200), (315.5, 40, 360, 3195),
            (10, 400, 360, 0), (-20, 40, 360, 0), (100, 0, 360, 1040), (100, 40, 0, 1040), (290, 66.5, 360, 2935)]
# (değer, fiyat ifadesi, aralık, çizim boyu, söz boyu, etiket boyu, beklenen) — L: 13 / 17 → eşik 15 pt; AX1: 23,6 / 27,6 → 25,6 pt
ORTER = [(63100, "63111.0", 400, 200, 13, 17, "true"), (63200, "63111.0", 400, 200, 13, 17, "false"), (63081, "63111.0", 400, 200, 13, 17, "false"),
         (63082, "63111.0", 400, 200, 13, 17, "true"), (63141, "63111.0", 400, 200, 13, 17, "false"), (63140, "63111.0", 400, 200, 13, 17, "true"),
         (63050, "62924.78", 500, 120, 23.6, 27.6, "false"), (63000, "62924.78", 500, 120, 23.6, 27.6, "true"), (62900, "62924.78", 500, 120, 23.6, 27.6, "true"),
         (63100, "nil", 400, 200, 13, 17, "false"), (63100, "63111.0", 0, 200, 13, 17, "false"), (63100, "63111.0", 400, 0, 13, 17, "false"),
         (63100, "63111.0", 400, 200, 0, 17, "false"), (63100, "Double.nan", 400, 200, 13, 17, "false")]
# (taban, oran ifadesi, beklenen ×1000 listesi)
BASAMAK = [("0.76", "0.6", [659, 557, 456]), ("0.76", "1.0", []), ("0.76", "1.2", []), ("0.76", "0.0", []), ("0.76", "-0.5", []),
           ("0.76", "CGFloat.nan", []), ("0.0", "0.6", []), ("0.76", "0.25", [570, 380, 190]), ("0.76", "0.99", [757, 755, 752])]
# (toplanir, bas, icerik, pencere, ekler, beklenen)
DOLGU = [("true", 202, 563, 374, 0, 13), ("true", 202, 576, 374, 13, 13), ("true", 202, 517, 342, 0, 27), ("true", 202, 744, 374, 0, 0),
         ("true", 202, 576, 374, 0, 0), ("false", 202, 563, 374, 0, 0), ("true", 0, 563, 374, 0, 0), ("true", 202, 0, 374, 0, 0),
         ("true", 202, 563, 0, 0, 0), ("true", 202.4, 563, 374, 0, 14), ("true", 202, 563, 374, -5, 0),
         ("true", 202, 637, 374, 74, 13), ("true", 202, 624, 374, 61, 13)]
# (toplanir, ust ifadesi, şerit oranı ifadesi, beklenen)
BAS_FAZLASI = [("true", "61", "0.8", 13), ("true", "59", "0.8", 12), ("true", "50", "0.8", 10), ("false", "61", "0.8", 0), ("true", "0", "0.8", 0),
               ("true", "-4", "0.8", 0), ("true", "CGFloat.nan", "0.8", 0), ("true", "61", "1", 0), ("true", "61", "0", 61), ("true", "61", "-0.5", 0),
               ("true", "61", "CGFloat.nan", 0)]
# (ofset, bas, fazla, beklenen) — beklenen 10 katı (yarım pt'leri de ölçmek için)
FAZLA = [("0", 202, 13, 0), ("100", 202, 13, 0), ("189", 202, 13, 0), ("195.5", 202, 13, 65), ("202", 202, 13, 130), ("400", 202, 13, 130),
         ("-80", 202, 13, 0), ("202", 202, 0, 0), ("202", 0, 13, 0), ("CGFloat.nan", 202, 13, 0), ("5", 10, 13, 80), ("0", 10, 13, 30)]

def yorumsuz(t: str) -> str:
    return "\n".join(s.split("//", 1)[0] for s in t.splitlines())


def swift_kos(yasa, dosyalar: list[str], kaynak: str) -> dict | None:
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    with tempfile.TemporaryDirectory(prefix="x420s-") as d:
        (Path(d) / "p.swift").write_text(kaynak, encoding="utf-8")
        try:
            r = subprocess.run(["xcrun", "swiftc", "-parse-as-library", *dosyalar, str(Path(d) / "p.swift"), "-o", str(Path(d) / "p")],
                               capture_output=True, text=True, env=env, timeout=600)
            if r.returncode != 0:
                yasa["V1"].append(f"swiftc derlemedi: {r.stderr.strip()[:300]}")
                return None
            c = subprocess.run([str(Path(d) / "p")], capture_output=True, text=True, timeout=60)
        except (OSError, subprocess.TimeoutExpired) as e:
            yasa["V1"].append(f"swiftc koşmadı: {e}")
            return None
    return dict(s.split("|", 1) for s in c.stdout.splitlines() if "|" in s)


def blok(yasa, ham: str, ad: str) -> str | None:
    m = re.search(rf"// {ad}:BAS\n(.*?)// {ad}:SON", ham, re.S)
    if not m:
        yasa["V1"].append(f"{ad}:BAS…SON bloğu yok")
        return None
    return m.group(1)


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in ("S1a", "S1b", "S1c", "S2a", "S2b", "S3a", "S3b", "S3c", "S4a", "S4b", "S5a", "S5b", "S6a", "S6b", "V1")}
    try:
        kabuk = yorumsuz(KABUK.read_text(encoding="utf-8"))
    except OSError as e:
        print(f"🔴 x420_sart: V1 · dosya okunamadı: {e}")
        return 1
    try:
        satir_ham = SATIR.read_text(encoding="utf-8")
        canli = yorumsuz(CANLI.read_text(encoding="utf-8"))
        grafik = yorumsuz(GRAFIK.read_text(encoding="utf-8"))
        piyasa_ham = PIYASA.read_text(encoding="utf-8")
        EKSEN.read_text(encoding="utf-8")
    except OSError as e:
        print(f"🔴 x420_sart: V1 · dosya okunamadı: {e}")
        return 1
    satir = yorumsuz(satir_ham)
    try:
        ustbar_ham = USTBAR.read_text(encoding="utf-8")
    except OSError as e:
        print(f"🔴 x420_sart: V1 · dosya okunamadı: {e}")
        return 1
    ustbar = yorumsuz(ustbar_ham)

    # S5a
    b = blok(yasa, ustbar_ham, "BUYUK-YAZI-BASAMAKLARI")
    if b:
        s = "\n".join(f'    print("{i}|" + S.buyukYaziBasamaklari(taban: {t}, oran: {o}).map {{ String(Int(($0 * 1000).rounded())) }}.joined(separator: ","))'
                      for i, (t, o, _) in enumerate(BASAMAK))
        c = swift_kos(yasa, [], f"import Foundation\nimport CoreGraphics\nenum S {{\n{b}\n}}\n@main struct P {{ static func main() {{\n{s}\n}} }}\n")
        for i, v in enumerate(BASAMAK):
            if c is not None and c.get(str(i)) != ",".join(str(x) for x in v[2]):
                yasa["S5a"].append(f"basamaklar{v[:2]}: beklenen {v[2]}, çıkan {c.get(str(i))}")
    # S5b
    if not re.search(r"SKSigmaMerdiveni \{\s*veriSeridi\s*\} tasarsa: \{\s*"
                     r"SKBuyukYaziMerdiveni\(basamaklar: Self\.buyukYaziBasamaklari\(taban: SKMetinSozlesmesi\.asgariOlcek, oran: rozetGlifOrani\)\) \{\s*"
                     r"veriSeridi\s*\} tasarsa: \{\s*ScrollView\(\.horizontal, showsIndicators: false\) \{\s*veriSeridi\s*\}", ustbar) \
            or ustbar.count("SKBuyukYaziMerdiveni(") != 1:
        yasa["S5b"].append("büyük yazı basamakları merdivenin `tasarsa` dalında, kayan şeritten önce ve aynı `veriSeridi` ile denenmeli")
    if not re.search(r"private struct SKBuyukYaziMerdiveni<Icerik: View, Tasma: View>: View \{.*?ViewThatFits\(in: \.horizontal\) \{\s*if basamaklar\.count == 3 \{\s*"
                     r"icerik\(\)\.environment\(\\\.skYaziOlcegi, basamaklar\[0\]\)\s*icerik\(\)\.environment\(\\\.skYaziOlcegi, basamaklar\[1\]\)\s*"
                     r"icerik\(\)\.environment\(\\\.skYaziOlcegi, basamaklar\[2\]\)\s*\}\s*tasarsa\(\)\s*\}", ustbar, re.S) or ustbar.count("tasarsa()") != 1:
        yasa["S5b"].append("`SKBuyukYaziMerdiveni`: üç basamak sırayla + `tasarsa()` (tek yerde); basamak yoksa tek aday `tasarsa()`")
    if "return Self.zilRozetOrani(tasarim: p, olcekli: Font.sinirliOlcek(p, RDLYaziRolu.rozet.stil))" not in ustbar:
        yasa["S5b"].append("oran rolün tasarım ÷ ölçekli puntosundan gelmiyor (`rozetGlifOrani`)")
    piyasa = yorumsuz(piyasa_ham)

    # S1a
    b = blok(yasa, satir_ham, "PIYASA-FIYAT-SATIRI")
    if b:
        s = "\n".join(f'    print("{i}|" + String(S.altAlta(dogal: {a}, en: {e})))' for i, (a, e, _) in enumerate(ALT_ALTA))
        c = swift_kos(yasa, [], f"import CoreGraphics\nenum S {{\n{b}\n}}\n@main struct P {{ static func main() {{\n{s}\n}} }}\n")
        for i, v in enumerate(ALT_ALTA):
            if c is not None and c.get(str(i)) != ("true" if v[2] else "false"):
                yasa["S1a"].append(f"vaka {v[:2]}: beklenen {v[2]}, çıkan {c.get(str(i))}")
    # S1b
    if not re.search(r"\.background \{\s*tekSatir\(olcu: true\)\s*\.monospacedDigit\(\)\s*\.fixedSize\(\)\s*\.hidden\(\)\s*"
                     r"\.accessibilityHidden\(true\)\s*\.onGeometryChange\(for: CGFloat\.self\) \{ \$0\.size\.width \} action: \{ dogalEn = \$0 \}\s*\}", satir):
        yasa["S1b"].append("ölçü kopyası kalıbı bozuk (aynı satır · eş genişlikli rakam · kısıtsız · gizli · `dogalEn`)")
    if not re.search(r"\.frame\(maxWidth: \.infinity\)\s*\.onGeometryChange\(for: CGFloat\.self\) \{ \$0\.size\.width \} action: \{ satirEni = \$0 \}", satir):
        yasa["S1b"].append("satırın eni ölçülmüyor (`satirEni`)")
    if satir.count("dogalEn = ") != 1 or satir.count("satirEni = ") != 1 or satir.count("onGeometryChange") != 2:
        yasa["S1b"].append("iki ölçüm olmalı: kopyanın doğal eni + satırın eni (canlı metin ölçülmez)")
    if "private var altAltaDizilim: Bool { Self.altAlta(dogal: dogalEn, en: satirEni) }" not in satir:
        yasa["S1b"].append("dizilim kararı `altAlta(dogal:en:)` kuralından gelmiyor")
    if "Text(olcu ? CoinValue.olcuDizgesi(pnl) : pnl)" not in satir \
            or "LivePriceText(symbol: text, font: .inter(normalize(16), weight: .regular), olcu: olcu)" not in satir:
        yasa["S1b"].append("kopyada yüzde / fiyat temsilî dizgeden gelmiyor (`olcu`)")
    if 'Text(olcu ? CoinValue.olcuDizgesi("$\\(formattedPrice(price, dil: AppLocale.paraDili))") : "$\\(formattedPrice(price, dil: AppLocale.paraDili))")' not in canli \
            or "var olcu: Bool = false" not in canli:
        yasa["S1b"].append("`LivePriceText` ölçü kipinde temsilî dizge basmıyor (çizimde canlı fiyat aynen)")
    # S1c
    if not re.search(r"if altAltaDizilim \{\s*VStack\(alignment: \.leading, spacing: normalizeHeight\(4\)\) \{\s*"
                     r"HStack \{\s*adVeYuzde\(olcu: false\)\s*Spacer\(\)\s*\}\s*"
                     r"HStack \{\s*fiyat\(olcu: false\)\s*Spacer\(\)\s*muhur\s*\}\s*\}\s*\} else \{\s*tekSatir\(olcu: false\)\s*\}", satir):
        yasa["S1c"].append("alt alta dizilim: üstte ad + yüzde, altta fiyat + mühür; sığınca bugünkü tek satır")
    if re.search(r"\.lineLimit\(|\.minimumScaleFactor\(|\.truncationMode\(", satir):
        yasa["S1c"].append("satırda kesme / küçültme olmamalı (sığmazsa alt alta)")
    if satir.count('Text(AppLocale.t("sim.badge"))') != 1 or satir.count("LivePriceText(") != 1:
        yasa["S1c"].append("mühür ve fiyat tek tanımdan çizilmeli (kopya aynı tanımı kullanır)")

    # S2a
    s = "\n".join(f'    print("a{i}|" + String(E.sozAdimi(sayi: {n}, cozunurluk: .{c}, yaziOlcegi: {o})))' for i, (n, c, o, _) in enumerate(SOZ_ADIMI))
    s += '''
    let t = (0..<5).map { Date(timeIntervalSince1970: Double($0) * 120) }
    let l = E.sozluler(t, cozunurluk: .dakika, yaziOlcegi: 20.0 / 12.0)
    print("l1|" + String(l == [t[0], t[2], t[4]]))
    print("l2|" + String(E.sozluler(t, cozunurluk: .dakika, yaziOlcegi: 1) == t))
    let d = Array(t.prefix(4))
    print("l3|" + String(E.sozluler(d, cozunurluk: .dakika, yaziOlcegi: 20.0 / 12.0) == [d[1], d[3]]))
    print("l4|" + String(E.sozluler([], cozunurluk: .dakika, yaziOlcegi: 2).isEmpty))
    print("l5|" + String(E.sozluler(t, cozunurluk: .dakika, yaziOlcegi: 28.0 / 12.0) == [t[1], t[4]]))
'''
    s += "\n".join(f'    print("x{i}|" + String(Int((E.sozSolu(isaret: {a}, soz: {b}, en: {e}) * 10).rounded())))' for i, (a, b, e, _) in enumerate(SOZ_SOLU))
    s += '\n    print("x_nan|" + String(Int(E.sozSolu(isaret: Double.nan, soz: 40, en: 360))))\n'
    s += "\n".join(f'    print("o{i}|" + String(E.fiyatEtiketiOrter(deger: {d}, fiyat: {f}, aralik: {a}, cizimBoyu: {c}, sozBoyu: {sb}, etiketBoyu: {eb})))'
                   for i, (d, f, a, c, sb, eb, _) in enumerate(ORTER)) + "\n"
    c = swift_kos(yasa, [str(EKSEN)], f"import Foundation\ntypealias E = SKGrafikEksenIsaretleri\n@main struct P {{ static func main() {{\n{s}\n}} }}\n")
    if c is not None:
        for i, v in enumerate(SOZ_ADIMI):
            if c.get(f"a{i}") != str(v[3]):
                yasa["S2a"].append(f"sozAdimi{v[:3]}: beklenen {v[3]}, çıkan {c.get(f'a{i}')}")
        for k, ne in (("l1", "AX1'de beş işaretten 1. · 3. · 5. sözlü"), ("l2", "L'de her işaret sözlü"), ("l3", "dört işarette son işaret sözlü"),
                      ("l4", "boş liste"), ("l5", "AX5'te iki söz, son işaret sözlü")):
            if c.get(k) != "true":
                yasa["S2a"].append(f"sozluler: {ne}")
        for i, v in enumerate(SOZ_SOLU):
            if c.get(f"x{i}") != str(v[3]):
                yasa["S4a"].append(f"sozSolu{v[:3]}: beklenen {v[3] / 10}, çıkan {c.get(f'x{i}')} (×10)")
        if c.get("x_nan") != "0":
            yasa["S4a"].append("sozSolu: işaret okunamıyorsa 0")
        for i, v in enumerate(ORTER):
            if c.get(f"o{i}") != v[6]:
                yasa["S6a"].append(f"fiyatEtiketiOrter{v[:6]}: beklenen {v[6]}, çıkan {c.get(f'o{i}')}")
    # S6b
    if not re.search(r"AxisGridLine\(\)\s*AxisTick\(\)\.foregroundStyle\(Color\.rdlMetin\)\s*if let val: Double = v\.as\(Double\.self\),\s*"
                     r"!SKGrafikEksenIsaretleri\.fiyatEtiketiOrter\(deger: val, fiyat: items\.last\?\.close, aralik: yDomain\.upperBound - yDomain\.lowerBound,\s*"
                     r"cizimBoyu: Double\(cizimAlaniBoyu\), sozBoyu: Double\(eksenSozBoyu\),\s*"
                     r"etiketBoyu: Double\(eksenSozBoyu \+ 2 \* Self\.fiyatEtiketiDikeyPayi\)\) \{\s*AxisValueLabel \{ Text\(SKSayi\.eksen\(val, dil: dil, hane: eksenHane\)\)", grafik):
        yasa["S6b"].append("Y ekseni: ızgara + çentik her işarette, söz yalnız fiyat etiketi örtmüyorsa (kural `fiyatEtiketiOrter`, son kapanış · Y ölçeği · ölçülen çizim boyu)")
    if not re.search(r"\.chartPlotStyle \{ alan in\s*alan\.onGeometryChange\(for: CGFloat\.self\) \{ \$0\.size\.height \} action: \{ h in\s*"
                     r"if abs\(h - cizimAlaniBoyu\) >= 1 \{ cizimAlaniBoyu = h \}", grafik) or grafik.count("cizimAlaniBoyu = ") != 1:
        yasa["S6b"].append("çizim alanının boyu ölçülmüyor (ya da ≥ 1 pt kapısı yok: kare başına yazım)")
    if "@ScaledMetric(relativeTo: .caption2) private var eksenSozBoyu: CGFloat = 13" not in grafik \
            or not re.search(r"\.foregroundStyle\(Color\.rdlSoluk\)\s*\.font\(\.caption2\)", grafik):
        yasa["S6b"].append("söz boyu Y ekseni sözünün puntosuyla (`.caption2`) ölçeklenmiyor")
    if "static let fiyatEtiketiDikeyPayi: CGFloat = 2" not in grafik \
            or not re.search(r"font: \.caption2\.bold\(\),\s*forcedColor: Color\.rdlMetin\s*\)\s*\.padding\(\.horizontal, 4\)\s*\.padding\(\.vertical, PriceLineChart\.fiyatEtiketiDikeyPayi\)", grafik):
        yasa["S6b"].append("etiketin dikey payı ile kuralın sayısı aynı sabitten gelmiyor (etiket `.caption2` + pay)")
    # S2b
    if "@ScaledMetric(relativeTo: .caption) private var eksenYaziOlcegi: CGFloat = 1" not in grafik:
        yasa["S2b"].append("grafik eksen sözünün ölçeğini okumuyor (`@ScaledMetric(relativeTo: .caption)`)")
    if "let sozluSirali: [Date] = SKGrafikEksenIsaretleri.sozluler(eksen.anlar, cozunurluk: eksen.cozunurluk, yaziOlcegi: Double(eksenYaziOlcegi))" not in grafik \
            or "let sozlu: Set<Date> = Set(sozluSirali)" not in grafik:
        yasa["S2b"].append("sözlü işaretler kuraldan (`sozluler`) gelmiyor")
    if not re.search(r"AxisMarks\(values: ticks\) \{ v in\s*AxisGridLine\(\)\s*"
                     r"if let d: Date = v\.as\(Date\.self\), sozlu\.contains\(d\) \{\s*AxisTick\(\)\.foregroundStyle\(Color\.rdlMetin\)\s*"
                     r"AxisValueLabel \{ Text\(verbatim: xLabelFormat\.format\(d\)\)\.fixedSize\(\)\.hidden\(\)\.frame\(width: 0\) \}\s*"
                     r"\} else \{\s*AxisTick\(length: Self\.sozsuzCentik\)\.foregroundStyle\(Color\.rdlMetin\)\s*\}\s*\}", grafik) \
            or "private static let sozsuzCentik: CGFloat = 4" not in grafik:
        yasa["S2b"].append("eksen: çizgi + çentik her işarette (sözsüz işarette kısa çentik: komşu sözün içinden geçmez), söz payı yalnız sözlü işarette olmalı")
        yasa["S4b"].append("`chartXAxis`teki söz yer tutucu olmalı (gizli, eni 0: taşamaz → düşmez); başka çizim taşımamalı")
    if grafik.count("AxisValueLabel") != 2:
        yasa["S4b"].append("saat ekseninde tek yer tutucu söz olmalı (görünen söz `eksenSozleri`nde)")
    if not re.search(r"\.chartBackground \{ proxy in\s*eksenSozleri\(proxy: proxy, sozluler: sozluSirali, xLabelFormat: xLabelFormat\)\s*\}", grafik) \
            or grafik.count("eksenSozleri(") != 2:
        yasa["S4b"].append("görünen sözler `chartBackground`da, `sozluler`in bütün anlarıyla basılmalı")
    i = grafik.find("private func eksenSozleri(")
    j = grafik.find("private func snapToLive", i)
    es = grafik[i:j] if 0 <= i < j else ""
    for parca, ne in (
            ("ForEach(sozluler, id: \\.self) { d in", "her sözlü an için bir söz"),
            ("if let x: CGFloat = proxy.position(forX: d) {", "sözün yeri işaretin ekrandaki yerinden"),
            ("Text(verbatim: xLabelFormat.format(d)).font(.caption)", "söz eksenin biçimi ve puntosuyla (hazır metin)"),
            (".foregroundStyle(Color.rdlMetin)\n                                    .fixedSize()", "söz eksenin renginde ve doğal eninde"),
            ("-CGFloat(SKGrafikEksenIsaretleri.sozSolu(isaret: Double(alan.minX + x), soz: Double(s.width), en: Double(en)))", "sözün solu `sozSolu` kuralından (çizim alanının solu + işaret · sözün eni · grafiğin eni)"),
            ("let alan: CGRect = geo[cerceve]\n                let en: CGFloat = geo.size.width", "ölçüler çizim alanından ve grafiğin bütün eninden"),
            (".alignmentGuide(.top) { s in -(alan.maxY + max(0, (boy - alan.maxY - s.height) / 2)) }", "söz eksen bandında (çizim alanının altında)")):
        if es.count(parca) != 1:
            yasa["S4b"].append(f"`eksenSozleri`: {ne}")
    for yasak in (".lineLimit(", ".minimumScaleFactor(", ".truncationMode(", ".clipped(", ".opacity(", ".hidden("):
        if yasak in es:
            yasa["S4b"].append(f"`eksenSozleri`: söz kesilmez / küçülmez / gizlenmez (`{yasak}`)")

    # S3a · S3b
    b = blok(yasa, piyasa_ham, "PIYASA-BAS-TOPLANMA")
    if b:
        s = "\n".join(f'    print("d{i}|" + String(Int(S.toplanmaDolgusu(toplanir: {t}, bas: {a}, icerik: {ic}, pencere: {p}, ekler: {d}))))'
                      for i, (t, a, ic, p, d, _) in enumerate(DOLGU))
        s += "\n" + "\n".join(f'    print("u{i}|" + String(Int(S.toplanmaBasFazlasi(toplanir: {t}, ust: {u}, seritDolu: {o}))))' for i, (t, u, o, _) in enumerate(BAS_FAZLASI))
        s += "\n" + "\n".join(f'    print("f{i}|" + String(Int((S.toplanmaFazlasi(ofset: {o}, bas: {a}, fazla: {f}) * 10).rounded())))' for i, (o, a, f, _) in enumerate(FAZLA))
        c = swift_kos(yasa, [], f"import Foundation\nimport CoreGraphics\nenum S {{\n{b}\n}}\n@main struct P {{ static func main() {{\n{s}\n}} }}\n")
        if c is not None:
            for i, v in enumerate(BAS_FAZLASI):
                if c.get(f"u{i}") != str(v[3]):
                    yasa["S3a"].append(f"başın fazlası{v[:3]}: beklenen {v[3]}, çıkan {c.get(f'u{i}')}")
            for i, v in enumerate(FAZLA):
                if c.get(f"f{i}") != str(v[3]):
                    yasa["S3a"].append(f"kanala eklenen pay{v[:3]}: beklenen {v[3] / 10}, çıkan {c.get(f'f{i}')} (×10)")
            for i, v in enumerate(DOLGU):
                if c.get(f"d{i}") != str(v[5]):
                    yasa["S3b"].append(f"dolgu{v[:5]}: beklenen {v[5]}, çıkan {c.get(f'd{i}')}")
    # S3c
    if not re.search(r"if basUzanir \{ Color\.clear\.frame\(height: piyasaBasBoyu\) \}\s*TimeButtons\(", piyasa) \
            or "UstPay" in piyasa or "ustPay" in piyasa:
        yasa["S3c"].append("başın payından sonra içerikte boşluk olmamalı (baş açıkken skorla «Süre» arasında bant kalır)")
    if not re.search(r"listContent\s*Spacer\(\)\s*\}\s*\}\s*if piyasaToplanmaDolgusu > 0 \{ Color\.clear\.frame\(height: piyasaToplanmaDolgusu\) \}", piyasa):
        yasa["S3c"].append("dolgu içeriğin SONUNDA değil")
    if piyasa.count("piyasaToplanmaDolgusu") != 4 or "@State private var piyasaToplanmaDolgusu: CGFloat = 0" not in piyasa:
        yasa["S3c"].append("dolgu tek durumdan gelmeli; yalnız toplayıcı yazar (bağlar tek yerde)")
    i = piyasa.find("final class PiyasaBasKaymasi: ObservableObject")
    j = piyasa.find("struct PiyasaBasOkuyucu", i)
    kn = piyasa[i:j] if 0 <= i < j else ""
    for parca, ne in (
            ("self.ham = ham\n        let yeni = min(max(Self.taban, ham + Market.toplanmaFazlasi(ofset: ham, bas: bas, fazla: fazla)), Self.tavan)",
             "kanal ofsete `toplanmaFazlasi`nı katmalı (toplanmayan boyutlarda 0)"),
            ("guard bas > 0, fazla > 0, abs(bas - self.bas) >= 1 || abs(fazla - self.fazla) >= 1 else { return }\n        self.bas = bas\n        self.fazla = fazla\n        yaz(ham)",
             "`toplanma(bas:fazla:)` yalnız ölçü varken ve değişince yazmalı, ofseti yeniden kurmalı (0 yazılmaz: kanalda kalır)")):
        if kn.count(parca) != 1:
            yasa["S3c"].append(f"`PiyasaBasKaymasi`: {ne}")
    if kn.count("fazla = ") != 1 or kn.count("bas = ") != 1:
        yasa["S3c"].append("`PiyasaBasKaymasi`: fazla / baş tek yerden yazılmalı")
    if not re.search(r"enum SKSaatSeridiOlcusu \{\s*static var dolu: CGFloat \{ CGFloat\(SKSaatSeridi\.dolu\) \}\s*\}", kabuk):
        yasa["S3c"].append("şeridin örten oranı tek kaynaktan (`SKSaatSeridi.dolu`) gelmiyor")
    i = piyasa.find("struct PiyasaBasToplayici: ViewModifier")
    j = piyasa.find("struct PiyasaBasKaymaEfekti", i)
    g = piyasa[i:j] if 0 <= i < j else ""
    for parca, ne in (
            ("Olcu(icerik: g.contentSize.height, pencere: g.containerSize.height, ust: g.contentInsets.top)", "ölçü içerik boyu + pencere + üst güvenli alan (paylar içeriğe katılmaz)"),
            ("private var kayabilir: Bool { boy > 0 && olcu.icerik - olcu.pencere >= boy - 1 }", "«kayabilir» içerik − pencere ile, hedefe (baş) göre ölçülmeli"),
            ("kayma.toplanma(bas: boy, fazla: Market.toplanmaBasFazlasi(toplanir: toplanir, ust: olcu.ust, seritDolu: SKSaatSeridiOlcusu.dolu))\n"
             "            guard !dokunuldu else { return }\n            let d = Market.toplanmaDolgusu(toplanir: toplanir, bas: boy, icerik: olcu.icerik, pencere: olcu.pencere, ekler: dolgu)\n"
             "            if abs(d - dolgu) >= 1 { dolgu = d }", "başın fazlası kanala, dolgu kuraldan ve oyuncu dokunana dek yazılmalı"),
            (".onChange(of: toplanir) { _, _ in bosluklariYaz() }", "kural değişince boşluklar yeniden hesaplanmalı"),
            (".onChange(of: boy) { _, _ in bosluklariYaz() }", "başın boyu değişince boşluklar yeniden hesaplanmalı"),
            ("olcu = yeni\n                    bosluklariYaz()", "ölçü gelince boşluklar yeniden hesaplanmalı"),
            ("guard h.hazir, !dokunuldu else { return }\n                    konum.scrollTo(y: h.boy)", "hedef başın boyu olmalı (içerikte üst boşluk yok)"),
            (".onChange(of: Hedef(hazir: toplanir && kayabilir, boy: boy, dolgu: dolgu), initial: true)", "dolgu hedefin parçası olmalı")):
        if g.count(parca) != 1:
            yasa["S3c"].append(f"`PiyasaBasToplayici`: {ne}")
    if g.count("contentInsets") != 1:
        yasa["S3c"].append("`PiyasaBasToplayici`: kayabilecek boya içerik payları katılmamalı (ölçüldü: paylar kaymaya katılmıyor)")

    kirmizi = [(h, m) for h, l in yasa.items() for m in l]
    if kirmizi:
        print("🔴 x420_sart")
        for h, m in kirmizi:
            print(f"  {h} · {m}")
        return 1
    print(f"✅ x420_sart: S1 fiyat satırı sığmazsa alt alta (swiftc {len(ALT_ALTA)} vaka · ölçü kopyası temsilî · fiyat + mühür birlikte) · "
          f"S2 eksen sözü seyrelir (swiftc {len(SOZ_ADIMI) + 5} vaka · işaretler aynen) · S4 en yeni an hep sözlü, söz doğal eninde ve grafiğin "
          f"içinde (swiftc {len(SOZ_SOLU) + 1} vaka · bağ) · S5 üst çubuk şeridi büyük yazıda kaymadan sığar (swiftc {len(BASAMAK)} vaka · bağ) · S6 fiyat etiketinin hizasındaki Y sözü basılmaz (swiftc {len(ORTER)} vaka · bağ) · S3 toplanmış baş saatin altından "
          f"tamamen çıkar, baş açıkken bant yok (swiftc fazla {len(BAS_FAZLASI) + len(FAZLA)} + dolgu {len(DOLGU)} vaka · bağ)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
