#!/usr/bin/env python3
"""
PARA YÜZEYİ DİLİ — DEX jargonu ve TUTULMAYAN SÖZ nöbeti (3.9, 2026-09-07)

═══ NİYE VAR ════════════════════════════════════════════════════════════════
Oyun **%100 simülasyondur** ve tüm ban-proof çerçevesi buna dayanır. Terminal'in
para yüzeyleri gerçek bir merkeziyetsiz borsa (DEX) gibi konuşursa hem inceleme
riski doğar hem de oyuncuya olmayan bir mekanizma ima edilir.

⚠ ÖLÇÜLDÜ (2026-09-07): `PriceInfoSheet` DÖRT ham İngilizce etiket taşıyordu ve
İKİSİ DEX sözlüğündendi. Biri sadece jargon değil, **kodun hesabını YANLIŞ
tarif ediyordu**; öteki **kodun tutmadığı bir SÖZ veriyordu**:

  · "Price Impact"     → AMM havuzunda SENİN işleminin fiyatı kaydırması.
    Kodun hesabı bu DEĞİL: gerçekleşme fiyatı ile SON fiyat arasındaki fark.
  · "Minimum Received" → DEX'te kayma toleransının GARANTİ ALT SINIRI.
    Kodun gösterdiği `estimatedTotal` — bir TAHMİN. Tahmini "minimum" diye
    sunmak oyuncuya olmayan bir TABAN vaat etmektir.

Adlar kodun YAPTIĞI şeye çekildi (Birim Fiyat · Son Fiyata Fark · Tahmini
Toplam), hesap DEĞİŞMEDİ, dördü de EN+TR yerelden okunur. Bu nöbet geri
gelmelerini engeller.

⚠ DÜRÜST SINIR — BU BİR SÖZLÜKTÜR, ANLAM ÇÖZÜCÜ DEĞİL. Yakaladığı şey
listelenen KALIPLARDIR; başka bir dille yazılmış aynı ima buradan geçer.
Yeni kalıp görülünce LİSTEYE EKLENİR. (Bir taramanın bulguları tarayıcısının
sözlüğü kadar geniştir ve bu satır bilerek yazılıdır.)

⚠ NE YASAK DEĞİL: emir defteri terimleri (Trigger Price · Expiry · Order
Summary · Unit Price) DOĞRUDUR ve oyunun gerçekten yaptığı şeydir. Yasak olan
oyunun YAPMADIĞI bir mekanizmanın (AMM havuzu, kayma garantisi) dilidir.

MUTASYON KANITI:
  MD1 "Price Impact" geri konur        → 🔴
  MD2 "Minimum Received" geri konur    → 🔴
  MD3 TR "minimum alınacak" sızar      → 🔴
  MD4 etiket yerelden çıkar (ham EN)   → 🔴
  MD5 dedektör körleştirilir           → 🔴 (vakum kapısı)
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]

# Para yüzeyi görünümleri — terminalde emir/fiyat gösteren ekranlar.
PARA_GORUNUMLERI = [
    KOK / "CryptoHighway/NewComponents/Sheets/PriceInfoSheet.swift",
    KOK / "CryptoHighway/NewComponents/Sheets/PriceSheet.swift",
    KOK / "CryptoHighway/Components/Trade/AcceptOrRejectSheet.swift",
]
DIZELER = [
    KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings",
    KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings",
]

# Oyunun YAPMADIĞI mekanizmayı ima eden kalıplar.
YASAK_KALIPLAR = [
    (r"price impact", "AMM havuzu ima ediyor — oyunda havuz YOK"),
    (r"fiyat etkisi", "AMM havuzu ima ediyor (TR)"),
    (r"minimum received", "TAHMİNİ garanti taban gibi sunuyor"),
    (r"minimum alınacak", "TAHMİNİ garanti taban gibi sunuyor (TR)"),
    (r"slippage|kayma toleransı", "kayma toleransı — oyunda böyle bir garanti YOK"),
    (r"liquidity pool|likidite havuzu", "havuz mekanizması YOK"),
]

KANIT_ORNEGI = '"x" = "Minimum Received";'

# ═══ SK TERMİNAL İSTİSNASI (M1-D I-b, 2026-09-27) — MEKANİZMA VAR ═══════════
# Bu nöbetin gerekçesi "oyun YAPMADIĞI mekanizmanın dilini konuşamaz". SK
# CryptoTerminal'in perps modeli (Server `sk-piyasa/perps.rules.ts` `quote` →
# `impactFee` · `slippageUsd`; `CostBreakdown {impact, slippage}`; iOS saf
# çekirdek `SKPerpsKotasyon.etkiUcreti` · `kaymaUsd`) fiyat etkisini ve kaymayı
# GERÇEKTEN hesaplar ve oyuncudan alır (Jupiter Perps kuralı; kaynak izi
# kodları). Bu yüzden `sk.terminal.` anahtarlarında "Price impact" ve
# "Slippage (est.)" yapılan şeyin adıdır, ima değil — ve "(est.)" tahmin
# olduğunu söyler, garanti vermez. İstisna YALNIZ bu önekte; CH Item
# Terminal'in (PriceInfoSheet vb.) yasağı aynen sürer.
# P07-PLAN I-P07a (2026-11-01): Train P07 «likidite» dersi kaymayı GERÇEKTEN ölçer — Server `kalip/likidite.ts`
# `defterYuru` kilitten 3 sn sonraki depth-500 defterini yürür, `slip` puanlanır (pilot P07-A017). «Guess the
# slippage» ölçülen şeyin adıdır, garanti değil; istisna yalnız `sk.train.p07.` öneki.
ISTISNA_ANAHTAR_ONEKI = ('"sk.terminal.', '"sk.train.p07.')

# Bu görünümlerde ham (yerelleştirilmemiş) UI metni olmamalı.
# ⚠ SAYI/BİRİM interpolasyonları (`Text("\\(x)")`) metin DEĞİLDİR — dışarıda kalır.
HAM_METIN = re.compile(r'Text\("(?!\\\()[^"]{2,}"\)')


def yorumsuz(metin: str) -> str:
    """Yorumları atar — bu deponun yorumları kusuru ANLATIR ve ham metin
    taraması onları kanıt sanardı."""
    metin = re.sub(r"/\*[\s\S]*?\*/", "", metin)
    satirlar = []
    for l in metin.split("\n"):
        s = l.strip()
        if s.startswith("//") or s.startswith("///"):
            continue
        satirlar.append(l)
    return "\n".join(satirlar)


def main() -> int:
    # 0 · VAKUM — dedektör bilinen-kötü örneği yakalıyor mu?
    if not any(re.search(d, KANIT_ORNEGI, re.I) for d, _ in YASAK_KALIPLAR):
        print("🔴 VAKUM: dedektör bilinen-kötü örneği YAKALAYAMADI — tarama kör")
        return 1

    hatalar = []
    okunan_gorunum = 0
    okunan_dize = 0

    # 1 · Görünümlerde ham UI metni YOK (etiketler yerelden gelir).
    for yol in PARA_GORUNUMLERI:
        if not yol.exists():
            hatalar.append(f"para yüzeyi dosyası YOK: {yol.name}")
            continue
        kod = yorumsuz(yol.read_text(encoding="utf-8"))
        okunan_gorunum += 1
        for ham in HAM_METIN.findall(kod):
            hatalar.append(f"{yol.name}: yerelleştirilmemiş etiket → Text(\"{ham[6:-2]}\")")

    # 2 · Ne görünümlerde ne sözlükte YASAK KALIP geçmez.
    for yol in PARA_GORUNUMLERI + DIZELER:
        if not yol.exists():
            continue
        metin = yol.read_text(encoding="utf-8")
        if yol.suffix == ".swift":
            metin = yorumsuz(metin)
        else:
            okunan_dize += len(metin.split("\n"))
            # ⚠ `.strings` YORUMLARI DA AYIKLANIR. İlk koşuda nöbet KENDİ
            # açıklama bloğunu ihlal saydı: yasak terimleri NİYE yasak
            # olduklarını anlatmak için ALINTILIYORDUM. Bir kuralın gerekçesi,
            # kuralın ihlali değildir ([[feedback_yorum_kodu_taklit_eder]] —
            # burada tersi: yorum kusuru değil YASAĞI taklit etti).
            metin = re.sub(r"/\*[\s\S]*?\*/", "", metin)
            # SK terminal istisnası (başlıktaki gerekçe): satır boşaltılır,
            # satır SAYISI korunur (numaralar kaymaz).
            metin = "\n".join("" if l.lstrip().startswith(ISTISNA_ANAHTAR_ONEKI) else l
                              for l in metin.split("\n"))
        for desen, aciklama in YASAK_KALIPLAR:
            for m in re.finditer(desen, metin, re.I):
                satir = metin[: m.start()].count("\n") + 1
                hatalar.append(f"{yol.name}:{satir} — {aciklama} (“{m.group(0)}”)")

    # 3 · VAKUM — gerçekten okuduk mu?
    if okunan_gorunum < 3 or okunan_dize < 1000:
        print(f"🔴 VAKUM: {okunan_gorunum} görünüm / {okunan_dize} dize satırı — tarama şüpheli")
        return 1

    if hatalar:
        print("🔴 PARA YÜZEYİ DİLİ — %d KUSUR" % len(hatalar))
        for h in hatalar:
            print(f"   · {h}")
        print("\n   Oyun %100 SİMÜLASYON: yapmadığı bir mekanizmanın dilini konuşamaz.")
        print("   Emir defteri terimleri (Trigger Price · Expiry · Unit Price) SERBESTTİR.")
        return 1

    print(f"✅ para yüzeyi dili temiz — {okunan_gorunum} görünüm, {len(YASAK_KALIPLAR)} kalıp")
    return 0


if __name__ == "__main__":
    sys.exit(main())
