#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — KAP DİLİ (G6 · görsel authenticity)

═══ NEDEN VAR ══════════════════════════════════════════════════════════════
The Reader (2026-09-13): *"baştan sonra kopuk bir deneyim veriyor."*

Renk ekseni ölçüldü ve kapandı (`kare_uyumu_guard`). Sıradaki eksen KAP:
oyuncunun gördüğü her kutu, kart, hap ve rozet aynı dilden mi geliyor?

ÖLÇÜLDÜ (2026-09-14, ilk sayım):

    664 `cornerRadius` · **21 AYRI DEĞER**
    12(172) 14(109) 16(101) 8(76) 10(70) 4(28) 6(21) 20(17) 18(17)
    24(13) 2(12) 100(7) 1(5) 3(4) 13(2) 32(2) 40(2) 34(2) 9(2) 28(1) 5(1)

    206 dosyanın 129'u TEK yarıçap kullanıyor  ⇒ kopukluk çoğunlukla
    dosya İÇİNDE değil, dosyalar ARASINDA.

⚠ VE "DOSYA BAŞINA KAÇ DEĞER" DE HAM BİR SAYIDIR. `LongShortSheet` yedi
  değer taşıyor [6,8,10,12,16,32,40] ama bu bir sürüklenme DEĞİL bir
  HİYERARŞİ olabilir: sayfa kenarı 40, kart 16, hap 10, rozet 6. Bir kabın
  boyutu büyüdükçe yarıçapı büyür — bu tasarımın kendisidir.
  ⇒ Bu yüzden yasa "dosya başına tek değer" DEĞİL.

