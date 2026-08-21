#!/usr/bin/env python3
"""
BAYAT FİYAT NÖBETİ — iOS yarısı (2026-08-21, envanter [54])

═══ NEDEN AYRI NÖBET ════════════════════════════════════════════════════════
Sunucu tarafı `tests/marketplace/bayat-fiyat.test.ts` ile çivili: DTO alanı
zorunlu, iki mapper da türetmeyi uyguluyor, ıssız çiftte `lastPrice`
silinmiyor. Ama sunucunun SÖYLEMESİ ile ekranın GÖSTERMESİ ayrı şeylerdir —
alan gelip hiçbir yüzeyde okunmazsa iş yarım kalır ve bu deponun kayıtlı
"var ama koşmuyor" sınıfına düşer.

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
Sunucu 24 saatte işlem görmeyen çiftte `lastPrice`ı KORUYOR ama `high24h`ı
nullıyor. PROD ÖLÇÜMÜ: 42 aktif çiftin 40'ı ıssız, **26'sı 38-626 SAATLİK**
(26 güne kadar) bir fiyatı "son fiyat" diye taşıyordu — sayı gerçek, bağlamı
yalan.

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
1. 🔴 Model alanı TAŞIR (`PairData` + `PairSnapshotData`, ikisi de).
2. 🔴 Alan OPSİYONEL (`Bool?`) ve `?? false` YOK — alan gelmiyorsa (eski
   sunucu) `nil`dir ve `nil` "bilinmiyor"dur. Bilinmeyeni "taze" saymak
   kapatılan yalanı geri getirir.
3. 🔴 Yüzey `== true` ile sorar — `!= false` DEĞİL. `nil` iken ne bayat
   işareti basılır ne fiyat soldurulur.
4. Bayat fiyat SİLİNMEZ, sönük basılır + erişilebilirlik etiketi taşır.
5. `PairSnapshotData` CodingKey'i alanı içerir (yoksa decode sessizce atlar).

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
PAIR = IOS_KOK / "CryptoHighway" / "Model" / "PairData.swift"
SNAP = IOS_KOK / "CryptoHighway" / "Model" / "PairSnapshotData.swift"
KART = IOS_KOK / "CryptoHighway" / "NewComponents" / "Terminal" / "TerminalMerchantsCard.swift"
EN = IOS_KOK / "CryptoHighway" / "Localization" / "en.lproj" / "Localizable.strings"
TR = IOS_KOK / "CryptoHighway" / "Localization" / "tr.lproj" / "Localizable.strings"


def kodu_ayikla(src: str) -> str:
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
    for y in (PAIR, SNAP, KART, EN, TR):
        if not y.exists():
            print(f"🔴 ÖLÇÜLEMEDİ: {y.name} yok — 'bakamadım' ile 'temiz' aynı değildir.")
            return 1

    pair = kodu_ayikla(PAIR.read_text(encoding="utf-8"))
    snap = kodu_ayikla(SNAP.read_text(encoding="utf-8"))
    kart = kodu_ayikla(KART.read_text(encoding="utf-8"))
    en = EN.read_text(encoding="utf-8")
    tr = TR.read_text(encoding="utf-8")

    # ── 🔴 VAKUM
    if "struct PairData" not in pair or len(kart) < 3000:
        print("🔴 VAKUM: kaynaklar okunamadı ya da ayrıştırılamadı.")
        return 1
    if kodu_ayikla("// lastPriceStale: Bool?").strip():
        print("🔴 DEDEKTÖR KÖR: yorum sökücü bozuk.")
        return 1

    ihlaller: list[str] = []

    # ── 1/2. Model alanı ve OPSİYONELLİĞİ
    for ad, kod in (("PairData", pair), ("PairSnapshotData", snap)):
        if not re.search(r"let lastPriceStale:\s*Bool\?", kod):
            ihlaller.append(
                f"`{ad}` `lastPriceStale: Bool?` taşımıyor — sunucu söylüyor, "
                "model duymuyor (ya da opsiyonellik kaybolmuş: `Bool` yapmak "
                "eski sunucu yanıtında DECODE'U ÇÖKERTİR)."
            )

    # ── 5. CodingKey (custom key listesi varsa alan orada da olmalı)
    if "enum CodingKeys" in snap and "case lastPriceStale" not in snap:
        ihlaller.append(
            "`PairSnapshotData` CodingKeys listesinde `lastPriceStale` yok — "
            "özel anahtar listesi varken eksik alan SESSİZCE decode edilmez."
        )

    # ── 3. Yüzey `== true` ile sorar
    if "lastPriceStale" not in kart:
        ihlaller.append(
            "🔴 `TerminalMerchantsCard` bayatlığı hiç okumuyor — sunucu söylüyor "
            "ama EKRAN göstermiyor; iş yarım kalır ('var ama koşmuyor')."
        )
    else:
        if re.search(r"lastPriceStale\s*!=\s*false", kart):
            ihlaller.append(
                "🔴 `!= false` kullanılmış — `nil` (bilinmiyor) BAYAT sayılır ve "
                "sağlam bir fiyat sebepsiz soldurulur."
            )
        if re.search(r"lastPriceStale\s*\?\?\s*", kart):
            ihlaller.append(
                "🔴 `??` varsayılanı — bilinmeyeni iyi/kötü habere çevirmek yasak."
            )
        # ⚠ HER KULLANIM AYRI ÇİVİLENİR. Mutasyon turu bunun şart olduğunu
        # gösterdi: yalnız "dosyada `== true` var mı" diye sormak, İŞARETİ
        # gizleyen mutasyonu YEŞİL bırakıyordu — renk kararındaki ikinci
        # kullanım kuralı maskeliyordu. İki yüzey iki ayrı vaattir:
        # (a) bayat rozeti, (b) sönük renk.
        if not re.search(r"if pair\.lastPriceStale == true \{", kart):
            ihlaller.append(
                "Bayat ROZETİ koşulu yok — oyuncu fiyatın eski olduğunu göremez."
            )
        if not re.search(r"foregroundStyle\(pair\.lastPriceStale == true", kart):
            ihlaller.append(
                "Bayat fiyat SÖNÜK basılmıyor — bugünün fiyatı gibi parlar."
            )
        if "clock.badge.exclamationmark" not in kart:
            ihlaller.append("Bayat rozetinin glifi yok.")

    # ── 4. Fiyat silinmez, sönük basılır + a11y
    if "market.price.stale.a11y" not in kart:
        ihlaller.append("Bayat fiyat erişilebilirlik etiketi taşımıyor (bilgi gizlenmiş olur).")
    for ad, dosya in (("EN", en), ("TR", tr)):
        if '"market.price.stale.a11y"' not in dosya:
            ihlaller.append(f"{ad}'de `market.price.stale.a11y` yok (lock-step kırık).")

    if ihlaller:
        print(f"🔴 BAYAT FİYAT (iOS) İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print("✅ BAYAT FİYAT (iOS) TEMİZ")
    print("   · iki model de alanı opsiyonel taşıyor · CodingKey yerinde")
    print("   · yüzey `== true` ile soruyor — `nil` ne taze ne bayat sayılıyor")
    print("   · fiyat silinmiyor, sönük basılıyor + a11y etiketi EN+TR")
    return 0


if __name__ == "__main__":
    sys.exit(main())
