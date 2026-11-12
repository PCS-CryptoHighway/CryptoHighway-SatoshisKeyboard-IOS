#!/usr/bin/env python3
"""UYUM OKUNURLUĞU NÖBETİ — bildirim OKUNMUYORSA bildirim değildir (21.237).

Apple 3.1.5(a) her simüle fiyat yüzeyinin "açıkça işaretli" olmasını ister.
2026-09-15'te ölçüldü ve üç taşıyıcının ÜÇÜ DE eşiğin altındaydı:

    filigran    1.23 : 1      rozet   2.53 : 1      dip uyarı   1.86 : 1
    (WCAG AA: normal metin 4.5 · İRİ metin 3.0)

İkisi düzeltildi. Bu nöbet o düzeltmenin GERİ KAYMASINI engeller — bir
opaklık değeri bir yorumda değil bir KAPIDA durmalıdır.

⚠ NEDEN PİKSEL DEĞİL KAYNAK ÖLÇÜLÜYOR: gerçek kontrast ancak KAREDE görünür
  ve kare bir simülatör ister; `nobetler.sh` her koşuda simülatör açamaz.
  Bu yüzden nöbet, kareden TÜRETİLMİŞ eşik değerlerini kaynakta çiviler.
  Kare ölçümü ayrı bir alettir: `tools/numbers/kare_kontrasti.py`.
  ⇒ Bu nöbetin yeşili "kontrast ölçüldü" demez; "ölçülmüş değerin ALTINA
    düşülmedi" der. İkisi farklı şeydir ve karıştırılmaz.

YASA U1 — ROZET  (`CoinValue`, 8pt "SIMULATED")   opaklık ≥ 0.58
    Kapsül dolgusu (%10 beyaz) zemini AÇIYOR, yani rozetin KENDİ KABI
    kontrastını düşürüyor. 0.58 → kapsül üstünde ~5.15:1.

YASA U2 — DİP UYARI (`TradingDisclaimerFooter`)   opaklık ≥ 0.46
    "İşlemler gerçek değildir" diyen hukuki metin. 0.46 → 4.62:1.

YASA U3 — FİLİGRANIN KARARI KAYITLI KALIR
    Filigran (α=0.08 · 1.23:1) BİLEREK değiştirilmedi: 3.0 için α dört
    katına çıkmalı, o da ALTINDAKİ FİYAT GRAFİĞİNİ okunmaz yapardı.
    Bu karar dosyanın yanında yazılı ve filigran kayıtta bir TAŞIYICI
    DEĞİL bir DOKUDUR. Karar yazısı silinirse ya da α sessizce değişirse
    KIRMIZI: bir "bilerek" ancak gerekçesi duruyorsa bilerektir.

🔴 VAKUM KAPISI (U0) — konusu yoksa "temiz" demez: üç çapanın üçü de
   bulunamazsa `all([])` True döner ve nöbet körlüğünü "temiz" diye
   raporlar. Çapa sayısı ÖNCE doğrulanır.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2] / "CryptoHighway"
ROZET = KOK / "NewComponents/Crypto/CoinValue.swift"
DIP = KOK / "Components/Common/TradingDisclaimerFooter.swift"
FILIGRAN = KOK / "NewComponents/Crypto/SimulatedChartWatermark.swift"

ROZET_TABAN = 0.58
DIP_TABAN = 0.46
FILIGRAN_ALFA = 0.08
KARAR_IZI = "bir TAŞIYICI değil bir DOKU"


def opaklik(metin: str, desen: str):
    """`desen` satırındaki `opacity(x)` değeri — yorumlar AYIKLANIR."""
    kod = "\n".join(s for s in metin.split("\n")
                    if not s.strip().startswith(("//", "///", "*")))
    m = re.search(desen, kod)
    return float(m.group(1)) if m else None


def main() -> int:
    hata = 0
    capa = 0

    # ── U1 rozet ─────────────────────────────────────────────────────────
    if not ROZET.exists():
        print(f"🔴 U0 VAKUM: {ROZET.name} YOK.")
        return 1
    t = ROZET.read_text(encoding="utf-8")
    a = opaklik(t, r'Text\(AppLocale\.t\("sim\.badge"\)\)(?:.|\n)*?'
                   r'\.foregroundStyle\(\.colorTextDark\.opacity\((0?\.\d+)\)\)')
    # M1-E E2-2: rozet metni adsız α yerine ROL (`Color.rdlSoluk`, her temada
    # AA — E1-7 dip kuralının ikizi); SK'de rozet çifti `SKCanliRozeti`.
    if a is None and re.search(r'Text\(AppLocale\.t\("sim\.badge"\)\)(?:.|\n)*?'
                               r'\.foregroundStyle\(Color\.rdlSoluk\)', t):
        a = 1.0
    if a is None:
        print("🔴 U0 VAKUM: rozetin opaklık çapası BULUNAMADI — "
              "nöbet konusunu göremiyor, bu 'temiz' değil KÖRLÜK.")
        return 1
    capa += 1
    if a < ROZET_TABAN:
        print(f"🔴 U1 ROZET SÖNÜKLEŞTİ: {a} < {ROZET_TABAN}")
        print("   8pt 'SIMULATED' rozeti; kapsül dolgusu zemini açtığı için")
        print("   kendi kabı kontrastını düşürüyor. Apple 3.1.5(a).")
        hata = 1

    # ── U2 dip uyarı ─────────────────────────────────────────────────────
    if not DIP.exists():
        print(f"🔴 U0 VAKUM: {DIP.name} YOK.")
        return 1
    t2 = DIP.read_text(encoding="utf-8")
    # M1-B5: metin rolü `.colorTextDark`tan `Color.rdlMetin`e geçti (tema
    # katmanı; Pro'da DEĞER birebir aynı). Çapa İKİ biçimi de tanır, yoksa
    # nöbet doğru bir değişimde vakuma düşerdi — ve bu nöbet tam da onu
    # yakaladı: koştu, kırmızı yandı, çapanın koptuğunu SÖYLEDİ.
    b = opaklik(t2, r'\.foregroundStyle\((?:\.colorTextDark|Color\.rdlMetin)'
                    r'\.opacity\((0?\.\d+)\)\)')
    # M1-E E1-7: adsız α yerine ROL (`Color.rdlSoluk`, her temada AA — Pro
    # #94A3B8, Simple/Focus #6A6A6A = M0 `--muted`, X127-3). Rolün α'sı 1; çapa
    # rol biçimini de tanır, yoksa doğru bir değişimde vakuma düşerdi.
    if b is None and re.search(r'\.foregroundStyle\(Color\.rdlSoluk\)', t2):
        b = 1.0
    if b is None:
        print("🔴 U0 VAKUM: dip uyarının opaklık çapası BULUNAMADI.")
        return 1
    capa += 1
    if b < DIP_TABAN:
        print(f"🔴 U2 DİP UYARI SÖNÜKLEŞTİ: {b} < {DIP_TABAN}")
        print("   'İşlemler gerçek değildir' diyen HUKUKİ metin.")
        hata = 1

    # ── U3 filigranın kararı ─────────────────────────────────────────────
    if not FILIGRAN.exists():
        print(f"🔴 U0 VAKUM: {FILIGRAN.name} YOK.")
        return 1
    t3 = FILIGRAN.read_text(encoding="utf-8")
    # X95 T5: filigran metni `.colorTextDark`tan `Color.rdlMetin`e geçti (Pro'da aynı asset, değer birebir).
    c = opaklik(t3, r'\.foregroundStyle\((?:\.colorTextDark|Color\.rdlMetin)\.opacity\((0?\.\d+)\)\)')
    if c is None:
        print("🔴 U0 VAKUM: filigranın opaklık çapası BULUNAMADI.")
        return 1
    capa += 1
    karar_var = KARAR_IZI in t3
    if abs(c - FILIGRAN_ALFA) > 1e-9 and karar_var:
        print(f"🔴 U3 FİLİGRAN DEĞİŞTİ AMA KARAR YAZISI ESKİYİ ANLATIYOR: "
              f"α={c} (kayıt {FILIGRAN_ALFA})")
        print("   Değeri değiştirmek serbest — ama gerekçe METNİ de o turda")
        print("   güncellenir, yoksa yorum kodu YANLIŞ anlatır.")
        hata = 1
    if not karar_var:
        print("🔴 U3 FİLİGRANIN KARAR YAZISI SİLİNDİ.")
        print("   Filigran 1.23:1 ile BİLEREK bırakıldı; bir 'bilerek' ancak")
        print("   gerekçesi duruyorsa bilerektir. Yoksa geriye yalnız sönük")
        print("   bir yazı kalır ve kimse neden sönük olduğunu bilmez.")
        hata = 1

    # ── U0 vakum ─────────────────────────────────────────────────────────
    if capa < 3:
        print(f"🔴 U0 VAKUM: 3 çapadan {capa} tanesi bulundu.")
        return 1

    if not hata:
        print(f"✅ UYUM OKUNURLUĞU TEMİZ  (rozet {a} ≥ {ROZET_TABAN} · "
              f"dip {b} ≥ {DIP_TABAN} · filigran α={c} kararıyla birlikte)")
    return hata


if __name__ == "__main__":
    sys.exit(main())
