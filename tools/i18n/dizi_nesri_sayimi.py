#!/usr/bin/env python3
"""
DİZİ NESRİ SAYIMI — Swift dizi literalindeki oyuncu metni GÖRÜNÜR olmalı (PK-dil-04)

═══ KÖR NOKTA ═════════════════════════════════════════════════════════════
`strings_doctor`ın 19 sınıfının HİÇBİRİ Swift `[String]` dizi literallerine
bakmıyor. `LFAPlayView`in altı koç havuzu (~45 dize) oyuncunun LFA'da GÖRDÜĞÜ
metindir ve hiçbir dil sınıfı onları saymıyor. `koc_dili_guard` bu havuzları
adıyla tanıyor ama yalnız **belirli yasak cümleleri** arıyor:
YENİ BİR HAVUZ eklenirse hiçbir şey görmez.

Bu sayım o boşluğu kapatır: nesir taşıyan her dizi literali GÖRÜNÜR olur ve
sayı MANDALLIDIR — yeni bir görünmez havuz sessizce doğamaz.

═══ 🔴 ÇEVİRİ KARARI — VE NİYE ÇEVİRMİYORUM (SKILL, veto Reader'ın) ═══════
PK-dil-04 *"TR yolu YOK"* diyor. Ölçtüm ve **çevirmiyorum**; gerekçe:

Koç havuzu **USTANIN SESİDİR** ve üç mühürlü karar taşıyor — K4 (2026-08-12,
ikiz 8 dizeyi SİLDİ), V10 (2026-08-17, talimat cümlelerini çıkardı), V27
(2026-08-22, kural-kitabı biçimini çıkardı). Bu ses, oyunun tezinin
kendisiyle aynı sınıfta: anayasa *"It is going to hurt more"* cümlesini
İNGİLİZCE alıntılıyor. Aynı sınıfın öteki üyeleri (`THE CONVERGENCE`,
`THE CHRONICLE`, `IT HURTS MORE.`) `cevirisiz_kopya_guard`ta da MEŞRU
sayıldı — orada ad, burada ses.

⇒ Ustanın sesini Türkçeleştirmek bir yerelleştirme düzeltmesi DEĞİL, oyunun
KARAKTERİNİ değiştiren bir karardır ve tek başına verilmez. Bu kalemin
ölçülebilir yarısı GÖRÜNÜRLÜKTÜR; o kapatıldı. Çeviri kararı ayrı ve
AÇIKÇA Reader'ın vetosuna açık bırakılıyor — sessizce yapılmadı, sessizce
de atlanmadı.

MUTASYON KANITI:
  MD1 yeni bir görünmez nesir havuzu eklenir     → 🔴 taban aşıldı
  MD2 altı koç havuzundan biri kaybolur           → 🔴 (kapı kör olmuş olur)
  MD3 dedektör deseni bozulur                     → 🔴 vakum
  MD4 taban silinir                               → 🔴 mandalsız kapı ölçmez
"""
import argparse
import io
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
TABAN = Path(__file__).resolve().parent / "dizi_nesri_taban.txt"

# `... : [String] = [ "…", "…" ]` — çok satırlı.
DIZI = re.compile(r"(\w+)\s*:\s*\[String\]\s*=\s*\[([^\]]*)\]", re.S)
DIZE = re.compile(r'"((?:[^"\\]|\\.)*)"')
# Kapının KÖR OLMADIĞINI kanıtlayan çapa: bu altı havuz HER KOŞUDA görünmeli.
BEKLENEN_HAVUZLAR = {
    "coachIdlePrompts",
    "coachActivePrompts",
    "coachHardPrompts",
    "coachUltimatePrompts",
    "coachOmegatsuPrompts",
    "coachOmegatsuConsumedPrompts",
}


def yorumsuz(metin: str) -> str:
    metin = re.sub(r"/\*[\s\S]*?\*/", "", metin)
    return "\n".join(
        l for l in metin.split("\n")
        if not l.strip().startswith(("//", "///"))
    )


ANAHTAR = re.compile(r"^[a-z][A-Za-z0-9]*(?:\.[a-zA-Z0-9]+)+$")


def anahtar_mi(v: str) -> bool:
    """Çeviri ANAHTARI mı? (2026-09-11 · kapının kendi körlüğü)

    `"identity.depth.title"` noktayla bölününce üç "kelime" görünür ve nesir
    sanılırdı. Oysa anahtar, metnin çeviri katmanından GEÇTİĞİNİN kanıtıdır —
    bu kapı tam tersini, katmandan GEÇMEYEN havuzları arıyor. Gerçek nesirde
    BOŞLUK vardır; anahtarda yoktur.
    """
    return " " not in v and bool(ANAHTAR.match(v))


