#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — BİRİNCİL EYLEM (G5 · görsel authenticity)

═══ NEDEN VAR ══════════════════════════════════════════════════════════════
Bir ekranın **bir tane** "şimdi bunu yap"ı olur. İki tane varsa oyuncu
seçmek zorunda kalır ve **seçim bir maliyettir**; üç tane varsa ekran
bağırır ve hiçbiri duyulmaz.

BİRİNCİL EYLEMİN ŞEKLİ (kaynaktan okunabilir):
    bir `Button` · DOLU zemin (`.background`/`.fill` + aksan) ·
    TAM GENİŞLİK (`maxWidth: .infinity`)
İkincil eylemler kenarlıklıdır (`strokeBorder`) ya da düz metindir.

═══ ÖLÇÜM (2026-09-14) ═════════════════════════════════════════════════════
    dolu + tam genişlik tuş taşıyan dosya : 16
    ekran düzeyinde TEK birincil          : 10
    ekran düzeyinde İKİ+ birincil         :  4

⚠ VE DÖRDÜ DE OKUNDU — HAM SAYI YANILTIR:
  · `PassiveHarvestSheet`  → `if sonuç { Done } else { Claim }`
       AYNI SLOTUN iki hâli, iki tuş DEĞİL.            **YANLIŞ ALARM**
  · `DailyChallengeView`   → `claim` (kazandığını al) ve `takePosition`
       (bugünün işi) FARKLI aşamalar; dosyada zaten yazılı bir
       birincil/ikincil kararı var (`playSecondaryLink` düz metin). **AKLANDI**
  · `LongShortSheet`       → ikisi de KART içi satış CTA'sı, ekranın
       birincili değil.                                 **AKLANDI**
  · `DailyReturnSceneHost` → altın "CLAIM DAY N" ve camgöbeği "CONTINUE"
       AYNI VStack'te, ikisi de tam genişlik DOLU.       🔴 **GERÇEK**
  ⇒ Düzeltildi: tahsil varken CONTINUE ikincilleşir (kenarlık + saydam).
     Tuş KALDIRILMADI — kaldırmak bir çıkışı yok ederdi (ESC kuralı);
     ikincilleştirmek SIRAYI söyler.

═══ YASALAR ════════════════════════════════════════════════════════════════
  B1  AYNI YIĞINDA İKİ DOLU BİRİNCİL DOĞMAZ. Bir `VStack` gövdesinde
      `maxWidth: .infinity` + DOLU aksan zemini taşıyan `Button` sayısı
      `YIGIN_TAVANI`nı aşamaz.
      ⚠ Koşullu dallar (`if/else`) TEK slot sayılır: aynı yerin iki hâli
        iki tuş değildir. Bu ayrım yapılmazsa sayı şişer.
  B2  ŞARTLI DOLGU KORUNUR. `DailyReturnSceneHost`ta CONTINUE tuşunun
      dolgusu `ikincil` bayrağına bağlıdır; bayrak sökülürse iki birincil
      geri gelir ve kimse görmez.

═══ VAKUM ══════════════════════════════════════════════════════════════════
  V1  Hiç dolu-tam-genişlik tuş bulunamazsa tarama KÖRDÜR → kırmızı.
      ("0 ihlal" ile "hiç bakmadım" aynı şekle sahip olamaz.)
  V2  ÇIPA: `fikstur/BirincilEylemFiksturu.swift.ornek` aynı yığında İKİ
      dolu birincil taşır. Görülmezse B1 taraması kördür.

═══ KÖR NOKTA — YAZILI ═════════════════════════════════════════════════════
  · Bir tuşun ekranın birincili mi yoksa bir KART'ın CTA'sı mı olduğunu
    kaynaktan kesin ayıramaz (ölçüm sırasında `LongShortSheet` tam bu
    sınırda kaldı ve ELLE okundu). Bu yüzden yasa "ekran başına" değil
    **AYNI VStack gövdesinde** kuruludur — orada iki dolu tuş her hâlükârda
    yan yana çizilir.
  · Renk/kontrast ölçmez; yalnız DOLU/DOLGUSUZ ayrımı yapar.
  · `sheet`/`overlay` içindekiler de sayılır (onlar da bir yüzeydir).
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
CIPA = Path(__file__).resolve().parent / "fikstur/BirincilEylemFiksturu.swift.ornek"

