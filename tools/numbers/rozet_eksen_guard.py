#!/usr/bin/env python3
"""
ROZET + ZAMAN EKSENİ NÖBETİ — kapsül yazısı kırılmaz, grafik ucu kesilmez
(sk-grafik-eksen, kabul turu 59799879, 2026-10-08)

═══ NEDEN DOĞDU ═════════════════════════════════════════════════════════════
SK-m1c kabul turu (kareler `IOS-dil-rol/karne/kabul-59799879/`) iki yerleşim
bulgusu yazdı:
  (a) grafik zaman ekseninin UÇ etiketleri kesik — "35:59" (05:35:59'un sağı),
      "05:5" (fiyat ekseninin altında kalan "05:50");
  (b) Activity Market kartının `● CANLI VERİ · SANAL $` rozeti 402 pt'de İKİ
      SATIRA kırılıyor (EN `● LIVE DATA · VIRTUAL $` de).
İkisi de bir örnek; kural ROLÜN kuralıdır (plan §0.3 "tek satır sözleşmesi",
rol kuralları: "aynı rol = aynı görünüm"). `metin_sigma_guard` yalnız
`CryptoHighway/SK/` altındaki `.rdlYazi(.rozet …)` rollerini ölçüyordu; (b)'nin
rozeti `NewComponents/` altında ve `.rdlYazi(.satir)` ile çizilmiş — iki
kapıdan birden kaçtı. Bu nöbet rozeti ROLÜYLE değil ŞEKLİYLE tanır: bir
`Capsule` zemini taşıyan yazı, adı ne olursa olsun bir rozet ya da kapsül
düğmedir ve §0.3'te ikisi de kırılmaz.

═══ ÜÇ YASA ═════════════════════════════════════════════════════════════════
  R1 · KAPSÜL TEK SATIR — `Text(` ile başlayan bir zincir kendi içinde
       `Capsule(` taşıyorsa tek satır sözleşmesinden geçer: `skTekSatir()`
       (ya da önceden bilinçli yazılmış `lineLimit(1)` / `fixedSize()`; #469'dan beri küçülmeyen adı
       `skSatirSarar(dogalEn: true)` — doğal en, sözcük bölünmez, «…» yok).
       Tüm `CryptoHighway/` (Classic + SK), `Arsiv/` hariç.
  R2 · MARKET ROZETİ ÖLÇÜLÜR — `CryptoMarketActivityCard` çipi `skTekSatir()`
       taşır ve üst satır `ViewThatFits` ile İKİ düzen sunar (çip sağda /
       çip kendi satırında). Sığıp sığmadığına sayı değil ölçüm karar verir.
  R3 · ZAMAN EKSENİ UCU — `TradingChart` zaman ölçeği `fixLeftEdge: true` ve
       `fixRightEdge: true` taşır. Gömülü LWC 4.0 uç etiketini ölçüp
       (`measureText`) içeri kaydırır, ama yalnız bu iki bayrak açıkken.
       `TradingChart` üç ekranın tek grafiğidir (SK Terminal · Classic
       Terminal · Pro coin detayı) — bayrak bir kez, üç yerde.

═══ KAPSAM DIŞI, VE SEBEBİ YAZILI ═══════════════════════════════════════════
· Kapsül zemini ÇEVRE kaptaysa (`HStack { ikon; Text } .background(Capsule())`)
  R1 o yazıyı göremez: kap birden çok yazı taşıyabilir ve biri cümle olabilir
  (`streak.first.keepAlive`, `cosmetic.confirm.color.effect` — `.mantra`).
  sk-grafik-eksen bu 25 yeri ELLE okudu, 23'üne `skTekSatir()` koydu, iki
  cümleyi bıraktı; liste DURUM satırında.
· `CandleStickGraph` (Swift Charts `PriceLineChart`) Piyasa'nın grafiğidir
  (`Market` › `MarketChartSection` › `PriceLineChart`; eski «ölü yüzey» notu
  YANLIŞTI — X401 · 33. denetim Ş3). R3 yalnız LWC bayraklarını ölçer; Piyasa
  ekseninin işaretleri ve sözü `x401_grafik_emir_guard` G'de (görünen pencere,
  ayrı söz). AÇIK MADDE: Piyasa ekseninde uç etiketin kırpılmaması hiçbir
  nöbette ölçülmüyor (Swift Charts yerleşimi saf işlevle ölçülemez; kare ister).

═══ VAKUM ÇAPASI ════════════════════════════════════════════════════════════
Zincir okuyucu SENTETİK bir parçada iki yönden sınanır (sahte yeşil / sahte
kırmızı) ve kapsamda en az `ASGARI_KAPSUL` yazı bulunmalı — bulamayan bir
tarama "ihlal yok" değil "bakamadım" demektir.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
MARKET = KAYNAK / "NewComponents" / "Activity" / "CryptoMarketActivityCard.swift"
GRAFIK = KAYNAK / "NewComponents" / "Crypto" / "TradingChart.swift"
ASGARI_KAPSUL = 70  # 10-08 ölçüm: 73 (67 süpürülen + 6 önceden korunan)

sys.path.insert(0, str(KOK / "tools" / "ortak"))
try:
    from kaynak import yorumsuz  # type: ignore
except Exception:  # pragma: no cover
    yorumsuz = None

# #469: `skSatirSarar(dogalEn: true)` aynı tek satır sözleşmesinin KÜÇÜLMEYEN adı (doğal en, kesme / ölçek tabanı yok).
TEK_SATIR = re.compile(r"skTekSatir\(\)|skSatirSarar\(dogalEn: true\)|lineLimit\(1\)|fixedSize\(\)")


def fark(s: str) -> int:
    return s.count("{") + s.count("(") - s.count("}") - s.count(")")


def zincir_sonu(sat: list[str], bas: int) -> int:
    """`bas` satırındaki `Text(` zincirinin son satırı (dahil).

    Zincir = `Text(` + açık parantez/süslü içi + `.` ile başlayan satırlar.
    Derinlik 0'dayken gelen `}` / `)` ÇEVREYİ kapatır → zincir orada biter.
    (`metin_sigma_guard`ın okuyucusu `}` ile sürer; çevre kabın kapsülünü
    yazınınki sanardı — R1'de sahte yeşil.)
    """
    d = fark(sat[bas])
    i = bas + 1
    while i < len(sat):
        k = sat[i].strip()
        if d > 0:
            d += fark(sat[i])
            i += 1
            if d < 0:
                return i - 2
            continue
        if k.startswith("."):
            d += fark(sat[i])
            i += 1
            continue
        break
    return i - 1


def kapsul_ihlalleri(sat: list[str]) -> tuple[int, list[int]]:
    sayi, ihlal = 0, []
    for i, s in enumerate(sat):
        if not re.match(r"\s*Text\(", s):
            continue
        govde = "\n".join(sat[i:zincir_sonu(sat, i) + 1])
        if not re.search(r"\bCapsule\(", govde):
            continue
        sayi += 1
        if not TEK_SATIR.search(govde):
            ihlal.append(i + 1)
    return sayi, ihlal


def okuyucu_sinavi() -> str | None:
    ornek = [
        'HStack {',
        '    Text("A")',
        '        .rdlYazi(.satir)',
        '        .background(',
        '            Capsule().fill(x)',
        '        )',
        '        .skTekSatir()',
        '    Text("B")',
        '        .padding(4)',
        '        .background(Capsule())',
        '    Text("C")',
        '        .font(.x)',
        '}',
        '.background(Capsule())',
    ]
    sayi, ihlal = kapsul_ihlalleri(ornek)
    if (sayi, ihlal) != (2, [8]):
        return f"zincir okuyucu yanıldı: {sayi} kapsül, ihlal {ihlal} (beklenen 2, [8])"
    return None


def main() -> int:
    if yorumsuz is None:
        print("🔴 ÖLÇÜLEMEDİ: tools/ortak/kaynak.py yüklenemedi")
        return 2
    sinav = okuyucu_sinavi()
    if sinav:
        print(f"🔴 VAKUM — {sinav}")
        return 1
    if not KAYNAK.is_dir():
        print(f"🔴 ÖLÇÜLEMEDİ: {KAYNAK.relative_to(KOK)} yok")
        return 2

    hata: list[str] = []
    toplam = 0

    # ── R1 · KAPSÜL TEK SATIR ────────────────────────────────────────────
    for p in sorted(KAYNAK.rglob("*.swift")):
        if "Arsiv" in p.parts:
            continue
        sat = yorumsuz(p.read_text(encoding="utf-8")).split("\n")
        sayi, ihlal = kapsul_ihlalleri(sat)
        toplam += sayi
        for n in ihlal:
            hata.append(f"R1 KAPSÜL — {p.relative_to(KOK)}:{n} Capsule zeminli yazı "
                        "tek satır sözleşmesinden geçmiyor (`skTekSatir()` yok)")

    # ── R2 · MARKET ROZETİ ───────────────────────────────────────────────
    if not MARKET.is_file():
        hata.append(f"R2 — dosya yok: {MARKET.relative_to(KOK)}")
    else:
        kod = yorumsuz(MARKET.read_text(encoding="utf-8"))
        m = re.search(r"var gameplayOnlyChip: some View \{(.*?)\n    \}", kod, re.S)
        # #470: küçülmeyen adı `skSatirSarar(dogalEn: true)` da tek satır sözleşmesidir (R1 ile aynı).
        if not m or not re.search(r"skTekSatir\(\)|skSatirSarar\(dogalEn: true\)", m.group(1)):
            hata.append("R2 MARKET — `gameplayOnlyChip` tek satır sözleşmesinden geçmiyor")
        u = re.search(r"var topRow: some View \{(.*?)\n    \}", kod, re.S)
        if not u or "ViewThatFits" not in u.group(1) or u.group(1).count("gameplayOnlyChip") < 2:
            hata.append("R2 MARKET — üst satır `ViewThatFits` ile iki düzen sunmuyor "
                        "(çip sığmazsa kırılır)")

    # ── R3 · ZAMAN EKSENİ UCU ────────────────────────────────────────────
    if not GRAFIK.is_file():
        hata.append(f"R3 — dosya yok: {GRAFIK.relative_to(KOK)}")
    else:
        kod = yorumsuz(GRAFIK.read_text(encoding="utf-8"))
        m = re.search(r"options\.timeScale\s*=\s*LCTimeScaleOpts\((.*?)\)\n", kod, re.S)
        govde = m.group(1) if m else ""
        for bayrak in ("fixLeftEdge: true", "fixRightEdge: true"):
            if bayrak not in govde:
                hata.append(f"R3 EKSEN — TradingChart zaman ölçeğinde `{bayrak}` yok "
                            "(LWC uç etiketi ölçüp içeri almaz → kesik)")
        # X267 (KARAR 97): eksen genişleyince görünür zaman aralığı korunur; yoksa son çubuk sağdan taşar ve son değer
        # etiketi eski bir kapanışı canlı fiyat gibi yazar (Pro «Tümü/All» 75.776,38 ↔ 64.317,50).
        if "lockVisibleTimeRangeOnResize: true" not in govde:
            hata.append("R3 EKSEN — TradingChart zaman ölçeğinde `lockVisibleTimeRangeOnResize: true` yok "
                        "(eksen genişleyince son çubuk taşar, etiket eski kapanışı yazar — X267)")

    if toplam < ASGARI_KAPSUL:
        print(f"🔴 VAKUM — kapsamda {toplam} kapsül yazısı (< {ASGARI_KAPSUL}); "
              "tarama boşa koştu")
        return 1

    if hata:
        print("🔴 ROZET/EKSEN")
        for h in hata:
            print(f"   · {h}")
        return 1

    print(f"✅ rozet_eksen: {toplam} kapsül yazısı tek satır · market rozeti "
          "ViewThatFits · zaman ekseni uçları ölçülü (fixLeft/RightEdge)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
