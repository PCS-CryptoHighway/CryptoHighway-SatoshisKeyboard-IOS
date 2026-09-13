#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — ALT BAR DİP PAYI TEK KAYNAKTAN (G9 · görsel authenticity)

═══ NEDEN VAR ══════════════════════════════════════════════════════════════
`karne/probe/inventory-alt.png` — sayfanın DİBİ — şunu gösterdi:
`OPEN QUANTUM REFOR…` tuşu yüzen alt sekme barının ALTINDA kalıyordu ve
yazısı kesiliyordu. Sayfa artık kaydırılamıyor: oyuncu boş-durum kapısına
**ulaşamıyordu**.

Sebep: kaydırılan içeriğin dibine `normalizeHeight(60)` payı konuyordu, bu
sayı depoda **17 yerde elle** yazılıydı ve hiçbir yerde adı yoktu.
Ölçüm (414×900 kare, pil üst kenarı y≈818): gereken pay **82pt + nefes**.
60 idi ⇒ **22pt eksik**, ve tam o kadarı kesiliyordu.

⚠ 17'NİN HEPSİ AYNI İŞİ YAPMIYORDU ([[feedback_ham_sayi_yaniltir]]):
  5'i tuş yüksekliği ya da ÜST boşluktu, 12'si dip payıydı. Kör bir
  arama-değiştirme tuşları da büyütürdü. Sınıflandırma önce yapıldı.

═══ 🔴 BU NÖBET, ÇALIŞMAYAN BİR ALETİN YERİNE GEÇTİ ════════════════════════
Önce PİKSEL tabanlı bir alet yazdım: alt karede barın kapladığı bantta,
barın dışında içerik pikseli arıyordu. **Çalışmadı ve yayınlanmadı.**

  · Sezgisel pil bulucu ("satırdaki en uzun koşu ≥150px") 17 karenin
    DOKUZUNDA pili bulamadı — yoğun ekranlarda içeriğin kendisi uzun
    koşular üretiyor.
  · Ortak-payda maskesi de çöktü: **bar SAYDAM**, yani pikselleri ekrandan
    ekrana AYNI DEĞİL. Karelerin çoğunda uzlaşan tek şey bildirim rozetiydi
    (266 piksel, y∈[824,847]).

⇒ Piksel yolu bu bar için YAPISAL OLARAK kapalı. Alet ayırt etmiyorsa
  süstür (hüküm 21.143) ve süs yayınlanmaz. Ama yasa gerçekti — o yüzden
  KAYNAK seviyesine taşındı: dip payı tek bir ölçülmüş sabitten gelir,
  sihirli sayıdan değil.

═══ YASALAR ════════════════════════════════════════════════════════════════
  Y1  `RDLOlcu.altBarPayi` VAR OLMALI ve ölçülmüş bir değer taşımalı.
  Y2  BAR BOYUTUNDAKİ bir dip boşluğu sihirli sayı OLAMAZ.
      🔴 İLK YAZIMDA BU YASA ÇOK GENİŞTİ ve 181 isabet verdi — çünkü her
         `.padding(.bottom, 12)`i de sayıyordu. Kendi başlığımda uyardığım
         tuzağa düştüm: SAYI SINIFLANDIRILMADAN SAYILMAZ.
         Dağılım ölçüldü: 2-48 arası 179 isabet (sıradan boşluk), ve
         **yalnız 6 tanesi ≥50** — yani bar boyutunda. Yasa o aralığa
         çekildi: [`ARALIK_ALT`, `ARALIK_UST`].
      ⚠ Ve kalan 6'sı BOŞ BULGU DEĞİL: üçü (96 · 92 · 90) yüzen barın
        üstünde durmak isteyen overlay host'ları — AYNI BAR için ÜÇ AYRI
        tahmin. Mandal onları tutuyor.
  Y3  Sabitin değeri `ASGARI_PAY`ın altına DÜŞÜRÜLEMEZ; ölçüm 82pt dedi,
      altına inmek kusuru geri getirir.

═══ VAKUM ══════════════════════════════════════════════════════════════════
  V1  Sabit dosyası okunamazsa "temiz" DENMEZ → kırmızı.
  V2  Hiç Swift dosyası taranamazsa ölçüm YAPILMAMIŞTIR → kırmızı.
  V3  `RDLOlcu.altBarPayi` HİÇBİR YERDE kullanılmıyorsa sabit bir SÜStür —
      var olmak kullanılmak değildir → kırmızı.
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
SABIT_DOSYASI = KAYNAK / "Extensions&Enums/RDLOlcu.swift"
TABAN_DOSYASI = Path(__file__).resolve().parent / "alt_bar_payi_taban.txt"

