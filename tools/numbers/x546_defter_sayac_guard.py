#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — #546: P05 defteri başlıkla AYNI sayacı yazar · kaçırılan «geçerli» turlar tek grup satırı (2026-11-28)

═══ BULGU ══════════════════════════════════════════════════════════════════
  P05: başlık «TUR 4 / 5», defter «TUR 138»; kaçan 134 tur tek tek listeleniyordu (günde 4–5 büyür).
  Karar (karar ajanı 11-27 · KARAR 9b · 14a) + Reader 2026-11-28 «Hepsi olur»: defter yalnız SAYILAN turları numaralar;
  ardışık «kaçırıldı · geçerli» tek satırda katlıdır; «kaçırıldı · hata» gruplanmaz; hiçbir kayıt silinmez.
  DAVRANIŞ (öğe sırası, numara, grup metni EN/TR) `sk_defter_sunum_534_guard` probe'unda swiftc ile sınanır; bu nöbet
  METİN baytlarını ve KABLOLAMAYI (View → saf `ogeler`) kilitler.

═══ YASALAR ════════════════════════════════════════════════════════════════
  M  METİN — dört söz EN/TR bayt bayt (grup satırı + açıklama başlığı).
  G  GRUP — `ogeler` yalnız `.kacirildiGecerli`yi gruplar (`.kacirildiHata` anılmaz); grup satırı tek `kacirilanGrup` sözünü yazar.
  D  DEFTER — `SKDefter` öğeleri `SKDefterSunum.ogeler`den alır, bütün listeyi `ForEach(sirali)` kurmaz; grup içi satır küresel
     numarayı yazmaz (`numaraGizli`); grup açılınca TÜM turlar erişilebilir (eksiltme yok: `turlar.prefix` sayfalı, `MORE` var).
  V  VAKUM — dosya okunamaz / gövde bulunamaz = 🔴.

Koşum: python3 tools/numbers/x546_defter_sayac_guard.py (SK_X546_KOK=<kopya> ile başka köke).
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X546_KOK") or Path(__file__).resolve().parents[2])
T = KOK / "CryptoHighway/SK/Train"
STR = KOK / "CryptoHighway/Localization/{}.lproj/Localizable.strings"
YASALAR = ["M", "G", "D", "V"]
SOZLER = {
    "en": {"sk.train.defter.kacirilanGrup": "%@ missed · valid",
           "sk.train.defter.kacirilanGrupBaslik": "Missed while away or offline — not counted as errors"},
    "tr": {"sk.train.defter.kacirilanGrup": "%@ kaçırıldı · geçerli",
           "sk.train.defter.kacirilanGrupBaslik": "Uzaktayken ya da çevrimdışıyken kaçanlar — hata sayılmaz"},
}


def yorumsuz(t: str) -> str:
    return "\n".join(s.split("//", 1)[0] for s in t.splitlines())


def govde(t: str, imza: str) -> str | None:
    i = t.find(imza)
    if i < 0:
        return None
    j = t.find("{", i)
    d = 0
    for k in range(j, len(t)):
        if t[k] == "{":
            d += 1
        elif t[k] == "}":
            d -= 1
            if d == 0:
                return t[j + 1:k]
    return None


def oku(p: Path, y: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError:
        y["V"].append(f"{p.name} okunamadı")
        return ""


def main() -> int:
    y: dict[str, list[str]] = {k: [] for k in YASALAR}
    for dil, sozler in SOZLER.items():
        s = oku(Path(str(STR).format(dil)), y)
        for anahtar, bek in sozler.items():
            m = re.findall(r'^"' + re.escape(anahtar) + r'" = "([^"]*)";$', s, re.M)
            if m != [bek]:
                y["M"].append(f"{dil}: {anahtar} {m!r}, beklenen {bek!r}")
    sunum = yorumsuz(oku(T / "SKDefterSunum.swift", y))
    defter = yorumsuz(oku(T / "SKDefter.swift", y))

    og = govde(sunum, "static func ogeler(")
    if og is None:
        y["V"].append("`ogeler` gövdesi yok")
        og = ""
    if "kacirildiGecerli" not in og:
        y["G"].append("`ogeler` `.kacirildiGecerli`yi gruplamıyor")
    if "kacirildiHata" in og:
        y["G"].append("`ogeler` `.kacirildiHata`ya dokunuyor — hata GRUPLANMAZ (karar ajanı 11-27)")
    gm = govde(sunum, "static func kacirilanGrupMetni(")
    if gm is None or '"sk.train.defter.kacirilanGrup"' not in gm:
        y["G"].append("`kacirilanGrupMetni` `sk.train.defter.kacirilanGrup` okumuyor")

    sd = govde(defter, "struct SKDefter: View")
    if sd is None:
        y["V"].append("`SKDefter` gövdesi yok")
        sd = ""
    if "SKDefterSunum.ogeler(" not in sd:
        y["D"].append("`SKDefter` öğeleri `SKDefterSunum.ogeler`den almıyor")
    if "ForEach(sirali)" in defter:
        y["D"].append("defter yine bütün turları kuruyor (`ForEach(sirali)`)")
    if "numaraGizli: numara == nil" not in defter:
        y["D"].append("grup içi satır küresel numarayı yazabilir (`numaraGizli: numara == nil` yok)")
    grup = govde(defter, "private struct SKDefterKacirilanGrup")
    if grup is None:
        y["V"].append("`SKDefterKacirilanGrup` gövdesi yok")
        grup = ""
    if "SKDefterSunum.kacirilanGrupMetni(adet: turlar.count" not in grup:
        y["D"].append("grup satırı sayıyı `turlar.count`tan yazmıyor")
    if "sk.train.defter.kacirilanGrupBaslik" not in grup:
        y["D"].append("grup açıklama başlığı yok")
    if "turlar.prefix(SKDefterSunum.gorunenTurSayisi(toplam: turlar.count" not in grup or "SKDefterDahaTusu" not in grup:
        y["D"].append("grup içi turlar sayfalı + «MORE ›» ile TAMAMEN erişilebilir değil")
    if "SKDefterTuru(tur: tur, turSuresiMs: turSuresiMs, kararSuresiMs: kararSuresiMs, grafikAraligi: grafikAraligi)" not in grup:
        y["D"].append("grup içi tur satırı `SKDefterTuru` (numarasız) değil")

    kirmizi = {a: v for a, v in y.items() if v}
    for a, v in kirmizi.items():
        for x in v:
            print(f"🔴 {a}: {x}")
    print(("🔴" if kirmizi else "🟢") + f" x546 defter sayacı: {len(YASALAR) - len(kirmizi)}/{len(YASALAR)} yasa yeşil")
    return 1 if kirmizi else 0


if __name__ == "__main__":
    sys.exit(main())
