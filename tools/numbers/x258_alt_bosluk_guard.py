#!/usr/bin/env python3
"""X258 SAYFA SONU KAPSÜLÜN ÜSTÜNDE · SAAT BANDI ÖRTÜLÜ (2026-11-14) · mutasyon: x258_alt_bosluk_mutasyon.py

Kök (TF 2017 elle deneme, `TF-2017-kanit/elle-deneme-yeni-aday/EN-TURU.md` S-1 · S-5 · S-10 · S-13, `RAPOR.md` S19):
SK alt kapsülünün `safeAreaInset`i `NavigationStack`e takılı ve o pay yığının içindeki ekranların güvenli alanına
ULAŞMIYOR — sayfa sonunda bile Fun Chat'in metin alanı + SEND, Ayarlar'ın sürüm satırı, Signal'in son kartı, True
Mind'ın kaynak izi kapsülün ardında kalıyordu (ölçüm `X258-kare/`, `X258KareOlcum`). Saat şeridi %55 gradyandı:
kaydırınca LONG/SHORT yazısı saatin altında yarım okunuyor, yeşil düğme durum çubuğunda leke bırakıyordu.

  B1 PAY KABUKTA — `SKAltPay`: `.safeAreaInset(edge: .bottom, spacing: 0)` içinde `Color.clear`,
     `.frame(height: SKAltNavigator.ortuPayi)` ve `.allowsHitTesting(false)` (görünmez, dokunuş yutmaz).
  B2 TEK YER, İKİ TAKILMA — `SKKabuk` (dünya kökü) ve `SKItilenKabuk` (itilen ekran) gövdeleri `.modifier(SKAltPay())`
     takar; uygulamada başka takılma yok (üçüncüsü çift pay olur).
  B3 ÇİFT PAY YOK — `AltSeritAcikligi.pay` SK kabuğunda 0 (`SKKabukSecimi.ortak.mod == .sk ? 0 : normalizeHeight(96)`;
     Classic 96 aynen); hiçbir `.padding(.bottom, …)` `SKAltNavigator.ortuPayi` eklemez (LFA rayı x97 G1'de 0).
  B4 SAAT BANDI — `SKSaatSeridi` malzemesiz gradyan; zemin (`Color.rdlZemin`, saydamlıksız) 0'dan `Self.dolu`ya dek tam,
     1'de saydam; `dolu` 0,7 ≤ x < 1 (saat + çentik altı örtülü, alt kenar erir); eski `%55` tepe yok.
  B5 AYARLAR ÜST BANDI — `Settings` kaydırma kabının üst 20 pt'si içeriğin payı (`.contentMargins(.top, …,
     for: .scrollContent)`); kaba `.padding(.top, …)` yok (ScrollView güvenli alan kenarından ayrılınca SK'de üst çubuk
     kayıp gidince ≈160 pt boş koyu bant kalıyordu — EN-TURU S-1).
  V1 ÖLÇÜLEBİLİRLİK — dosyalar okunur, çıpalar bulunur; değilse ⚪ (çıkış 2).

Kök: `SK_X258_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X258_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
KABUK = UYG / "SK" / "Kabuk" / "SKKabuk.swift"
SERIT = UYG / "Components" / "Common" / "AltSeritAcikligi.swift"
AYAR = UYG / "View" / "Main" / "Settings" / "Settings.swift"
YASALAR = ("B1", "B2", "B3", "B4", "B5", "V1")


def yorumsuz(s: str) -> str:
    """`//` ve `/* */` yorumlarını boşlukla örter; dize içi korunur; satır yapısı korunur."""
    out, i, n, dize = [], 0, len(s), False
    while i < n:
        c = s[i]
        if dize:
            out.append(c)
            if c == "\\" and i + 1 < n:
                out.append(s[i + 1]); i += 2; continue
            if c in '"\n':
                dize = False
            i += 1
        elif c == '"':
            dize = True; out.append(c); i += 1
        elif s.startswith("//", i):
            j = s.find("\n", i); j = n if j < 0 else j
            out.append(" " * (j - i)); i = j
        elif s.startswith("/*", i):
            j = s.find("*/", i + 2); j = n if j < 0 else j + 2
            out.append(re.sub(r"[^\n]", " ", s[i:j])); i = j
        else:
            out.append(c); i += 1
    return "".join(out)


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
                return t[j:k + 1]
    return None


def oku(p: Path, yasa: dict) -> str:
    try:
        return yorumsuz(p.read_text(encoding="utf-8"))
    except OSError as e:
        yasa["V1"].append(f"{p.relative_to(KOK)} okunamadı: {e}")
        return ""


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in YASALAR}
    kabuk, serit, ayar = oku(KABUK, yasa), oku(SERIT, yasa), oku(AYAR, yasa)

    # B1 — pay kabukta
    if kabuk:
        p = govde(kabuk, "struct SKAltPay: ViewModifier")
        if p is None:
            yasa["V1"].append("`struct SKAltPay: ViewModifier` bulunamadı")
        else:
            if ".safeAreaInset(edge: .bottom, spacing: 0)" not in p:
                yasa["B1"].append("`SKAltPay` alt `safeAreaInset` (spacing 0) değil")
            if not re.search(r"Color\.clear\s*\.frame\(height:\s*SKAltNavigator\.ortuPayi\)", p):
                yasa["B1"].append("`SKAltPay` yüksekliği `SKAltNavigator.ortuPayi` değil (ikinci sayı doğar)")
            if ".allowsHitTesting(false)" not in p:
                yasa["B1"].append("`SKAltPay` dokunuşu yutabilir (`allowsHitTesting(false)` yok)")

    # B2 — tek yer, iki takılma
    if kabuk:
        kok = govde(kabuk, "struct SKKabuk: ViewModifier")
        itilen = govde(kabuk, "struct SKItilenKabuk: ViewModifier")
        if kok is None or itilen is None:
            yasa["V1"].append("`SKKabuk` / `SKItilenKabuk` gövdesi bulunamadı")
        else:
            if kok.count(".modifier(SKAltPay())") != 1:
                yasa["B2"].append("dünya kökü (`SKKabuk`) payı takmıyor")
            if itilen.count(".modifier(SKAltPay())") != 1:
                yasa["B2"].append("itilen ekran (`SKItilenKabuk`) payı takmıyor")
    if UYG.is_dir():
        toplam = 0
        for p in sorted(UYG.rglob("*.swift")):
            n = yorumsuz(p.read_text(encoding="utf-8", errors="replace")).count(".modifier(SKAltPay())")
            toplam += n
        if toplam != 2:
            yasa["B2"].append(f"`.modifier(SKAltPay())` {toplam} yerde (2 beklenir: kök + itilen; fazlası çift pay)")
    else:
        yasa["V1"].append("CryptoHighway/ yok")

    # B3 — çift pay yok
    if serit:
        if not re.search(r"static\s+var\s+pay:\s*CGFloat\s*\{\s*SKKabukSecimi\.ortak\.mod\s*==\s*\.sk\s*\?\s*0\s*:\s*normalizeHeight\(96\)\s*\}", serit):
            yasa["B3"].append("`AltSeritAcikligi.pay` SK'de 0 / Classic 96 değil (kabuğun payının üstüne ikinci pay)")
    if UYG.is_dir():
        for p in sorted(UYG.rglob("*.swift")):
            t = yorumsuz(p.read_text(encoding="utf-8", errors="replace"))
            for m in re.finditer(r"\.padding\(\.bottom,[^\n]*SKAltNavigator\.ortuPayi", t):
                satir = t[:m.start()].count("\n") + 1
                yasa["B3"].append(f"{p.relative_to(KOK)}:{satir} alt paya `ortuPayi` ekliyor (kabuk zaten veriyor)")

    # B4 — saat bandı
    if kabuk:
        s = govde(kabuk, "private struct SKSaatSeridi: View")
        if s is None:
            yasa["V1"].append("`SKSaatSeridi` bulunamadı")
        else:
            if "Material" in s or "material" in s:
                yasa["B4"].append("saat şeridi malzemeli (cam) — gradyan olmalı")
            stops = re.search(r"LinearGradient\(stops:\s*\[(.*?)\]", s, re.S)
            if not stops:
                yasa["B4"].append("saat şeridi durak (stops) gradyanı değil")
            else:
                d = [re.sub(r"\)\s*,?\s*$", "", x.strip()) for x in stops.group(1).split(".init(")[1:]]
                bekl = [r"color:\s*Color\.rdlZemin\s*,\s*location:\s*0$",
                        r"color:\s*Color\.rdlZemin\s*,\s*location:\s*Self\.dolu$",
                        r"color:\s*Color\.rdlZemin\.opacity\(0\)\s*,\s*location:\s*1$"]
                if len(d) != 3 or not all(re.search(b, x) for b, x in zip(bekl, d)):
                    yasa["B4"].append(f"duraklar zemin@0 · zemin@dolu · saydam@1 değil: {d}")
            m = re.search(r"static\s+let\s+dolu:\s*Double\s*=\s*([0-9.]+)", s)
            if not m:
                yasa["B4"].append("`dolu` oranı yok")
            elif not (0.7 <= float(m.group(1)) < 1.0):
                yasa["B4"].append(f"`dolu` {m.group(1)} (0,7 ≤ x < 1 beklenir: saat bandı örtülü, alt kenar erir)")
            if "opacity(Self.tepe)" in s:
                yasa["B4"].append("eski %55 tepe gradyanı geri geldi")

    # B5 — Ayarlar üst bandı
    if ayar:
        g = govde(ayar, "private func settingsContent() -> some View")
        if g is None:
            yasa["V1"].append("`Settings.settingsContent` bulunamadı")
        else:
            kap = g[g.rfind("\n            }\n", 0, g.rfind(".padding(.horizontal")):]
            if ".contentMargins(.top, normalizeHeight(20), for: .scrollContent)" not in kap:
                yasa["B5"].append("Ayarlar kaydırma kabının üst payı `contentMargins` değil")
            if re.search(r"^            \.padding\(\.top,", kap, re.M):
                yasa["B5"].append("Ayarlar kaydırma kabına `.padding(.top, …)` (üst boş bant geri gelir)")

    print("X258 SAYFA SONU KAPSÜLÜN ÜSTÜNDE · SAAT BANDI ÖRTÜLÜ")
    for k in YASALAR:
        print(f"  {'✅' if not yasa[k] else ('⚪' if k == 'V1' else '🔴')} {k}")
        for b in yasa[k]:
            print(f"      · {b}")
    if yasa["V1"]:
        print("⚪ ÖLÇÜLEMEDİ — yeşil sayılmaz")
        return 2
    if any(yasa[k] for k in YASALAR):
        print("🔴 KIRMIZI")
        return 1
    print("✅ yeşil · kapsül payı kabukta (kök + itilen), çift pay yok, saat bandı örtülü")
    return 0


if __name__ == "__main__":
    sys.exit(main())
