#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — #547 + #539: Train defteri sayfa sayfa açılır · tur etiketi şeridin aralığını yazar (2026-11-27)

═══ BULGU (kök önce) ═══════════════════════════════════════════════════════
  #547  #365 sürüşü: P05 defteri 139 turu (kaçırılan turlar da satır) ilk açılışta düz `VStack`te kuruyordu (Blok 538:
        kart içinde tembel yığın yok). Tur başına ≈ 8 erişilebilirlik düğümü → ağacın tamamı 1 385 düğüm; tek ağaç
        okuması (VoiceOver · Voice Control · UITest) ana thread'i 0,86–1,13 sn tuttu (Time Profiler + Hangs, 40 sn,
        16 potential-hang). Yığın: `_accessibilityUserTestingSnapshot…` → `AccessibilityNode.automationElements` →
        `linkRotor` → `resolvedAttributedTexts` → `SwiftUIAccessibilityTextResolver.resolveDefaultAttributes` →
        `Color.Resolved.accessibilityName(in:)` (%54) → `CFBundleCopyLocalizedStringForLocalization` → `_copyStringTable`
        (önbelleksiz dil tablosu okuması). Düğüm başına maliyet SwiftUI'ın; uygulamanın elindeki değişken DÜĞÜM SAYISI.
  #539  Şerit «BTC · 5DK / 15DK» (dersin grafik aralığı `IV`), defter «BTC · 1DK / 1S» (turun Server kayıt aralığı).
        Aynı rol (turun `sembol · aralık` etiketi) iki kaynaktan okunuyordu.

