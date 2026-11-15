#!/usr/bin/env python3
"""X265 YAPIŞKAN KARTLI İTİLEN SAYFADA ÇUBUK İÇERİKTE (2026-11-15) · mutasyon: x265_yapiskan_cubuk_mutasyon.py

Kök (X258 taraması, `X258-kare/sonra/en-pro-streak-orta.png`): `LFAModeStickyHeader` kaydırma kabının ÜSTÜNDE sabit
duruyordu; SK itilen ekranında üst çubuk inset'ti ve içerikle kayıp gidince yerinde ≈90 pt boş bant kalıyordu (kap
yukarı genişleyemez). Karar (orkestra b194c933, X258 önerisi): Pro kökünün `cubukIcerikte` emsali itilen ekrana
genelleşir — çubuk kaydırma kabının ilk çocuğu, kart sabitlenen bölüm başlığı, kabuk yalnız saat şeridini bindirir.

  C1 TABLO — `MainFlowRouter.Screen.skCubukIcerikte`: `.streakHub, .lfaCoreSettings, .lfaLaser, .tutorials` ve
     `.leaderBoard(context == .lfa)` true; başkası false (`default: return false`).
  C2 KABUK — `SKItilenKabuk` `cubukIcerikte` taşır, ortama yazar; `content` tek kez: saat şeridi bindirmesi
     `if cubukIcerikte`, çubuk inset'i `if !cubukIcerikte`; `skRotaHedefleri` tabloyu geçirir.
  C3 SAYFALAR — Streak · LFAGame · LFA Laser · Tutorials yapışkan kartı yalnız `LFAYapiskanIcerik(mod: …)` ile, bir
     `ScrollView` gövdesinde çizer (kabın üstünde çıplak `LFAModeStickyHeader` yok); LeaderBoard (liste kendi
     kabında kayar) çubuğu `if skCubukIcerikte { SKCamCubuk(…) }` ile sabit çizer.
  C4 GENELLEME — `LFAYapiskanIcerik`: `LazyVStack(…, pinnedViews: [.sectionHeaders])`, `if cubukIcerikte`
     `SKCamCubuk(dunya: dunya, etkinCip: nil)` bölümden ÖNCE, bölüm başlığı `LFAModeStickyHeader(currentMode: mod)`.
  C5 KALINTI YOK — `LFAYapiskanIcerik` dışında çıplak `LFAModeStickyHeader(currentMode:` yalnız LFA Play'de
     (`.core, chrome: .lintel` — kaydırmayan oyun sahnesi, çubuk kaymaz) ve LeaderBoard'da (`.rank`, çubuk sabit).
  V1 ÖLÇÜLEBİLİRLİK — dosyalar okunur, çıpalar bulunur; değilse ⚪ (çıkış 2).

Kök: `SK_X265_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X265_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
KABUK = UYG / "SK" / "Kabuk" / "SKKabuk.swift"
KART = UYG / "Components" / "LFAGame" / "LFAPairSelectCard.swift"
SAYFALAR = {
    "hub": UYG / "View" / "Main" / "Streak" / "StreakHubView.swift",
    "equipment": UYG / "View" / "Main" / "Game" / "LFAGame.swift",
    "laser": UYG / "View" / "Main" / "Game" / "LFALaserView.swift",
    "information": UYG / "View" / "Main" / "Tutorials" / "TutorialHubView.swift",
}
LIDER = UYG / "View" / "Main" / "LeaderBoard" / "LeaderBoard.swift"
OYUN = UYG / "View" / "Main" / "Game" / "LFAPlayView.swift"
YASALAR = ("C1", "C2", "C3", "C4", "C5", "V1")


def yorumsuz(s: str) -> str:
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


def govde(t: str, imza: str, bas: int = 0) -> tuple[int, str] | None:
    i = t.find(imza, bas)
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
                return i, t[j:k + 1]
    return None


def oku(p: Path, yasa: dict) -> str:
    try:
        return yorumsuz(p.read_text(encoding="utf-8"))
    except OSError as e:
        yasa["V1"].append(f"{p.relative_to(KOK)} okunamadı: {e}")
        return ""


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in YASALAR}
    kabuk, kart = oku(KABUK, yasa), oku(KART, yasa)

    # C1 — tablo
    if kabuk:
        e = kabuk.find("extension MainFlowRouter.Screen")
        g = govde(kabuk, "var skCubukIcerikte: Bool {", e) if e >= 0 else None
        if g is None:
            yasa["V1"].append("`Screen.skCubukIcerikte` bulunamadı")
        else:
            t = g[1]
            if not re.search(r"case\s+\.streakHub,\s*\.lfaCoreSettings,\s*\.lfaLaser,\s*\.tutorials:\s*return\s+true", t):
                yasa["C1"].append("tablo dört yapışkan kartlı ekranı (streakHub · lfaCoreSettings · lfaLaser · tutorials) true saymıyor")
            if not re.search(r"case\s+\.leaderBoard\(let context\):\s*return\s+context\s*==\s*\.lfa", t):
                yasa["C1"].append("LeaderBoard yalnız LFA bağlamında true değil")
            if not re.search(r"default:\s*return\s+false", t) or len(re.findall(r"return\s+true", t)) != 1:
                yasa["C1"].append("tablo başka ekranları da true sayıyor (çubuk görünmez kalır)")

    # C2 — kabuk
    if kabuk:
        g = govde(kabuk, "struct SKItilenKabuk: ViewModifier")
        if g is None:
            yasa["V1"].append("`SKItilenKabuk` bulunamadı")
        else:
            t = g[1]
            if not re.search(r"var\s+cubukIcerikte\s*=\s*false", t):
                yasa["C2"].append("`SKItilenKabuk.cubukIcerikte` yok")
            if ".environment(\\.skCubukIcerikte, cubukIcerikte)" not in t:
                yasa["C2"].append("itilen kabuk `skCubukIcerikte`yi ortama yazmıyor")
            if not re.search(r"\.overlay\(alignment: \.top\)\s*\{\s*if cubukIcerikte \{ SKSaatSeridi\(\) \}\s*\}", t):
                yasa["C2"].append("içerikte modda saat şeridi bindirilmiyor")
            if not re.search(r"\.safeAreaInset\(edge: \.top, spacing: 0\)\s*\{\s*if !cubukIcerikte \{ SKItilenUstCam\(", t):
                yasa["C2"].append("çubuk inset'i `if !cubukIcerikte` dalında değil (içerikte modda iki çubuk / Blok 381)")
        if ".modifier(SKItilenKabuk(dunya: dunya, cubukIcerikte: ekran.skCubukIcerikte))" not in kabuk:
            yasa["C2"].append("`skRotaHedefleri` tabloyu itilen kabuğa geçirmiyor")

    # C3 — sayfalar
    for mod, p in SAYFALAR.items():
        t = oku(p, yasa)
        if not t:
            continue
        if f"LFAModeStickyHeader(currentMode: .{mod})" in t:
            yasa["C3"].append(f"{p.name}: kabın üstünde çıplak yapışkan kart (bant geri gelir)")
        i = t.find(f"LFAYapiskanIcerik(mod: .{mod})")
        if i < 0:
            yasa["C3"].append(f"{p.name}: `LFAYapiskanIcerik(mod: .{mod})` yok (çubuk görünmez)")
        else:
            sc = [m.start() for m in re.finditer(r"ScrollView\(", t[:i])]
            if not sc:
                yasa["C3"].append(f"{p.name}: `LFAYapiskanIcerik` bir ScrollView gövdesinde değil")
            else:
                g = govde(t, "ScrollView(", sc[-1])
                if g is None or g[0] + len(g[1]) + (t.find("{", g[0]) - g[0]) < i:
                    yasa["C3"].append(f"{p.name}: `LFAYapiskanIcerik` ScrollView gövdesinin dışında")
    lider = oku(LIDER, yasa)
    if lider:
        if not re.search(r"if\s+skCubukIcerikte\s*\{\s*SKCamCubuk\(dunya:\s*skSeciliDunya,\s*etkinCip:\s*nil\)\s*\}", lider):
            yasa["C3"].append("LeaderBoard (LFA) çubuğu sabit çizmiyor (`if skCubukIcerikte { SKCamCubuk(…) }`)")

    # C4 — genelleme
    if kart:
        g = govde(kart, "struct LFAYapiskanIcerik<")
        if g is None:
            yasa["V1"].append("`LFAYapiskanIcerik` bulunamadı")
        else:
            t = g[1]
            if "LazyVStack(spacing: 0, pinnedViews: [.sectionHeaders])" not in t:
                yasa["C4"].append("kart sabitlenen bölüm başlığı değil (`pinnedViews: [.sectionHeaders]`)")
            c = re.search(r"if\s+cubukIcerikte\s*\{\s*SKCamCubuk\(dunya:\s*dunya,\s*etkinCip:\s*nil\)\s*\}", t)
            s_ = t.find("Section {")
            if not c:
                yasa["C4"].append("içerikte modda çubuk çizilmiyor")
            elif s_ < 0 or c.start() > s_:
                yasa["C4"].append("çubuk bölümden sonra (kartın altında kalır)")
            if not re.search(r"header:\s*\{\s*LFAModeStickyHeader\(currentMode:\s*mod\)\s*\}", t):
                yasa["C4"].append("bölüm başlığı yapışkan kart değil")

    # C5 — kalıntı yok
    if UYG.is_dir():
        for p in sorted(UYG.rglob("*.swift")):
            t = yorumsuz(p.read_text(encoding="utf-8", errors="replace"))
            for m in re.finditer(r"LFAModeStickyHeader\(currentMode:\s*([^)]*)\)", t):
                if p == KART and m.group(1).strip() == "mod":
                    continue
                if p == OYUN and m.group(1).replace(" ", "") == ".core,chrome:.lintel":
                    continue
                if p == LIDER and m.group(1).strip() == ".rank":
                    continue  # liste kendi kabında kayar; kart sabit, çubuk sabit (C3)
                satir = t[:m.start()].count("\n") + 1
                yasa["C5"].append(f"{p.relative_to(KOK)}:{satir} çıplak yapışkan kart «{m.group(1)}»")

    print("X265 YAPIŞKAN KARTLI İTİLEN SAYFADA ÇUBUK İÇERİKTE")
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
    print("✅ yeşil · 5 ekran tabloda, çubuk içerikte / sabit, kart sabitlenen başlık, kalıntı yok")
    return 0


if __name__ == "__main__":
    sys.exit(main())
