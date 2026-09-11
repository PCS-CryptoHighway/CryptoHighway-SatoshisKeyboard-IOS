#!/usr/bin/env python3
"""
HITCH ÖLÇÜM NÖBETİ — teknik kabul kriterinin OKUNABİLİR kaldığını korur.

═══ NEDEN VAR ═══════════════════════════════════════════════════════════════
Teknik sınıfın kabul kriteri İKİ yarılıdır: min fps >= 110 VE hitch <= 5 ms/s.
Bu nöbet doğmadan önce ikisi de ÖLÇÜLEMİYORDU ve bunu kimse göremiyordu:

  · Kullanıcıya AÇIK olan alet (Components/Settings/FPSCounterHUD.swift) yalnız
    ANLIK fps basıyordu. `grep -c hitch` -> 0, `minFps` yok. Yani HUD açıktı,
    yeşil bir sayı gösteriyordu ve kriterin HİÇBİR yarısını okumuyordu —
    aracın başarısızlığı başarısıyla aynı şekle sahipti.
  · Hitch'i olan ikinci alet (Components/Common/FpsCounterOverlay.swift) ise
    ÇİFTE KİLİTLİYDİ: bayrağı derleme-zamanı `false`du, VE açıldığında
    MainTabView'ın kök overlay zincirine @StateObject + 2Hz @Published olarak
    monte oluyordu. Yani onu açmak ÖLÇTÜĞÜ ŞEYİ BOZUYORDU (build 212/214'te
    "Activity açılmıyor" olarak kayda geçen desen).

Düzeltme: hitch biriktirmesi ayrı-pencere HUD'a TAŞINDI, minFps eklendi, ikinci
yol kaldırıldı. Bu nöbet o düzeltmenin GERİ ÇÜRÜMESİNİ engeller — iki yönde:
geri gelen bir ikinci sayaç, ve sessizce boşalan bir hitch ölçümü.

═══ NEDEN DÜZ grep DEĞİL ════════════════════════════════════════════════════
Düz `grep FpsCounterOverlay` bu depoda YANLIŞ KIRMIZI verir: HUD'un başlığında
kaldırılan yolun ADI, neden kaldırıldığıyla birlikte KAYIT olarak duruyor.
Bir nöbetin, mühür yorumunun bir yüzey adını anmasını "kullanım" sayması bu
oturumda zaten bir kez yaşandı. Bu yüzden nöbet KOD ile YORUM'u ayırır.

Ayrım YÖNLÜ seçilmiştir: emin olunamayan her satır KOD sayılır. Yanlış kırmızı
gürültülüdür ve düzeltilir; yanlış yeşil ise nöbetin var olmamasıyla aynı şeydir.

Kullanım:  python3 tools/numbers/hitch_olcum_guard.py
Çıkış   :  ihlalde 1.
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SWIFT_ROOT = ROOT / "CryptoHighway"
HUD = SWIFT_ROOT / "Components" / "Settings" / "FPSCounterHUD.swift"

# Kaldırılan ikinci ölçüm yolunun sembolleri. Biri KOD olarak geri gelirse,
# kriterin ölçülebilirliği yeniden ikiye bölünmüş demektir.
SOKULEN_SEMBOLLER = ("FpsCounterOverlay", "FpsTracker", "FpsDebug")
SOKULEN_DOSYA_ADI = "FpsCounterOverlay.swift"

# Ölçümün gerçekten HESAPLANDIĞININ ve EKRANA BASILDIĞININ çapaları.
# "Hesaplanıp gösterilmeyen" bir sayı, ilk kusurun yeni kostümüdür.
DESEN_CAPALARI = (
    ("hitch birikimi", re.compile(r"hitchAccumMs\s*\+=")),
    ("hitch yayını", re.compile(r"@Published\s+var\s+hitchMsPerSec")),
    ("taban yayını", re.compile(r"@Published\s+var\s+minFps")),
    ("hitch ekranda", re.compile(r"Text\(.*hitchMsPerSec")),
    ("taban ekranda", re.compile(r"Text\(.*(minFps|displayMinFps)")),
)

# Bu ikisi "bildirilmiş mi" değil, "SIFIRDAN BAŞKA bir şey hesaplanmış mı"
# sorusudur; deseni değil, atamanın SAĞ TARAFINI okur (bkz. anlamli_atama).
ATAMA_CAPALARI = (("hitch hesabı", "hitchMsPerSec"), ("taban hesabı", "minFps"))

# Bileşik/karşılaştırma operatörlerini DIŞLAYAN gerçek atama işareti:
# `==`, `+=`, `<=` ... hiçbiri atama değildir.
ATAMA = re.compile(r"(?<![=!<>+\-*/%&|^])=(?!=)")

# Depo ölçeği — dosya listesi bunun altına düşerse tarama boşluğa bakıyordur.
# `all([])` True'dur: boş liste üzerinde "ihlal yok" demek YALANDIR.
ASGARI_SWIFT = 300


def kod_kismi(satir: str) -> str:
    """Satırın KOD kısmını döndürür; yorum kısmı atılır.

    Yorum işaretiyle BAŞLAYAN satır bütünüyle yorumdur (mühür/kayıt satırları
    böyledir). Diğer satırlarda ilk `//`den sonrası atılır. Blok yorumun ortası
    genelde `*` ile başlar; başlamıyorsa KOD sayılır — bilerek, kırmızı yönünde.
    """
    s = satir.lstrip()
    if s.startswith("//") or s.startswith("/*") or s.startswith("*"):
        return ""
    return satir.split("//", 1)[0]


def anlamli_atama(kod: str, sembol: str) -> bool:
    """`sembol`e SIFIRDAN BAŞKA bir şey atayan en az bir satır var mı?

    🔴 BU FONKSİYON BİR YEŞİL YALANIN ÜZERİNE DOĞDU. Nöbetin ilk sürümü
    "hesaplanıyor mu"yu `minFps\\s*=\\s*(?!0\\b)` desenine soruyordu. O desen
    `minFps = 0` SIFIRLAMASIYLA da eşleşiyor: `\\s*` geri izleyip boşluğu
    bırakınca ileri-bakış rakamı hiç görmüyor, boşluğu görüyor ve geçiyor.
    Sonuç: taban hesabı SİLİNDİĞİ hâlde nöbet YEŞİL kaldı — kusur dururken
    yeşil bir kapı, kapının olmamasıyla aynı şeydir. Mutasyon yakaladı.

    Bu yüzden sağ taraf artık desene değil, GÖZE bakılarak sınanır: atama
    işaretinin sağındaki ifade sıfırsa, o satır bir hesap değil bir sıfırlamadır.
    """
    for satir in kod.splitlines():
        for m in ATAMA.finditer(satir):
            sol = satir[: m.start()]
            # Atanan şey gerçekten BU sembol mü? (`var x = minFps` değil.)
            if not re.search(rf"\b{re.escape(sembol)}\s*$", sol):
                continue
            sag = satir[m.end() :].strip().rstrip("}").strip()
            if sag and sag not in ("0", "0.0", ".zero"):
                return True
    return False


def _ayirici_kendi_testi() -> list:
    """Ayırıcının KENDİSİ nöbetin kör noktasıdır: her zaman '' dönerse ikinci
    koşul bedavaya yeşile döner. O yüzden önce ayırıcı sınanır."""
    hatalar = []
    vakalar = [
        ("// FpsCounterOverlay() burada yaşardı", "FpsCounterOverlay", False),
        ("///  hitchAccumMs += 1 (örnek)", "hitchAccumMs", False),
        ("   * FpsDebug.on eski bayraktı", "FpsDebug", False),
        ("            if FpsDebug.on { FpsCounterOverlay() }", "FpsCounterOverlay", True),
        ("        hitchAccumMs += lateBy * 1000  // borç", "hitchAccumMs", True),
    ]
    for satir, sembol, beklenen in vakalar:
        if (sembol in kod_kismi(satir)) != beklenen:
            hatalar.append(f"ayırıcı kendi testinde düştü: {satir!r} (beklenen kod={beklenen})")

    # Atama okuyucusunun kendi testi — yeşil yalanın geri dönmesini engeller.
    atama_vakalari = [
        ("        minFps = 0", "minFps", False),
        ("        minFps = 0.0", "minFps", False),
        ("    @Published var minFps: Double = 0", "minFps", False),
        ("        if a && (minFps == 0 || fps < minFps) { minFps = fps }", "minFps", True),
        ("        hitchMsPerSec = hitchAccumMs / span", "hitchMsPerSec", True),
        ("        hitchMsPerSec = 0", "hitchMsPerSec", False),
        ("        hitchAccumMs += lateBy * 1000", "hitchAccumMs", False),
    ]
    for satir, sembol, beklenen in atama_vakalari:
        if anlamli_atama(satir, sembol) != beklenen:
            hatalar.append(
                f"atama okuyucusu kendi testinde düştü: {satir!r} "
                f"({sembol}, beklenen anlamlı={beklenen})"
            )
    return hatalar


def main() -> int:
    ihlaller = []

    ihlaller += _ayirici_kendi_testi()

    if not SWIFT_ROOT.is_dir():
        print(f"🔴 VAKUM: kaynak kökü yok — {SWIFT_ROOT}")
        return 1

    # build/ altında ~20.900 TÜRETİLMİŞ .swift kopyası var; sayımı kirletir.
    dosyalar = [p for p in SWIFT_ROOT.rglob("*.swift") if "/build/" not in str(p)]
    if len(dosyalar) < ASGARI_SWIFT:
        print(f"🔴 VAKUM: yalnız {len(dosyalar)} .swift tarandı (>= {ASGARI_SWIFT} bekleniyor).")
        print("   'İhlal yok' burada iyi haber DEĞİLDİR — tarama boşluğa bakıyor.")
        return 1

    # ── KOŞUL 1: sökülen dosya adı geri gelmemeli.
    # Boş bir dosya metin taramasına GÖRÜNMEZ; bu yüzden ad ayrıca aranır.
    for p in dosyalar:
        if p.name == SOKULEN_DOSYA_ADI:
            ihlaller.append(f"sökülen ikinci ölçüm yolu geri gelmiş: {p.relative_to(ROOT)}")

    # ── KOŞUL 2: sökülen semboller KOD olarak hiçbir yerde geçmemeli.
    for p in dosyalar:
        try:
            satirlar = p.read_text(encoding="utf-8").splitlines()
        except (UnicodeDecodeError, OSError) as e:
            ihlaller.append(f"okunamadı ({e}): {p.relative_to(ROOT)}")
            continue
        for i, satir in enumerate(satirlar, 1):
            kod = kod_kismi(satir)
            for sembol in SOKULEN_SEMBOLLER:
                if sembol in kod:
                    ihlaller.append(
                        f"{p.relative_to(ROOT)}:{i} — `{sembol}` KOD olarak geri gelmiş: {satir.strip()[:70]}"
                    )

    # ── KOŞUL 3: HUD kriterin iki yarısını HESAPLAMALI ve EKRANA BASMALI.
    if not HUD.is_file():
        print(f"🔴 VAKUM: ölçüm aleti yok — {HUD}")
        return 1
    hud_satirlar = HUD.read_text(encoding="utf-8").splitlines()
    hud_kod = "\n".join(kod_kismi(s) for s in hud_satirlar)
    if not hud_kod.strip():
        print("🔴 VAKUM: HUD'un kod kısmı boş çıktı — ayırıcı her şeyi yutmuş.")
        return 1
    for ad, desen in DESEN_CAPALARI:
        if not desen.search(hud_kod):
            ihlaller.append(
                f"{HUD.relative_to(ROOT)} — '{ad}' çapası KOD'da yok: kabul kriterinin "
                f"bir yarısı yeniden ölçülemez durumda ({desen.pattern})"
            )
    for ad, sembol in ATAMA_CAPALARI:
        if not anlamli_atama(hud_kod, sembol):
            ihlaller.append(
                f"{HUD.relative_to(ROOT)} — '{ad}' yok: `{sembol}` bildirilmiş ama "
                f"SIFIRDAN BAŞKA bir şey atanmıyor (yalnız sıfırlanıyorsa ölçüm yoktur)"
            )

    # ── KOŞUL 4: TAKILMA TANIMI (17.5, 2026-09-11 — prod cebiriyle)
    #
    # Önceki hâl HAM GECİKMEYİ sayıyordu ve canlı veri onun bağımsız bir
    # ölçü olmadığını gösterdi:  hitchMsPerSec ≈ (1 − fps / 120) × 1000
    #   · minFps 18  → beklenen 850 · ÖLÇÜLEN 852,1
    #   · minFps 105 → beklenen 125 · ÖLÇÜLEN  83,5
    # Yani alan `minFps`in yeniden yazılmış hâliydi: `preferred: 120`
    # istendiği için 120'nin altındaki HER kare — akıcı 60 Hz dahil — "geç"
    # sayılıyordu ve `hitch ≤ 5 ms/s` kapısı YAPISAL OLARAK geçilemezdi.
    #
    # Doğru tanım: kaçırılan teslim BİR KAREDEN uzun olmalı. Aşağıdaki iki
    # çapa o çıkarmayı çiviler; biri düşerse ölçüm sessizce eski hâline
    # döner ve altı efekt yeniden park eder.
    if "let kareSuresi = max(l.targetTimestamp - l.timestamp" not in hud_kod:
        ihlaller.append(
            f"{HUD.relative_to(ROOT)} — TAKILMA TANIMI: karenin kendi süresi ölçülmüyor "
            "(`kareSuresi`). Bu olmadan ölçüm bir takılma değil KADANS AÇIĞI sayar."
        )
    if "let lateBy = (l.timestamp - prevTarget) - kareSuresi" not in hud_kod:
        ihlaller.append(
            f"{HUD.relative_to(ROOT)} — TAKILMA TANIMI: gecikmeden bir kare ÇIKARILMIYOR. "
            "Ham gecikme (1 − fps/120)×1000'e eşittir; ölçüldü (852,1 ≈ 850). "
            "Böyle bir alan `minFps`i tekrar eder ve eşiği yapısal olarak kapatır."
        )

    if ihlaller:
        print(f"🔴 HITCH ÖLÇÜMÜ: {len(ihlaller)} ihlal")
        for i in ihlaller:
            print(f"  ✕ {i}")
        return 1

    print(
        f"✅ HITCH ÖLÇÜMÜ TEK YOLDA: {len(dosyalar)} .swift tarandı, ikinci sayaç yok; "
        f"HUD hitch+taban'ı hesaplıyor VE basıyor."
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
