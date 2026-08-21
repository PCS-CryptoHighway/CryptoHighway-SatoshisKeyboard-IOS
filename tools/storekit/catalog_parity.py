#!/usr/bin/env python3
"""
KATALOG PARİTESİ — `.storekit` ↔ sunucu kanonik fiyat listesi (2026-08-21)

═══ NEDEN VAR ═══════════════════════════════════════════════════════════════
İki taraf hiç karşılaştırılmıyordu ve bu deponun en pahalı hata sınıfı tam
budur. Ölçüm (2026-08-21):

  · `com.cryptohighway.pack.hpremium.s2` sunucu kataloğunda AKTİF ($4.99) ama
    HER İKİ `.storekit` dosyasında da YOKTU → Sezon 2 premium pass'i
    simülatörde HİÇ test edilemiyordu. Sezon devri gecesi satılacak ürün,
    geliştirme ortamında var olmayan bir üründü.

Daha önce aynı sınıftan iki olay yaşandı ve ikisi de kayıtlı:
  · `.storekit`te premium 4.99 / pro 14.99 yazıyordu, katalog 1.99 / 8.99 —
    her QA oturumu YANLIŞ fiyat okuyordu (N-03).
  · `gold_tier2` ASC'de "5,000 Gold" derken sunucu 7.500 teslim ediyordu.

═══ NE YAPAR ════════════════════════════════════════════════════════════════
İKİ YÖNLÜ karşılaştırır:
  (a) katalogda olup `.storekit`te olmayan → simülatörde TEST EDİLEMEZ
  (b) `.storekit`te olup katalogda olmayan → test edilir ama SATILAMAZ
  (c) ikisinde de var ama FİYAT farklı → QA yanlış rakam okur

`KNOWN_UNTESTABLE`: bilinçli ayrışmalar, GEREKÇESİYLE. Boş bir istisna
kabul edilmez — gerekçesiz muafiyet, kuralın sessizce delinmesidir.

⚠ YAPILAMAYAN KARŞILAŞTIRMA "TEMİZ" DEĞİLDİR: sunucu deposu bulunamazsa bu
script exit 1 verir. "Bakamadım" ile "temiz" aynı şey değildir — bu deponun
kayıtlı vakum kuralı.

Çıkış kodu: ayrışma ya da ölçülemezlik varsa 1, temizse 0.
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
STOREKIT = [
    IOS_KOK / "CryptoHighway" / "CryptoHighway.storekit",
    IOS_KOK / "CryptoHighway" / "CryptoHighwaySynced.storekit",
]

# Sunucu deposunun bilinen konumları (geliştirme makinesi düzeni).
SUNUCU_ADAYLARI = [
    IOS_KOK.parent / "CryptoH1" / "CryptoHighwayServer",
    IOS_KOK.parent / "CryptoHighwayServer",
]
KATALOG_REL = Path("src/features/store-product/catalog-prices.config.ts")

# Bilinçli ayrışmalar — HER BİRİ GEREKÇELİ. Gerekçesiz giriş kabul edilmez.
KNOWN_UNTESTABLE: dict[str, str] = {
    # (bugün boş — s2 eklendikten sonra ayrışma kalmadı)
}


def storekit_urunleri(yol: Path) -> dict[str, str]:
    """productID → displayPrice (ürünler + abonelikler)."""
    d = json.loads(yol.read_text(encoding="utf-8"))
    sonuc: dict[str, str] = {}
    for p in d.get("products", []):
        sonuc[p["productID"]] = str(p.get("displayPrice", ""))
    for g in d.get("subscriptionGroups", []):
        for s in g.get("subscriptions", []):
            sonuc[s["productID"]] = str(s.get("displayPrice", ""))
    return sonuc


def katalog_fiyatlari(dosya: Path) -> dict[str, str]:
    """`CATALOG_USD_PRICES` benzeri bloktan `'id': fiyat` çiftlerini çıkarır."""
    ham = dosya.read_text(encoding="utf-8")
    # Yorumları sök — kuralı ANLATAN satır katalog girdisi değildir.
    kod = re.sub(r"/\*[\s\S]*?\*/", "", ham)
    kod = "\n".join(
        (l if l.find("//") < 0 else l[: l.find("//")]) for l in kod.split("\n")
    )
    return {
        m.group(1): m.group(2)
        for m in re.finditer(r"'(com\.cryptohighway\.[\w.]+)'\s*:\s*([\d.]+)", kod)
    }


def esit_fiyat(a: str, b: str) -> bool:
    try:
        return abs(float(a) - float(b)) < 0.005
    except ValueError:
        return False


def main() -> int:
    # ── Sunucu kataloğu bulunabildi mi?
    katalog_dosya = None
    for aday in SUNUCU_ADAYLARI:
        y = aday / KATALOG_REL
        if y.exists():
            katalog_dosya = y
            break
    if katalog_dosya is None:
        print("🔴 ÖLÇÜLEMEDİ: sunucu kataloğu bulunamadı.")
        print("   Aranan yerler:")
        for a in SUNUCU_ADAYLARI:
            print(f"     {a / KATALOG_REL}")
        print('   "Bakamadım" ile "temiz" aynı şey DEĞİLDİR — bu yüzden exit 1.')
        return 1

    katalog = katalog_fiyatlari(katalog_dosya)
    print(f"sunucu kataloğu : {katalog_dosya.name} · {len(katalog)} ürün")

    # 🔴 VAKUM KORUMASI: katalog boş okunduysa aşağıdaki her karşılaştırma
    # "storekit fazla" der ve rapor gürültüye döner.
    if len(katalog) < 5:
        print(f"🔴 VAKUM: katalogdan yalnız {len(katalog)} ürün okundu — ayrıştırıcı bozuk.")
        return 1

    # Dedektör kör mü?
    ornek = katalog_fiyatlari.__doc__ or ""
    if not re.search(r"'(com\.cryptohighway\.[\w.]+)'\s*:\s*([\d.]+)", "'com.cryptohighway.x': 1.99"):
        print("🔴 DEDEKTÖR KÖR: fiyat deseni eşleşmiyor.")
        return 1

    toplam_sorun = 0
    for sk_yol in STOREKIT:
        if not sk_yol.exists():
            print(f"🔴 ÖLÇÜLEMEDİ: {sk_yol.name} yok.")
            return 1
        sk = storekit_urunleri(sk_yol)
        print(f"\n── {sk_yol.name} · {len(sk)} ürün ──")

        eksik = [k for k in katalog if k not in sk and k not in KNOWN_UNTESTABLE]
        fazla = [k for k in sk if k not in katalog and k not in KNOWN_UNTESTABLE]
        fiyat_farki = [
            (k, katalog[k], sk[k]) for k in katalog if k in sk and not esit_fiyat(katalog[k], sk[k])
        ]

        for k in eksik:
            print(f"   🔴 KATALOGDA VAR, .storekit'TE YOK: {k} (${katalog[k]})")
            print("      → simülatörde TEST EDİLEMEZ")
        for k in fazla:
            print(f"   🔴 .storekit'TE VAR, KATALOGDA YOK: {k}")
            print("      → test edilir ama SATILAMAZ")
        for k, kf, sf in fiyat_farki:
            print(f"   🔴 FİYAT AYRIŞMASI: {k} katalog=${kf} storekit=${sf}")
            print("      → QA yanlış rakam okur (N-03 sınıfı)")

        n = len(eksik) + len(fazla) + len(fiyat_farki)
        toplam_sorun += n
        if n == 0:
            print("   ✅ parite tam")

    # Gerekçesiz muafiyet kuralın sessizce delinmesidir.
    gerekcesiz = [k for k, v in KNOWN_UNTESTABLE.items() if not v.strip()]
    if gerekcesiz:
        print(f"\n🔴 GEREKÇESİZ MUAFİYET: {', '.join(gerekcesiz)}")
        toplam_sorun += len(gerekcesiz)

    print()
    if toplam_sorun == 0:
        print("✅ KATALOG PARİTESİ TAM — iki taraf da aynı ürünleri aynı fiyatla tanıyor.")
        return 0
    print(f"🔴 TOPLAM AYRIŞMA: {toplam_sorun}")
    return 1


if __name__ == "__main__":
    sys.exit(main())
