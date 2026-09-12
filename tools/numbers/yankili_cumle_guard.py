#!/usr/bin/env python3
"""YANKILI CÜMLE NÖBETİ — aynı yüzeyde bir cümle ötekinin ÖNEKİ olamaz.

═══ NİYE VAR — DESEN ÜÇ KEZ DOĞDU, ÜÇÜNÜ DE GÖZLE BULDUM ═══════════════════
2026-09-12, simülatör turu:

  ① THE PROVING — aynı mantra ekranda İKİ KEZ basılıyordu.
  ② KAYIT SALONU — alt başlık, altındaki paragrafın İLK CÜMLESİYDİ:
        "Every chain you closed has a row here."
        "Every chain you closed has a row here. The run writes it. …"
     Oyuncu aynı cümleyi üst üste iki kez okuyordu (karne/probe/recordhall.png).
  ③ KANIT RAFI — doktrin cümlesi kaide başına basılıyordu; üç boş kaidede
     ÜÇ KEZ göründü (karne/probe/sicil.png).

Üçünü de 291 nöbet YEŞİL geçirdi, çünkü hepsi metnin VARLIĞINI ölçüyor.
"Bu cümle zaten bir üst satırda yazıyor mu" diye soran bir yasa yoktu.
Hatırlamak mekanizma değildir; bu dosya o mekanizmadır.

═══ YASA ═══════════════════════════════════════════════════════════════════
Y1 · ÖNEK YASAĞI — bir YÜZEY tablosundaki uzun bir değer, aynı tablodaki
     başka bir değerin ÖNEKİ olamaz. Önek olmak, o cümlenin iki kez
     okunacağı anlamına gelir (biri tek başına, biri paragrafın içinde).
Y2 · VAKUM — tarama en az `EN_AZ_TABLO` tablo ve `EN_AZ_KAYIT` kayıt
     görmeden YEŞİL diyemez. Sıfır kayıt bir başarı değil bir KÖRLÜKTÜR:
     aracın başarısızlığı başarısıyla aynı şekle sahip olmamalıdır.

═══ KAPSAM — NİYE HER TABLO DEĞİL ══════════════════════════════════════════
Bu depoda bir `.strings` tablosu = BİR OKUMA YÜZEYİ (`DayLedgerMetin` ·
`RecordHallMetin` · `SicilMetin` … her biri kendi tablosunu taşır ve
gerekçesi kendi künyesinde yazılıdır). İki tablo bu kuralın DIŞINDADIR ve
gerekçesi ÖLÇÜLMÜŞTÜR (2026-09-12 taraması):

  · `Localizable.strings` — tüm oyunun ortak tablosu. Yedi önek çifti var ve
    yedisi de MEŞRU: bir uyarı penceresinin metni bir durum satırının
    uzunudur, ama ikisi AYNI ANDA çizilmez (forge.status.* ↔ forge.err.*).
  · `Harita.strings` — VoiceOver cümleleri; "Opens the Terminal caravan"
    ile "Opens the Terminal caravan store" ayrı düğmelerdir.

⚠ Bu iki muafiyet DOSYAYA değil TİPE verilmiştir: "çok yüzeyli ortak tablo".
  Yeni bir tek-yüzey tablosu eklendiğinde otomatik olarak yasanın İÇİNDEDİR.

═══ EŞİK ═══════════════════════════════════════════════════════════════════
`EN_AZ_UZUNLUK = 25` — kısa etiketler ("WRITTEN" ⊂ "WRITTEN TODAY") doğal
olarak birbirini kapsar ve bu bir kusur değildir. Yasa CÜMLELER içindir.
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from ortak.kaynak import strings_kayitlari  # noqa: E402

KOK = Path(__file__).resolve().parents[2]
DILLER = ["en", "tr"]

# Çok yüzeyli ortak tablolar — yasa YÜZEY başınadır, bunlar yüzey değildir.
ORTAK_TABLOLAR = {"Localizable.strings", "Harita.strings"}

EN_AZ_UZUNLUK = 25
# ⚠ VAKUM TABANI DİL BAŞINADIR, toplam DEĞİL. İlk yazımda toplama bakıyordu
#   ve mutasyon sınavı bunu yakaladı: bütün EN tabloları silindiğinde kalan
#   TR tarafı (16 tablo · 582 kayıt) eşiğin üstünde kalıyor ve nöbet YEŞİL
#   diyordu. Bir dilin tamamı kaybolduğunda susan bir nöbet, kör bir nöbettir.
#   Bugünkü gerçek: EN 16/584 · TR 16/582.
EN_AZ_TABLO = 14
EN_AZ_KAYIT = 450


def tablolar(dil: str):
    dizin = KOK / "CryptoHighway/Localization" / f"{dil}.lproj"
    for yol in sorted(dizin.glob("*.strings")):
        if yol.name in ORTAK_TABLOLAR:
            continue
        yield yol


def main() -> int:
    ihlal: list[str] = []
    sayim: dict[str, tuple[int, int]] = {}

    for dil in DILLER:
        tablo_sayisi = kayit_sayisi = 0
        for yol in tablolar(dil):
            kayitlar = strings_kayitlari(yol.read_text(encoding="utf-8"))
            tablo_sayisi += 1
            kayit_sayisi += len(kayitlar)
            kalemler = list(kayitlar.items())
            for k1, v1 in kalemler:
                if len(v1) < EN_AZ_UZUNLUK:
                    continue
                for k2, v2 in kalemler:
                    if k1 == k2 or len(v2) <= len(v1):
                        continue
                    if v2.startswith(v1):
                        ihlal.append(
                            f"Y1 · {dil}/{yol.name}: '{k1}' cümlesi '{k2}' cümlesinin ÖNEKİ — "
                            f"aynı yüzeyde iki kez okunur « {v1[:60]}… »"
                        )
        sayim[dil] = (tablo_sayisi, kayit_sayisi)

    # ── Y2 · VAKUM (DİL BAŞINA) ─────────────────────────────────────────────
    for dil, (t, k) in sayim.items():
        if t < EN_AZ_TABLO or k < EN_AZ_KAYIT:
            print(f"🔴 Y2 · VAKUM: {dil} tarafında {t} tablo / {k} kayıt görüldü "
                  f"(en az {EN_AZ_TABLO} / {EN_AZ_KAYIT}). Tarama KÖR — yeşil sayılmaz.")
            return 1

    if ihlal:
        print(f"🔴 YANKILI CÜMLE — {len(ihlal)} ihlal:")
        for i in ihlal:
            print("   " + i)
        return 1

    ozet = " · ".join(f"{d} {t}/{k}" for d, (t, k) in sayim.items())
    print(f"✅ yankılı cümle yok — {ozet} (tablo/kayıt)")
    return 0


sys.exit(main())
