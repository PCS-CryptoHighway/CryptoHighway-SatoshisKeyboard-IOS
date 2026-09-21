#!/usr/bin/env python3
"""
ÖLÜ EKRAN ENVANTERİ — kodda var, uygulamada YOK (2026-09-14).

═══ NİYE VAR ═══════════════════════════════════════════════════════════════

`Market.swift` ölçüldü ve şu çıktı: `Market()` YALNIZ kendi `#Preview`'ünde
geçiyor. Hiçbir gezinme oraya götürmüyor, hiçbir sekme barındırmıyor — yani
o ekran KODDA VAR, UYGULAMADA YOK. İçindeki yerel grafik oyuncuya hiç
ulaşmıyordu ve bu, "iki grafik motoru var" teşhisini yanlış kılmıştı.

⇒ Soru: `Market` tek örnek mi, yoksa bir DESEN mi?
  Bu betik o soruyu SAYIYLA cevaplar.

═══ YÖNTEM (ve sınırları AÇIKÇA) ═══════════════════════════════════════════

Her `struct X: View` için X'in KURUCU çağrısı (`X(`) aranır:
  · kendi tanım dosyası HARİÇ
  · `#Preview { … }` blokları ÇIKARILIR (önizleme bir kullanım DEĞİLDİR)
  · yorumlar ÇIKARILIR (yorum kodu taklit eder)

⚠ BU BİR KANIT DEĞİL BİR ADAY LİSTESİDİR. Üç yol bu taramadan KAÇAR:
  (a) `AnyView(X())` gibi sarmalayıcılar — yine `X(` geçer, KAÇMAZ
  (b) tip olarak taşınan görünümler (`let v: any View = X()`) — KAÇMAZ
  (c) YANSIMA / dize ile kurulan görünümler — Swift'te pratikte yok
  (d) `.sheet(item:)` içinde tip adıyla kurulan — `X(` geçer, KAÇMAZ
  ⇒ Gerçek kaçış yolu: aynı ADI taşıyan İKİ ayrı tip. Bu yüzden çıktı
    "ölü" demez, "ÇAĞRISIZ" der ve elle sınıflandırma bekler.

⚠ EKRAN mı BİLEŞEN mi ayrımı OTOMATİK YAPILMAZ: bir `View` ekran da olabilir
  parça da. Betik ipucu verir (dosya yolu · `NavigationStack`/`pageTitle`
  içeriyor mu · satır sayısı), kararı insan verir.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
AGAC = KOK / "CryptoHighway"

BLOK_YORUM = re.compile(r"/\*[\s\S]*?\*/")
SATIR_YORUM = re.compile(r"(^|[^:])//[^\n]*")
ONIZLEME = re.compile(r"#Preview[^{]*\{")
GORUNUM = re.compile(r"^\s*(?:public\s+)?struct\s+([A-Z]\w*)\s*:\s*(?:[^{]*\b)?View\b", re.M)

# Ekran ipuçları — karar DEĞİL, İPUCU.
EKRAN_IZI = ("NavigationStack", "pageTitle(", "navigationTitle(", "HeaderView(",
             "DoctrineAtmosphere(", "router.")


def yorumsuz(kod: str) -> str:
    return SATIR_YORUM.sub(r"\1", BLOK_YORUM.sub("", kod))


def onizlemesiz(kod: str) -> str:
    """`#Preview { … }` bloklarını süslü parantez sayarak çıkarır.
    ⚠ Basit regex YETMEZ: gövde iç içe süslü parantez taşır."""
    out, i = [], 0
    while True:
        m = ONIZLEME.search(kod, i)
        if not m:
            out.append(kod[i:])
            break
        out.append(kod[i:m.start()])
        derinlik, j = 1, m.end()
        while j < len(kod) and derinlik > 0:
            if kod[j] == "{":
                derinlik += 1
            elif kod[j] == "}":
                derinlik -= 1
            j += 1
        i = j
    return "".join(out)


def main() -> int:
    dosyalar = sorted(AGAC.rglob("*.swift"))
    if len(dosyalar) < 400:
        print(f"🔴 VAKUM: yalnız {len(dosyalar)} Swift dosyası — kök yanlış olabilir.")
        return 1

    # ① Tüm görünüm tiplerini ve tanım dosyalarını topla.
    tanim: dict[str, Path] = {}
    ham: dict[Path, str] = {}
    temiz: dict[Path, str] = {}
    for p in dosyalar:
        h = p.read_text(encoding="utf-8")
        ham[p] = h
        temiz[p] = onizlemesiz(yorumsuz(h))
        for ad in GORUNUM.findall(h):
            tanim.setdefault(ad, p)

    if len(tanim) < 100:
        print(f"🔴 VAKUM: yalnız {len(tanim)} View tipi bulundu — desen çürümüş olabilir.")
        return 1

    # ② Her tip için KURUCU ÇAĞRISI say.
    #
    # 🔴 İLK YAZIM KUSURLUYDU ve ölçümle yakalandı: tanım dosyası HARİÇ
    # tutuluyordu. Oysa bir yardımcı görünüm YALNIZ kendi dosyasında
    # kullanılabilir (`MenuRowButton` · `HeaderCoin` · `LargeActionButton`…)
    # ve o hâliyle CANLIDIR. Hariç tutma, 31 "ölü ekran" uydurmuştu.
    # ⇒ Kendi dosyası DAHİL sayılır; yalnız TANIM satırı ve `#Preview` düşer.
    cagrisiz: list[tuple[str, Path, int, bool]] = []
    TANIM_SATIRI = lambda a: re.compile(r"struct\s+" + re.escape(a) + r"\s*:")

    # ⚡ SAYIM TEK GEÇİŞTE (2026-09-21) — HÜKÜM DEĞİŞMEDİ, MALİYET DEĞİŞTİ.
    #   Eski gövde her TİP için her DOSYAYI yeniden tarıyordu: ~700 tip ×
    #   ~750 dosya = yarım milyon regex taraması, ölçülen 24 sn. Filonun
    #   bütçesi 30 sn ve en yavaş nöbet tek başına onu yiyordu.
    #   Yeni gövde her dosyada `\b(\w+)\s*\(` desenini BİR KEZ arar ve
    #   sayar; aranan desen aynıdır (tip adları `\w+`), bu yüzden sayılar
    #   birebir aynı çıkar — çıktı dosyası önce/sonra karşılaştırıldı.
    CAGRI = re.compile(r"\b(\w+)\s*\(")
    sayac: dict[str, int] = {}
    for g in temiz.values():
        for m in CAGRI.findall(g):
            sayac[m] = sayac.get(m, 0) + 1

    for ad, kaynak in sorted(tanim.items()):
        # Tanım satırı `X(` içermez (`X:` ile devam eder) — güvenli.
        kullanim = sayac.get(ad, 0)
        if kullanim == 0:
            # Yapının KENDİ satır sayısı (dosyanınki DEĞİL — ilk yazımda
            # dosya satırı basılıyordu ve 1103 satırlık bir dosyadaki
            # 20 satırlık yardımcı "dev ekran" gibi görünüyordu).
            g = ham[kaynak]
            m = TANIM_SATIRI(ad).search(g)
            govdeSatir = 0
            if m:
                i, derinlik = g.find("{", m.start()), 0
                j = i
                while j < len(g) and (derinlik > 0 or j == i):
                    if g[j] == "{":
                        derinlik += 1
                    elif g[j] == "}":
                        derinlik -= 1
                    j += 1
                govdeSatir = g[i:j].count("\n") + 1
            ekranMi = any(iz in g[m.start():m.start() + 4000] for iz in EKRAN_IZI) if m else False
            cagrisiz.append((ad, kaynak, govdeSatir, ekranMi))

    print("═══ ÇAĞRISIZ GÖRÜNÜMLER — kodda var, dışarıdan kurulmuyor ═══")
    print()
    print(f"   taranan dosya : {len(dosyalar)}")
    print(f"   View tipi     : {len(tanim)}")
    print(f"   ÇAĞRISIZ      : {len(cagrisiz)}")
    print()

    ekranlar = [c for c in cagrisiz if c[3]]
    parcalar = [c for c in cagrisiz if not c[3]]

    print(f"   ── EKRAN İZİ TAŞIYANLAR ({len(ekranlar)}) — muhtemel ölü EKRAN ──")
    for ad, kaynak, satir, _ in sorted(ekranlar, key=lambda c: -c[2]):
        print(f"   {ad:<32} {satir:>5} satır · {kaynak.relative_to(KOK)}")
    print()
    print(f"   ── EKRAN İZİ TAŞIMAYANLAR ({len(parcalar)}) — muhtemel ölü PARÇA ──")
    for ad, kaynak, satir, _ in sorted(parcalar, key=lambda c: -c[2])[:25]:
        print(f"   {ad:<32} {satir:>5} satır · {kaynak.relative_to(KOK)}")
    if len(parcalar) > 25:
        print(f"   … ve {len(parcalar) - 25} tane daha")
    print()
    print("   ⚠ BU BİR ADAY LİSTESİDİR, HÜKÜM DEĞİL. 'Ekran izi' bir İPUCU;")
    print("     ekran mı parça mı kararını insan verir. Önizleme kullanım SAYILMAZ.")
    return 0


sys.exit(main())