YIGIN_TAVANI = 1        # aynı VStack gövdesinde en fazla 1 dolu birincil
TARAMA_TABANI = 12      # 🔴 VAKUM EŞİĞİ, ölçüldü 2026-09-14: 18 tuş taranıyor.
                        # "0 bulundu" yetmez — tarama DARALIRSA da kör kalır.
                        # İlk yazımda `VStack\([^)]*\)` iç parantezde durdu ve
                        # sayı 18 yerine 2 çıktı; exit yine 0'dı. Bir eşik
                        # olmasaydı o daralma SESSİZ geçerdi.
SARTLI_DOLGU = (KAYNAK / "Components/DailyReturn/DailyReturnSceneHost.swift",
                "ikincil ? Color.clear : Color.brandCyan")

AKSAN = re.compile(
    r"\.(?:background|fill)\(\s*(?:Color\.)?\.?(?:brand\w+|tier\w+|accent\w*|"
    r"inkOnAccent|coin\w+|pulse\w+|set\w+|kervanAltini|LinearGradient|\w*[Aa]ccent\w*)")


YIGIN_BASI = re.compile(r"\bVStack\b")


def yigin_acilisi(t: str, bas: int) -> int:
    """`VStack`ten SONRAKİ gövde `{`inin yerini bul.

    🔴 İLK YAZIMDA `\bVStack\s*(?:\([^)]*\))?\s*\{` YAZMIŞTIM ve tarama
    2 tuş buldu — çünkü `[^)]*` İÇ PARANTEZDE DURUR:
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                                              ^^^^^^^^^^^^^^^^ burada biter
    ve `{` hiç görülmez. Depodaki VStack'lerin ÇOĞU bu biçimdedir, yani
    nöbet neredeyse HİÇBİR ŞEYİ taramıyordu ama exit 0 veriyordu —
    aracın başarısızlığı başarısıyla aynı şekle sahipti.
    ⇒ Argüman listesi PARANTEZ DENGESİ sayılarak atlanır (hüküm 21.173).
    """
    j = bas
    while j < len(t) and t[j] in " \t":
        j += 1
    if j < len(t) and t[j] == "(":
        d, j = 1, j + 1
        while j < len(t) and d > 0 and j - bas < 600:
            if t[j] == "(":
                d += 1
            elif t[j] == ")":
                d -= 1
            j += 1
    while j < len(t) and t[j] in " \t\n":
        j += 1
    return j if j < len(t) and t[j] == "{" else -1


def suz(t: str) -> str:
    t = re.sub(r"^[^\S\n]*//.*$", "", t, flags=re.M)
    return re.sub(r"/\*.*?\*/", "", t, flags=re.S)


def govde(t: str, bas: int, tavan: int = 20000) -> tuple[str, int]:
    d, j = 1, bas
    while j < len(t) and d > 0 and j - bas < tavan:
        if t[j] == "{":
            d += 1
        elif t[j] == "}":
            d -= 1
        j += 1
    return t[bas:j], j


def dolu_birincil(g: str) -> bool:
    return "maxWidth: .infinity" in g and bool(AKSAN.search(g))


