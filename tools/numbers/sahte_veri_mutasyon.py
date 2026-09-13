#!/usr/bin/env python3
"""
SAHTE VERİ MAKETİ — mutasyon karnesi (A6, 2026-09-15).

Her mutasyon ya BİR KUSUR enjekte eder (nöbet KIRMIZI yanmalı) ya da
MASUM bir değişiklik yapar (nöbet YEŞİL kalmalı). Beklenen sonucu
vermeyen mutasyon, o YASANIN kanıtsız olduğunu söyler.

⚠ GÖZLENEMEYEN MUTASYON KANIT DEĞİLDİR. İlk koşumda `esik-kaldir`
  (`n < 3` → `n < 0`) yeşil kaldı; sebep nöbetin körlüğü değil, ağaçta
  eşiğin ALTINDA hiç örnek OLMAMASIYDI. Düzeltme: mutasyon artık örneği
  KENDİ ENJEKTE EDER, sonra eşiği kaldırır. Aynı ders `derlenmeyen
  mutasyon kanıt değildir` yasasının ikinci yüzüdür.

⚠ Bu dosya `sys.exit(main())` DESENİNİ KULLANMAZ — `nobetler.sh`
  nöbetleri o çıpayla bulur; koşucu nöbet değildir.
"""
from __future__ import annotations

import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/sahte_veri_guard.py"
# ⚠ VAKUM ÇIPASI 2026-09-15'te TAŞINDI: eskiden `CryptoHighwayHome`in
#   gerçek maketiydi, o kusur kapandı ve nöbet doğru davranıp "çıpa düştü"
#   dedi. Çıpa artık uygulama ağacının DIŞINDA, bilerek kusurlu bir fikstür.
EV = KOK / "tools/numbers/fikstur/SahteVeriFiksturu.swift.ornek"
CANLI = KOK / "CryptoHighway/View/Main/Market/Market.swift"
CAPA = "struct Market: View {"


def kos() -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return r.returncode, r.stdout + r.stderr


# ═══ A · NÖBETİN KENDİ YASALARI ═════════════════════════════════════════
YASALAR = [
    ("kalip-daralt",
     r'\s*[^)]*\)\s*\{\s*(\w+)?")', r'\s*\)\s*\{\s*(\w+)?")',
     "KIRMIZI", "vakum bilinen kusuru GERÇEK dosyada arar"),

    ("piyasa-genislet",
     r'r"\$\s*\d"', r'r"USDT\b|\$\s*\d"',
     "KIRMIZI", "vakum masum sembol listesini sahte saymaz"),

    ("iskelet-say",
     'if "Text(" not in govde:', 'if False:',
     "KIRMIZI", "iskelet ızgarası sahte veri değildir"),

    ("indeks-ters",
     "if not kullanim:", "if kullanim:",
     "KIRMIZI", "indeksi KULLANAN ForEach gerçek listedir"),

    ("mandal-gevset",
     "TABAN = 0", "TABAN = 99",
     "YESIL", "KONTROL: mandal gevşetmek sayıyı gizler — nöbet susar"),
]


# ═══ B · AĞACA ENJEKTE EDİLEN KUSURLAR ══════════════════════════════════
def _enjekte(govde: str) -> tuple[int, str]:
    ham = CANLI.read_text(encoding="utf-8")
    if CAPA not in ham:
        raise RuntimeError("çıpa yok: " + CAPA)
    CANLI.write_text(ham.replace(CAPA, CAPA + govde, 1), encoding="utf-8")
    try:
        return kos()
    finally:
        CANLI.write_text(ham, encoding="utf-8")


MAKET = """
    private var mutasyonMaketi: some View {
        ForEach(0..<9, id: \\.self) { _ in Text("$1,024.50") }
    }
"""
GERCEK_LISTE = """
    private var mutasyonGercekListe: some View {
        ForEach(0..<9, id: \\.self) { i in Text("satır \\(i)") }
    }
"""
IKI_SATIR = """
    private var mutasyonIkiSatir: some View {
        ForEach(0..<2, id: \\.self) { _ in Text("$1,024.50") }
    }
"""
# ⚠ ESKİ `dirilis-bedeli` MUTASYONU KALDIRILDI, sebebi ölçüldü:
#   `CryptoHighwayHome()`u canlı bir ekrana koyup "ölü ekran dirilirse
#   mandal korumaz" diye sınıyordu. O ekranın MAKETİ ARTIK YOK (2026-09-15,
#   gerçek çiftlere bağlandı), yani mutasyon kırmızı üretemez —
#   GÖZLENEMEZ hâle geldi. Gözlenemeyen mutasyon kanıt değildir (21.131);
#   sildim, yerine aynı yasayı GÖZLENEBİLİR sınayan `canli-maket` ve
#   `canli-dizi` duruyor: ikisi de ulaşılabilir yüzeye maket enjekte eder
#   ve "CANLI SAHTE VERİ" beklemesiyle ölçülür.
DIZI = """
    private let mutasyonDizi = ["$1,024.50", "$2,048.10", "$4,096.25"]
"""


