#!/usr/bin/env python3
"""
TİPOGRAFİ MANDALI — "tek yazı dili" yasası ÖLÇÜLÜR hâle geliyor.
(2026-08-31, K60 · ONE LANGUAGE)

═══ KUSUR NEYDİ ═══════════════════════════════════════════════════════════════
Renk için mandal vardı (rdl_token_guard), hareket için vardı (rdl_benimseme),
glif için vardı, offscreen için vardı — YAZI AİLESİ için HİÇBİR kapı yoktu.
K60 denetiminde ölçüldü: `design: .rounded` (SF Rounded) diye ÜÇÜNCÜ bir aile
oyunda geziyordu ve hiçbir nöbet onu görmüyordu. Kanon iki katmandır:
  · Inter/DM Sans (`Font.swift` — metin katmanı)
  · SF Mono `.system(design: .monospaced)` (HUD katmanı — Font.swift başlığı
    bunu "RDL kimliğinin çekirdeği, dokunulmaz AYRI katman" ilan eder)
Üçüncü aile bu iki katmanın dışıdır ve tek dili bozar.

═══ İKİ MANDAL ════════════════════════════════════════════════════════════════
  ROUNDED   `design: .rounded` çağrıları. İKİ MEŞRU İSTİSNA dosyası var —
            SIMULATED uyum damgaları (Apple 3.1.5a; "metin ve görünürlüğü
            birebir korunur" dokunulmazı):
              NewComponents/Crypto/SimulatedChartWatermark.swift
              NewComponents/Crypto/CoinValue.swift
            İstisnalar AYRI sayılır ve kendi tabanlarına kilitlenir (oradaki
            sayı bile BÜYÜYEMEZ — yeni rounded, uyum damgası kılığında
            giremez). Geri kalan her yerde taban 0'dır ve 0 KALIR.
  CIPLAK    `.font(.system(size:` içinde `design:` HİÇ geçmeyen çağrılar
            (ör. `.system(size: 10, weight: .regular)`) — ne mono ne kanon
            ailesi: SF varsayılanına düşer, ÜÇÜNCÜ aile sessizce budur.
            Dosya bazlı tek yönlü mandal.
`design: .monospaced` (HUD kanonu), `.default` açık yazımı ve `Image(` satırı
üstündeki boyutlandırmalar bu aracın KONUSU DEĞİLDİR (ikon boyutu yazı dili
değildir; ham sayı yanıltır dersi).

═══ MANDAL KURALLARI (rdl_token_guard ile aynı ahlak) ═════════════════════════
  · Taban AYRI dosyada (tipografi_taban.txt) — gevşetme tek başına görünür.
  · Tek yön: ölçüm tabandan KÜÇÜKSE taban ölçüme İNDİRİLİR (araç kendisi
    yazar); elle yukarı çekilmiş taban kalıcı olamaz.
  · Ölçüm tabandan BÜYÜKSE kırmızı, çıkış 1.
  · Yorumlar sökülerek sayılır (bir yorum kodu taklit edebilir).
  · Sıfır isabet İYİ HABER DEĞİLDİR: tarama kökü yanlışsa çıkış 2.
"""

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
IOS = KOK / "CryptoHighway"
TABAN = Path(__file__).with_name("tipografi_taban.txt")

ROUNDED_ISTISNA = {
    "CryptoHighway/NewComponents/Crypto/SimulatedChartWatermark.swift",
    "CryptoHighway/NewComponents/Crypto/CoinValue.swift",
}

YORUM_SATIR = re.compile(r"//.*$", re.M)
YORUM_BLOK = re.compile(r"/\*.*?\*/", re.S)


def kodu_ayikla(metin: str) -> str:
    return YORUM_SATIR.sub("", YORUM_BLOK.sub("", metin))


def tara():
    rounded: dict[str, int] = {}
    ciplak: dict[str, int] = {}
    dosya_sayisi = 0
    for p in sorted(IOS.rglob("*.swift")):
        rel = str(p.relative_to(KOK))
        dosya_sayisi += 1
        kod = kodu_ayikla(p.read_text(errors="ignore"))
        r = len(re.findall(r"design:\s*\.rounded", kod))
        if r:
            rounded[rel] = r
        # .system(size: ... ) çağrısında design: hiç yoksa = ÇIPLAK.
        # Çok satırlı çağrılar için parantez dengesiyle argüman gövdesi alınır.
        for m in re.finditer(r"\.system\(\s*size:", kod):
            i = m.end()
            derinlik = 1
            j = i
            while j < len(kod) and derinlik:
                if kod[j] == "(":
                    derinlik += 1
                elif kod[j] == ")":
                    derinlik -= 1
                j += 1
            govde = kod[m.start():j]
            if "design:" not in govde:
                ciplak[rel] = ciplak.get(rel, 0) + 1
    return rounded, ciplak, dosya_sayisi


