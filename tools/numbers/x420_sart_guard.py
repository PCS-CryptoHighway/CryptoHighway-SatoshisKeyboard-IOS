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
  S3 TOPLANMIŞ BAŞ — her açılışta tam, baş içerikle hep 1:1, baş açıkken boş bant yok.
     Denetim 1 Ş3: toplanmış açılışta skor satırı saatin altında yarım (baş `baş` kadar kayınca alt kenarı saat şeridinin
     eriyen payında). Denetim 2 Ş3: içeriğe konan 61 pt boşluk baş açıkken bant bırakıyordu. Denetim 3 Ş2: başı son 13 pt'de
     önden götürmek REDDEDİLDİ (plan § 0.3 Chrome: içerikle 1:1). Denetim 3 Ş1: toplanma BAZEN yarım (iz: TR 3/4 · EN 2/4) —
     dolgu ÖLÇÜLEN içerik boyundan hesaplanıyordu, `LazyVStack`in bildirdiği boy kuruluşta oynuyor (744 → 563 → 655),
     geçici uzun ölçüm dolguyu 0'a geri yazıyordu.
       S3a hedef payı (swiftc, `Market.toplanmaHedefPayi` KOŞAR): şeridin eriyen payı = üst güvenli alan × (1 − örten oran),
           yukarı yuvarlı (61 · 0,8 → 13), aralık çiplerinin tepe boşluğunu (32) aşmaz; toplanmıyorsa, ölçü yoksa 0.
       S3b asgari içerik (swiftc, `Market.toplanmaAsgariIcerik` KOŞAR): pencere + baş + pay, yukarı yuvarlı (374 + 202 + 32 →
           608); toplanmıyorsa, ölçü yoksa 0. İçerik boyu girdide YOK.
       S3c bağ — OLAY ZİNCİRİ YOK (iz: `onChange` aynı karede ikinci değişimi düşürüyor; asgari boy hiç yazılmadı, EN 2/9):
           içerikte baştan sonra boşluk yok, sonda dolgu yok; asgari boy `Market`in GÖVDESİNDE türer (`piyasaAsgariIcerik`:
           durum değil, `onChange` yok, klavyeye bakmaz; pay = çiplerin tepe boşluğu) ve içeriğe `frame(minHeight:)` ile
           verilir. Toplayıcı durum zinciri tutmaz (yalnız üst güvenli alan + dokunuş): kural doğruyken kabın GERÇEK ofsetini
           (`PiyasaBasKaymasi.ofset`) sınırlı sayıda yoklar, hedefin (`baş + pay`) gerisindeyse komutu yineler (animasyonsuz;
           dokunuşta durur; tetik değişince baştan). Başın kanalı ofseti AYNEN taşır (ek pay yok: 1:1), baş efekti aynen
           (`x400_piyasa_dokunus_guard` K).
  S6 FİYAT ETİKETİ Y EKSENİ SÖZÜNÜ ÖRTMEZ (denetim 2; L'de de var) — güncel fiyat etiketi hizasındaki sözü yarım örtüyordu.
       S6a kural (swiftc, `SKGrafikEksenIsaretleri.fiyatEtiketiOrter` KOŞAR): iki kutunun dikey mesafesi yarı boylarının
           toplamından küçükse örter (sınırda örtmez); uzak söz, ölçüsüz çizim alanı, fiyat yok → örtmez.
       S6b bağ: Y ekseninde söz yalnız örtülmüyorsa görünür (ızgara + çentik her işarette); fiyat = son kapanış (etiketin
           çizgisi), aralık = Y ölçeği, çizim alanının boyu ölçülür (`chartPlotStyle`, ≥ 1 pt), etiketin boyu = sözün satır
           boyu (`.caption2` ile ölçekli) + iki dikey iç pay (etiketin kendi payıyla AYNI sabit).
           Denetim 4 (b): kurala sözün SATIR boyu değil MÜREKKEP boyu girer (`eksenSozMurekkebi`: rakam boyu + 1 + 1 pt
           nefes, `.caption2` ile ölçekli). Satır boyuyla kural rakamı etikete değmeyen sözü de düşürüyordu (EN AX1
           «62,850.00» etiketin 27 pt üstünde basılmadı; TR'de 30 pt → basıldı).
  S7 FİYAT ETİKETİ EKRANDA KALIR (denetim 4 a; rakam enine bağlı) — AX1'de etiket («$62.803,08») ekranın sağ kenarında
     kırpılıyordu: Y ekseni bandı yalnız sözün eni kadardı (ince, `$` yok), etiket (kalın + `$` + 8 pt iç pay) ondan geniş.
     Alfa kararı: L'de (etiket kırpılmıyorken) çizim alanı DARALMAZ; bant yalnız etiket kırpılacaksa açılır.
       S7a kural (swiftc, `SKGrafikEksenIsaretleri.etiketBantEni` KOŞAR): etiketin sözden taşan kısmı kenar boşluğu +
           bant payına (4 pt: Swift Charts bandı sözden geniş tutar; iz L söz 55,7 → bant 62) sığıyorsa 0 (sınır dahil; L:
           73,7 − 55,7 = 18 ≤ 20,7); sığmıyorsa etiket − kenar boşluğu − bant payı + 4 pt kenar payı (AX1: 120 − 16,7 → 103,3);
           ölçü yoksa 0.
       S7b bağ: Y ekseninin HER sözü kuralın verdiği ende, boyu 0 bir yer tutucu taşır (örtme kuralına bağlı değil);
           etiket ve söz TEMSİLÎ kopyadan ölçülür (eş genişlikli rakam, kısıtsız, gizli; tick'te ölçüm yok), grafiğin sağ
           kenarı pencere koordinatında, pencere eni `Normalize.kullanilabilirGenislik`; ölçümler ≥ 0,5 pt kapılı.
       S7c bağ — etiket TEK tanım: çizim (`olcu: false`) ve ölçü kopyası aynı `GrafikFiyatEtiketi`; punto + iç pay tek yerde;
           etikette kesme / küçültme yok.
  S8 ÇİZGİ ÇİZİM ALANININ DIŞINA TAŞMAZ (denetim 4 gezerken görülen; alfa: bu dalda) — Swift Charts çizim alanını kırpmaz;
     pencere yeni mumla kayınca dışarıda kalan eski mumlar sola, kenar boşluğuna çiziliyordu (iz: «Süre» 600 sn pencere,
     30 sn'de bir kayma, 19 → 56 mum dışarıda; karede çizginin en sol sütunu 49 → 11 px).
       S8a kural (swiftc, `SKGrafikEksenIsaretleri.pencereyeKirp` KOŞAR): içerideki noktalar aynen (sınır dahil), pencereyi
           kesen parçanın kenar değeri doğrusal aradeğerle (solda ve sağda), pencereyi boydan boya geçen tek parça iki kenar
           noktası verir; tümü dışarıda → boş; pencere okunamıyorsa aynen.
       S8b bağ: seri `pencereMumlari(items, bas: domainStart, son: domainEnd)`den çizilir (kural `pencereyeKirp`, x =
           `openTime`, y = kapanış); son nokta işareti yalnız pencerenin içindeyse; fiyat çizgisi + etiket hep.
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
# Denetim 4 (b) — son yedi vaka grafiğin verdiği ölçüyle (söz = mürekkep; iz 11-19: AX1 19,33 / 29 → eşik 24,165 pt; L 10 / 17 →
# 13,5 pt). Aralık = çizim boyu = 100 → mesafe pt = |değer − fiyat|. EN AX1 karesi: söz etiketin 27 pt üstünde → basılır
# (satır boyuyla 25 / 29 → eşik 27: sınırda düşüyordu).
ORTER = [(63100, "63111.0", 400, 200, 13, 17, "true"), (63200, "63111.0", 400, 200, 13, 17, "false"), (63081, "63111.0", 400, 200, 13, 17, "false"),
         (63082, "63111.0", 400, 200, 13, 17, "true"), (63141, "63111.0", 400, 200, 13, 17, "false"), (63140, "63111.0", 400, 200, 13, 17, "true"),
         (63050, "62924.78", 500, 120, 23.6, 27.6, "false"), (63000, "62924.78", 500, 120, 23.6, 27.6, "true"), (62900, "62924.78", 500, 120, 23.6, 27.6, "true"),
         (63100, "nil", 400, 200, 13, 17, "false"), (63100, "63111.0", 0, 200, 13, 17, "false"), (63100, "63111.0", 400, 0, 13, 17, "false"),
         (63100, "63111.0", 400, 200, 0, 17, "false"), (63100, "Double.nan", 400, 200, 13, 17, "false"),
         (62835, "62808.0", 100, 100, 19.33, 29, "false"), (62832.5, "62808.0", 100, 100, 19.33, 29, "false"), (62832, "62808.0", 100, 100, 19.33, 29, "true"),
         (62784, "62808.0", 100, 100, 19.33, 29, "true"), (62783.5, "62808.0", 100, 100, 19.33, 29, "false"),
         (62821.5, "62808.0", 100, 100, 10, 17, "false"), (62821, "62808.0", 100, 100, 10, 17, "true")]
# (etiket, söz, grafiğin sağı, pencere, beklenen ×10) — iz 11-19: L 73,7 / 55,7 / 385,3 / 402 → 0 · AX1 120 / 94,7 → 103,3
BANT = [(73.7, 55.7, 385.3, 402, 0), (120, 94.7, 385.3, 402, 1033), (79.6, 59, 385.3, 402, 0), (79.8, 59, 385.3, 402, 631), (120, 97, 402, 402, 1200),
        (120, 97, 400, 402, 1180), (120, 97, 300, 402, 0), (0, 59, 385.3, 402, 0), (73.7, 0, 385.3, 402, 0), (73.7, 59, 0, 402, 0),
        (73.7, 59, 385.3, 0, 0), ("Double.nan", 59, 385.3, 402, 0), (120, 97, 420, 402, 1200), (50, 59, 385.3, 402, 0)]
# (noktalar [(x, y)], bas, son, beklenen [(x, y)])
KIRP = [([(0, 10), (10, 20), (20, 30), (30, 40)], 10, 20, [(10, 20), (20, 30)]),
        ([(0, 10), (10, 20), (20, 30), (30, 40)], 5, 30, [(5, 15), (10, 20), (20, 30), (30, 40)]),
        ([(0, 10), (10, 20), (20, 30), (30, 40)], 0, 25, [(0, 10), (10, 20), (20, 30), (25, 35)]),
        ([(0, 10), (10, 20), (20, 30), (30, 40)], 12, 18, [(12, 22), (18, 28)]),
        ([(0, 10), (10, 20), (20, 30), (30, 40)], -5, 35, [(0, 10), (10, 20), (20, 30), (30, 40)]),
        ([(0, 10), (10, 20)], 20, 30, []), ([(40, 10), (50, 20)], 20, 30, []), ([], 0, 10, []),
        ([(0, 10), (10, 20), (20, 30)], 20, 10, [(0, 10), (10, 20), (20, 30)]),
        ([(0, 10), (10, 30), (20, 10)], 5, 15, [(5, 20), (10, 30), (15, 20)]), ([(5, 7)], 0, 10, [(5, 7)]), ([(15, 7)], 0, 10, [])]
# (taban, oran ifadesi, beklenen ×1000 listesi)
BASAMAK = [("0.76", "0.6", [659, 557, 456]), ("0.76", "1.0", []), ("0.76", "1.2", []), ("0.76", "0.0", []), ("0.76", "-0.5", []),
           ("0.76", "CGFloat.nan", []), ("0.0", "0.6", []), ("0.76", "0.25", [570, 380, 190]), ("0.76", "0.99", [757, 755, 752])]
# (toplanir, ust ifadesi, şerit oranı ifadesi, tepe boşluğu ifadesi, beklenen)
HEDEF_PAYI = [("true", "61", "0.8", "32", 13), ("true", "61.98", "0.8", "32", 13), ("true", "59", "0.8", "32", 12), ("true", "50", "0.8", "32", 10),
              ("false", "61", "0.8", "32", 0), ("true", "0", "0.8", "32", 0), ("true", "-4", "0.8", "32", 0), ("true", "CGFloat.nan", "0.8", "32", 0),
              ("true", "61", "1", "32", 0), ("true", "61", "0", "32", 32), ("true", "61", "0", "29.7", 29), ("true", "61", "-0.5", "32", 0),
              ("true", "61", "CGFloat.nan", "32", 0), ("true", "61", "0.8", "0", 0), ("true", "61", "0.8", "8", 8)]
# (toplanir, bas, pay, pencere ifadesi, beklenen)
ASGARI = [("true", 202, 32, "374", 608), ("true", 202, 13, "374", 589), ("true", 202, 13, "342.3333", 558), ("true", 202, 0, "374", 576), ("false", 202, 13, "374", 0),
          ("true", 0, 13, "374", 0), ("true", 202, 13, "0", 0), ("true", 202, -1, "374", 0), ("true", 202, 13, "CGFloat.nan", 0),
          ("true", 202.4, 13, "374", 590)]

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
    yasa: dict[str, list[str]] = {k: [] for k in ("S1a", "S1b", "S1c", "S2a", "S2b", "S3a", "S3b", "S3c", "S4a", "S4b", "S5a", "S5b", "S6a", "S6b", "S7a", "S7b", "S7c", "S8a", "S8b", "V1")}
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
    s += "\n".join(f'    print("b{i}|" + String(Int((E.etiketBantEni(etiket: {e}, soz: {z}, grafikSagi: {g}, pencere: {w}) * 10).rounded())))'
                   for i, (e, z, g, w, _) in enumerate(BANT)) + "\n"
    s += "\n".join(f'    print("k{i}|" + E.pencereyeKirp([{", ".join(f"E.Nokta(x: {x}, y: {y})" for x, y in n)}], bas: {b}, son: {so}).map {{ "\\($0.x):\\($0.y)" }}.joined(separator: " "))'
                   for i, (n, b, so, _) in enumerate(KIRP)) + "\n"
    s += '    print("b_pay|" + String(Int((E.etiketBantEni(etiket: 120, soz: 97, grafikSagi: 385.3, pencere: 402, kenarPayi: 0) * 10).rounded())))\n'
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
        for i, v in enumerate(BANT):
            if c.get(f"b{i}") != str(v[4]):
                yasa["S7a"].append(f"etiketBantEni{v[:4]}: beklenen {v[4] / 10}, çıkan {c.get(f'b{i}')} (×10)")
        if c.get("b_pay") != "993":
            yasa["S7a"].append(f"etiketBantEni: kenar payı 0 iken 120 − 16,7 − 4 = 99,3 olmalı, çıkan {c.get('b_pay')} (×10)")
        for i, v in enumerate(KIRP):
            bek = " ".join(f"{float(x)}:{float(y)}" for x, y in v[3])
            if c.get(f"k{i}", "").strip() != bek:
                yasa["S8a"].append(f"pencereyeKirp{v[:3]}: beklenen «{bek}», çıkan «{c.get(f'k{i}')}»")
        for i, v in enumerate(ORTER):
            if c.get(f"o{i}") != v[6]:
                yasa["S6a"].append(f"fiyatEtiketiOrter{v[:6]}: beklenen {v[6]}, çıkan {c.get(f'o{i}')}")
    # S6b
    # #440 ikinci aşama: ızgara çizgisi gövde katmanına taşındı (`GrafikGovdeKatmani.swift`, nöbet `x440b_kuyruk_guard` B: her işarette ızgara).
    if not re.search(r"AxisTick\(\)\.foregroundStyle\(Color\.rdlMetin\)\s*if let val: Double = v\.as\(Double\.self\) \{\s*"
                     r"let ortulu: Bool = SKGrafikEksenIsaretleri\.fiyatEtiketiOrter\(deger: val, fiyat: items\.last\?\.close, aralik: yDomain\.upperBound - yDomain\.lowerBound,\s*"
                     r"cizimBoyu: Double\(cizimAlaniBoyu\), sozBoyu: Double\(eksenSozMurekkebi\),\s*"
                     r"etiketBoyu: Double\(eksenSozBoyu \+ 2 \* Self\.fiyatEtiketiDikeyPayi\)\)\s*AxisValueLabel \{", grafik) \
            or not re.search(r"if !ortulu \{\s*Text\(SKSayi\.eksen\(val, dil: dil, hane: eksenHane\)\)\s*\}\s*\}\s*\}\s*\.foregroundStyle\(Color\.rdlSoluk\)\s*\.font\(\.caption2\)", grafik) \
            or grafik.count("fiyatEtiketiOrter(") != 1:
        yasa["S6b"].append("Y ekseni: ızgara + çentik her işarette, söz yalnız fiyat etiketi örtmüyorsa görünür (kural `fiyatEtiketiOrter`, son kapanış · Y ölçeği · ölçülen çizim boyu · sözün mürekkep boyu)")
    if "@ScaledMetric(relativeTo: .caption2) private var eksenSozMurekkebi: CGFloat = 10" not in grafik:
        yasa["S6b"].append("sözün mürekkep boyu `.caption2` ile ölçeklenmiyor (L'de 10 pt: rakam 8 + nefes 1 + 1)")
    # S7b
    if not re.search(r"AxisValueLabel \{\s*ZStack\(alignment: \.leading\) \{\s*Color\.clear\s*\.frame\(width: bantEni, height: 0\)\s*\.accessibilityHidden\(true\)\s*if !ortulu \{", grafik):
        yasa["S7b"].append("Y ekseni sözü bandın yer tutucusunu taşımıyor (en kuraldan · boyu 0) — bant etiketten dar kalır, AX1'de etiket sağdan taşar")
    # #440 ikinci aşama: `bantEni` gövde katmanına da aynen geçer (`bantEni: bantEni`, ikiz eksen) → 2 + 2.
    if grafik.count("ortulu") != 2 or grafik.count("AxisValueLabel {") != 2 or grafik.count("bantEni") != 4 or grafik.count("bantEni: bantEni") != 1:
        yasa["S7b"].append("yer tutucu örtme kuralına bağlanmış (örtülen sözde bant daralır) ya da Y ekseninde ikinci bir söz / bant var")
    if not re.search(r"let bantEni: CGFloat = CGFloat\(SKGrafikEksenIsaretleri\.etiketBantEni\(etiket: Double\(etiketEni\), soz: Double\(sozEni\), grafikSagi: Double\(grafikSagi\),\s*"
                     r"pencere: Double\(Normalize\.kullanilabilirGenislik\)\)\)", grafik):
        yasa["S7b"].append("bandın eni kuraldan gelmiyor (`etiketBantEni`: etiket · söz · grafiğin sağı · pencere; kenar payı kuralın sabiti)")
    if not re.search(r"\.frame\(width: normalizeWidth\(360\), height: cizimBoyu\)\s*\.onGeometryChange\(for: CGFloat\.self\) \{ \$0\.frame\(in: \.global\)\.maxX \} action: \{ x in\s*"
                     r"if abs\(x - grafikSagi\) >= 0\.5 \{ grafikSagi = x \}", grafik) or grafik.count("grafikSagi = ") != 1:
        yasa["S7b"].append("grafiğin sağ kenarı pencere koordinatında ölçülmüyor (çerçeveden sonra · ≥ 0,5 pt kapısı)")
    if not re.search(r"\.background \{\s*GrafikFiyatEtiketi\(symbol: symbol, olcu: true\)\s*\.monospacedDigit\(\)\s*\.fixedSize\(\)\s*\.hidden\(\)\s*\.accessibilityHidden\(true\)\s*"
                     r"\.onGeometryChange\(for: CGFloat\.self\) \{ \$0\.size\.width \} action: \{ en in\s*if abs\(en - etiketEni\) >= 0\.5 \{ etiketEni = en \}", grafik) \
            or grafik.count("etiketEni = ") != 1:
        yasa["S7b"].append("etiketin eni temsilî kopyadan ölçülmüyor (aynı etiket · `olcu: true` · eş genişlikli rakam · kısıtsız · gizli · ≥ 0,5 pt)")
    if not re.search(r"\.background \{\s*Text\(CoinValue\.olcuDizgesi\(SKSayi\.eksen\(items\.last\?\.close \?\? 0, dil: dil, hane: eksenHane\)\)\)\s*\.font\(\.caption2\)\s*"
                     r"\.monospacedDigit\(\)\s*\.fixedSize\(\)\s*\.hidden\(\)\s*\.accessibilityHidden\(true\)\s*"
                     r"\.onGeometryChange\(for: CGFloat\.self\) \{ \$0\.size\.width \} action: \{ en in\s*if abs\(en - sozEni\) >= 0\.5 \{ sozEni = en \}", grafik) \
            or grafik.count("sozEni = ") != 1:
        yasa["S7b"].append("sözün eni temsilî kopyadan ölçülmüyor (eksenin biçimi · `.caption2` · eş genişlikli rakam · kısıtsız · gizli · ≥ 0,5 pt)")
    b = blok(yasa, EKSEN.read_text(encoding="utf-8"), "FIYAT-ETIKETI-BANDI")
    if b and ("static let etiketKenarPayi = 4.0" not in b or "static let etiketBantPayi = 4.0" not in b):
        yasa["S7b"].append("kenar payı 4 pt, bant payı 4 pt olmalı (ölçülen değerler; bant payı büyürse AX1'de etiket kenara yaklaşır)")
    # S7c
    if grafik.count("GrafikFiyatEtiketi(") != 2 or grafik.count("struct GrafikFiyatEtiketi: View") != 1 or grafik.count("LivePriceText(") != 1 \
            or not re.search(r"\.annotation\(position: \.trailing, alignment: \.leading\) \{\s*GrafikFiyatEtiketi\(symbol: symbol, olcu: false\)\s*\}", grafik):
        yasa["S7c"].append("etiket tek tanımdan çizilmeli: çizim `GrafikFiyatEtiketi(olcu: false)`, ölçü kopyası `olcu: true` (ayrı tanım = ölçü ile etiket ayrışır)")
    m = re.search(r"struct GrafikFiyatEtiketi: View \{(.*?)\n\}\n", grafik, re.S)
    if not m or not re.search(r"LivePriceText\(\s*symbol: symbol,\s*font: \.caption2\.bold\(\),\s*forcedColor: Color\.rdlMetin,\s*olcu: olcu\s*\)\s*"
                              r"\.padding\(\.horizontal, PriceLineChart\.fiyatEtiketiYatayPayi\)\s*\.padding\(\.vertical, PriceLineChart\.fiyatEtiketiDikeyPayi\)", m.group(1)):
        yasa["S7c"].append("`GrafikFiyatEtiketi`: kopya ile çizim aynı punto, aynı iç pay, `olcu` aynen `LivePriceText`e")
    elif re.search(r"\.lineLimit\(|\.minimumScaleFactor\(|\.truncationMode\(|\.frame\(", m.group(1)):
        yasa["S7c"].append("etikette kesme / küçültme / sabit en olmamalı")
    # S8b
    if "let cizilen: [Candle] = Self.pencereMumlari(items, bas: domainStart, son: domainEnd)" not in grafik \
            or "let seyrek: [Candle] = Self.seyrekMumlar(cizilen, bas: domainStart, son: domainEnd, en: cizimAlaniEni)" not in grafik \
            or "let govde: [Candle] = bolum.map { Array(seyrek[..<$0.sabitSon]) } ?? []" not in grafik \
            or "let kuyruk: [Candle] = bolum.map { Array(seyrek[$0.kuyrukBas...]) } ?? seyrek" not in grafik \
            or "seriesContent(items: kuyruk, yMin: yMin, pad: pad, renk: yonRenk, dolguUstu: dolguUstu)" not in grafik or grafik.count("seriesContent(") != 2:  # #440: kırpılan seri seyreltilip çizilir (ikinci aşama: gövde + kuyruk, ikisi de `seyrek`ten)
        yasa["S8b"].append("seri görünen pencereye kırpılmadan çiziliyor (`pencereMumlari(items, bas: domainStart, son: domainEnd)`) — pencere kayınca çizgi sola taşar")
    if not re.search(r"static func pencereMumlari\(_ mumlar: \[Candle\], bas: Date, son: Date\) -> \[Candle\] \{.*?"
                     r"SKGrafikEksenIsaretleri\.pencereyeKirp\(mumlar\.map \{ SKGrafikEksenIsaretleri\.Nokta\(x: \$0\.openTime, y: \$0\.close\) \}, bas: b, son: s\)", grafik, re.S) \
            or "let b = bas.timeIntervalSince1970, s = son.timeIntervalSince1970" not in grafik:
        yasa["S8b"].append("`pencereMumlari` kuraldan kırpmıyor (`pencereyeKirp`: x = `openTime`, y = kapanış, pencere = görünen aralık)")
    if "let sonNoktaGorunur: Bool = items.last.map { $0.day >= domainStart && $0.day <= domainEnd } ?? false" not in grafik \
            or "currentPriceIndicator(symbol: symbol, item: lastItem, nokta: sonNoktaGorunur)" not in grafik \
            or not re.search(r"if nokta \{\s*PointMark\(\s*x: \.value\(\"Time\", item\.day\),", grafik):
        yasa["S8b"].append("son nokta işareti pencerenin dışındayken de çiziliyor (çizim alanının dışına düşer)")
    if not re.search(r"nokta: Bool\s*\) -> some ChartContent \{\s*RuleMark\(y: \.value\(\"Current Price\", item\.close\)\).*?\.annotation\(position: \.trailing, alignment: \.leading\) \{\s*GrafikFiyatEtiketi\(symbol: symbol, olcu: false\)\s*\}\s*if nokta \{", grafik, re.S):
        yasa["S8b"].append("fiyat çizgisi + etiket nokta koşuluna bağlanmış (hep çizilmeli)")
    if grafik.count("nokta ?") or grafik.count("if nokta") != 1:
        yasa["S8b"].append("`nokta` yalnız son nokta işaretini açıp kapatmalı")
    if not re.search(r"\.chartPlotStyle \{ alan in\s*alan\.onGeometryChange\(for: CGFloat\.self\) \{ \$0\.size\.height \} action: \{ h in\s*"
                     r"if abs\(h - cizimAlaniBoyu\) >= 1 \{ cizimAlaniBoyu = h \}", grafik) or grafik.count("cizimAlaniBoyu = ") != 1:
        yasa["S6b"].append("çizim alanının boyu ölçülmüyor (ya da ≥ 1 pt kapısı yok: kare başına yazım)")
    if "@ScaledMetric(relativeTo: .caption2) private var eksenSozBoyu: CGFloat = 13" not in grafik \
            or not re.search(r"\.foregroundStyle\(Color\.rdlSoluk\)\s*\.font\(\.caption2\)", grafik):
        yasa["S6b"].append("söz boyu Y ekseni sözünün puntosuyla (`.caption2`) ölçeklenmiyor")
    if "static let fiyatEtiketiDikeyPayi: CGFloat = 2" not in grafik or grafik.count(".padding(.vertical, PriceLineChart.fiyatEtiketiDikeyPayi)") != 1 \
            or not re.search(r"font: \.caption2\.bold\(\),\s*forcedColor: Color\.rdlMetin,\s*olcu: olcu\s*\)\s*\.padding\(\.horizontal, PriceLineChart\.fiyatEtiketiYatayPayi\)\s*\.padding\(\.vertical, PriceLineChart\.fiyatEtiketiDikeyPayi\)", grafik):
        yasa["S6b"].append("etiketin dikey payı ile kuralın sayısı aynı sabitten gelmiyor (etiket `.caption2` + pay)")
    # S2b
    if "@ScaledMetric(relativeTo: .caption) private var eksenYaziOlcegi: CGFloat = 1" not in grafik:
        yasa["S2b"].append("grafik eksen sözünün ölçeğini okumuyor (`@ScaledMetric(relativeTo: .caption)`)")
    if "let sozluSirali: [Date] = SKGrafikEksenIsaretleri.sozluler(eksen.anlar, cozunurluk: eksen.cozunurluk, yaziOlcegi: Double(eksenYaziOlcegi))" not in grafik \
            or "let sozlu: Set<Date> = Set(sozluSirali)" not in grafik:
        yasa["S2b"].append("sözlü işaretler kuraldan (`sozluler`) gelmiyor")
    if not re.search(r"AxisMarks\(values: ticks\) \{ v in\s*"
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
        s = "\n".join(f'    print("u{i}|" + String(Int(S.toplanmaHedefPayi(toplanir: {t}, ust: {u}, seritDolu: {o}, tepeBoslugu: {tb}))))'
                      for i, (t, u, o, tb, _) in enumerate(HEDEF_PAYI))
        s += "\n" + "\n".join(f'    print("a{i}|" + String(Int(S.toplanmaAsgariIcerik(toplanir: {t}, bas: {a}, pay: {py}, pencere: {pn}))))'
                               for i, (t, a, py, pn, _) in enumerate(ASGARI))
        c = swift_kos(yasa, [], f"import Foundation\nimport CoreGraphics\nenum S {{\n{b}\n}}\n@main struct P {{ static func main() {{\n{s}\n}} }}\n")
        if c is not None:
            for i, v in enumerate(HEDEF_PAYI):
                if c.get(f"u{i}") != str(v[4]):
                    yasa["S3a"].append(f"hedef payı{v[:4]}: beklenen {v[4]}, çıkan {c.get(f'u{i}')}")
            for i, v in enumerate(ASGARI):
                if c.get(f"a{i}") != str(v[4]):
                    yasa["S3b"].append(f"asgari içerik{v[:4]}: beklenen {v[4]}, çıkan {c.get(f'a{i}')}")
        if "icerik" in b.split("static func toplanmaAsgariIcerik", 1)[-1].split("{", 1)[0]:
            yasa["S3b"].append("asgari içerik ÖLÇÜLEN içerik boyunu girdi almamalı (kuruluşta oynuyor)")
    # S3c
    if not re.search(r"if basUzanir \{ Color\.clear\.frame\(height: piyasaBasBoyu\) \}\s*TimeButtons\(", piyasa) \
            or "UstPay" in piyasa or "ustPay" in piyasa:
        yasa["S3c"].append("başın payından sonra içerikte boşluk olmamalı (baş açıkken skorla «Süre» arasında bant kalır)")
    if "Dolgu" in piyasa or "dolgu" in piyasa:
        yasa["S3c"].append("ölçüme bağlı dolgu geri gelmiş (içerik asgari boyla uzar)")
    if not re.search(r"\.coordinateSpace\(\.named\(Self\.icerikAlani\)\)\s*"
                     r"\.frame\(minHeight: piyasaAsgariIcerik > 0 \? piyasaAsgariIcerik : nil, alignment: \.top\)", piyasa):
        yasa["S3c"].append("içerik asgari boyu almıyor (`frame(minHeight:)`, tepeye hizalı; toplanmıyorsa yok)")
    if not re.search(r"private var piyasaAsgariIcerik: CGFloat \{\s*guard basUzanir, kademe >= Self\.sonKademe else \{ return 0 \}\s*"
                     r"let kural = Self\.basToplanir\(pencere: piyasaPencereBoyu, grafikTepesi: piyasaGrafikTepesi, sekme: piyasaSekmeBoyu,\s*"
                     r"bas: piyasaBasBoyu, bosluk: normalizeHeight\(6\), asgariGrafik: normalizeHeight\(180\)\)\s*"
                     r"return Self\.toplanmaAsgariIcerik\(toplanir: kural, bas: piyasaBasBoyu, pay: normalizeHeight\(32\), pencere: piyasaPencereBoyu\)\s*\}", piyasa):
        yasa["S3c"].append("asgari boy gövdede kuraldan türemiyor (`piyasaAsgariIcerik`: SK · son kademe · toplanma kuralının sayıları · pay 32; klavyeye bakmaz)")
    if piyasa.count("piyasaAsgariIcerik") != 4 or "@State private var piyasaAsgariIcerik" in piyasa or "piyasaToplanmaAsgariIcerik" in piyasa \
            or "$piyasaAsgariIcerik" in piyasa:
        yasa["S3c"].append("asgari boy DURUM olmamalı (olayla yazılan durum kuruluşta kaçıyor); gövdede türer, iki yerde okunur")
    if "AralikKomsuPayi(ust: normalizeHeight(32), alt: normalizeHeight(6))" not in piyasa \
            or "tepeBoslugu: normalizeHeight(32), asgariIcerik: piyasaAsgariIcerik, kayma: basKayma))" not in piyasa:
        yasa["S3c"].append("payın tavanı aralık çiplerinin tepe boşluğuyla (32) aynı sayı olmalı")
    i = piyasa.find("final class PiyasaBasKaymasi: ObservableObject")
    j = piyasa.find("struct PiyasaBasOkuyucu", i)
    kn = piyasa[i:j] if 0 <= i < j else ""
    if "let yeni = min(max(Self.taban, ham), Self.tavan)" not in kn or "toplanma" in kn or "fazla" in kn:
        yasa["S3c"].append("`PiyasaBasKaymasi`: baş içerikle 1:1 — kanal ofsete pay eklememeli (denetim 3 şart 2)")
    if "toplanmaFazlasi" in piyasa:
        yasa["S3c"].append("`toplanmaFazlasi` geri gelmiş (baş önden gidemez: plan § 0.3 Chrome)")
    if not re.search(r"enum SKSaatSeridiOlcusu \{\s*static var dolu: CGFloat \{ CGFloat\(SKSaatSeridi\.dolu\) \}\s*\}", kabuk):
        yasa["S3c"].append("şeridin örten oranı tek kaynaktan (`SKSaatSeridi.dolu`) gelmiyor")
    i = piyasa.find("struct PiyasaBasToplayici: ViewModifier")
    j = piyasa.find("struct PiyasaBasKaymaEfekti", i)
    g = piyasa[i:j] if 0 <= i < j else ""
    for parca, ne in (
            ("boy + Market.toplanmaHedefPayi(toplanir: toplanir, ust: ust, seritDolu: SKSaatSeridiOlcusu.dolu, tepeBoslugu: tepeBoslugu)", "hedef = baş + pay (pay kuraldan, şeridin oranından)"),
            (".onScrollGeometryChange(for: CGFloat.self) { g in\n                    g.contentInsets.top\n                } action: { _, yeni in\n                    ust = yeni", "üst güvenli alan kabın ölçüsünden"),
            (".task(id: Tetik(toplanir: toplanir, boy: boy, ust: ust, asgari: asgariIcerik)) {\n                    guard toplanir, boy > 0 else { return }", "tetik = kural + baş + üst güvenli alan + asgari boy; yalnız kural doğruyken"),
            ("for _ in 0..<Self.yoklamaSayisi {\n                        if Task.isCancelled || dokunuldu { return }\n                        let h = hedef\n"
             "                        if kayma.ofset < h - 1 { konum.scrollTo(y: h) }\n                        try? await Task.sleep(for: Self.yoklamaArasi)",
             "kabın gerçek ofseti sınırlı sayıda yoklanmalı; gerideyse komut yinelenmeli; dokunuşta durmalı"),
            ("private static let yoklamaSayisi = 16", "yoklama sınırlı olmalı"),
            ("private static let yoklamaArasi: Duration = .milliseconds(250)", "yoklama aralığı"),
            ("if yeni == .interacting { dokunuldu = true }", "oyuncu dokununca toplanma bırakılmalı")):
        if g.count(parca) != 1:
            yasa["S3c"].append(f"`PiyasaBasToplayici`: {ne}")
    if g.count("let kayma: PiyasaBasKaymasi") != 2:
        yasa["S3c"].append("`PiyasaBasToplayici`: kanal gözlenmemeli (yayını gövdeye gelmez; düz `let`)")
    if ".onChange(" in g or "@Binding" in g or "contentSize" in g or "@ObservedObject" in g or g.count("@State") != 3:
        yasa["S3c"].append("`PiyasaBasToplayici`: olay zinciri / içerik boyu ölçümü / bağ geri gelmiş (durum: üst güvenli alan · konum · dokunuş)")
    if "withAnimation" in g or ".animation(" in g:
        yasa["S3c"].append("`PiyasaBasToplayici`: toplanmış açılış animasyonsuz olmalı")

    kirmizi = [(h, m) for h, l in yasa.items() for m in l]
    if kirmizi:
        print("🔴 x420_sart")
        for h, m in kirmizi:
            print(f"  {h} · {m}")
        return 1
    print(f"✅ x420_sart: S1 fiyat satırı sığmazsa alt alta (swiftc {len(ALT_ALTA)} vaka · ölçü kopyası temsilî · fiyat + mühür birlikte) · "
          f"S2 eksen sözü seyrelir (swiftc {len(SOZ_ADIMI) + 5} vaka · işaretler aynen) · S4 en yeni an hep sözlü, söz doğal eninde ve grafiğin "
          f"içinde (swiftc {len(SOZ_SOLU) + 1} vaka · bağ) · S5 üst çubuk şeridi büyük yazıda kaymadan sığar (swiftc {len(BASAMAK)} vaka · bağ) · S6 fiyat etiketinin hizasındaki Y sözü basılmaz, rakamı etikete değmeyen basılır (swiftc {len(ORTER)} vaka · bağ) · S7 fiyat etiketi ekranda kalır, bant yalnız etiket kırpılacaksa açılır (swiftc {len(BANT) + 1} vaka · bağ · tek tanım) · S8 çizgi görünen pencereye kırpılır, çizim alanının dışına taşmaz (swiftc {len(KIRP)} vaka · bağ) · S3 toplanmış baş saatin altından "
          f"tamamen çıkar, baş 1:1, bant yok, asgari içerik ölçüme bağlı değil (swiftc pay {len(HEDEF_PAYI)} + asgari {len(ASGARI)} vaka · bağ)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
