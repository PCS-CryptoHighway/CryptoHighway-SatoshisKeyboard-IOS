#!/usr/bin/env python3
"""`import SwiftUI` NÖBETİ — hex dizesi uğruna ViewModel/Service'e SwiftUI girmez;
taşıyıcı Foundation-only kalır; nöbet listesi taşıyıcıdan ÖNCE gelir (sıra mandalı).

═══ NİYE VAR (M1-E · E-1 süpürme (d), arşiv Parti 4 hükmü) ══════════════════
M1-B1 renk süpürmesi altı ViewModel/Service dosyasına yalnız `Color.<token>Hex`
dizesi için `import SwiftUI` sokmuştu. Hüküm: iki adımda çözülür — ① nöbetlerin
KANON'u liste olur (Color.swift + RenkHex.swift) ② hex'ler Foundation-only
taşıyıcıya (`RenkHex`) taşınır, altı import düşer. TERS SIRA KIRMIZI: taşıyıcı
varken nöbet onu kanon saymıyorsa, dizeler "ham kopya" olur ve mandal yalan söyler.

S1 · Altı dosyada `import SwiftUI` YOK.
S2 · `RenkHex.swift` var, `import Foundation` dışında import taşımaz.
S3 · Sıra: `rdl_token_guard.KANON` ve `kanon_hex_guard.RENKHEX` `RenkHex.swift`i anar.
S4 · Altı dosyada `Color.` çağrısı yok (dize `RenkHex.`ten gelir).
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
K = KOK / "CryptoHighway"
ALTI = [
    "Service/LFAStreakReminderScheduler.swift",
    "ViewModel/LFAViewModel.swift",
    "ViewModel/LiveEventsViewModel.swift",
    "ViewModel/QuestHomeViewModel.swift",
    "ViewModel/RefinementViewModel.swift",
    "ViewModel/ShowcaseViewModel.swift",
]
TASIYICI = K / "Extensions&Enums/RenkHex.swift"
NOBETLER = [KOK / "tools/numbers/rdl_token_guard.py", KOK / "tools/numbers/kanon_hex_guard.py"]


def _kod(s: str) -> str:
    return re.sub(r"^[^\S\n]*//.*$", "", re.sub(r"/\*.*?\*/", "", s, flags=re.S), flags=re.M)


def main() -> int:
    hata = []
    for f in ALTI:
        p = K / f
        if not p.is_file():
            hata.append(f"S1 · dosya yok: {f}"); continue
        kod = _kod(p.read_text(encoding="utf-8"))
        if re.search(r"^\s*import SwiftUI\b", kod, flags=re.M):
            hata.append(f"S1 · `import SwiftUI` geri geldi: {f}")
        if re.search(r"\bColor\.", kod):
            hata.append(f"S4 · `Color.` çağrısı (dize RenkHex'ten gelir): {f}")
    if not TASIYICI.is_file():
        hata.append("S2 · RenkHex.swift yok")
    else:
        importlar = re.findall(r"^\s*import (\w+)", _kod(TASIYICI.read_text(encoding="utf-8")), flags=re.M)
        if importlar != ["Foundation"]:
            hata.append(f"S2 · RenkHex.swift Foundation-only değil: {importlar}")
    for n in NOBETLER:
        if "RenkHex.swift" not in n.read_text(encoding="utf-8"):
            hata.append(f"S3 · sıra mandalı: {n.name} RenkHex.swift'i kanon saymıyor (① nöbet listesi ② taşıma)")
    if hata:
        for h in hata:
            print(f"  🔴 {h}")
        print(f"🔴 IMPORT SWIFTUI NÖBETİ KIRMIZI — {len(hata)} bulgu")
        return 1
    print(f"✅ IMPORT SWIFTUI NÖBETİ TEMİZ — {len(ALTI)} dosya SwiftUI'siz · RenkHex Foundation-only · 2 nöbet kanon listesi")
    return 0


sys.exit(main())