def taban_oku():
    if not TABAN.exists():
        return None
    r: dict[str, int] = {}
    c: dict[str, int] = {}
    bolum = None
    for satir in TABAN.read_text().splitlines():
        satir = satir.strip()
        if not satir or satir.startswith("#"):
            continue
        if satir == "[ROUNDED]":
            bolum = r
            continue
        if satir == "[CIPLAK]":
            bolum = c
            continue
        if bolum is None:
            continue
        yol, _, n = satir.rpartition(" ")
        bolum[yol] = int(n)
    return r, c


def taban_yaz(rounded, ciplak):
    satirlar = ["# tipografi_guard tabanı — ARAÇ YAZAR, elle oynanmaz.",
                "# Tek yön: yalnız düşer. Gevşetme bu dosyada TEK BAŞINA görünür.",
                "[ROUNDED]"]
    satirlar += [f"{k} {v}" for k, v in sorted(rounded.items())]
    satirlar.append("[CIPLAK]")
    satirlar += [f"{k} {v}" for k, v in sorted(ciplak.items())]
    TABAN.write_text("\n".join(satirlar) + "\n")


def main() -> int:
    if not IOS.is_dir():
        print("🔴 ÖLÇÜLEMEDİ: CryptoHighway kökü yok — yol yanlış.")
        return 2
    rounded, ciplak, dosya_sayisi = tara()
    if dosya_sayisi < 100:
        print(f"🔴 ÖLÇÜLEMEDİ: yalnız {dosya_sayisi} .swift görüldü — kök şüpheli.")
        return 2

    # Rounded: istisna dışı HER kullanım ihlaldir (taban 0).
    ihlaller = []
    istisna_rounded = {k: v for k, v in rounded.items() if k in ROUNDED_ISTISNA}
    yasak_rounded = {k: v for k, v in rounded.items() if k not in ROUNDED_ISTISNA}
    for k, v in sorted(yasak_rounded.items()):
        ihlaller.append(
            f"ÜÇÜNCÜ AİLE: `design: .rounded` × {v} → {k}\n"
            "       Yazı iki katman konuşur: Inter/DM Sans (metin) ve SF Mono"
            " (HUD).\n       Rounded ikisine de ait değil — kanona çevrilir,"
            " istisna listesine EKLENMEZ."
        )

    onceki = taban_oku()
    if onceki is None:
        taban_yaz(istisna_rounded, ciplak)
        print("ⓘ İLK KOŞU: taban yazıldı "
              f"(istisna-rounded {sum(istisna_rounded.values())} · "
              f"çıplak {sum(ciplak.values())}).")
        if ihlaller:
            print(f"🔴 TİPOGRAFİ KIRIK: {len(ihlaller)}\n")
            for i in ihlaller:
                print(f"   ✕ {i}")
            return 1
        print("✅ TİPOGRAFİ MANDALI KURULDU")
        return 0

    taban_r, taban_c = onceki
    dusen = False

    def mandalla(ad, olcum, taban):
        nonlocal dusen
        for k, v in sorted(olcum.items()):
            t = taban.get(k, 0)
            if v > t:
                ihlaller.append(
                    f"{ad} ARTTI: {k} → {v} > taban {t}\n"
                    "       Yeni yüzey kanon dışına yazı yazdı. Metin `.inter`,"
                    " rakam/HUD `.system(design: .monospaced)`."
                )
            elif v < t:
                taban[k] = v
                dusen = True
        for k in list(taban):
            if k not in olcum and taban[k] != 0:
                taban[k] = 0
                dusen = True

    mandalla("ÇIPLAK .system(size:)", ciplak, taban_c)
    mandalla("UYUM-DAMGASI ROUNDED", istisna_rounded, taban_r)

    if dusen and not ihlaller:
        taban_yaz(
            {k: v for k, v in taban_r.items() if v},
            {k: v for k, v in taban_c.items() if v})
        print("ⓘ taban ölçüme İNDİRİLDİ (tek yön).")

    if ihlaller:
        print(f"🔴 TİPOGRAFİ KIRIK: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print("✅ TİPOGRAFİ TEK DİL: "
          f"rounded yalnız uyum damgalarında ({sum(istisna_rounded.values())}) · "
          f"çıplak {sum(ciplak.values())} (mandallı, {len(ciplak)} dosya) · "
          f"{dosya_sayisi} dosya tarandı")
    return 0


if __name__ == "__main__":
    sys.exit(main())
