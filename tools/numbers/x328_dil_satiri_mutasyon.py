#!/usr/bin/env python3
"""X328 DİL SATIRI — mutasyon koşusu (2026-11-16) · tools/numbers/x328_dil_satiri_guard.py

Nöbetin okuduğu Swift ağacının GEÇİCİ kopyası bozulur; nöbet `SK_X328_KOK=<kopya>` ile koşar ve beklenen yasayla
KIRMIZI olmalı. KONTROL yeşil kalır. Depoya YAZILMAZ. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x328_dil_satiri_guard.py"
DIL = "CryptoHighway/NewComponents/Settings/ChooseLanguageView.swift"
YENI_KALIP = "CryptoHighway/NewComponents/Settings/X328MutantSecim.swift"

RADYO = '''import SwiftUI
struct X328MutantSecim: View {
    var secili = false
    var body: some View {
        HStack {
            Text("A")
            Spacer()
            Button {
            } label: {
                if secili {
                    Image("checkGreen")
                } else {
                    Circle()
                }
            }
        }
    }
}
'''

ESKI_DAIRE_ONCE = """                    Spacer()

                    if isSelected {"""
ESKI_DAIRE_SONRA = """                    Spacer()

                    Button { sec() } label: { Circle().frame(width: 24, height: 24) }

                    if isSelected {"""

MUTANTLAR = [
    ("M1 contentShape düşer (Spacer boşluğu ölü)", DIL, "        .contentShape(Rectangle())\n", "", "S"),
    ("M2 satır onTapGesture'a döner", DIL, "        .contentShape(Rectangle())\n    }\n}",
     "        .contentShape(Rectangle())\n        .onTapGesture { sec() }\n    }\n}", "S"),
    ("M3 satır sessiz action çağırır", DIL, "        Button {\n            sec()\n        } label: {",
     "        Button {\n            action()\n        } label: {", "E"),
    ("M4 sec() sesi düşer", DIL, "        SFXManager.shared.playEnhanced(.success, haptic: .successPop)\n        action()\n    }",
     "        action()\n    }", "E"),
    ("M5 merdiven stili düşer", DIL, "        .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven\n", "        .buttonStyle(.plain)\n", "S"),
    ("M6 VoiceOver seçili hâli düşer", DIL, "        .accessibilityAddTraits(isSelected ? .isSelected : [])\n", "", "S"),
    ("M7 ikinci (iç) düğme doğar", DIL, ESKI_DAIRE_ONCE, ESKI_DAIRE_SONRA, "S"),
    ("M8 düğme yalnız bayrağı sarar", DIL, "        } label: {\n            satir\n        }",
     "        } label: {\n            Image(flagName)\n        }", "S"),
    ("M9 English satırı bileşensiz", DIL, "                    ChooseLanguageItem(\n                        flagName: \"en-flag\"",
     "                    ChooseLanguageItemEski(\n                        flagName: \"en-flag\"", "R"),
    ("M10 yeni radyo kalıbı satırsız doğar", None, None, RADYO, "R"),
    ("KONTROL yorum satırı", DIL, "    /// Satırın tek seçim eylemi", "    /// Satırın tek seçim eylemi · kontrol", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X328_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=300)
    return p.returncode, (p.stdout + p.stderr).strip()


def yalniz_swift(dizin: str, adlar: list[str]) -> list[str]:
    return [a for a in adlar if not os.path.isdir(os.path.join(dizin, a)) and not a.endswith(".swift")]


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x328-mut-") as d:
        kopya = Path(d)
        shutil.copytree(KOK / "CryptoHighway", kopya / "CryptoHighway", ignore=yalniz_swift)
        k, c = kos(kopya)
        print(f"M0 temiz kopya exit={k}  {c.splitlines()[-1][:110] if c else ''}")
        if k != 0:
            print(c)
            return 1
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            if dosya is None:
                p = kopya / YENI_KALIP
                p.write_text(yeni, encoding="utf-8")
                k, c = kos(kopya)
                p.unlink()
            else:
                p = kopya / dosya
                t = p.read_text(encoding="utf-8")
                if eski not in t:
                    print(f"🔴 {ad}: çapa yok ({dosya})")
                    continue
                p.write_text(t.replace(eski, yeni, 1), encoding="utf-8")
                k, c = kos(kopya)
                p.write_text(t, encoding="utf-8")
            son = c.splitlines()[-1][:100] if c else ""
            ok = (k == 0) if beklenen is None else (k != 0 and any(l.strip().startswith(beklenen + " ") for l in c.splitlines()))
            tamam += ok
            print(f"{'✅' if ok else '🔴'} {ad} → exit={k} {('(' + beklenen + ')') if beklenen else '(kontrol)'} {son}")
    print(f"TOPLAM {tamam}/{len(MUTANTLAR)}")
    return 0 if tamam == len(MUTANTLAR) else 1


if __name__ == "__main__":
    raise SystemExit(main())