═══ YASALAR ════════════════════════════════════════════════════════════════
  S  SAYFA — `SKDefterSunum.sayfaBoyu = 10`; `gorunenTurSayisi(toplam:acikSayfa:)` gövdesi
     `min(max(toplam, 0), max(acikSayfa, 1) * sayfaBoyu)` ve davranışı (10 vaka) doğru.
  D  DEFTER — `SKDefter`: `@State private var acikSayfa = 1` (tek atama `acikSayfa += 1`, yalnız «MORE ›» tuşunda);
     `ForEach(gorunen)` (bütün liste `ForEach(sirali)` YOK); `gorunen` = `sirali.prefix(SKDefterSunum.gorunenTurSayisi(
     toplam: sirali.count, acikSayfa: acikSayfa))`; tuş yalnız `gorunen.count < sirali.count` iken.
  E  EKSİLTME YOK / ROL — «MORE ›» Activity sade görünümünün tuşuyla aynı söz ve görünüm: `activity.sade.more` ·
     `.rdlYazi(.dugme)` · `Color.rdlVurgu` · `RDLOlcu.dokunmaTabani` · `›`; emsal `ActivityView` aynı anahtarı okur.
     Sıralama en yeni üstte (`$0.sira > $1.sira`).
  A  ARALIK (#539) — oynatıcı `SKDefter(` çağrısı ve `SKTurDurumu(` çağrısı AYNI ifadeyi geçirir
     (`grafikAraligi: SKTrainGrafikSunum.seritAraligi(ders.kart.kalip, ders.sabitler)`, dosyada 2 kez);
     `SKDefterTurGirdisi.init` `aralik: grafikAraligi ?? tur.aralik` (şerit `SKTurDurumu` ile aynı ifade);
     `SKDefterTuru` girdiyi `SKDefterTurGirdisi(tur, grafikAraligi: grafikAraligi)` ile kurar; `SKDefter` aktarır.
  V  VAKUM — dosya okunamaz / gövde bulunamaz = 🔴.

Koşum: python3 tools/numbers/x547_defter_sayfa_guard.py · Mutasyon: x547_defter_sayfa_mutasyon.py (SK_X547_KOK=<kopya>).
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X547_KOK") or Path(__file__).resolve().parents[2])
T = KOK / "CryptoHighway/SK/Train"
DEFTER = T / "SKDefter.swift"
SUNUM = T / "SKDefterSunum.swift"
OYN = T / "SKDersOynatici.swift"
SERIT = T / "SKTurDurumu.swift"
EMSAL = KOK / "CryptoHighway/View/Main/Activity/ActivityView.swift"
YASALAR = ["S", "D", "E", "A", "V"]
IFADE = "grafikAraligi: SKTrainGrafikSunum.seritAraligi(ders.kart.kalip, ders.sabitler)"


def yorumsuz(t: str) -> str:
    return "\n".join(s.split("//", 1)[0] for s in t.splitlines())


def oku(p: Path, y: dict[str, list[str]]) -> str:
    try:
        return yorumsuz(p.read_text(encoding="utf-8"))
    except OSError:
        y["V"].append(f"{p.name} okunamadı")
        return ""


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


def bosluksuz(s: str) -> str:
    return re.sub(r"\s+", " ", s).strip()


def main() -> int:
    y: dict[str, list[str]] = {k: [] for k in YASALAR}
    dk, sk, ok, st, em = (oku(p, y) for p in (DEFTER, SUNUM, OYN, SERIT, EMSAL))

    # S
    m = re.search(r"static let sayfaBoyu = (\d+)\b", sk)
    boy = int(m.group(1)) if m else None
    if boy != 10:
        y["S"].append(f"`SKDefterSunum.sayfaBoyu = 10` yok ({boy})")
    g = govde(sk, "static func gorunenTurSayisi(toplam: Int, acikSayfa: Int) -> Int")
    if g is None:
        y["V"].append("`gorunenTurSayisi` gövdesi yok")
    elif bosluksuz(g) != "min(max(toplam, 0), max(acikSayfa, 1) * sayfaBoyu)":
        y["S"].append(f"`gorunenTurSayisi` gövdesi değişti: {bosluksuz(g)[:90]}")
    else:
        b = boy or 0
        vakalar = [((0, 1), 0), ((3, 1), 3), ((10, 1), 10), ((11, 1), 10), ((139, 1), 10), ((139, 2), 20),
                   ((139, 14), 139), ((139, 99), 139), ((139, 0), 10), ((-1, 1), 0)]
        for (top, sayfa), bek in vakalar:
            olan = min(max(top, 0), max(sayfa, 1) * b)
            if olan != bek:
                y["S"].append(f"gorunenTurSayisi({top}, {sayfa}) = {olan}, beklenen {bek}")

    # D
    sd = govde(dk, "struct SKDefter: View")
    if sd is None:
        y["V"].append("`struct SKDefter` gövdesi yok")
        sd = ""
    if "@State private var acikSayfa = 1" not in sd:
        y["D"].append("`@State private var acikSayfa = 1` yok")
    atamalar = re.findall(r"\bacikSayfa\s*(\+=|-=|=)(?!=)", dk)
    # #546: iki sayfalı yapı — `SKDefter` (öğeler) ve `SKDefterKacirilanGrup` (grup içi turlar): her biri bildirim (=) + tek artış (+=)
    if atamalar.count("+=") != 2 or len(atamalar) != 4:
        y["D"].append(f"`acikSayfa` ataması tek `+= 1` değil ({atamalar})")
    if "SKDefterDahaTusu { acikSayfa += 1 }" not in sd:
        y["D"].append("«MORE ›» tuşu bir sayfa eklemiyor (`SKDefterDahaTusu { acikSayfa += 1 }`)")
    if "ForEach(sirali)" in dk:
        y["D"].append("defter yine bütün turları kuruyor (`ForEach(sirali)`)")
    if "ForEach(Array(gorunen.enumerated()), id: \\.offset) { yer, oge in" not in sd:
        y["D"].append("`ForEach(Array(gorunen.enumerated())…` yok (#546: öğe = tur ya da kaçırılan grup)")
    if "let gorunen = Array(ogeler.prefix(SKDefterSunum.gorunenTurSayisi(toplam: ogeler.count, acikSayfa: acikSayfa)))" not in sd:
        y["D"].append("`gorunen` sayfa kuralından değil")
    if not re.search(r"if gorunen\.count < ogeler\.count \{\s*SKDefterDahaTusu", sd):
        y["D"].append("tuş koşulu `gorunen.count < ogeler.count` değil")
    if "LazyVStack" in dk or "LazyVGrid" in dk:
        y["D"].append("kart içinde tembel yığın (Blok 538)")

    # E
    if "let sirali = turlar.sorted { $0.sira > $1.sira }" not in sd:
        y["E"].append("sıralama en yeni üstte değil")
    tus = govde(dk, "private struct SKDefterDahaTusu: View")
    if tus is None:
        y["V"].append("`SKDefterDahaTusu` yok")
        tus = ""
    for parca in ('AppLocale.t("activity.sade.more", value: "MORE")', ".rdlYazi(.dugme)", ".foregroundStyle(Color.rdlVurgu)",
                  "RDLOlcu.dokunmaTabani", 'Text(verbatim: "›")', ".buttonStyle(.plain)",
                  "hapticFeedback()", "withAnimation(RDLMotion.honest(RDLMotion.panel)) { ac() }"):
        if parca not in tus:
            y["E"].append(f"«MORE ›» emsalden ayrıldı: `{parca}` yok")
    if 'AppLocale.t("activity.sade.more", value: "MORE")' not in em:
        y["E"].append("emsal `ActivityView` artık `activity.sade.more` okumuyor (rol çapası kayıp)")

    # A
    if ok.count(IFADE) != 2:
        y["A"].append(f"oynatıcı şerit ve defter aynı aralığı geçirmiyor (`{IFADE}` {ok.count(IFADE)} kez, 2 olmalı)")
    defter_cagri = re.search(r"SKDefter\(turlar: sefer\.turlar,.*?\)\n", ok, re.S)
    if not defter_cagri or IFADE not in defter_cagri.group(0):
        y["A"].append("oynatıcının `SKDefter(` çağrısı `grafikAraligi` geçirmiyor")
    if "aralik: grafikAraligi ?? tur.aralik" not in st:
        y["A"].append("şerit `aralik: grafikAraligi ?? tur.aralik` değil")
    gi = govde(dk, "init(_ tur: SKTrainTurDTO, grafikAraligi: String? = nil, numara: Int? = nil)")
    if gi is None or "aralik: grafikAraligi ?? tur.aralik," not in gi:
        y["A"].append("`SKDefterTurGirdisi.init` `aralik: grafikAraligi ?? tur.aralik` değil")
    if "SKDefterTurGirdisi(tur, grafikAraligi: grafikAraligi, numara: numara)" not in dk:
        y["A"].append("`SKDefterTuru` girdiyi şerit aralığıyla kurmuyor")
    if "grafikAraligi: grafikAraligi)" not in sd:
        y["A"].append("`SKDefter` aralığı `SKDefterTuru`ye aktarmıyor")

    kirmizi = {k: v for k, v in y.items() if v}
    if kirmizi:
        print("🔴 x547_defter_sayfa: " + " · ".join(f"{k}: {v[0]}" for k, v in kirmizi.items()))
        for k, v in kirmizi.items():
            for s in v:
                print(f"   {k}  {s}")
        return 1
    print(f"✅ x547_defter_sayfa: S sayfa {boy} tur (10 vaka) · D defter yalnız açık sayfaları kurar, «MORE ›» bir sayfa ekler · "
          "E tuş Activity «MORE ›» rolü, en yeni üstte · A şerit + defter tek aralık ifadesi")
    return 0


if __name__ == "__main__":
    sys.exit(main())