def canli_maket():
    kod, c = _enjekte(MAKET)
    return kod != 0 and "CANLI SAHTE VERİ" in c


def gercek_liste():
    kod, _ = _enjekte(GERCEK_LISTE)
    return kod == 0


def iki_satir():
    kod, _ = _enjekte(IKI_SATIR)
    return kod == 0


def canli_dizi():
    kod, c = _enjekte(DIZI)
    return kod != 0 and "CANLI SAHTE VERİ" in c


def esik_gozlenebilir():
    """Eşiği kaldır AMA önce eşiğin altında bir örnek koy — yoksa görünmez."""
    ham = NOBET.read_text(encoding="utf-8")
    if "if n < 3:" not in ham:
        return False
    NOBET.write_text(ham.replace("if n < 3:", "if n < 0:", 1), encoding="utf-8")
    try:
        kod, c = _enjekte(IKI_SATIR)
        return kod != 0
    finally:
        NOBET.write_text(ham, encoding="utf-8")


def capa_kaybi():
    """Fikstür giderse → vakum ÇIPA KAYBINI SÖYLEMELİ; sınav KOŞAMAZ."""
    yedek = EV.with_suffix(".mutasyon-yedek")
    EV.rename(yedek)
    try:
        _, c = kos()
        return "VAKUM ÇIPASI DÜŞTÜ" in c
    finally:
        yedek.rename(EV)


AGAC_MUTASYONLARI = [
    ("canli-maket", canli_maket, "KIRMIZI", "ulaşılabilir yüzeyde maket her zaman ihlal"),
    ("canli-dizi", canli_dizi, "KIRMIZI", "canlı ekranda değer taklidi dizisi"),
    ("esik-gozlenebilir", esik_gozlenebilir, "KIRMIZI", "eşik kalkınca 2 satır da maket sayılır"),
    ("capa-kaybi", capa_kaybi, "KIRMIZI", "vakum çıpası düşünce SUSMAZ, söyler"),
    ("k:gercek-liste", gercek_liste, "YESIL", "KONTROL: indeksi kullanan liste maket değil"),
    ("k:iki-satir", iki_satir, "YESIL", "KONTROL: 2 satır liste taklidi değildir"),
]


def main() -> int:
    kod0, _ = kos()
    print("═══ SAHTE VERİ MAKETİ — MUTASYON KARNESİ ═══")
    print()
    print(f"M0 (dokunulmamış ağaç) : {'🟢 yeşil' if kod0 == 0 else '🔴 KIRMIZI'}")
    if kod0 != 0:
        print("   M0 yeşil değil — mutasyon kanıtı anlamsız.")
        return 1
    print()

    tuttu = toplam = 0

    for ad, eski, yeni, beklenen, yasa in YASALAR:
        toplam += 1
        ham = NOBET.read_text(encoding="utf-8")
        if eski not in ham:
            print(f"  ✕ {ad:18} ÇIPA YOK — uygulanamadı")
            continue
        NOBET.write_text(ham.replace(eski, yeni, 1), encoding="utf-8")
        try:
            kod, _ = kos()
        finally:
            NOBET.write_text(ham, encoding="utf-8")
        oldu = (kod != 0) if beklenen == "KIRMIZI" else (kod == 0)
        tuttu += oldu
        print(f"  {'✓' if oldu else '✕'} {ad:18} {beklenen:8} → "
              f"{'tuttu' if oldu else 'KAÇTI':6} ({yasa})")

    for ad, fn, beklenen, yasa in AGAC_MUTASYONLARI:
        toplam += 1
        try:
            oldu = fn()
        except Exception as e:                      # noqa: BLE001
            oldu = False
            yasa = f"HATA: {e}"
        tuttu += oldu
        print(f"  {'✓' if oldu else '✕'} {ad:18} {beklenen:8} → "
              f"{'tuttu' if oldu else 'KAÇTI':6} ({yasa})")

    print()
    print(f"SONUÇ: {tuttu}/{toplam}")
    kod1, _ = kos()
    print(f"Geri alma doğrulaması  : {'🟢 ağaç eski hâlinde' if kod1 == 0 else '🔴 AĞAÇ BOZUK'}")
    return 0 if (tuttu == toplam and kod1 == 0) else 1


_kod = main()
sys.exit(_kod)