def nesir_mi(v: str) -> bool:
    if anahtar_mi(v):
        return False
    """≥3 kelimelik oyuncu metni. Tek kelimelik jetonlar (`+ + +`) sayılmaz."""
    return len(re.findall(r"[A-Za-zçğıöşüÇĞİÖŞÜ']+", v)) >= 3


def bulgular():
    out = []
    for p in sorted(KAYNAK.rglob("*.swift")):
        g = yorumsuz(p.read_text(encoding="utf-8", errors="replace"))
        for m in DIZI.finditer(g):
            ad, govde = m.group(1), m.group(2)
            nesirler = [d.group(1) for d in DIZE.finditer(govde) if nesir_mi(d.group(1))]
            if nesirler:
                out.append((str(p.relative_to(KOK)), ad, nesirler))
    return out


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--mandalla", action="store_true")
    ap.add_argument("--liste", action="store_true")
    a = ap.parse_args()

    # 🔴 VAKUM-1: desen ya da çapa kümesi bozulursa kapı HER ŞEYE temiz der.
    if not DIZI.pattern or len(BEKLENEN_HAVUZLAR) != 6:
        print("🔴 VAKUM: kural kümeleri bozulmuş (çapa havuz %d/6) — "
              "bu kapı ÖLÇMÜYOR" % len(BEKLENEN_HAVUZLAR))
        return 1

    b = bulgular()
    adlar = {ad for _, ad, _ in b}
    n = sum(len(x[2]) for x in b)

    # 🔴 VAKUM-2: KÖRLÜK ÇAPASI. Altı koç havuzu bu kapının GÖRMESİ GEREKEN
    # asgari kümesidir; biri görünmüyorsa ayrıştırıcı bayatlamıştır ve "0 kusur"
    # bir başarı değil bir KÖRLÜKTÜR ([[feedback_vakum_basari]]).
    kayip = BEKLENEN_HAVUZLAR - adlar
    if kayip:
        print(f"🔴 VAKUM: çapa havuzları GÖRÜNMÜYOR → {sorted(kayip)}")
        print("   Ayrıştırıcı bayatlamış olabilir; bu kapı ÖLÇMÜYOR.")
        return 1

    if a.liste:
        for yol, ad, nesirler in b:
            print(f"  {ad}  ({len(nesirler)})  {yol}")
            for v in nesirler[:4]:
                print(f"      {v[:76]}")

    if a.mandalla:
        eski = int(io.open(TABAN, encoding="utf-8").read().split()[0]) if TABAN.exists() else n
        if n > eski:
            print(f"🔴 MANDAL YÜKSELTİLEMEZ: bugün {n}, taban {eski}. "
                  "Görünmez havuz eklemek bir ayar değil bir KUSURDUR.")
            return 1
        io.open(TABAN, "w", encoding="utf-8").write(
            f"{n}\n"
            "# DİZİ NESRİ TABANI (PK-dil-04) — Swift `[String]` literalindeki\n"
            "# ≥3 kelimelik oyuncu metni. Bu sayı ARTAMAZ.\n"
            "# ⚠ Sayının kendisi bir KUSUR sayısı DEĞİL, bir GÖRÜNÜRLÜK sayısıdır:\n"
            "#   koç havuzu bilerek İngilizcedir (ustanın sesi, K4/V10/V27 mühürlü).\n"
            "#   Kapının işi yeni bir GÖRÜNMEZ havuzun sessizce doğmamasıdır.\n")
        print(f"🔩 MANDAL → {eski} → {n}")
        return 0

    if not TABAN.exists():
        print(f"🔴 TABAN YOK ({TABAN.name}) — kapı ölçemez. `--mandalla` ile kurulur.")
        return 1
    taban = int(io.open(TABAN, encoding="utf-8").read().split()[0])

    if n > taban:
        print(f"🔴 DİZİ NESRİ ARTTI — {n} > taban {taban}")
        print("   Swift dizi literaline yeni oyuncu metni girdi ve hiçbir")
        print("   `strings_doctor` sınıfı onu GÖRMÜYOR.")
        return 1
    if n < taban:
        print(f"✅ dizi nesri {n} < taban {taban} — DÜŞTÜ. `--mandalla` ile çek.")
        return 0
    print(f"✅ dizi nesri {n} = taban {taban} — artmadı "
          f"({len(adlar)} dizi · 6/6 koç havuzu GÖRÜNÜYOR)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