═══ YASALAR ════════════════════════════════════════════════════════════════
  K1  YENİ DEĞER DOĞMAZ. Ayrı yarıçap değerlerinin sayısı `TABAN`ı aşamaz.
      Bir tasarım dilinin adımları SONLUDUR; 22. değer, 21'in zaten fazla
      olduğunu kabul etmeden eklenemez.
  K2  KUYRUK ADLANDIRILIR. `KUYRUK_ESIGI`den az kullanılan her değer tek tek
      SAYILIR ve çıktıda ADIYLA görünür — bir kez kullanılan bir yarıçap ya
      bir kararın ya bir kazanın izidir; ikisi de görünmelidir.
  K4  RİTİM ALFABESİ BÜYÜMEZ. Dikey/yatay boşluk (`padding` · `spacing`)
      için ayrı değer sayısı `RITIM_TABAN`ı aşamaz.
      ÖLÇÜLDÜ 2026-09-14: **64 ayrı değer · 4221 kullanım** → ölçek
      uygulandı (0·2·4·6·8·12·16·20·24·32·40·48·64) → **13**.
      En büyük taşımalar: 10→8 ×305 · 14→12 ×241 · 3→2 ×107 · 28→24 ×75.
  K3  ÖLÇEKLENMEMİŞ YARIÇAP SAYILIR. `cornerRadius: 12` (normalize'sız)
      küçük ekranda oransız kalır; sayısı `OLCEKSIZ_TABAN`ı aşamaz.

═══ VAKUM ══════════════════════════════════════════════════════════════════
  V1  Hiç `cornerRadius` bulunamazsa ölçüm YAPILMAMIŞTIR → kırmızı.
      ("Sürüklenme yok" ile "hiç bakamadım" aynı şekle sahip olamaz.)
  V2  Kanonik reçete (`cardStyle`) kaynakta YOKSA bu nöbetin dayanağı
      çürümüştür → kırmızı.
  V3  ÇIPA: `fikstur/KapDiliFiksturu.swift.ornek` bilerek kanonda OLMAYAN
      bir yarıçap taşır. Sayımda görünmezse tarama kördür.
      Çıpa ağacın İÇİNDE ama `CryptoHighway/` DIŞINDA durur (21.140).

═══ KÖR NOKTA — YAZILI ═════════════════════════════════════════════════════
  · Bu nöbet YARIÇAPI sayar; DOLGU (`padding`) ve ZEMİN (`fill`) ölçülmez.
    Kap dilinin üç ayağı var, bu araç birini tutuyor.
  · `Capsule()` ve `Circle()` sayılmaz — onların yarıçapı yoktur.
  · Bir yarıçapın DOĞRU olup olmadığını söylemez, yalnız ALFABENİN kaç
    harfi olduğunu sayar. Yeşili "kap dili tutarlı" demek DEĞİLDİR.

Koşum:
    python3 tools/numbers/kap_dili_guard.py
    python3 tools/numbers/kap_dili_guard.py --rapor
"""

from __future__ import annotations

import re
import sys
from collections import Counter, defaultdict
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
KANON_DOSYASI = KAYNAK / "Extensions&Enums/Color.swift"   # `cardStyle` burada
CIPA = Path(__file__).resolve().parent / "fikstur/KapDiliFiksturu.swift.ornek"
TABAN_DOSYASI = Path(__file__).resolve().parent / "kap_dili_taban.txt"

KUYRUK_ESIGI = 5       # bundan az kullanılan değer "kuyruk"tur, adıyla sayılır
OLCEKSIZ_TABAN = 48    # ÖLÇÜLDÜ (2026-09-14): normalize'sız yazım sayısı
RITIM_TABAN = 13       # ÖLÇÜLDÜ: ölçek uygulandıktan sonra (64 idi)

DESENLER = [
    re.compile(r"cornerRadius:\s*normalize\((\d+(?:\.\d+)?)\)"),
    re.compile(r"cornerRadius:\s*normalizeWidth\((\d+(?:\.\d+)?)\)"),
    re.compile(r"cornerRadius:\s*normalizeHeight\((\d+(?:\.\d+)?)\)"),
    re.compile(r"cornerRadius:\s*(\d+(?:\.\d+)?)\s*[,)]"),
]


def suz(metin: str) -> str:
    """Yorumları ayıkla — ÖNCE satır, SONRA blok.

    ⚠ SIRA ÖNEMLİ: bir `//` yorumunun içinde geçen `/*` (örneğin bir yol
    deseni: `karne/probe/*.png`) sahte blok açar ve dosyanın geri kalanını
    yutar. Bu tam olarak `olu_colorset_guard`da yaşandı (2026-09-13) ve
    2,88 MB kaynak siliniyordu.
    """
    metin = re.sub(r"^[^\S\n]*//.*$", "", metin, flags=re.M)
    return re.sub(r"/\*.*?\*/", "", metin, flags=re.S)


def say(kokler: list[Path]) -> tuple[Counter, dict, int, int]:
    deger: Counter = Counter()
    dosya: dict[str, set] = defaultdict(set)
    toplam = olceksiz = 0
    for kk in kokler:
        for p in sorted(kk.rglob("*.swift")) if kk.is_dir() else [kk]:
            try:
                t = suz(p.read_text(encoding="utf-8"))
            except (OSError, UnicodeDecodeError):
                continue
            ad = str(p.relative_to(KOK))
            for i, d in enumerate(DESENLER):
                for g in d.findall(t):
                    v = float(g)
                    deger[v] += 1
                    dosya[ad].add(v)
                    toplam += 1
                    if i == 3:
                        olceksiz += 1
    return deger, dosya, toplam, olceksiz


RITIM_DESEN = [
    re.compile(r"\.padding\(\s*normalize(?:Width|Height)?\((\d+(?:\.\d+)?)\)"),
    re.compile(r"\.padding\(\.\w+,\s*normalize(?:Width|Height)?\((\d+(?:\.\d+)?)\)"),
    re.compile(r"spacing:\s*normalize(?:Width|Height)?\((\d+(?:\.\d+)?)\)"),
    re.compile(r"\.padding\(\s*(\d+(?:\.\d+)?)\s*\)"),
    re.compile(r"\.padding\(\.\w+,\s*(\d+(?:\.\d+)?)\s*\)"),
    re.compile(r"spacing:\s*(\d+(?:\.\d+)?)\s*[,)]"),
]


def ritim_say() -> Counter:
    """Boşluk alfabesi — `padding` + `spacing`."""
    d: Counter = Counter()
    for p in sorted(KAYNAK.rglob("*.swift")):
        try:
            t = suz(p.read_text(encoding="utf-8"))
        except (OSError, UnicodeDecodeError):
            continue
        for desen in RITIM_DESEN:
            for g in desen.findall(t):
                d[float(g)] += 1
    return d


def main() -> int:
    rapor = "--rapor" in sys.argv

    # ── V2 — kanonik reçete duruyor mu ───────────────────────────────────
    if not KANON_DOSYASI.exists() or "func cardStyle(" not in KANON_DOSYASI.read_text(encoding="utf-8"):
        print("🔴 VAKUM V2 — kanonik `cardStyle` reçetesi bulunamadı. "
              "Bu nöbetin dayanağı çürümüş.")
        return 1

    deger, dosya, toplam, olceksiz = say([KAYNAK])

    # ── V1 ───────────────────────────────────────────────────────────────
    if toplam == 0:
        print("🔴 VAKUM V1 — hiç `cornerRadius` bulunamadı; ÖLÇÜM YAPILMADI. "
              "'Sürüklenme yok' ile 'hiç bakamadım' aynı şekle sahip olamaz.")
        return 1

    # ── V3 — çıpa görülüyor mu ───────────────────────────────────────────
    if not CIPA.exists():
        print(f"🔴 VAKUM V3 — çıpa dosyası yok: {CIPA}")
        return 1
    c_deger, _, c_toplam, _ = say([CIPA])
    if c_toplam == 0:
        print("🔴 VAKUM V3 — ÇIPADAKİ YARIÇAP GÖRÜLMEDİ. Tarama kör.")
        return 1

    taban = 0
    if TABAN_DOSYASI.exists():
        taban = int(TABAN_DOSYASI.read_text(encoding="utf-8").strip() or 0)

    kuyruk = {v: n for v, n in deger.items() if n < KUYRUK_ESIGI}
    cardstyle = sum(
        p.read_text(encoding="utf-8", errors="replace").count(".cardStyle(")
        for p in KAYNAK.rglob("*.swift")
    )

    print(f"ⓘ KAP DİLİ: {toplam} `cornerRadius` · **{len(deger)} AYRI DEĞER** "
          f"(taban {taban})")
    print(f"   kanonik `cardStyle` çağrısı: {cardstyle}  ·  elle çizilen: {toplam}")
    print(f"   ölçeklenmemiş (normalize'sız): {olceksiz} (taban {OLCEKSIZ_TABAN})")
    print(f"   çıpa görüldü: {sorted(c_deger)} ✓")
    ritim = ritim_say()
    print(f"   RİTİM: {sum(ritim.values())} boşluk · **{len(ritim)} AYRI DEĞER** "
          f"(taban {RITIM_TABAN})")
    print("   ⚠ BU NÖBET YARIÇAPI SAYAR — dolgu ve zemin ÖLÇÜLMEZ. Kap dilinin")
    print("     üç ayağı var, bu araç birini tutuyor. Ve bir yarıçapın DOĞRU")
    print("     olduğunu söylemez; yalnız ALFABENİN kaç harfi olduğunu sayar.")

    if rapor:
        print("\n   ── değer dağılımı ──")
        for v, n in deger.most_common():
            isaret = "  kuyruk" if n < KUYRUK_ESIGI else ""
            print(f"   {v:6.1f} → {n:4d}{isaret}")
        cok = sorted(((len(s), f) for f, s in dosya.items()), reverse=True)[:10]
        print("\n   ── en çok yarıçap karıştıran dosyalar ──")
        print("      (⚠ bu bir İHLAL listesi DEĞİL: büyük kap büyük yarıçap")
        print("        alır; sayfa kenarı 40 · kart 16 · hap 10 · rozet 6 bir")
        print("        HİYERARŞİ olabilir. Okunmak için var, saymak için değil.)")
        for n, f in cok:
            print(f"   {n:2d} değer · {f}")
    elif kuyruk:
        print(f"   ── kuyruk ({len(kuyruk)} değer, her biri <{KUYRUK_ESIGI} kullanım) ──")
        print("      " + " · ".join(f"{v:g}({n})" for v, n in sorted(kuyruk.items())))

    kirmizi = False
    if len(deger) > taban:
        print(f"🔴 K1 MANDAL KIRILDI: {len(deger)} ayrı değer > taban {taban}")
        kirmizi = True
    elif len(deger) < taban:
        print(f"🟢 K1 MANDAL SIKILABİLİR: {len(deger)} < taban {taban}")
    if len(ritim) > RITIM_TABAN:
        print(f"🔴 K4 RİTİM ALFABESİ BÜYÜDÜ: {len(ritim)} > {RITIM_TABAN}")
        kirmizi = True
    elif len(ritim) < RITIM_TABAN:
        print(f"🟢 K4 MANDAL SIKILABİLİR: {len(ritim)} < {RITIM_TABAN}")
    if olceksiz > OLCEKSIZ_TABAN:
        print(f"🔴 K3 ÖLÇEKLENMEMİŞ YARIÇAP ARTTI: {olceksiz} > {OLCEKSIZ_TABAN}")
        kirmizi = True
    return 1 if kirmizi else 0


sys.exit(main())
