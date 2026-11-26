"""
`x475_uygulama_dili_guard` — Signal bileşenlerinde sabit metin UYGULAMA dilinden çözülür (sk-orkestra #475 · #473).

Kök: `Text("Rank")` gibi çıplak bir dize `LocalizedStringKey` olur ve `Bundle.main` üzerinden TELEFONUN dilini okur;
uygulamanın seçili dilini (`AppLocale.code`) okumaz (`AppLocale.swift` başlık notu). Telefon İngilizce, uygulama
Türkçe iken başlık İngilizce kalır. Çözüm #473 biçimi: `Text(AppLocale.t("<aynı anahtar>"))` — yeni anahtar yok,
yeni TR baytı yok (`ONAY-PAKETI-2026-11-26.md` #475 tablosu).

  U1  Üç dosyada (SignalLeaderboardSheet · Probabilities · TruePositionCard) yorum dışında çıplak `Text("…")` 0 —
      harfsiz sabit de (`Text("0")` da `LocalizedStringKey`dir; alfa #475). Yalnız `\\(…)` araya sokmasından oluşan
      dize serbest (`Text("\\(entry.rank)")` sayıdır); `Text(verbatim:` serbest.
  U2  Sekiz yer `Text(AppLocale.t("<anahtar>"))` ile, beklenen dosyada beklenen sayıda.
  U3  Sekiz anahtar EN + TR tablosunda tek kez, kesin baytla (paketteki kaynak satırları).
  U4  MTPI / LTPI ders terimi: TR baytı EN ile aynı (çevrilmez; Crypto Investing kampüsü, paket notu).
  U5  Makro kartının dikey ekseni beş etiketin beşi de `Text(verbatim: SKSayi.sayi(…, dil: AppLocale.paraDili))`
      (1 · 0,5 · 0 · −0,5 · −1; aynı rol, aynı biçimleyici).

Mutasyon: `tools/i18n/x475_uygulama_dili_mutasyon.py`.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X475_KOK") or Path(__file__).resolve().parents[2])
SIG = "CryptoHighway/Components/Signal"
LB = f"{SIG}/SignalLeaderboardSheet.swift"
PR = f"{SIG}/Probabilities.swift"
TP = f"{SIG}/TruePositionCard.swift"
EN = "CryptoHighway/Localization/en.lproj/Localizable.strings"
TR = "CryptoHighway/Localization/tr.lproj/Localizable.strings"

# (dosya, .strings anahtarı (kaçışlı yazım), EN bayt, TR bayt) — paket #475 + #473
CAPA = [
    (LB, "Rank", "Rank", "Sıralama"),
    (LB, "User", "User", "Kullanıcı"),
    (LB, "You", "You", "Sen"),
    (PR, r"Macro\nEnvironment", r"Macro\nEnvironment", r"Makro\nOrtam"),
    (PR, "Medium", "Medium", "Orta"),
    (PR, "MTPI", "MTPI", "MTPI"),
    (PR, "LTPI", "LTPI", "LTPI"),
    (TP, "Execute", "Execute", "Uygula"),
]
TERIM = ("MTPI", "LTPI")

CIPLAK = re.compile(r'\bText\(\s*"((?:[^"\\]|\\.)*)"')


def yorumsuz(metin: str) -> str:
    metin = re.sub(r"/\*.*?\*/", lambda m: "\n" * m.group(0).count("\n"), metin, flags=re.S)
    satirlar = []
    for s in metin.split("\n"):
        # dize içindeki `//` korunur: satırı dize/yorum ayrımıyla tara
        cikti, i, dizede = [], 0, False
        while i < len(s):
            c = s[i]
            if dizede:
                cikti.append(c)
                if c == "\\" and i + 1 < len(s):
                    cikti.append(s[i + 1]); i += 2; continue
                if c == '"':
                    dizede = False
            else:
                if s.startswith("//", i):
                    break
                cikti.append(c)
                if c == '"':
                    dizede = True
            i += 1
        satirlar.append("".join(cikti))
    return "\n".join(satirlar)


def sabit_var(dize: str) -> bool:
    # `\(...)` araya sokmalarını at (iç içe parantez sayılır)
    out, i = [], 0
    while i < len(dize):
        if dize.startswith("\\(", i):
            d, i = 1, i + 2
            while i < len(dize) and d:
                d += {"(": 1, ")": -1}.get(dize[i], 0); i += 1
            continue
        out.append(dize[i]); i += 1
    return "".join(out).strip() != ""


def tablo(rel: str) -> dict[str, list[str]]:
    d: dict[str, list[str]] = {}
    for s in (KOK / rel).read_text(encoding="utf-8").split("\n"):
        m = re.match(r'^"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)";', s)
        if m:
            d.setdefault(m.group(1), []).append(m.group(2))
    return d


def main() -> int:
    hata: list[str] = []
    ciplak_toplam = 0
    kaynak = {}
    for rel in (LB, PR, TP):
        p = KOK / rel
        if not p.is_file():
            hata.append(f"U0 {rel} okunamadı")
            continue
        kaynak[rel] = yorumsuz(p.read_text(encoding="utf-8"))
        for no, s in enumerate(kaynak[rel].split("\n"), 1):
            for m in CIPLAK.finditer(s):
                if sabit_var(m.group(1)):
                    ciplak_toplam += 1
                    hata.append(f'U1 {rel}:{no} çıplak Text("{m.group(1)}") — telefon dilini okur; '
                                f'Text(AppLocale.t("…")) ya da Text(verbatim:) olmalı')
    for rel, anahtar, _, _ in CAPA:
        if rel not in kaynak:
            continue
        cagri = f'Text(AppLocale.t("{anahtar}"))'
        if kaynak[rel].count(cagri) != 1:
            hata.append(f"U2 {rel}: {cagri} {kaynak[rel].count(cagri)} kez (beklenen 1)")
    en, tr = tablo(EN), tablo(TR)
    for _, anahtar, eb, tb in CAPA:
        for ad, t, b in (("EN", en, eb), ("TR", tr, tb)):
            v = t.get(anahtar, [])
            if v != [b]:
                hata.append(f'U3 {ad} "{anahtar}" = {v or "YOK"} (beklenen ["{b}"])')
    for k in TERIM:
        if en.get(k) != tr.get(k):
            hata.append(f"U4 {k} ders terimi çevrilmez: EN {en.get(k)} ≠ TR {tr.get(k)}")
    eksen = ["1.0, hane: 0", "0.5, hane: 1", "0.0, hane: 0", "-0.5, hane: 1", "-1.0, hane: 0"]
    if PR in kaynak:
        for e in eksen:
            c = f"Text(verbatim: SKSayi.sayi({e}, dil: AppLocale.paraDili))"
            if kaynak[PR].count(c) != 1:
                hata.append(f"U5 {PR}: eksen etiketi {c} {kaynak[PR].count(c)} kez (beklenen 1)")
    if hata:
        print("🔴 x475_uygulama_dili_guard")
        for h in hata:
            print("   " + h)
        return 1
    print(f"✅ x475_uygulama_dili_guard — U1 3 dosyada çıplak Text 0 · U2 {len(CAPA)} yer AppLocale.t · "
          f"U3 {len(CAPA)} anahtar EN+TR bayt · U4 MTPI/LTPI terim EN = TR · U5 eksen 5/5 verbatim SKSayi")
    return 0


if __name__ == "__main__":
    sys.exit(main())
