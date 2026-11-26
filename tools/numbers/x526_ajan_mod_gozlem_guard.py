#!/usr/bin/env python3
"""X526 AJAN MOD GÖZLEMİ — Signal › SK·AI paneli modu kendi diliminden gözler (2026-11-26) · mutasyon: x526_ajan_mod_gozlem_mutasyon.py

Kaynak: sk-orkestra #526 (denetci-3, #476 denetimi). `SKAjanDunyasi` (Signal › SK·AI kökü) paneli
`SKAjanPaneli(mod: SKKabukDurumu.ortak.mod, …)` ile kuruyordu: gözlemsiz okuma. Ajan Signal'deyken modu değiştirince
(`SKAjanDurumu.uygula` `.mod` → `SKKabukDurumu.sec(.terminal, …)` → `mod`) Signal sekmesi kendi dilimini gözler
(`$altPil[.signal]` · çip · açılış, #476) — hiçbiri değişmez, kök gövdesi koşmaz; panelin çerçeve rengi
(`mod == .ranked`) ve `ajan.sor(mod:)` girdisi ESKİ modla kalır. Düzeltme: #476 dilim kalıbı — yalnız `$mod`u
izleyen `SKKabukDilimi.mod`; gözlem yaprakta (`SKAjanDunyaPaneli`), bütün `SKKabukDurumu` gözlenmez (perf, #476).

  A1 BAYAT OKUMA YOK — `SKAjanDunyasi.swift`te `SKKabukDurumu.ortak.mod` okuması 0; panel `mod: dilim.mod` alır.
  A2 YAPRAK DAR GÖZLER — `private struct SKAjanDunyaPaneli` `@ObservedObject private var dilim = SKKabukDilimi.mod`
     taşır ve `SKAjanPaneli(mod: dilim.mod, tamEkran: true, …)` kurar; kök bunu kullanır (`SKAjanDunyaPaneli()`);
     dosyada `SKKabukDurumu`yu `@ObservedObject` / `@StateObject` ile gözleyen yok.
  A3 GÖZLEM YAPRAKTA — `struct SKAjanDunyasi` gövdesi nesne gözlemez, paneli kendisi kurmaz (mod değişince akış
     paneli + jeton kartı koşmaz).
  A4 DİLİM DOĞRU — `SKKabukDilimi` içinde `static let mod: SKKabukDilimi = SKKabukDilimi(SKKabukDurumu.ortak.$mod)`
     ve `var mod: SKMod { SKKabukDurumu.ortak.mod }` (tek kaynak; ikinci gerçeklik yok).
  A5 TETİK YERİNDE — `SKAjanDurumu` `.mod` eylemi `SKKabukDurumu.ortak.sec(.terminal, hedef.rawValue)` (gözlenen alan bu).
  A6 YAZIM YERİNDE (#530) — `SKKabukDurumu.sec(_:_:)` `.terminal` dalında `mod = SKMod(rawValue: deger) ?? mod`
     yazar (blok yorumu `/* … */` da maskelenir); A5 ile zincir uçtan uca çivili: ajan `.mod` → `sec(.terminal, …)`
     → `mod` → `$mod` dilimi → panel.
  V1 ÖLÇÜLEBİLİRLİK — üç dosya okunur, gövdeler bulunur; değilse ⚪ (çıkış 2).

Kök: `SK_X526_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X526_KOK") or Path(__file__).resolve().parents[2])
DUNYA = "CryptoHighway/SK/Terminal/SKAjanDunyasi.swift"
DURUM = "CryptoHighway/SK/Kabuk/SKKabukDurumu.swift"
AJAN = "CryptoHighway/SK/Terminal/SKAjanDurumu.swift"
YASALAR = ["A1", "A2", "A3", "A4", "A5", "A6", "V1"]


def yorumsuz(t: str) -> str:
    return "\n".join(s.split("//", 1)[0] for s in t.splitlines())


def blok(t: str, bas: str) -> str:
    """`bas` ile başlayan ilk süslü bloğun gövdesi (yoksa boş)."""
    i = t.find(bas)
    if i < 0:
        return ""
    j = t.find("{", i + len(bas) - 1)
    if j < 0:
        return ""
    d = 0
    for k in range(j, len(t)):
        if t[k] == "{":
            d += 1
        elif t[k] == "}":
            d -= 1
            if d == 0:
                return t[j + 1:k]
    return ""


def sikis(t: str) -> str:
    return re.sub(r"\s+", "", t)


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in YASALAR}
    try:
        dunya = yorumsuz((KOK / DUNYA).read_text(encoding="utf-8"))
        durum = yorumsuz((KOK / DURUM).read_text(encoding="utf-8"))
        ajan = yorumsuz((KOK / AJAN).read_text(encoding="utf-8"))
    except OSError as e:
        yasa["V1"].append(f"dosya okunamadı: {e.filename}")
        return rapor(yasa)

    kok = blok(dunya, "struct SKAjanDunyasi: View {")
    yaprak = blok(dunya, "struct SKAjanDunyaPaneli: View {")
    dilim = blok(durum, "final class SKKabukDilimi: ObservableObject {")
    uygula = blok(ajan, "private func uygula(")
    sec = blok(durum, "func sec(_ dunya: SKDunya, _ deger: String) {")
    if not kok or not dilim or not uygula or not sec:
        yasa["V1"].append("`SKAjanDunyasi` / `SKKabukDilimi` / `SKAjanDurumu.uygula` / `SKKabukDurumu.sec` gövdesi bulunamadı")
        return rapor(yasa)

    d = sikis(dunya)
    # A1
    if re.search(r"SKKabukDurumu\s*\.\s*ortak\s*\.\s*mod\b", dunya):
        yasa["A1"].append("`SKAjanDunyasi.swift` modu gözlemsiz okuyor (`SKKabukDurumu.ortak.mod`) — ajan modu değiştirince panel bayat kalır")
    for m in re.finditer(r"SKAjanPaneli\(mod:([^,]+),", d):
        if m.group(1) != "dilim.mod":
            yasa["A1"].append(f"panel modu `{m.group(1)}`dan alıyor — `dilim.mod` değil")
    if "SKAjanPaneli(" not in d:
        yasa["A1"].append("dosyada `SKAjanPaneli` kurulmuyor — Signal › SK·AI paneli kayıp")

    # A2
    if re.search(r"@(ObservedObject|StateObject)\b[^\n]*\bSKKabukDurumu\b", dunya):
        yasa["A2"].append("`SKKabukDurumu`nun TAMAMI gözleniyor — her kabuk yazımında panel koşar (#476 perf)")
    if not yaprak:
        yasa["A2"].append("`private struct SKAjanDunyaPaneli: View` yok")
    else:
        y = sikis(yaprak)
        if "@ObservedObjectprivatevardilim=SKKabukDilimi.mod" not in y:
            yasa["A2"].append("yaprak mod dilimini gözlemiyor (`@ObservedObject private var dilim = SKKabukDilimi.mod`)")
        if "SKAjanPaneli(mod:dilim.mod,tamEkran:true," not in y:
            yasa["A2"].append("yaprak paneli `mod: dilim.mod, tamEkran: true` ile kurmuyor")
        if "privatestructSKAjanDunyaPaneli:View{" not in d:
            yasa["A2"].append("yaprak `private struct` değil")
    if "SKAjanDunyaPaneli()" not in sikis(kok):
        yasa["A2"].append("kök yaprağı kullanmıyor (`SKAjanDunyaPaneli()`)")

    # A3
    if re.search(r"@(ObservedObject|StateObject)\b", kok):
        yasa["A3"].append("`SKAjanDunyasi` gövdesi bir nesne gözlüyor — mod değişince akış paneli + jeton kartı da koşar")
    if "SKAjanPaneli(" in sikis(kok):
        yasa["A3"].append("kök paneli kendisi kuruyor — gözlem yaprakta değil")

    # A4
    s = sikis(dilim)
    if "staticletmod:SKKabukDilimi=SKKabukDilimi(SKKabukDurumu.ortak.$mod)" not in s:
        yasa["A4"].append("mod dilimi yalnız `$mod`u izlemiyor (`static let mod: SKKabukDilimi = SKKabukDilimi(SKKabukDurumu.ortak.$mod)`)")
    if "varmod:SKMod{SKKabukDurumu.ortak.mod}" not in s:
        yasa["A4"].append("`SKKabukDilimi.mod` tek kaynaktan modu döndürmüyor")

    # A5
    if "case.mod(lethedef):SKKabukDurumu.ortak.sec(.terminal,hedef.rawValue)" not in sikis(uygula):
        yasa["A5"].append("ajanın `.mod` eylemi `SKKabukDurumu.ortak.sec(.terminal, hedef.rawValue)` değil — gözlenen alanla bağ koptu")

    # A6 — sec(.terminal, …) modu yazar (blok yorumları da maskelenir; gövdede dize yok)
    sg = sikis(re.sub(r"/\*.*?\*/", "", sec, flags=re.S))
    if "elseifdunya==.terminal{mod=SKMod(rawValue:deger)??mod}" not in sg:
        yasa["A6"].append("`SKKabukDurumu.sec(.terminal, …)` modu yazmıyor (`mod = SKMod(rawValue: deger) ?? mod`) — ajan tetiği gözlenen alana ulaşmaz")

    return rapor(yasa)


def rapor(yasa: dict[str, list[str]]) -> int:
    print("X526 AJAN MOD GÖZLEMİ (Signal › SK·AI)")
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
    print("✅ yeşil · Signal › SK·AI paneli modu kendi diliminden gözler · bütün kabuk gözlenmez · gözlem yaprakta · ajan tetiği yerinde · sec(.terminal) modu yazar")
    return 0


if __name__ == "__main__":
    sys.exit(main())
