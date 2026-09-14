#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — BAKİYE SIĞMASI (G9 · para hanesi asla kırpılmaz)

═══ NEDEN VAR — AYNI YASA, ÜÇÜNCÜ KEZ ═════════════════════════════════════
*"Para hanesi asla kırpılmaz"* hükmü bu depoda İKİ KEZ verildi ve iki kez
AYRI BİR BİLEŞENDE yeniden kırıldı:

  · 21.144 — `HeaderView`in zincir satırı bakiyeyi kırpıyordu.
             `.layoutPriority(2)` + `ViewThatFits` merdiveniyle kapandı.
  · 21.189 — `WalletCoin` (2026-09-14, `karne/probe/primer.png`):
             zemin `Rectangle().frame(width: 40, height: 30)` SABİTTİ,
             sayı ZStack'in içinde plakanın DIŞINA taşıyordu.
               "1,046,368"             ≈ 45pt → plakayı  5pt aşıyor
               "4,067,990,958,340,273" ≈ 95pt → plakayı 55pt aşıyor
             Karede iki sayı BİRBİRİNE DEĞİYORDU, sağdaki ekrandan TAŞIYORDU.

⚠ İkinci kusur birinciden BAĞIMSIZ doğdu: `HeaderView` düzeltilirken
  `WalletCoin` hiç okunmadı. **Bir hüküm, uygulandığı yüzeyde kalır;
  YASAYA dönüşmesi için bir nöbet ister.** Bu nöbet o dönüşümdür.

═══ KUSURUN MEKANİĞİ — YAZILI ══════════════════════════════════════════════
`minimumScaleFactor(0.5)` tek başına KURTARMAZ. SwiftUI metni ancak ona bir
GENİŞLİK SINIRI verildiğinde ölçekler. Sabit genişlikli bir plakanın ÜSTÜNE
(ZStack) konan metne sınır verilmez — plaka metni kırpmaz, metin plakayı
AŞAR ve komşusuna girer. Doğru kurgu terstir: metin ölçülür, plaka ONUN
etrafında `.background` olarak büyür.

═══ YASALAR ════════════════════════════════════════════════════════════════
  P1  BAKİYE PLAKASI SABİT GENİŞLİKLİ OLAMAZ. Bir bakiye bileşeninin
      gövdesinde `Rectangle()` + `.frame(width:` ikilisi bulunamaz.
      Plaka `.background(...)` ile içeriğin ETRAFINDA doğar.
  P2  BAKİYE ÖLÇEKLENİR. Her bakiye bileşeninde `minimumScaleFactor` ve
      `lineLimit(1)` durur — bakiye KISALMAZ, ÖLÇEKLENİR (21.x, FACT).
  P3  ŞERİDİN İKİ KENARI VAR. `ScoreHeading`de hem `.padding(.leading`
      hem `.padding(.trailing` bulunur. Tek kenarlı bir satır, uzun bir
      sayı geldiğinde ekrandan taşar — kusur tam buydu.

═══ VAKUM ══════════════════════════════════════════════════════════════════
  V1  İzlenen bileşenlerin HEPSİ diskte bulunmalı; biri kaybolursa
      "ihlal yok" bir ölçüm değil bir KÖRLÜKTÜR.
  V2  Her bileşende bakiye metninin kendisi görülmeli (`coinValue` /
      `.monospacedDigit()`); görülmezse tarama yanlış dosyayı okuyordur.

═══ KÖR NOKTA — YAZILI ═════════════════════════════════════════════════════
  · Bu nöbet PİKSEL ölçmez; kaynakta bilinen üç tuzağı arar. Yeni bir
    kırpılma biçimi (ör. `.frame(maxWidth:)` ile daraltma) GÖRÜLMEZ —
    kare hâlâ gereklidir.
  · İzlenen bileşen listesi ELLE tutulur; yeni bir bakiye bileşeni
    doğarsa buraya YAZILMALIDIR (V1 onu bulamaz, çünkü adını bilmez).
  · 🔴 İLK HÂLİ ALT-DİZE ARIYORDU ve mutasyon onu yakaladı: `.padding(
    .trailing_SOKULDU` doğru adı İÇERDİĞİ için P3 sessiz kalıyordu.
    Artık her ara SINIRLI bir desen (paren/virgül) ile yapılır.
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"

# İZLENEN BAKİYE BİLEŞENLERİ — elle tutulur (bkz. kör nokta).
BILESENLER = {
    "WalletCoin": KAYNAK / "Components/Silkroad/WalletCoin.swift",
    "HeaderCoin": KAYNAK / "NewComponents/Activity/HeaderView.swift",
}
SERIT = KAYNAK / "Components/Silkroad/ScoreHeading.swift"

SABIT_PLAKA = re.compile(r"Rectangle\(\)[\s\S]{0,120}?\.frame\(\s*width:")


