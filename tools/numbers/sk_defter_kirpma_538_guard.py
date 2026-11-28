#!/usr/bin/env python3
"""
SK DEFTER KIRPMA NÖBETİ (2026-10-30, Blok 538 · orkestra 938ef051 · Brif 538)

Bulgu (537 oturumu, EN P03 karesi `yan-bulgu-ledger-kirpma-en.png`): Train defter kartında
«LEDGER» başlığı kartın üst kenarına biniyor, son tur satırı («ROUND 1 … BUY $77,319.87») alt
kenarda kesiliyordu. Kök: `SKDefter` turları `LazyVStack` ile diziyordu ve o yığın kaydırmanın
DOĞRUDAN içeriği değildi (ScrollView › VStack › SKYuzeyKarti › LazyVStack). Bu konumda tembel
yığın yüksekliğini çizilmemiş satırlardan TAHMİN eder; dolumlu turlar (başlık + SELL + BUY) tek
satırlı turlardan uzun → kart zemini kısa kalır, içerik iki yana taşar. Metin uzunluğu ya da sabit
yükseklik değil (kartta `frame(height:)` yok; TR karesinde aynı veri düzgündü = tahmin sırası).

  K0 · VAKUM: `struct SKDefter: View` ve `ForEach(Array(gorunen.enumerated())…` var; SK ağacında kaydırma kökü
       `LazyVStack` sayısı ≥ 6 (desen körleşirse yeşil demez).
  K1 · `SKDefter.swift` kodunda `Lazy{V,H}{Stack,Grid}` YOK; tur yığını tam satır
       `VStack(alignment: .leading, spacing: normalizeHeight(8)) {` ve hemen altında `ForEach(Array(gorunen.enumerated())…` (#546: öğe = tur ya da grup).
  K2 · ROL (aynı sınıf = satır listesi, SK ağacı): her `LazyVStack(` kaydırmanın doğrudan içeriğidir
       (önceki kod satırı `ScrollView … {`). Değilse İSTİSNA tablosunda gerekçeyle durur; istisna
       dosyada artık iç içe tembel yığın yoksa istisna BAYAT → 🔴 (dar, kendiliğinden kapanan).
       `LazyVGrid` kapsam dışı: SK'daki üç kart içi ızgara (Arena royale · Arcade · LSA) eş yükseklikli
       hücre dizer (tahmin = gerçek); satır yüksekliği değişen liste yalnız `LazyVStack`.
  K3 · Kartın ve çağrının yüksekliği sabitlenmez: `SKYuzeyKarti.swift` ve `SKDefter.swift` kodunda
       `.frame(height:` / `maxHeight:` / `.clipped()` yok (1 pt ayraç `Rectangle()` hariç); `SKDersOynatici` `SKDefter(` çağrısının
       ardından gelen satırlarda (sonraki boş olmayan 3 satır) `.frame(` yok.

⚠ KAPSAM: kaynak yapısını okur; ekranı ÇİZMEZ. Ekran kanıtı: DURUM Blok 538 kareleri (EN+TR önce/sonra)
  ve `CryptoHighwayUITests/Defter538KareOlcum.swift` boşluk ölçümü.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_DEFTER_KIRPMA_KOK") or Path(__file__).resolve().parents[2])
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "tools" / "ortak"))
from kaynak import yorumsuz  # noqa: E402

SK = KOK / "CryptoHighway/SK"
DEFTER = SK / "Train/SKDefter.swift"
KART = SK / "Bilesen/SKYuzeyKarti.swift"
OYNATICI = SK / "Train/SKDersOynatici.swift"

# K2 istisnaları — SK ağacına göre yol → gerekçe. Satır düzelince silinir (bayat → 🔴).
# 538 d1: `SKKalipSinyal.kacirmaDefteri` (P02 kaçırma defteri) VStack'e çevrildi, istisnası kalktı.
ISTISNA = {
    "Ekranlar/SKKulvarTahtasi.swift":
        "kulvar tahtası satırları (Train dışı, tek yükseklik); Blok 538 kapsamı dışı → KUYRUK (orkestra 538 d1)",
}
TEMBEL = re.compile(r"\bLazyVStack\s*\(")
TEMBEL_HEPSI = re.compile(r"\bLazy(?:V|H)(?:Stack|Grid)\b")
KAYDIRMA = re.compile(r"\bScrollView\b.*\{\s*$")
YIGIN = "VStack(alignment: .leading, spacing: normalizeHeight(8)) {"
# K0 eşiği bugünkü sayının (8) altında: kök LazyVStack meşru azalırsa yanlış 🔴 vermesin (denetim 538 NOT).
KOK_TABANI = 6


def kod(p: Path) -> list[str]:
    return yorumsuz(p.read_text(encoding="utf-8")).split("\n")


def ic_ice(satirlar: list[str]) -> tuple[int, int]:
    """(kaydırma kökü, iç içe) tembel yığın sayısı."""
    kok = ic = 0
    for i, s in enumerate(satirlar):
        if not TEMBEL.search(s):
            continue
        j = i - 1
        while j >= 0 and not satirlar[j].strip():
            j -= 1
        if j >= 0 and KAYDIRMA.search(satirlar[j]):
            kok += 1
        else:
            ic += 1
    return kok, ic


def main() -> int:
    kirmizi: list[str] = []
    for p in (DEFTER, KART, OYNATICI):
        if not p.exists():
            print(f"🔴 K0 dosya yok: {p.relative_to(KOK)}")
            return 1
    defter = kod(DEFTER)
    metin = "\n".join(defter)

    # K0
    if "struct SKDefter: View" not in metin or "ForEach(Array(gorunen.enumerated())" not in metin:
        kirmizi.append("K0 `struct SKDefter: View` / `ForEach(gorunen)` bulunamadı — nöbet konusuz")
    toplam_kok, iceri = 0, {}
    for p in sorted(SK.rglob("*.swift")):
        k, ic = ic_ice(kod(p))
        toplam_kok += k
        if ic:
            iceri[str(p.relative_to(SK))] = ic
    if toplam_kok < KOK_TABANI:
        kirmizi.append(f"K0 SK ağacında kaydırma kökü tembel yığın {toplam_kok} < {KOK_TABANI} — desen kör")

    # K1
    if TEMBEL_HEPSI.search(metin):
        kirmizi.append("K1 SKDefter.swift kodunda tembel yığın var (kart içinde yükseklik tahmini → kırpma, 10-30)")
    yigin = [i for i, s in enumerate(defter) if s.strip() == YIGIN]
    if len(yigin) != 1:
        kirmizi.append(f"K1 tur yığını tam satırı `{YIGIN}` {len(yigin)} kez (1 olmalı)")
    else:
        sonraki = next((s.strip() for s in defter[yigin[0] + 1:] if s.strip()), "")
        if not sonraki.startswith("ForEach(Array(gorunen.enumerated())"):   # #546: öğe = tur ya da kaçırılan grup
            kirmizi.append(f"K1 tur yığınının ilk çocuğu `ForEach(Array(gorunen.enumerated())…` değil: «{sonraki[:60]}»")

    # K2
    for yol, ic in iceri.items():
        if yol not in ISTISNA:
            kirmizi.append(f"K2 {yol}: kaydırma kökü olmayan tembel yığın ×{ic} (kart içinde yükseklik tahmini)")
    for yol in ISTISNA:
        if yol not in iceri:
            kirmizi.append(f"K2 istisna BAYAT: {yol} artık iç içe tembel yığın taşımıyor — ISTISNA satırını sil")

    # K3
    sabit = re.compile(r"\.frame\([^)]*\b(?:height|maxHeight):|\.clipped\(\)")
    for p, satirlar in ((DEFTER, defter), (KART, kod(KART))):
        for i, s in enumerate(satirlar, 1):
            if sabit.search(s) and not s.strip().startswith("Rectangle()"):
                kirmizi.append(f"K3 {p.name}:{i} yükseklik sabitleniyor/kırpılıyor: «{s.strip()[:70]}»")
    oyn = kod(OYNATICI)
    cagri = [i for i, s in enumerate(oyn) if "SKDefter(" in s]
    if not cagri:
        kirmizi.append("K3 SKDersOynatici'de `SKDefter(` çağrısı yok — nöbet konusuz")
    for i in cagri:
        dolu = [s.strip() for s in oyn[i:i + 8] if s.strip()][:4]
        if any(s.startswith(".frame(") for s in dolu[1:]):
            kirmizi.append(f"K3 SKDersOynatici:{i + 1} `SKDefter(` çağrısına `.frame(` eklenmiş")

    if kirmizi:
        for k in kirmizi:
            print("🔴 " + k)
        return 1
    print(f"✅ sk_defter_kirpma_538: 4 yasa yeşil · SK kaydırma kökü tembel yığın {toplam_kok} · "
          f"iç içe yalnız istisnada ({', '.join(f'{y} ×{n}' for y, n in iceri.items())})")
    return 0


if __name__ == "__main__":
    sys.exit(main())
