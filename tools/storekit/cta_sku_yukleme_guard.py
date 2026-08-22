#!/usr/bin/env python3
"""
CTA ↔ SKU YÜKLEME NÖBETİ — fiyat SORAN ekran, ürünü YÜKLEMELİ de (2026-08-22)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`HighwayPassView` premium CTA'sını çizerken `iapManager.products` içinde
`com.cryptohighway.pack.hpremium…` ARIYORDU:

    let premiumPurchasable = iapManager.products
        .contains { $0.id.hasPrefix("com.cryptohighway.pack.hpremium") }

Ama o ürünü YÜKLEYEN kimse yoktu — `loadProducts` bu dosyada **sıfır** kez
geçiyordu. Tek yükleyen `PackCatalogViewModel`di ve onun tek tüketicisi
Purchase→Packs sekmesiydi. Yani Packs'e HİÇ girmemiş bir oyuncu için liste
boş kalıyor, CTA `else` dalına düşüyor, `offer.fault.storeNotReady` toast'ı
çıkıyor ve yol BİTİYOR.

🔴 Kataloğun tek SEZONLUK gelir ürünü, ait olduğu ekrandan yapısal olarak
satılamıyordu. Ve sessizdi: hiçbir şey kırmızı değildi, hiçbir test düşmedi —
ekran "mağaza hazır değil" diyordu, ki teknik olarak DOĞRUYDU. Aracın
başarısızlığı başarısıyla aynı şekle sahipti.

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
`iapManager.products` üzerinde bir ÜRÜN ARAYAN (fiyat basan ya da
satın-alınabilirlik soran) her View, o ürünü yükleten bir yol da taşır:
kendi `loadProducts` çağrısı YA DA yükleyen bir ViewModel örneği.

⚠ KAPSAM: yalnız `View/` altındaki `.swift` dosyaları ve yalnız
`iapManager.products` / `IAPManager.shared.products` deseni. Ürünü başka bir
sarmalayıcı üzerinden okuyan bir ekran bu nöbetin GÖRÜŞ ALANINDA DEĞİLDİR —
ve bu bir mazeret değil, kapatılacak bir borçtur.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
VIEW = IOS_KOK / "CryptoHighway" / "View"

# Ürünü OKUYAN desen — fiyat basmak ya da satılabilirlik sormak.
OKUR = re.compile(r"(?:iapManager|IAPManager\.shared)\s*\.\s*products\b")

# Ürünü YÜKLEYEN yollar. Ya doğrudan çağrı, ya yükleyen bir VM örneği.
YUKLER = (
    re.compile(r"loadProducts\s*\("),
    re.compile(r"PackCatalogViewModel\s*\("),
    re.compile(r"CaravanTopupsViewModel"),
)


def kodu_ayikla(src: str) -> str:
    """Yorumları düşür — bir kusuru ANLATAN yorum, onu ÇÖZMÜŞ sayılmasın."""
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
    if not VIEW.is_dir():
        print(f"🔴 ÖLÇÜLEMEDİ: {VIEW} yok — yol yanlış.")
        return 1

    dosyalar = [
        y
        for y in VIEW.rglob("*.swift")
        if not any(p in str(y) for p in ("/build/", "DerivedData", "/Pods/"))
    ]
    # 🔴 VAKUM: tarama boşsa "ihlal yok" iyi haber DEĞİLDİR.
    if len(dosyalar) < 50:
        print(f"🔴 VAKUM: yalnız {len(dosyalar)} View dosyası bulundu — yol şüpheli.")
        return 1

    # 🔴 DEDEKTÖR KÖRLÜĞÜ: yorum ayıklayıcı ürünü de yutuyorsa nöbet sağırdır.
    if OKUR.search(kodu_ayikla("// iapManager.products")):
        print("🔴 DEDEKTÖR KÖR: yorum içindeki desen kod sayılıyor.")
        return 1
    if not OKUR.search(kodu_ayikla('let x = iapManager.products.first')):
        print("🔴 DEDEKTÖR KÖR: gerçek okuma deseni yakalanamıyor.")
        return 1

    okuyanlar: list[tuple[Path, bool]] = []
    for y in dosyalar:
        kod = kodu_ayikla(y.read_text(encoding="utf-8", errors="replace"))
        if not OKUR.search(kod):
            continue
        yukluyor = any(d.search(kod) for d in YUKLER)
        okuyanlar.append((y, yukluyor))

    # 🔴 VAKUM: ürünü okuyan HİÇBİR ekran bulunamadıysa desen bozulmuştur.
    if not okuyanlar:
        print("🔴 VAKUM: `iapManager.products` OKUYAN ekran bulunamadı — desen bozuk.")
        return 1

    eksik = [y for y, ok in okuyanlar if not ok]
    if eksik:
        print(f"🔴 CTA FİYAT SORUYOR AMA SKU YÜKLENMİYOR: {len(eksik)}\n")
        for y in eksik:
            print(f"   ✕ {y.relative_to(IOS_KOK)}")
            print("     `iapManager.products` içinde ürün arıyor ama onu yükleten")
            print("     bir yol taşımıyor. Başka ekrana uğramamış oyuncuda bu CTA")
            print("     'mağaza hazır değil'e düşer ve yol BİTER.")
        return 1

    print("✅ CTA ↔ SKU YÜKLEME TEMİZ")
    print(f"   · {len(okuyanlar)} ekran `iapManager.products` okuyor")
    print(f"   · {len(okuyanlar)}'i de o ürünü yükleten bir yol taşıyor")
    print("   ⚠ KAPSAM: yalnız View/ altı ve `iapManager.products` deseni.")
    print("     Ürünü başka bir sarmalayıcıdan okuyan ekran GÖRÜLMEZ.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
