#!/usr/bin/env python3
"""sk_fiyat_farki_x156_guard — fiyat FARKI rolü referansın hanesiyle (X156, 2026-11-13).

Kusur: P04 «İLK DEĞMEYE UZAKLIK» 900 dolarlık farkı fiyat gibi kendi büyüklüğünün hanesiyle yazıyordu
(`fiyatBasamagi(900)` = 3) → TR `$900,000` / EN `$900.000`, okuyan 900 bin sanıyordu. Kural: fark / uzaklık /
aralık genişliği / ATR / değişim, REFERANS fiyatın hanesiyle (`SKSayi.fark(_:referans:dil:)`; iOS P03 ve web W-4).

Yasalar:
  K1 rol (b) çağrı yerleri tek yardımcıda: listedeki her yer `SKSayi.fark(<fark>, referans: <referans>` taşır.
  K2 çıplak fark yok: `SKSanalDolar.fiyat(` · `SKSayi.fiyat(` · `SKSayi.fiyatSayisi(` · `SKPiyasaBicim.fiyat(` ·
     `SKPiyasaBicim.dolarFiyat(` · `SKP12Bicim.fiyat(` çağrısının (hane: almayan) ilk argümanı fark kokuyorsa
     (çıkarma, abs, magnitude, atr/olcu/aralik/uzak/fark/change/delta/mesafe/genis) kırmızı. Yorumlar ayıklanır.
  K3 yardımcının gövdesi: hane referanstan (`fiyatBasamagi($0)`), sıfır/sonsuz referans elenir, yedek iki hane.
  D1 swiftc ile derlenen gerçek `SKSayi` + `SKSanalDolar` üstünde probe tablosu (EN + TR).
  V1 kapsama: ≥ 300 Swift dosyası · ≥ 100 fiyat çağrısı tarandı · K1 listesi tam.

Bilerek dışarıda (raporda): P07 başa baş (pilot `fp` tablosu, dört hane — binlik karışıklığı doğurmaz; referansa
bağlamak ATOM'da `$0.0037825`i `$0.004`e düşürür) · sabit haneli farklar (P17 `hane: 0`, P08/P09/P18 ATR `hane: 2`,
Rejim/KabulRet ATR `hane: 0` — pilotun basamağı) · `SKKarne` sunucunun `ondalik`ı. Bunlar `hane:` aldığı için K2 dışı.
⚠ ÖLÇÜLEMEDİ ≠ TEMİZ: dosya yoksa ya da swiftc çalışmazsa çıkış 2. Mutasyon: `sk_fiyat_farki_x156_mutasyon.py`.
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

BURASI = Path(__file__).resolve().parent
KOK = BURASI.parents[1]
KAYNAK = KOK / "CryptoHighway"
PROBE = BURASI / "sk_fiyat_farki_x156_probe.swift"
SAYI = [KAYNAK / y for y in ("SK/Cekirdek/SKSayi.swift", "SK/Cekirdek/SKSanalDolar.swift",
                             "Extensions&Enums/SymbolFormatting.swift", "Utils/BuyukHarf.swift")]
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")
SK = "CryptoHighway/SK/"

# K1 — rol (b): fark ↔ referans (dosya, zorunlu dize, ne).
ROL_B = [
    (SK + "Train/Kalip/SKKalipBolge.swift", "SKSayi.fark(u.fiyat, referans: z.y0, dil: dil)", "P04 uzaklık satırı"),
    (SK + "Train/Kalip/SKKalipBolge.swift", "SKSayi.fark($0.fiyat, referans: z.y0, dil: dil)", "P04 odak kartı uzaklık"),
    (SK + "Terminal/SKPozisyonPaneli.swift", "SKSayi.fark(abs(m.fiyat - pozisyon.liqPrice), referans: m.fiyat,", "Terminal likidasyona uzaklık"),
    (SK + "Train/SKP16Parcalari.swift", "SKSayi.fark($0.aralikBirim, referans: $0.fiyat, dil: dil)", "P16 aralık birimi"),
    (SK + "Train/Kalip/SKKalipTpSlTur.swift", 'SKSayi.fark(olcu, referans: i["flagP"].sayi, dil: dil)', "P02/P05 işaret ATR"),
    (SK + "Train/Kalip/SKKalipTpSlTur.swift", "SKSayi.fark(olcu, referans: t.dolumlar.first.flatMap", "P05 açık işlem ATR"),
    (SK + "Train/Kalip/SKKalipTpSlTur.swift", "SKSayi.fark(a.deger, referans: o.canli?.fiyat ?? o.plan?.giris, dil: dil)", "P01 önizleme ATR"),
    (SK + "Train/Kalip/SKKalipSinyal.swift", "SKSayi.fark(atrDegeri, referans: Self.kuralGirdileri", "P02 kural ATR"),
    (SK + "Train/SKKalipKarnesi.swift", "SKSayi.fark($0, referans: nil, dil: KB.dil)", "P01 karne ATR ort. (sunucu fiyat vermez → iki hane)"),
    (SK + "Train/SKP12Parcalari.swift", "SKSayi.fark($0.deger, referans: onizleme?.canli?.fiyat ?? p?.giris, dil: dil)", "P12 ATR"),
    ("CryptoHighway/NewComponents/Crypto/CoinValue.swift", "SKSayi.fark(change, referans: price,", "Classic fiyat değişimi"),
    (SK + "Train/SKP03Parcalari.swift", "hane: SKSanalDolar.fiyatBasamagi(referans), dil: dil))", "P03 fark (önceden doğru, sk_p03 M28)"),
]
CAGRI = re.compile(r"\b(SKSanalDolar\.fiyat|SKSayi\.fiyat|SKSayi\.fiyatSayisi|SKPiyasaBicim\.fiyat|SKPiyasaBicim\.dolarFiyat|SKP12Bicim\.fiyat)\(")
FARK = re.compile(r"(?i)(atr|olcu|aralik|uzak|fark|change|delta|mesafe|genis)|\s-\s|\babs\(|\.magnitude")
YARDIMCI = "public static func fark(_ f: Double, referans: Double?, dil: SKParaDili) -> String {"
YARDIMCI_GOVDE = ("referans.flatMap { $0.isFinite && $0 != 0 ? SKSanalDolar.fiyatBasamagi($0) : nil } ?? 2",
                  "return fiyat(f, dil: dil, hane: hane)")

# D1 — (fark, referans) → EN, TR. nil/0/nan referans → iki hane.
VEKTOR = [
    ("900|65000", "$900.00", "$900,00"),
    ("1500|65000", "$1,500.00", "$1.500,00"),
    ("0.5|101", "$0.50", "$0,50"),  # KARAR 154 (a): 1–1000 referansı 2 hane
    ("830|98250", "$830.00", "$830,00"),
    ("0.0004|0.23", "$0.00040", "$0,00040"),
    ("0.00002|0.004", "$0.00002000", "$0,00002000"),
    ("-12.5|65000", "-$12.50", "-$12,50"),
    ("900|nil", "$900.00", "$900,00"),
    ("900|0", "$900.00", "$900,00"),
    ("900|nan", "$900.00", "$900,00"),
    ("nan|65000", "—", "—"),
]


def yorumsuz(s: str) -> str:
    """`//` yorumlarını ayıklar (dize içindeki `://` korunur); satır sayısı aynı kalır."""
    return "\n".join(re.sub(r"(?<!:)//.*$", "", satir) for satir in s.split("\n"))


def ilk_arguman(metin: str, bas: int) -> tuple[str, str]:
    """`(`dan sonraki paren dengeli çağrı: (ilk argüman, tüm argümanlar)."""
    d, i, virgul = 1, bas, None
    while i < len(metin) and d:
        c = metin[i]
        if c in "([{":
            d += 1
        elif c in ")]}":
            d -= 1
        elif c == "," and d == 1 and virgul is None:
            virgul = i
        i += 1
    tum = metin[bas:i - 1]
    return (metin[bas:virgul] if virgul is not None else tum), tum


def main() -> int:
    kirmizi: list[str] = []
    if not KAYNAK.is_dir() or not PROBE.is_file() or not all(p.is_file() for p in SAYI):
        print("⚠ ÖLÇÜLEMEDİ: kaynak / probe / SKSayi dosyası yok")
        return 2
    # K1
    for yol, dize, ne in ROL_B:
        p = KOK / yol
        if not p.is_file() or dize not in yorumsuz(p.read_text(encoding="utf-8")):
            kirmizi.append(f"K1 {ne}: `{dize}` yok ({yol})")
    # K2 + V1
    dosyalar = sorted(KAYNAK.rglob("*.swift"))
    cagri_sayisi = 0
    for p in dosyalar:
        metin = yorumsuz(p.read_text(encoding="utf-8"))
        for m in CAGRI.finditer(metin):
            cagri_sayisi += 1
            ilk, tum = ilk_arguman(metin, m.end())
            if re.search(r"\bhane:", tum):
                continue
            if FARK.search(ilk):
                satir = metin.count("\n", 0, m.start()) + 1
                kirmizi.append(f"K2 çıplak fark {p.relative_to(KOK)}:{satir}: {m.group(1)}({ilk.strip()[:60]}…) → SKSayi.fark(…, referans:)")
    # K3
    sayi_metni = SAYI[0].read_text(encoding="utf-8")
    if YARDIMCI not in sayi_metni or not all(g in sayi_metni for g in YARDIMCI_GOVDE):
        kirmizi.append("K3 SKSayi.fark gövdesi: hane referanstan · 0/nan elenir · yedek 2 değil")
    # D1
    with tempfile.TemporaryDirectory() as t:
        cikti = Path(t) / "probe"
        env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
        try:
            d = subprocess.run(["xcrun", "swiftc", "-parse-as-library", *map(str, SAYI), str(PROBE), "-o", str(cikti)],
                               capture_output=True, text=True, env=env, timeout=600)
        except (OSError, subprocess.TimeoutExpired) as e:
            print(f"⚠ ÖLÇÜLEMEDİ: swiftc çalışmadı ({e})")
            return 2
        if d.returncode != 0:
            print("⚠ ÖLÇÜLEMEDİ: probe derlenmedi\n" + d.stderr[-1500:])
            return 2
        girdi = "\n".join(v[0] for v in VEKTOR) + "\n"
        r = subprocess.run([str(cikti)], input=girdi, capture_output=True, text=True, timeout=60)
        satirlar = r.stdout.strip("\n").split("\n")
        if r.returncode != 0 or len(satirlar) != len(VEKTOR):
            print(f"⚠ ÖLÇÜLEMEDİ: probe {len(satirlar)} satır verdi ({len(VEKTOR)} beklendi)")
            return 2
        for (g, en, tr), s in zip(VEKTOR, satirlar):
            if s != f"{en}\t{tr}":
                kirmizi.append(f"D1 fark({g}) beklenen `{en}` · `{tr}` · gerçek `{s}`")
    # V1
    if len(dosyalar) < 300 or cagri_sayisi < 100 or len(ROL_B) < 12:
        kirmizi.append(f"V1 kapsama düştü: {len(dosyalar)} dosya · {cagri_sayisi} çağrı · {len(ROL_B)} rol-b yeri")
    if kirmizi:
        print(f"🔴 sk_fiyat_farki_x156_guard: {len(kirmizi)} kırmızı")
        for k in kirmizi:
            print("  " + k)
        return 1
    print(f"✅ sk_fiyat_farki_x156_guard: {len(ROL_B)} rol-b yeri referansla (K1) · {cagri_sayisi} fiyat çağrısı / "
          f"{len(dosyalar)} dosya çıplak fark 0 (K2) · yardımcı gövdesi (K3) · {len(VEKTOR)} vektör EN+TR swiftc (D1)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