def tara(kokler: list[Path]) -> tuple[list[str], int]:
    """(ihlaller, görülen dolu-birincil sayısı)"""
    ihlal: list[str] = []
    toplam = 0
    for kk in kokler:
        dosyalar = sorted(kk.rglob("*.swift")) if kk.is_dir() else [kk]
        for p in dosyalar:
            try:
                t = suz(p.read_text(encoding="utf-8"))
            except (OSError, UnicodeDecodeError):
                continue
            try:
                ad = str(p.relative_to(KOK))
            except ValueError:
                ad = p.name
            for m in YIGIN_BASI.finditer(t):
                acilis = yigin_acilisi(t, m.end())
                if acilis < 0:
                    continue
                yigin, _ = govde(t, acilis + 1)
                # Bu yığındaki DOĞRUDAN Button'lar (iç içe VStack'ler de
                # taranır; ama aynı ekranda yan yana çizildikleri için bu
                # KASITLIDIR — yasa "yan yana çizilen" üstünedir).
                sayi = 0
                i = 0
                while True:
                    bm = re.search(r"\bButton\s*[({]", yigin[i:])
                    if not bm:
                        break
                    bas = yigin.find("{", i + bm.start())
                    if bas < 0:
                        break
                    g, son = govde(yigin, bas + 1)
                    if "label:" in yigin[son:son + 40]:
                        j = yigin.find("{", son)
                        if j >= 0:
                            g2, son = govde(yigin, j + 1)
                            g += g2
                    if dolu_birincil(g):
                        # KOŞULLU DAL TEK SLOTTUR: tuşun ETRAFINDA `else`
                        # varsa bu aynı yerin ikinci hâlidir.
                        onceki = yigin[max(0, bm.start() + i - 120):bm.start() + i]
                        if not re.search(r"\}\s*else\s*\{?\s*$", onceki):
                            sayi += 1
                            toplam += 1
                    i = son
                if sayi > YIGIN_TAVANI:
                    satir = t[:m.start()].count("\n") + 1
                    ihlal.append(f"{ad}:{satir} — aynı VStack'te {sayi} dolu birincil")
    return ihlal, toplam


def main() -> int:
    ihlal, toplam = tara([KAYNAK])

    # ── V1 ───────────────────────────────────────────────────────────────
    if toplam < TARAMA_TABANI:
        print(f"🔴 VAKUM V1 — yalnız {toplam} dolu+tam-genişlik tuş görüldü "
              f"(taban {TARAMA_TABANI}); tarama DARALMIŞ.")
        print("   '0 ihlal' ile 'hiç bakmadım' aynı şekle sahip olamaz;")
        print("   daralan bir tarama da temiz görünür.")
        return 1

    # ── V2 ───────────────────────────────────────────────────────────────
    if not CIPA.exists():
        print(f"🔴 VAKUM V2 — çıpa yok: {CIPA}")
        return 1
    c_ihlal, c_toplam = tara([CIPA])
    if not c_ihlal:
        print(f"🔴 VAKUM V2 — ÇIPADA iki-birincil ihlali GÖRÜLMEDİ "
              f"(bulunan dolu tuş {c_toplam}). B1 taraması kör.")
        return 1

    print(f"ⓘ BİRİNCİL EYLEM: {toplam} dolu+tam-genişlik tuş taranmış · "
          f"yığın tavanı {YIGIN_TAVANI}")
    print(f"   çıpa görüldü: {len(c_ihlal)} ihlal ✓")
    print("   ⚠ Bir tuşun EKRANIN birincili mi KART'ın CTA'sı mı olduğunu "
          "kaynaktan")
    print("     kesin ayıramaz; yasa bu yüzden AYNI VStack gövdesi üstüne kurulu.")

    kirmizi = False

    # ── B1 ───────────────────────────────────────────────────────────────
    if ihlal:
        print(f"🔴 B1 AYNI YIĞINDA İKİ DOLU BİRİNCİL: {len(ihlal)}")
        for y in ihlal[:12]:
            print(f"   · {y}")
        print("   Bir ekranın BİR tane 'şimdi bunu yap'ı olur; seçim bir maliyettir.")
        kirmizi = True

    # ── B2 ───────────────────────────────────────────────────────────────
    yol, iz = SARTLI_DOLGU
    if not yol.exists():
        print(f"🔴 B2 VAKUM — dosya yok: {yol.name}")
        kirmizi = True
    elif iz not in yol.read_text(encoding="utf-8"):
        print(f"🔴 B2 ŞARTLI DOLGU SÖKÜLMÜŞ: {yol.name}")
        print(f"   beklenen: `{iz}`")
        print("   Bayrak sökülürse iki birincil geri gelir ve kimse görmez.")
        kirmizi = True

    return 1 if kirmizi else 0


sys.exit(main())
