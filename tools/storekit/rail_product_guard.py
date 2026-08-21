#!/usr/bin/env python3
"""
ÖLÜ TEKLİF KARTI NÖBETİ — ray, olmayan bir ürüne kart çizemez (2026-08-21)

═══ KAPATILAN KUSUR (üç katman, hepsi ölçüldü) ═══════════════════════════

1. `Product.products(for:)` TANIMADIĞI ID'yi **sessizce atlar** — hata
   fırlatmaz, `catch` çalışmaz, `isLoading` false olur, log yalnız
   "Loaded N products" der ve N'in kaçtan geldiğini SÖYLEMEZ. Yani aracın
   BAŞARISIZLIĞI başarısıyla aynı şekle sahipti: "ürün henüz yüklenmedi" ile
   "ürün Apple'da YOK" ne ekranda ne logda ayırt edilebiliyordu.

2. `OffersRailViewModel` StoreKit'e HİÇ SORMUYORDU. Ray, `IAPManager.products`
   paylaşımlı listesine bakıyor; o listeyi yalnız BAŞKA ekranlar dolduruyor
   (pack kimlikleri → `PackCatalogViewModel`, yalnız `PurchaseScreen` içinde).
   Ray ise Terminal'de yaşıyor.
   PROD ÖLÇÜMÜ: aktif 2 şablondan `starter_099` bir PACK kimliği taşıyor
   (`com.cryptohighway.pack.starter099`, katalogda ACTIVE) → Terminal'de o
   kimlik hiç sorulmuyordu → fiyat nil → kart "VIEW" yazıyordu.
   **Rayın fiyat gösterip göstermemesi, oyuncunun daha önce mağazaya girmiş
   olmasına bağlıydı** — mağazaya hiç girmemiş oyuncu, yani rayın tam hedef
   kitlesi, fiyatı ASLA görmüyordu.

3. Ölü SKU'ya işaret eden kart yine de çiziliyordu: basılınca mağazaya
   gidiliyor, karşılığı yok. Kalkanın ÖLÜ_BUTON sınıfının istemci ikizi.

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════
1. 🔴 `IAPManager` sordukları ↔ dönenler farkını hesaplar (`unknownProductIDs`).
2. 🔴 `catch` dalı o kümeye YAZMAZ — ağ düştüğünde Apple'ın ürünü tanıyıp
   tanımadığı BİLİNMEZ, ve bilinmeyeni "yok" saymak sağlam ürünü raydan siler.
3. Sonradan gelen ürün kümeden ÇIKARILIR (kalıcı "yok" damgası olmaz).
4. 🔴 Ray kendi ürünlerini SORAR — fallback kimliği dahil.
5. 🔴 Kart `unknownProductIDs` ile elenir; eleme `prefix(3)`ten ÖNCE gelir.
6. Statik fallback İKİZİ aynı kuralı taşır.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2] / "CryptoHighway"
IAP = KOK / "Service" / "IAPManager.swift"
RAIL_VM = KOK / "ViewModel" / "OffersRailViewModel.swift"
SECTION = KOK / "NewComponents" / "Terminal" / "CaravanSection.swift"


def kodu_ayikla(src: str) -> str:
    """Yorumları söker — kuralı ANLATAN satır, kuralı UYGULAYAN satır değildir."""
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
    ihlaller: list[str] = []

    for yol in (IAP, RAIL_VM, SECTION):
        if not yol.exists():
            print(f"🔴 ÖLÇÜLEMEDİ: {yol.name} yok — 'bakamadım' ile 'temiz' aynı değildir.")
            return 1

    iap = kodu_ayikla(IAP.read_text(encoding="utf-8"))
    vm = kodu_ayikla(RAIL_VM.read_text(encoding="utf-8"))
    sec = kodu_ayikla(SECTION.read_text(encoding="utf-8"))

    # ── 🔴 VAKUM KORUMASI: dosyalar gerçekten okundu, sökücü kör değil
    if len(iap) < 2000 or "loadProducts" not in iap:
        print("🔴 VAKUM: IAPManager okunamadı ya da ayrıştırılamadı.")
        return 1
    if len(sec) < 5000 or "offersMiniRail" not in sec:
        print("🔴 VAKUM: CaravanSection okunamadı ya da ayrıştırılamadı.")
        return 1
    if kodu_ayikla('// let x = unknownProductIDs').strip():
        print("🔴 DEDEKTÖR KÖR: yorum sökücü bozuk.")
        return 1

    # ── 1. Küme var ve sordukları↔dönenler farkından hesaplanıyor
    if "unknownProductIDs" not in iap:
        ihlaller.append(
            "`IAPManager.unknownProductIDs` YOK — `Product.products` sessiz "
            "atlamasının tek kaydı buydu; olmadan 'yüklenmedi' ile 'yok' "
            "ayırt edilemez."
        )
    if not re.search(r"Set\(ids\)\.subtracting\(", iap):
        ihlaller.append(
            "SORDUK↔DÖNDÜ farkı hesaplanmıyor: `Set(ids).subtracting(donen)` "
            "yok. Fark hesaplanmadan eksik ürün hiçbir yerde görünmez."
        )
    if "formUnion" not in iap:
        ihlaller.append("Tanınmayan kimlikler kümeye eklenmiyor (`formUnion` yok).")

    # ── 2. 🔴 catch dalı kümeye YAZMAZ (bilinmeyeni 'yok' sayma)
    catch_bas = iap.find("} catch {")
    if catch_bas < 0:
        ihlaller.append("`loadProducts` catch dalı bulunamadı — dosya beklenenden farklı.")
    else:
        catch_govde = iap[catch_bas:iap.find("isLoading = false", catch_bas)]
        if len(catch_govde) < 10:
            ihlaller.append("🔴 VAKUM: catch gövdesi boş kesildi, denetim anlamsız.")
        elif "unknownProductIDs" in catch_govde:
            ihlaller.append(
                "🔴 `catch` dalı `unknownProductIDs`e YAZIYOR. Ağ düştüğünde "
                "Apple'ın ürünü tanıyıp tanımadığı BİLİNMEZ; bilinmeyeni 'yok' "
                "saymak sağlam bir teklifi raydan siler."
            )

    # ── 3. Sonradan gelen ürün kümeden çıkar
    if "subtract(donen)" not in iap:
        ihlaller.append(
            "Sonradan yayına alınan SKU kümeden çıkarılmıyor (`subtract(donen)` "
            "yok) → kalıcı 'yok' damgası; ASC'de açılan ürün raya dönemez."
        )

    # ── 4. 🔴 Ray KENDİ ürünlerini sorar
    if "loadProducts" not in vm:
        ihlaller.append(
            "🔴 `OffersRailViewModel` `loadProducts` ÇAĞIRMIYOR — ray yine "
            "başka ekranın doldurduğu paylaşımlı listeye bağımlı olur ve "
            "mağazaya girmemiş oyuncu fiyatı göremez."
        )
    if "starterPackProductID" not in vm:
        ihlaller.append(
            "Ray, statik fallback kimliğini (`starterPackProductID`) sormuyor "
            "→ ray boşken çizilen kart yine fiyatsız kalır (kusurun ikizi)."
        )
    if not re.search(r"payload\?\.appleProductId", vm):
        ihlaller.append("Ray, teklif payload'ındaki `appleProductId`leri toplamıyor.")

    # ── 5. 🔴 Kart eleniyor ve eleme prefix'ten ÖNCE
    if "teklifCizilebilir" not in sec:
        ihlaller.append(
            "🔴 `CaravanSection` ölü teklifi elemiyor — Apple'ın tanımadığı bir "
            "ürüne işaret eden kart çizilirse basıldığında karşılığı yoktur."
        )
    if "unknownProductIDs" not in sec:
        ihlaller.append("`CaravanSection` `unknownProductIDs`i hiç okumuyor.")
    if not re.search(r"sunucuKartlari\.prefix\(3\)", sec):
        ihlaller.append(
            "🔴 ELEME SIRASI BOZUK: `prefix(3)` filtrelenmemiş listeye "
            "uygulanıyor. İlk teklif ölüyse ray sessizce iki karta düşer — "
            "kotayı bir hayalet yer."
        )
    # `pid == nil` → navigasyon kartı MEŞRU; eleme onu vurmamalı.
    if not re.search(r"guard let pid = offer\.payload\?\.appleProductId else \{ return true \}", sec):
        ihlaller.append(
            "SKU'suz teklif (navigasyon kartı, prod'da `gold_best_rate`) "
            "elenmemeli — `pid == nil` dalı `true` dönmüyor."
        )

    # ── 6. İkiz: statik fallback aynı kurala tabi
    fb_bas = sec.find("private var staticFallbackCards")
    if fb_bas < 0:
        ihlaller.append("`staticFallbackCards` bulunamadı — dosya beklenenden farklı.")
    else:
        fb = sec[fb_bas:fb_bas + 1200]
        if len(fb) < 200:
            ihlaller.append("🔴 VAKUM: fallback gövdesi boş kesildi.")
        elif "unknownProductIDs" not in fb:
            ihlaller.append(
                "İKİZ AÇIK: `staticFallbackCards` starter kartını "
                "`unknownProductIDs`e karşı denetlemiyor — tek yerde kapatılan "
                "kusur ikizinde yaşar."
            )

    if ihlaller:
        print(f"🔴 ÖLÜ TEKLİF KARTI İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print("✅ ÖLÜ TEKLİF KARTI NÖBETİ TEMİZ")
    print("   · sordukları↔dönenler farkı ölçülüyor, catch'te 'yok' denmiyor")
    print("   · ray kendi ürünlerini soruyor (fallback kimliği dahil)")
    print("   · ölü kart elenmiyor değil ELENİYOR, eleme prefix'ten önce")
    print("   · SKU'suz navigasyon kartı korunuyor · ikiz aynı kuralda")
    return 0


if __name__ == "__main__":
    sys.exit(main())