def suz(t: str) -> str:
    t = re.sub(r"^[^\S\n]*//.*$", "", t, flags=re.M)
    return re.sub(r"/\*.*?\*/", "", t, flags=re.S)


def govde(t: str, ad: str) -> str:
    """`struct <ad>: View { … }` gövdesini PARANTEZ DENGESİYLE al."""
    m = re.search(rf"struct\s+{re.escape(ad)}\s*:\s*View\s*{{", t)
    if not m:
        return ""
    d, j = 1, m.end()
    while j < len(t) and d > 0:
        if t[j] == "{":
            d += 1
        elif t[j] == "}":
            d -= 1
        j += 1
    return t[m.end():j]


def main() -> int:
    kirmizi = False
    okunan = 0

    # ── V1 ───────────────────────────────────────────────────────────────
    for ad, yol in BILESENLER.items():
        if not yol.exists():
            print(f"🔴 VAKUM V1 — dosya YOK: {yol.relative_to(KOK)} (bileşen {ad})")
            return 1
    if not SERIT.exists():
        print(f"🔴 VAKUM V1 — şerit YOK: {SERIT.relative_to(KOK)}")
        return 1

    for ad, yol in BILESENLER.items():
        g = govde(suz(yol.read_text(encoding="utf-8")), ad)
        if not g:
            print(f"🔴 VAKUM V1 — `struct {ad}: View` gövdesi bulunamadı "
                  f"({yol.name}); tarama kör.")
            return 1
        okunan += 1

        # ── V2 ───────────────────────────────────────────────────────────
        if "monospacedDigit" not in g and "coinValue" not in g:
            print(f"🔴 VAKUM V2 — {ad} gövdesinde bakiye metni GÖRÜLMEDİ; "
                  f"yanlış dosya okunuyor olabilir.")
            return 1

        # ── P1 ───────────────────────────────────────────────────────────
        m = SABIT_PLAKA.search(g)
        if m:
            satir = g[:m.start()].count("\n") + 1
            print(f"🔴 P1 SABİT GENİŞLİKLİ BAKİYE PLAKASI: {ad} (+{satir}. satır)")
            print("   Plaka metni kırpmaz — metin plakayı AŞAR ve komşusuna girer.")
            print("   Doğrusu: metin ölçülür, plaka `.background(...)` ile ETRAFINDA doğar.")
            kirmizi = True

        # ── P2 ───────────────────────────────────────────────────────────
        # 🔴 ALT-DİZE DEĞİL, ÇAĞRI ARANIR (2026-09-14, mutasyon öğretti):
        # ilk hâli `"minimumScaleFactor" not in g` diyordu ve mutasyon
        # `minimumScaleFactor_SOKULDU(0.5)` yazınca KAÇTI — çünkü bozuk ad
        # doğru adı İÇERİYOR. Aynı tuzak `.padding(.trailing` için de vardı.
        # ⇒ Depoda kayıtlı ders: *"varlık sorgusu kördür"* — bir metin
        #   nöbeti SINIR (paren/virgül) aramadan bir şeyin VARLIĞINI
        #   kanıtlayamaz.
        for etiket, desen in (("minimumScaleFactor(", r"\.minimumScaleFactor\s*\("),
                              ("lineLimit(1)", r"\.lineLimit\s*\(\s*1\s*\)")):
            if not re.search(desen, g):
                print(f"🔴 P2 BAKİYE ÖLÇEKLENMİYOR: {ad} içinde `{etiket}` YOK.")
                print("   Bakiye KISALMAZ, ÖLÇEKLENİR (FACT sayılar kısaltılmaz).")
                kirmizi = True

    # ── P3 ───────────────────────────────────────────────────────────────
    st = suz(SERIT.read_text(encoding="utf-8"))
    # Aynı sınır kuralı (bkz. P2): `.trailing_SOKULDU` doğru adı içerir.
    eksik = [e for e, d in ((".padding(.leading", r"\.padding\(\s*\.leading\s*,"),
                            (".padding(.trailing", r"\.padding\(\s*\.trailing\s*,"))
             if not re.search(d, st)]
    if eksik:
        print(f"🔴 P3 ŞERİDİN TEK KENARI VAR: {SERIT.name} içinde eksik → {eksik}")
        print("   Bir kenarı olan satırın iki kenarı olur; yoksa uzun sayı taşar.")
        kirmizi = True

    print(f"ⓘ BAKİYE SIĞMASI: {okunan} bileşen okundu · şerit iki kenarlı · "
          f"sabit plaka yok")
    print("   ⚠ Bu nöbet PİKSEL ölçmez; kaynakta bilinen ÜÇ tuzağı arar.")
    print("     Yeni bir kırpılma biçimi görünmez — kare hâlâ gereklidir.")
    print("   ⚠ İzlenen bileşen listesi ELLE tutulur: yeni bir bakiye bileşeni")
    print("     doğarsa bu dosyaya YAZILMALIDIR.")
    return 1 if kirmizi else 0


sys.exit(main())
