#!/usr/bin/env python3
"""X336 KAPSÜL HÜCRESİ — mutasyon koşusu (2026-11-16) · tools/numbers/x336_kapsul_hucre_guard.py

Nöbetin okuduğu dosyanın GEÇİCİ kopyası bozulur; nöbet `SK_X336_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI
olmalı. KONTROL yeşil kalır. Depoya YAZILMAZ. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x336_kapsul_hucre_guard.py"
NAV = "CryptoHighway/SK/Kabuk/SKAltNavigator.swift"
DUNYA = "CryptoHighway/SK/Kabuk/SKDunya.swift"

MUTANTLAR = [
    ("M1 dokunma şekli düşer (eski kusur: yalnız ikon + ad)", "            .contentShape(Self.hucreSekli(d))\n", "", "H"),
    ("M2 hücre tam boyu almaz (üst / alt bant ölü)", "            .frame(maxHeight: .infinity)\n", "", "H"),
    ("M3 şekil hapın önüne geçer (hap boyu değişir)",
     "            .background {\n                if secili {",
     "            .frame(maxHeight: .infinity)\n            .background {\n                if secili {", "H"),
    ("M4 şekil kapsülün bandı değil (yalnız orta yarı)",
     "y: r.midY - yari, width: r.width + sol + sag, height: 2 * yari)",
     "y: r.midY - yari / 2, width: r.width + sol + sag, height: yari)", "H"),
    ("M15 sol köşe kesilmez (Fun köşe dışını alır)", "let solR: CGFloat = sol > 0 ? yari : 0", "let solR: CGFloat = 0", "K"),
    ("M16 sağ köşe kesilmez (Pro köşe dışını alır)", "let sagR: CGFloat = sag > 0 ? yari : 0", "let sagR: CGFloat = 0", "K"),
    ("M17 şekil yeniden dikdörtgen", "        return UnevenRoundedRectangle(", "        return Path(bant)\n        _ = UnevenRoundedRectangle(", "K"),
    ("M18 yarıçap kapsülden kopar", "yari: normalize(Self.yukseklik) / 2)", "yari: 20)", "K"),
    ("M19 köşe biçimi sürekli (çizilen Capsule dairesel)", "style: .circular).path(in: bant)", "style: .continuous).path(in: bant)", "K"),
    ("M5 Fun'ın solu iç kenara uzanmaz", "sol: d == SKDunya.allCases.first ? pay : 0", "sol: 0", "U"),
    ("M6 Pro'nun sağı iç kenara uzanmaz", "sag: d == SKDunya.allCases.last ? pay : 0", "sag: 0", "U"),
    ("M7 yan pay sabitten kopar", ".padding(.horizontal, normalizeWidth(Self.icPay))", ".padding(.horizontal, normalizeWidth(6))", "U"),
    ("M8 hücreler arası boşluk doğar", "HStack(spacing: 0) {\n            ForEach", "HStack(spacing: 4) {\n            ForEach", "U"),
    ("M9 iç pay 4 değil", "static let icPay: CGFloat = 4", "static let icPay: CGFloat = 2", "U"),
    ("M10 küçülme oranı değişir", "static let kucukOran: CGFloat = 0.84", "static let kucukOran: CGFloat = 0.9", "G"),
    ("M11 ölçek çapası kayar", "anchor: .center)", "anchor: .bottom)", "G"),
    ("M12 hap yerleşimi değişir", ".frame(maxWidth: .infinity, minHeight: 44)", ".frame(maxWidth: .infinity, minHeight: 52)", "G"),
    ("M13 dokunuş kesilir", "        .buttonStyle(.plain)\n", "        .buttonStyle(.plain)\n        .allowsHitTesting(true)\n", "G"),
    ("M14 dünya sayısı okunamaz (beş hücre ölçülmedi)", None, None, "V1"),
    ("KONTROL yorum satırı", "    /// X336 · hücrenin dokunma şekli:", "    /// X336 · hücrenin dokunma şekli (kontrol):", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X336_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=120)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x336-mut-") as d:
        kopya = Path(d)
        hedef = kopya / NAV
        hedef.parent.mkdir(parents=True)
        shutil.copy2(KOK / NAV, hedef)
        shutil.copy2(KOK / DUNYA, kopya / DUNYA)
        k, c = kos(kopya)
        print(f"M0 temiz kopya exit={k}  {c.splitlines()[-1][:110] if c else ''}")
        if k != 0:
            print(c)
            return 1
        t = hedef.read_text(encoding="utf-8")
        for ad, eski, yeni, beklenen in MUTANTLAR:
            if eski is None:
                dp = kopya / DUNYA
                dt = dp.read_text(encoding="utf-8")
                dp.unlink()
                k, c = kos(kopya)
                dp.write_text(dt, encoding="utf-8")
                ok = k != 0 and any(l.strip().startswith(beklenen + " ") for l in c.splitlines())
                tamam += ok
                print(f"{'✅' if ok else '🔴'} {ad} → exit={k} ({beklenen}) {c.splitlines()[-1][:100] if c else ''}")
                continue
            if eski not in t:
                print(f"🔴 {ad}: çapa yok")
                continue
            hedef.write_text(t.replace(eski, yeni, 1), encoding="utf-8")
            k, c = kos(kopya)
            hedef.write_text(t, encoding="utf-8")
            son = c.splitlines()[-1][:100] if c else ""
            ok = (k == 0) if beklenen is None else (k != 0 and any(l.strip().startswith(beklenen + " ") for l in c.splitlines()))
            tamam += ok
            print(f"{'✅' if ok else '🔴'} {ad} → exit={k} {('(' + beklenen + ')') if beklenen else '(kontrol)'} {son}")
    print(f"TOPLAM {tamam}/{len(MUTANTLAR)}")
    return 0 if tamam == len(MUTANTLAR) else 1


if __name__ == "__main__":
    raise SystemExit(main())
