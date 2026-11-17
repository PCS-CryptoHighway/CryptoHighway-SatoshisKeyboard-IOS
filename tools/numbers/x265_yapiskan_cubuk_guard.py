#!/usr/bin/env python3
"""X265 YAPIŞKAN KARTLI İTİLEN SAYFADA ÇUBUK İÇERİKTE (2026-11-15) · mutasyon: x265_yapiskan_cubuk_mutasyon.py

Kök (X258 taraması, `X258-kare/sonra/en-pro-streak-orta.png`): `LFAModeStickyHeader` kaydırma kabının ÜSTÜNDE sabit
duruyordu; SK itilen ekranında üst çubuk inset'ti ve içerikle kayıp gidince yerinde ≈90 pt boş bant kalıyordu (kap
yukarı genişleyemez). Karar (orkestra b194c933, X258 önerisi): Pro kökünün `cubukIcerikte` emsali itilen ekrana
genelleşir — çubuk kaydırma kabının ilk çocuğu, kart sabitlenen bölüm başlığı, kabuk yalnız saat şeridini bindirir.

  C1 TABLO — `MainFlowRouter.Screen.skCubukIcerikte`: `.streakHub, .lfaCoreSettings, .lfaLaser, .tutorials` ve
     `.leaderBoard(context == .lfa)` true; X400 (27. denetim şart 1 a) `.market` true — Piyasa çubuğu kendi başında
     çizer (`x400_piyasa_dokunus_guard` K); başkası false (`default: return false`). `return true` taşıyan satırların
     üye kümesi TAM bu (eksik de fazla da 🔴).
  C2 KABUK — `SKItilenKabuk` `cubukIcerikte` taşır, ortama yazar; `content` tek kez: saat şeridi bindirmesi
     `if cubukIcerikte`, çubuk inset'i `if !cubukIcerikte`; `skRotaHedefleri` tabloyu geçirir.
  C3 SAYFALAR — Streak · LFAGame · LFA Laser · Tutorials yapışkan kartı yalnız `LFAYapiskanIcerik(mod: …)` ile, bir
     `ScrollView` gövdesinde çizer (kabın üstünde çıplak `LFAModeStickyHeader` yok); LeaderBoard (liste kendi
     kabında kayar) çubuğu `if skCubukIcerikte { SKCamCubuk(…) }` ile sabit çizer.
  C4 GENELLEME — `LFAYapiskanIcerik`: `LazyVStack(…, pinnedViews: [.sectionHeaders])`, `if cubukIcerikte`
     `SKCamCubuk(dunya: dunya, etkinCip: etkinCip)` bölümden ÖNCE (çip ortamdan, `skEtkinCip`), bölüm başlığı
     `LFAModeStickyHeader(currentMode: mod)`.
  C5 KALINTI YOK — `LFAYapiskanIcerik` dışında çıplak `LFAModeStickyHeader(currentMode:` yalnız LFA Play'de
     (`.core, chrome: .lintel` — kaydırmayan oyun sahnesi, çubuk kaymaz) ve LeaderBoard'da (`.rank`, çubuk sabit).
  C6 KÖK ÇİPİ — aynı sayfalar dünya kökünde ÇİP olarak da açılır (Pro › STREAK, Train › TUTORIALS / LFA
     EQUIPMENT / LFA LASER; `X258-kare/x265-sonra/*-orta`: çubuk inset kalınca kart çubuğun eski yerine yapışıyor,
     içerik kartın üstünden akıyordu). `SKRayKoku.cubukIcerikte` çip → yol → `ekranlar[yol]?.skCubukIcerikte`
     (tek tablo); `SKKokKabuk` kökün `cubukIcerikte`sine `|| SKRayKoku.cubukIcerikte(…)` ekler; `SKKabuk` seçili
     çipi ortama yazar (`skEtkinCip`). KARAR 161 g · X289: `SKItilenKabuk` kökün çipini DEĞİL kendi `etkinCip`ini
     yazar (varsayılan `nil` = çekmeceden itilen, çipsiz ray); `skRotaHedefleri` onu tek tablodan geçirir
     (`Screen.skItilenCipi`: ders → LESSONS, yollar → PATHS; ayrıntı `x289_kabuk_guard` C).
  C7 SEÇİLİ ÇİP GÖRÜNÜR — içerikteki çubuk sayfayla yeni doğar; ray ilk görünüşte seçili çipe en az kaydırır
     (`ScrollViewReader` · çip `.id(cip.id)` · `onAppear` `scrollTo(etkinCip, anchor: nil)`), yoksa ray başa döner
     ve seçili çip ekran dışında kalır (`x265-sonra/tr-train-tutorials-ust`).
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
RAY = UYG / "SK" / "Ekranlar" / "SKRayKoku.swift"
KOKK = UYG / "SK" / "Kabuk" / "SKKokKabuk.swift"
RAYS = UYG / "SK" / "Kabuk" / "SKRaySatiri.swift"
OYUN = UYG / "View" / "Main" / "Game" / "LFAPlayView.swift"
YASALAR = ("C1", "C2", "C3", "C4", "C5", "C6", "C7", "V1")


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
            uyeler = sorted(u for g_ in re.findall(r"case\s+([^:\n]+):\s*return\s+true", t)
                            for u in re.findall(r"\.(\w+)", g_))
            if not re.search(r"default:\s*return\s+false", t) \
                    or uyeler != sorted(["streakHub", "lfaCoreSettings", "lfaLaser", "tutorials", "market"]):
                yasa["C1"].append(f"tablo başka ekranları da true sayıyor ya da biri düştü (çubuk görünmez kalır): {uyeler}")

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
        if not re.search(r"\.modifier\(SKItilenKabuk\(dunya: dunya, cubukIcerikte: ekran\.skCubukIcerikte\b", kabuk):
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
            c = re.search(r"if\s+cubukIcerikte\s*\{\s*SKCamCubuk\(dunya:\s*dunya,\s*etkinCip:\s*etkinCip\)\s*\}", t)
            if not re.search(r"@Environment\(\\\.skEtkinCip\)\s+private\s+var\s+etkinCip", t):
                yasa["C4"].append("çubuğun seçili çipi ortamdan (`skEtkinCip`) okunmuyor")
            s_ = t.find("Section {")
            if not c:
                yasa["C4"].append("içerikte modda çubuk çizilmiyor")
            elif s_ < 0 or c.start() > s_:
                yasa["C4"].append("çubuk bölümden sonra (kartın altında kalır)")
            # X311 · G19: başlık yapışıkken zemin alır (`x311_classic_kucukler_guard` G19) — kart aynı, değiştiriciler serbest.
            if not re.search(r"header:\s*\{\s*LFAModeStickyHeader\(currentMode:\s*mod\)", t):
                yasa["C4"].append("bölüm başlığı yapışkan kart değil")

    # C6 — kök çipi
    ray, kokk = oku(RAY, yasa), oku(KOKK, yasa)
    if ray:
        g = govde(ray, "static func cubukIcerikte(dunya: SKDunya, pilDegeri: String, cip: String?) -> Bool {")
        if g is None:
            yasa["V1"].append("`SKRayKoku.cubukIcerikte` bulunamadı")
        else:
            t = g[1]
            if "let ekran = ekranlar[yol]" not in t or not re.search(r"return\s+ekran\.skCubukIcerikte", t):
                yasa["C6"].append("`SKRayKoku.cubukIcerikte` çipi ekran tablosundan (`skCubukIcerikte`) okumuyor")
            if re.search(r"return\s+true", t):
                yasa["C6"].append("`SKRayKoku.cubukIcerikte` koşulsuz true dönüyor")
    if kokk:
        if not re.search(r"cubukIcerikte:\s*\(dunya == \.pro && durum\.rayCipi\[\.pro\] == nil\)\s*\|\|\s*"
                         r"SKRayKoku\.cubukIcerikte\(dunya:\s*dunya,\s*pilDegeri:\s*pilDegeri,\s*cip:\s*durum\.rayCipi\[dunya\]\)", kokk):
            yasa["C6"].append("`SKKokKabuk` kök çipinin yapışkan kartını saymıyor (`|| SKRayKoku.cubukIcerikte(…)`)")
    if kabuk:
        g = govde(kabuk, "struct SKKabuk: ViewModifier")
        if g is None or ".environment(\\.skEtkinCip, etkinCip)" not in g[1]:
            yasa["C6"].append("kök kabuk seçili çipi ortama yazmıyor (`skEtkinCip`)")
        # KARAR 161 g · X289: itilen kabuk kökün çipini değil KENDİ çipini yazar; varsayılan nil (çekmece).
        g = govde(kabuk, "struct SKItilenKabuk: ViewModifier")
        if g is None or ".environment(\\.skEtkinCip, etkinCip)" not in g[1] \
                or not re.search(r"var\s+etkinCip:\s*String\?\s*=\s*nil", g[1]):
            yasa["C6"].append("itilen kabuk kendi çipini (`etkinCip`, varsayılan nil) ortama yazmıyor — kökün çipi sızar")
        if not re.search(r"\.modifier\(SKItilenKabuk\([^)]*etkinCip:\s*ekran\.skItilenCipi\)\)", kabuk):
            yasa["C6"].append("`skRotaHedefleri` itilen ekranın çipini tablodan (`skItilenCipi`) geçirmiyor")

    # C7 — seçili çip görünür doğar
    rays = oku(RAYS, yasa)
    if rays:
        g = govde(rays, "struct SKRaySatiri: View")
        b = govde(g[1], "var body: some View {") if g else None
        if b is None:
            yasa["V1"].append("`SKRaySatiri.body` bulunamadı")
        else:
            t = b[1]
            if not re.search(r"ScrollViewReader\s*\{\s*ray\s+in\s*ScrollView\(\.horizontal", t):
                yasa["C7"].append("ray `ScrollViewReader` içinde değil")
            if not re.search(r"cipDugmesi\(cip\)\s*\.id\(cip\.id\)", t):
                yasa["C7"].append("çip düğmesi kimlik (`.id(cip.id)`) taşımıyor — `scrollTo` hedef bulamaz")
            if not re.search(r"\.onAppear\s*\{\s*if let etkinCip \{ ray\.scrollTo\(etkinCip, anchor: nil\) \}\s*\}", t):
                yasa["C7"].append("ray ilk görünüşte seçili çipe en az kaydırmıyor (`scrollTo(etkinCip, anchor: nil)`)")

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
    print("✅ yeşil · 5 ekran tabloda, kök çipi de sayılır, çubuk içerikte / sabit, kart sabitlenen başlık, kalıntı yok")
    return 0


if __name__ == "__main__":
    sys.exit(main())
