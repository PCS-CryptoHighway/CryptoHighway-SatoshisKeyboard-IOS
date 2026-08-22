#!/usr/bin/env python3
"""
AŞAĞI YUVARLAMA NÖBETİ — GEREK-0864 (2026-08-23)

═══ NEDEN VAR ═══════════════════════════════════════════════════════════════
`anayasa.json` GEREK-0864: *"Sayı kaybedildiğinde daima AŞAĞI yuvarlanmalı."*
İhlalin görünüşü: **"Oyuncu hak etmediği bir eşiği geçmiş görünür."**

Kanonik biçimlendiriciler kuralı ZATEN uyguluyor — `TrueScale.swift`'teki üç
`NumberFormatter`ın üçünde de `roundingMode = .floor`. Kural o geçidin
**DIŞINDA** çiğneniyordu: Swift'in `.rounded()` varsayılanı
`.toNearestOrAwayFromZero`, yani **yarımı YUKARI atar.**

Ölçülen üç canlı ihlal (hepsi 2026-08-23'te düzeltildi):
  · `AchievementsViewModel` — `Int(bestPeakAps.rounded())` bir EŞİĞE
    besleniyordu (`>= 30`, `>= 50`). Gerçek zirve **29,5 APS** iken rozet
    AÇILIYOR ve `detectAndFireUnlocks` kutlamayı ATEŞLİYORDU.
  · `CharacterHeroCard` — `p1xBalance` **BAKİYESİ** yukarı yuvarlanıyordu:
    oyuncu sahip OLMADIĞI parayı görüyordu.
  · `FounderPeakCardHost` + `CharacterHeroCard` chronicle — aynı APS'i rozetle
    TERS yönde yuvarlıyordu (kart 30 der, rozet 29 derdi).

Para ve eşik yönü **tek taraflıdır**: gösterim asla gerçeğin üstüne çıkamaz
([[feedback-olcek-sessiz-yuvarlar]] — asimetrik yuvarlama PARA YARATIR).

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
1. 🔴 EŞİK/PARA bağlamındaki hiçbir `.rounded()` YÖNSÜZ olamaz — `.rounded(.down)`
   ya da `.rounded(.towardZero)` olmalı. (Yön VERİLMİŞ her çağrı serbesttir:
   yukarı yuvarlamak bilinçli bir karar olabilir ve bu kapı onu yasaklamaz;
   yasakladığı şey KARARSIZ varsayılandır.)
2. 🔴 `TrueScale`in üç biçimlendiricisi `roundingMode = .floor` KALMALI —
   kanonik geçit gevşerse bu nöbetin dayandığı taban çöker.

⚠ KAPSAM: `aps · balance · p1x · gold · threshold · peak · combo · score`
sözcüklerinden birini taşıyan İFADELER. Piksel/açı/opaklık hesapları
(`size * ratio`) bu kapıyı ilgilendirmez ve bilerek dışarıdadır — yanlış
alarm, gerçek alarmı sağırlaştırır.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
KAYNAK = IOS_KOK / "CryptoHighway"
TRUESCALE = KAYNAK / "Extensions&Enums" / "TrueScale.swift"

# Bir ifadenin PARA/EŞİK bağlamında olduğunu söyleyen sözcükler.
BAGLAM = re.compile(
    r"aps|balance|p1x|gold|threshold|peak|combo|score|amount|price|quantity",
    re.I,
)
YONSUZ = re.compile(r"\.rounded\s*\(\s*\)")


def kodu_ayikla(src: str) -> str:
    """Yorumları düşür — kusuru ANLATAN yorum onu ÇÖZMÜŞ sayılmasın.

    Bu nöbette kritik: düzeltmelerin gerekçe yorumları `.rounded()` metnini
    ANIYOR ("`.rounded()` varsayılanı yarımı YUKARI atar"). Ayıklanmazsa
    nöbet kendi belgelemesini ihlal sayardı.
    """
    src = re.sub(r"/\*[\s\S]*?\*/", "", src)
    cikti = []
    for satir in src.split("\n"):
        i = satir.find("//")
        if i < 0:
            cikti.append(satir)
            continue
        once = satir[:i]
        cikti.append(satir if once.count('"') % 2 == 1 else once)
    return "\n".join(cikti)


def main() -> int:
    # 🔴 VAKUM 1 — dedektör körlüğü. Nöbetin İLK testi kendisidir.
    if YONSUZ.search(kodu_ayikla("// x.rounded() eski hâliydi")):
        print("🔴 DEDEKTÖR KÖR: yorum içindeki `.rounded()` kod sayılıyor.")
        return 1
    if not YONSUZ.search("let a = b.rounded()"):
        print("🔴 DEDEKTÖR KÖR: gerçek `.rounded()` görülmüyor.")
        return 1
    if YONSUZ.search("let a = b.rounded(.down)"):
        print("🔴 DEDEKTÖR KÖR: yön VERİLMİŞ çağrı yönsüz sayılıyor.")
        return 1

    if not KAYNAK.is_dir():
        print(f"🔴 ÖLÇÜLEMEDİ: {KAYNAK} yok.")
        return 1

    dosyalar = [p for p in KAYNAK.rglob("*.swift") if "/build/" not in str(p)]
    # 🔴 VAKUM 2 — tarama yola çıktı mı?
    if len(dosyalar) < 100:
        print(f"🔴 VAKUM: yalnız {len(dosyalar)} Swift dosyası — kök yanlış.")
        return 1

    ihlaller: list[str] = []
    olculen = 0          # kaç `.rounded()` görüldü (bağlamlı/bağlamsız)
    for p in dosyalar:
        kod = kodu_ayikla(p.read_text(encoding="utf-8"))
        for m in YONSUZ.finditer(kod):
            olculen += 1
            # İfadenin kendisi: satırın tamamı yeterli — `.rounded()` bir
            # zincirin ortasındaysa da aynı satırda bağlam sözcüğü bulunur.
            bas = kod.rfind("\n", 0, m.start()) + 1
            son = kod.find("\n", m.end())
            satir_metni = kod[bas : son if son > 0 else len(kod)]
            if not BAGLAM.search(satir_metni):
                continue
            satir = kod[: m.start()].count("\n") + 1
            ihlaller.append(
                f"{p.relative_to(IOS_KOK)}:{satir} · EŞİK/PARA bağlamında YÖNSÜZ "
                f"`.rounded()` → `{satir_metni.strip()[:76]}`"
            )

    # 🔴 VAKUM 3 — depoda hiç `.rounded()` yoksa desen bozulmuştur.
    if olculen == 0:
        print("🔴 VAKUM: depoda HİÇ `.rounded()` bulunamadı — desen bozuk.")
        return 1

    # ── SÖZLEŞME 2 — kanonik geçit hâlâ `.floor` mu?
    if not TRUESCALE.exists():
        print(f"🔴 ÖLÇÜLEMEDİ: {TRUESCALE.name} yok — kanonik geçit kayboldu.")
        return 1
    ts = kodu_ayikla(TRUESCALE.read_text(encoding="utf-8"))
    floor_sayisi = len(re.findall(r"roundingMode\s*=\s*\.floor", ts))
    if floor_sayisi < 3:
        ihlaller.append(
            f"TrueScale.swift · `roundingMode = .floor` yalnız {floor_sayisi} yerde "
            "(beklenen ≥3). Kanonik biçimlendirici gevşerse bu nöbetin dayandığı "
            "taban çöker: her sayı geçidin dışında yuvarlanmaya başlar."
        )

    if ihlaller:
        print(f"🔴 AŞAĞI YUVARLAMA İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        print("\n   Düzeltme: `.rounded(.down)` (ya da `.towardZero`).")
        print("   Yön VERİLMİŞ her çağrı serbesttir — yasak olan KARARSIZ varsayılan.")
        return 1

    print("✅ AŞAĞI YUVARLAMA TEMİZ")
    print(f"   · {olculen} yönsüz `.rounded()` görüldü, hiçbiri EŞİK/PARA bağlamında değil")
    print(f"   · TrueScale kanonik geçidi: `roundingMode = .floor` ×{floor_sayisi}")
    print("   ⚠ KAPSAM: para/eşik sözcüğü taşıyan ifadeler. Piksel/açı hesapları")
    print("     bilerek dışarıda — yanlış alarm gerçek alarmı sağırlaştırır.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
