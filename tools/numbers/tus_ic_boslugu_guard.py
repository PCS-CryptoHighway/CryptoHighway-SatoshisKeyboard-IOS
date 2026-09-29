#!/usr/bin/env python3
"""
TUŞ İÇ BOŞLUĞU NÖBETİ — çerçeveli/dolu tuş etiketi çerçeveye değmez
(sk-tus-etiket, 2026-09-29)

═══ BULGU ════════════════════════════════════════════════════════════════════
Teminat oturumunun elle denemesi (kare `sk-teminat/11-acik-pozisyon-karti`):
Terminal açık pozisyon kartında turuncu çerçeveli KAPAT'ın "K"si çerçeveye
değiyordu (EN "CLOSE" de). Sebep iki katlıydı:
  1. `SKAksiyonTusu`nun `.tus` gövdesinde yatay iç boşluk YOKTU; çağıran
     `.fixedSize` deyince tuş yazı genişliğine daraldı.
  2. SwiftUI `tracking` son harften SONRA da aralık bırakır; ortalı etiket
     `araliki` kadar sola kayar.
Aynı rolde ikinci taşma: Arcade tutar çipleri ("$100") yandaki yazıyla aynı
satırda sıkışıp "$10…"a kırpılıyordu.

═══ YASALAR ═════════════════════════════════════════════════════════════════
  Y1 · TEK KAYNAK — `rdlTusIcBoslugu` yalnız `RDLYazi.swift`te tanımlıdır ve
                    sol boşluğa `rol.araliki` ekler (aralık telafisi).
  Y2 · KAPSAM     — SK altında `.rdlYazi(.tus|.dugme|.rozet)` zinciri kendi
                    kutusunu çiziyorsa (`.background` / `.overlay`), zincir
                    `rdlTusIcBoslugu(` taşır, kutudan ÖNCE; elle
                    `.padding(.horizontal` yazılmaz.
  Y3 · BİLEŞEN    — yazıyı bir HStack'e saran tuşlar (zincir okuyucusunun
                    göremediği yer) adıyla sayılır: her biri çağrıyı taşır.
  Y4 · GENİŞLİK   — `SKMiktarCipleri` ve uyanışın tutar çipleri
                    `.fixedSize(horizontal: true` ile sıkışmaz ve satır
                    `ViewThatFits` ile alta iner.

═══ VAKUM ÇAPASI ════════════════════════════════════════════════════════════
Zincir okuyucu SENTETİK parçada iki yönden sınanır (boşluksuz kutuyu
yakalamazsa ya da kutusuz yazıyı suçlarsa düşer); kapsamda en az
`ASGARI_KUTU` kutulu etiket bulunmalıdır — bulamayan tarama "bakamadım"dır.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
SK = KOK / "CryptoHighway" / "SK"
SOZLESME = KOK / "CryptoHighway" / "Extensions&Enums" / "RDLYazi.swift"
ASGARI_KUTU = 20

# Y3: HStack sarmalı tuşlar — dosya → beklenen çağrılar.
BILESENLER = {
    "Bilesen/SKAksiyonTusu.swift": (".rdlTusIcBoslugu(.tus", ".rdlTusIcBoslugu(.dugme"),
    "Bilesen/SKRozet.swift": (".rdlTusIcBoslugu(.rozet",),
    "Ekranlar/Manipulation/SKManipBileti.swift": (".rdlTusIcBoslugu(.tus",),
    "Terminal/SKIslemGecmisi.swift": (".rdlTusIcBoslugu(.rozet, 8)",),
}
# Y4: tutar çipi sıkışmaz.
GENISLIK = ("Ekranlar/Arcade/SKTurMasasi.swift", "Uyanis/SKUyanisArcadeSahnesi.swift")

sys.path.insert(0, str(KOK / "tools" / "ortak"))
try:
    from kaynak import yorumsuz  # type: ignore
except Exception:  # pragma: no cover
    yorumsuz = None

ROL = re.compile(r"\.rdlYazi\(\.(tus|dugme|rozet)\)")
KUTU = re.compile(r"\.(background|overlay)\s*[({]")


def zincir_sonu(satirlar: list[str], bas: int) -> int:
    """Zincir `.` ile başlayan satırlarla ve açık blok içinde sürer; derinlik
    sıfırken tek başına `}` gelirse zincir BİTER (etiketi saran builder'ın
    kapanışı — ötesindeki `.background` başka bir görünümündür)."""
    def fark(s: str) -> int:
        return s.count("{") - s.count("}")

    derinlik = max(0, fark(satirlar[bas]))
    i = bas + 1
    while i < len(satirlar):
        k = satirlar[i].strip()
        if derinlik > 0:
            derinlik = max(0, derinlik + fark(satirlar[i]))
            i += 1
            continue
        if k.startswith("."):
            derinlik = max(0, derinlik + fark(satirlar[i]))
            i += 1
            continue
        break
    return i - 1


def denetle(satirlar: list[str]) -> tuple[int, list[tuple[int, str]]]:
    """(kutulu etiket sayısı, [(satır, neden)])"""
    kutulu, bulgu = 0, []
    for i, s in enumerate(satirlar):
        if not ROL.search(s):
            continue
        son = zincir_sonu(satirlar, i)
        govde = satirlar[i:son + 1]
        kutu = next((j for j, g in enumerate(govde) if KUTU.search(g)), None)
        if kutu is None:
            continue
        kutulu += 1
        bosluk = next((j for j, g in enumerate(govde) if "rdlTusIcBoslugu(" in g), None)
        if any(".padding(.horizontal" in g for g in govde):
            bulgu.append((i + 1, "elle `.padding(.horizontal` — tek kaynak `rdlTusIcBoslugu`"))
        elif bosluk is None:
            bulgu.append((i + 1, "kutulu etiket iç boşluksuz (`rdlTusIcBoslugu` yok)"))
        elif bosluk > kutu:
            bulgu.append((i + 1, "`rdlTusIcBoslugu` kutudan SONRA — boşluk kutunun dışında kalır"))
    return kutulu, bulgu


def okuyucu_sinavi() -> str | None:
    ornek = [
        'Text("A")',                                   # 1: boşluksuz kutu → bulgu
        '    .rdlYazi(.tus)',
        '    .background(Color.x, in: Capsule())',
        'Text("B")',                                   # 4: doğru → temiz
        '    .rdlYazi(.dugme)',
        '    .rdlTusIcBoslugu(.dugme)',
        '    .overlay {',
        '        Capsule().stroke()',
        '    }',
        'Text("C")',                                   # 10: kutusuz → sayılmaz
        '    .rdlYazi(.rozet)',
        '    .frame(minHeight: 44)',
        '}',
        '.background(Color.y)',                        # başka görünümün kutusu
    ]
    kutulu, bulgu = denetle(ornek)
    satirlar = [b[0] for b in bulgu]
    if kutulu != 2 or satirlar != [2]:
        return f"zincir okuyucu yanıldı: kutulu={kutulu} bulgu={satirlar} (beklenen 2 · [2])"
    return None


def main() -> int:
    if yorumsuz is None:
        print("🔴 ÖLÇÜLEMEDİ: tools/ortak/kaynak.py yüklenemedi")
        return 2
    sinav = okuyucu_sinavi()
    if sinav:
        print(f"🔴 VAKUM — {sinav}")
        return 1
    if not SK.is_dir() or not SOZLESME.is_file():
        print("🔴 ÖLÇÜLEMEDİ: SK klasörü ya da RDLYazi.swift yok")
        return 2

    hata: list[str] = []

    # ── Y1 · TEK KAYNAK ──────────────────────────────────────────────────
    soz = yorumsuz(SOZLESME.read_text(encoding="utf-8"))
    m = re.search(r"func rdlTusIcBoslugu\([^)]*\)[^{]*\{(.*?)\n    \}", soz, re.S)
    if not m:
        hata.append("Y1 — `rdlTusIcBoslugu` RDLYazi.swift'te yok")
    elif not re.search(r"\.padding\(\.leading,[^\n]*rol\.araliki", m.group(1)):
        hata.append("Y1 — sol boşluk `rol.araliki` telafisini taşımıyor")
    for p in sorted((KOK / "CryptoHighway").rglob("*.swift")):
        if p != SOZLESME and "func rdlTusIcBoslugu" in yorumsuz(p.read_text(encoding="utf-8")):
            hata.append(f"Y1 — ikinci tanım: {p.relative_to(KOK)}")

    # ── Y2 · KAPSAM ──────────────────────────────────────────────────────
    toplam = 0
    for p in sorted(SK.rglob("*.swift")):
        satirlar = yorumsuz(p.read_text(encoding="utf-8")).split("\n")
        kutulu, bulgu = denetle(satirlar)
        toplam += kutulu
        for satir, neden in bulgu:
            hata.append(f"Y2 — {p.relative_to(KOK)}:{satir} {neden}")

    # ── Y3 · BİLEŞEN ─────────────────────────────────────────────────────
    for yol, beklenen in BILESENLER.items():
        f = SK / yol
        if not f.is_file():
            hata.append(f"Y3 — {yol} yok")
            continue
        kod = yorumsuz(f.read_text(encoding="utf-8"))
        for b in beklenen:
            if b not in kod:
                hata.append(f"Y3 — {yol}: `{b}` yok")
        if yol == "Bilesen/SKAksiyonTusu.swift" and ".padding(.horizontal" in kod:
            hata.append(f"Y3 — {yol}: elle yatay boşluk (tek kaynak `rdlTusIcBoslugu`)")

    # ── Y4 · GENİŞLİK ────────────────────────────────────────────────────
    for yol in GENISLIK:
        f = SK / yol
        kod = yorumsuz(f.read_text(encoding="utf-8")) if f.is_file() else ""
        if ".fixedSize(horizontal: true" not in kod or "ViewThatFits" not in kod:
            hata.append(f"Y4 — {yol}: tutar çipi sıkışabilir (fixedSize + ViewThatFits yok)")

    if toplam < ASGARI_KUTU:
        print(f"🔴 VAKUM — kapsamda {toplam} kutulu etiket (< {ASGARI_KUTU}); tarama boşa koştu")
        return 1
    if hata:
        print("🔴 TUŞ İÇ BOŞLUĞU")
        for h in hata:
            print(f"   · {h}")
        return 1
    print(f"✅ tus_ic_boslugu: {toplam} kutulu etiket + {len(BILESENLER)} bileşen · "
          "hepsi tek boşluk kuralından geçiyor · tutar çipi sıkışmaz")
    return 0


if __name__ == "__main__":
    sys.exit(main())
