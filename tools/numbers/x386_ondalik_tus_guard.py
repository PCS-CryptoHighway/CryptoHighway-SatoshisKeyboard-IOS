#!/usr/bin/env python3
"""X386 · emir tuş takımının ondalık tuşu uygulama dilinin ayracını basar (2026-11-17, Ajan Z2b)
· mutasyon: x386_ondalik_tus_mutasyon.py

BULGU (son doğrulama 5cedb065 RAPOR-SOZ Y3): Pro › REINFORCE emir sayfası EN ekranda tuş takımının sol alt
ondalık tuşu «,», aynı sayfada tutar «$0.00». Kök: `TerminalNumpad.swift` `keypadData` son sıra `.text(",")` —
tuşun KİMLİĞİ ile ETİKETİ aynı literal; kaynak ne cihaz yereli ne uygulama dili, sabit virgül.
KURAL: KARAR 52 (b) sayı biçimi uygulamanın SEÇİLİ dilinden (`AppLocale.paraDili`), cihaz bölgesinden değil:
TR «,» · EN «.»; tek kaynak `SKParaDili.ondalik` (sayfanın tutarlarını basan `SKSanalDolar` ile aynı ayraç).

  O1 ETİKET — tuş takımında ayraç literali (`.text(",")` / `.text(".")`) yok; ondalık tuşu sabit kimlikle
     (`ondalikKimlik`) kurulur, etiketi `AppLocale.paraDili.ondalik`.
  O2 KİMLİK — `handleTextTap` ve `textColor` aynı kimliğe bakar (kimlik değişip dal ölmesin: tuş rakam dalına düşer).
  O3 DİL — `AppLocale.paraDili` uygulama dilinden (`code`), `Locale.current` değil.
  O4 AYNI TÜR — uygulamada `KeypadItem` / `TerminalNumpad` dışında sabit ayraç basan tuş yok
     (`.text(",")` · `.text(".")` literali Swift'te 0).
  P  swiftc (gerçek `SKSanalDolar.swift`): `SKParaDili.ondalik` EN «.» / TR «,» (kod `tr-TR` dahil); tuşun ayracı
     sayfanın tutar metnindeki ayraçla aynı; tuş takımına bağlı girdilerin çözme kuralı
     (`replacingOccurrences(of: ",", with: ".")`, LongShortSheet · PriceSheet) iki dilin ayracıyla yazılan sayıyı
     aynı değere çözer (12 ‹ayraç› 5 → 12,5) ve tam sayıyı bozmaz.
  V  ÖLÇÜLEBİLİRLİK — dosyalar okunur, swiftc koşar; değilse 🔴.

Kök: `SK_X386_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_X386_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
NUMPAD = UYG / "NewComponents/Terminal/TerminalNumpad.swift"
LOCALE = UYG / "Utils/AppLocale.swift"
EMIR = UYG / "NewComponents/Terminal/LongShortSheet/LongShortSheet.swift"
FIYAT = UYG / "NewComponents/Sheets/PriceSheet.swift"
CEKIRDEK = [UYG / "SK/Cekirdek/SKSayi.swift", UYG / "Extensions&Enums/P1XSymbol.swift", UYG / "Extensions&Enums/TrueScale.swift",
            UYG / "SK/Cekirdek/SKSanalDolar.swift", UYG / "SK/Cekirdek/SKKlavyeMerdiveni.swift",
            UYG / "SK/Uyanis/SKStrikeBicim.swift", UYG / "Extensions&Enums/SymbolFormatting.swift", UYG / "Utils/BuyukHarf.swift"]
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")

PROBE = r'''
import Foundation
func vaka(_ n: Int, _ ad: String, _ s: String, _ b: String) { print(s == b ? "OK \(n) \(ad)" : "FAIL \(n) \(ad): «\(s)» ≠ «\(b)»") }
// Tuş takımına bağlı girdilerin çözme kuralı (LongShortSheet · PriceSheet): virgül noktaya, sonra Double.
func coz(_ t: String) -> String { Double(t.replacingOccurrences(of: ",", with: ".")).map { "\($0)" } ?? "nil" }
@main enum P { static func main() {
  vaka(1, "EN ayraç «.»", SKParaDili(kod: "en").ondalik, ".")
  vaka(2, "TR ayraç «,»", SKParaDili(kod: "tr").ondalik, ",")
  vaka(3, "tr-TR ayraç «,»", SKParaDili(kod: "tr-TR").ondalik, ",")
  vaka(4, "en-TR (cihaz bölgesi TR, dil EN) «.»", SKParaDili(kod: "en-TR").ondalik, ".")
  for (n, d) in [(5, SKParaDili.en), (7, SKParaDili.tr)] {
    let a = d.ondalik
    vaka(n, "\(d) tutar metni aynı ayracı taşır", SKSanalDolar.metin(12.5, dil: d).contains("12" + a + "50") ? "evet" : SKSanalDolar.metin(12.5, dil: d), "evet")
    vaka(n + 1, "\(d) 12‹ayraç›5 çözülür", coz("12" + a + "5"), "12.5")
  }
  vaka(9, "tam sayı bozulmaz", coz("64885"), "64885.0")
  vaka(10, "EN biçimli fiyat (POSIX nokta) çözülür", coz("64885.80"), "64885.8")
  vaka(11, "TR biçimli fiyat çözülür", coz("64885,80"), "64885.8")
}}
'''
VAKA = 11
AYRAC_TUS = re.compile(r'\.text\(\s*"[.,]"\s*\)')


def kodsuz(s: str) -> str:
    out = []
    for l in s.split("\n"):
        if l.strip().startswith("//") or l.strip().startswith("///"):
            continue
        i = l.find("//")
        if i >= 0 and l[:i].count('"') % 2 == 0:
            l = l[:i]
        out.append(l)
    return "\n".join(out)


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError as e:
        yasa["V"].append(f"okunamadı: {p.name} ({e})")
        return ""


def yurut(yasa: dict[str, list[str]]) -> int:
    with tempfile.TemporaryDirectory(prefix="x386-") as t:
        src = Path(t) / "probe.swift"
        src.write_text(PROBE, encoding="utf-8")
        env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
        try:
            d = subprocess.run(["xcrun", "swiftc", "-parse-as-library", *map(str, CEKIRDEK), str(src), "-o", str(Path(t) / "p")],
                               env=env, capture_output=True, text=True, timeout=600)
            if d.returncode != 0:
                hata = [x for x in d.stderr.splitlines() if "error:" in x][:1] or d.stderr.strip().splitlines()[-1:]
                yasa["P"].append(f"swiftc derlenmedi: {hata[0][:200] if hata else ''}")
                return 0
            k = subprocess.run([str(Path(t) / "p")], capture_output=True, text=True, timeout=60)
        except (FileNotFoundError, subprocess.TimeoutExpired) as e:
            yasa["V"].append(f"swiftc koşulamadı: {e}")
            return 0
    satir = k.stdout.splitlines()
    ok = [x for x in satir if x.startswith("OK ")]
    yasa["P"].extend(x for x in satir if not x.startswith("OK "))
    if len(ok) != VAKA and not yasa["P"]:
        yasa["V"].append(f"vakalar eksik ({len(ok)}/{VAKA})")
    return len(ok)


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in ("O1", "O2", "O3", "O4", "P", "V")}
    np = kodsuz(oku(NUMPAD, yasa))
    if np:
        if AYRAC_TUS.search(np):
            yasa["O1"].append("TerminalNumpad: tuş takımında sabit ayraç literali (`.text(\",\")`) — EN ekranda virgül")
        if not re.search(r'static let ondalikKimlik = "[A-Z]+"', np):
            yasa["O1"].append("TerminalNumpad: ondalık tuşunun sabit kimliği (`ondalikKimlik`, harf) yok")
        if ".text(Self.ondalikKimlik)" not in np:
            yasa["O1"].append("TerminalNumpad: son sırada ondalık tuşu `.text(Self.ondalikKimlik)` ile kurulmuyor")
        if not re.search(r"if str == Self\.ondalikKimlik \{ return AppLocale\.paraDili\.ondalik \}", np):
            yasa["O1"].append("TerminalNumpad.keyLabel: ondalık tuşunun etiketi `AppLocale.paraDili.ondalik` değil")
        if not re.search(r"case Self\.ondalikKimlik:", np):
            yasa["O2"].append("TerminalNumpad.handleTextTap: ondalık dalı kimliğe bakmıyor (tuş rakam dalına düşer)")
        if "if str == Self.ondalikKimlik { return .rdlMetin }" not in np:
            yasa["O2"].append("TerminalNumpad.textColor: ondalık tuşu kimlikle eşleşmiyor")
    loc = kodsuz(oku(LOCALE, yasa))
    if loc and not re.search(r"static var paraDili: SKParaDili \{ SKParaDili\(kod: code\) \}", loc):
        yasa["O3"].append("AppLocale.paraDili uygulama dilinden (`code`) okunmuyor")
    for p in (EMIR, FIYAT):
        if '.replacingOccurrences(of: ",", with: ".")' not in kodsuz(oku(p, yasa)):
            yasa["V"].append(f"{p.name}: tuş takımı girdisinin çözme kuralı bulunamadı (P vakaları neyi sınıyor?)")
    taranan = 0
    for f in sorted(UYG.rglob("*.swift")):
        taranan += 1
        t = kodsuz(f.read_text(encoding="utf-8"))
        for i, l in enumerate(t.split("\n"), 1):
            if AYRAC_TUS.search(l) and f != NUMPAD:
                yasa["O4"].append(f"{f.relative_to(KOK)}:{i} sabit ayraç tuşu: {l.strip()[:80]}")
    if taranan < 100:
        yasa["V"].append(f"tarama kör ({taranan} Swift dosyası)")
    vaka = yurut(yasa)
    kirmizi = [f"{k} · {m}" for k, v in yasa.items() for m in v]
    if kirmizi:
        for m in kirmizi:
            print("  🔴", m)
        print(f"🔴 x386_ondalik_tus: {len(kirmizi)} ihlal")
        return 1
    print(f"✅ x386_ondalik_tus: O1 tuş etiketi uygulama dilinin ayracı · O2 kimlik tek · O3 paraDili = uygulama dili · "
          f"O4 {taranan} dosyada sabit ayraç tuşu 0 · P swiftc {vaka}/{VAKA} vaka")
    return 0


if __name__ == "__main__":
    sys.exit(main())
