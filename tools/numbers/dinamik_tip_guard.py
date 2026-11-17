#!/usr/bin/env python3
"""
DİNAMİK TİP MANDALI — sabit punto borcu DONAR, sonra erir (anayasa 'Dynamic Type' kuralı, 2026-09-10)

═══ ÖLÇÜLEN DURUM ═══════════════════════════════════════════════════════════
Anayasa 'Dynamic Type' kuralı (R12): "Dynamic Type desteklenmeli" (R12 erişilebilirlik).
Ölçüm (2026-09-10, 632 Swift dosyası): `.font(.system(size:` 1148 +
`.font(.inter(` 1337 = 2485 «SABİT» punto sitesi; `dynamicTypeSize` /
`@ScaledMetric` / semantik `.font(.body)` 5. Yani oyuncunun iOS "Daha Büyük
Metin" ayarı bu uygulamada NEREDEYSE HİÇ karşılık bulmuyor (`normalize()`
ekran boyutuna ölçekler, erişilebilirlik ayarına değil).
⚠ DÜZELTME (Onay 294 · 1.j, 2026-11-17): `.font(.inter(` sabit punto DEĞİL — `.inter(` =
`Font.custom(_:size:)` ve Apple belgesine göre GÖVDE stiliyle büyür (X403 karesi: AX3'te büyüdü).
Borç, rolün kendi stiline (`relativeTo`) bağlı olmamasıdır; sayım, kalıp ve taban (1980) aynen
anlamlı ve değişmez. Uygulamanın üst sınırı AX1 (`SKMetinSozlesmesi.enBuyukMetinBoyu`).

Bu tek turda kapanmaz (2485 site). Bu deponun büyük borç deseni (strings_doctor
C4/C8/C20): sayı DONAR — kapı yalnız sayı ARTARSA kırılır; düşürmek serbest ve
teşvik edilir; taban dosyası yalnız düşer.

═══ YASALAR ═════════════════════════════════════════════════════════════════
  Y1  Sabit punto sitesi sayısı (iki kalıp) `dinamik_tip_taban.txt`'yi AŞAMAZ.
  Y2  Sayı DÜŞTÜYSE taban otomatik kilitlenir (yalnız düşer; not düşülür).
  Y3  VAKUM: tarama < 300 dosya ya da sayı < 100 → ölçüm yok (kalıp çürümüş).
Yorumlar sökülerek sayılır ([[feedback_yorum_kodu_taklit_eder]]).
"""
import re
import sys
from datetime import date
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
TABAN = Path(__file__).resolve().parent / "dinamik_tip_taban.txt"
KALIP = re.compile(r"\.font\(\.(?:system\(size:|inter\()")


def yorumsuz(s: str) -> str:
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    return re.sub(r"^[^\S\n]*//.*$", "", s, flags=re.M)


def taban_oku():
    for satir in TABAN.read_text(encoding="utf-8").splitlines():
        s = satir.strip()
        if s and not s.startswith("#"):
            return int(s)
    return None


def taban_yaz(eski, yeni):
    satirlar = TABAN.read_text(encoding="utf-8").splitlines()
    for i, s in enumerate(satirlar):
        if s.strip() and not s.strip().startswith("#"):
            satirlar[i] = str(yeni); break
    satirlar.append("# %s · MANDAL: taban %d → %d — dinamik_tip_guard otomatik kilitledi." % (date.today().isoformat(), eski, yeni))
    TABAN.write_text("\n".join(satirlar) + "\n", encoding="utf-8")


# Mandal/taban yazımı yalnız `--yaz` ile; `--ilk-olcum` yalnız olmayan tabanı kurar — süit salt-okur (tools/ortak/yazim_kapisi.py, 2026-11-01).
import os as _os, sys as _sys  # noqa: E401,E402
_sys.path.insert(0, _os.path.join(_os.path.dirname(_os.path.abspath(__file__)), "..", "ortak"))
import yazim_kapisi  # noqa: E402
yazim_kapisi.kur()


def main() -> int:
    if not TABAN.exists():
        print("🔴 VAKUM: taban dosyası yok — %s" % TABAN.name); return 2
    taban = taban_oku()
    if taban is None:
        print("🔴 VAKUM: taban okunamadı"); return 2
    tarama, sayi = 0, 0
    for f in KAYNAK.rglob("*.swift"):
        if any(part.startswith(".") for part in f.parts):
            continue
        tarama += 1
        sayi += len(KALIP.findall(yorumsuz(f.read_text(encoding="utf-8", errors="replace"))))
    if tarama < 300 or sayi < 100:
        print("🔴 VAKUM: %d dosya / %d site — kalıp çürümüş olabilir" % (tarama, sayi)); return 2
    if sayi > taban:
        print("🔴 DİNAMİK TİP MANDALI KIRILDI — sabit punto sitesi %d > taban %d (yeni metin sabit puntoyla girdi; "
              "semantik `.font(.body/.headline…)` ya da `@ScaledMetric` kullan)" % (sayi, taban))
        return 1
    if sayi < taban:
        taban_yaz(taban, sayi)
        print("✅ DİNAMİK TİP MANDALI — borç eridi: %d → %d, taban kilitlendi (%d dosya)" % (taban, sayi, tarama))
        return 0
    print("✅ DİNAMİK TİP MANDALI TUTUYOR — sabit punto sitesi %d = taban %d (%d dosya); borç donuk, erimesi BACKLOG" % (sayi, taban, tarama))
    return 0


sys.exit(main())