ASGARI_PAY = 82   # ÖLÇÜLDÜ: 414×900 karede pil üst kenarı y≈818 ⇒ 900−818
# Bar boyutu aralığı — ÖLÇÜLDÜ, tahmin değil. Depodaki dip boşluklarının
# dağılımı: 2-48 arası 179 isabet (sıradan boşluk), ≥50 olan 6 isabet.
# Sıçrama 48 ile 70 arasında; eşik oraya konuyor.
ARALIK_ALT = 50
ARALIK_UST = 140

SABIT_DESENI = re.compile(r"static let altBarPayi:\s*CGFloat\s*=\s*(\d+)")
# Dip payı kalıpları — sihirli sayıyla yazılmış hâlleri
SIHIRLI = [
    re.compile(r"Spacer\(\)\.frame\(height:\s*normalizeHeight\((\d+)\)\)"),
    re.compile(r"\.padding\(\.bottom,\s*normalizeHeight\((\d+)\)\)"),
]
KULLANIM = "RDLOlcu.altBarPayi"


def main() -> int:
    # ── V1 ───────────────────────────────────────────────────────────────
    if not SABIT_DOSYASI.exists():
        print(f"🔴 VAKUM V1 — ölçü sabiti dosyası yok: {SABIT_DOSYASI}")
        return 1
    m = SABIT_DESENI.search(SABIT_DOSYASI.read_text(encoding="utf-8"))
    if not m:
        print("🔴 VAKUM V1 — `RDLOlcu.altBarPayi` bulunamadı ya da deseni çürümüş")
        return 1
    pay = int(m.group(1))

    dosyalar = sorted(KAYNAK.rglob("*.swift"))
    if not dosyalar:
        print(f"🔴 VAKUM V2 — {KAYNAK} altında Swift dosyası yok; ÖLÇÜM YAPILMADI")
        return 1

    kullanan = 0
    sihirli: list[tuple[str, int, int]] = []
    for p in dosyalar:
        try:
            t = p.read_text(encoding="utf-8")
        except (OSError, UnicodeDecodeError):
            continue
        kullanan += t.count(KULLANIM)
        for i, satir in enumerate(t.splitlines(), 1):
            if satir.lstrip().startswith("//"):
                continue
            for desen in SIHIRLI:
                for g in desen.findall(satir):
                    v = int(g)
                    if ARALIK_ALT <= v <= ARALIK_UST:
                        sihirli.append((str(p.relative_to(KOK)), i, v))

    # ── V3 — var olmak kullanılmak değildir ──────────────────────────────
    if kullanan == 0:
        print("🔴 VAKUM V3 — `RDLOlcu.altBarPayi` tanımlı ama HİÇBİR YERDE "
              "kullanılmıyor. Kullanılmayan sabit bir süstür.")
        return 1

    # ── Y3 ───────────────────────────────────────────────────────────────
    if pay < ASGARI_PAY:
        print(f"🔴 Y3 — altBarPayi {pay} < ölçülmüş asgari {ASGARI_PAY}. "
              "Ölçüm 414×900 karede pil üst kenarını y≈818 buldu; bunun "
              "altına inmek kesilen tuşu geri getirir.")
        return 1

    taban = 0
    if TABAN_DOSYASI.exists():
        taban = int(TABAN_DOSYASI.read_text(encoding="utf-8").strip() or 0)

    print(f"ⓘ ALT BAR DİP PAYI: sabit {pay}pt (asgari {ASGARI_PAY}) · "
          f"{kullanan} kullanım · {len(sihirli)} sihirli sayı (taban {taban})")
    print(f"   ⚠ KAPSAM: yalnız `Spacer().frame(height:)` ve `.padding(.bottom,)`")
    print(f"     kalıpları, ve yalnız [{ARALIK_ALT},{ARALIK_UST}] aralığında.")
    print("     Daha küçük boşluklar SIRADAN boşluktur (ölçüldü: 2-48 arası")
    print("     179 isabet). Başka biçimde yazılmış bir dip payı bu nöbetin")
    print("     GÖRMEDİĞİ bir yerdir — ve yeşili onu aklamaz.")
    print("   ⚠ Bu nöbet PİKSEL ölçmez: örtülmeyi gösteren tek kanıt hâlâ")
    print("     `karne/probe/*-alt.png` karesidir. Piksel yolu bu bar için")
    print("     denendi ve KAPALI çıktı (bar saydam) — gerekçe başlıkta.")
    if sihirli:
        for yol, satir, deger in sihirli[:12]:
            print(f"   · {yol}:{satir} → normalizeHeight({deger})")
        if len(sihirli) > 12:
            print(f"   … +{len(sihirli) - 12} tane daha")

    if len(sihirli) > taban:
        print(f"🔴 MANDAL KIRILDI: {len(sihirli)} > taban {taban}")
        return 1
    if len(sihirli) < taban:
        print(f"🟢 MANDAL SIKILABİLİR: {len(sihirli)} < taban {taban} — tabanı düşür")
    return 0


sys.exit(main())
