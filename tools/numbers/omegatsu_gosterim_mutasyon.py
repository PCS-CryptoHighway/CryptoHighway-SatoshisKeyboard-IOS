#!/usr/bin/env python3
"""omegatsu_gosterim_guard MUTASYON SINAVI (iOS Blok 315, KARAR 109).

Her bilinçli bozma 🔴, kontroller ✅. iOS dosyaları bayt bayt geri yazılır;
Server dosyaları ASLA yazılmaz: üç Server dosyası geçici bir kopyaya alınır
ve nöbet o kopyaya `CHW_SERVER` ile bakar (kaynak kök `SK_SUNUCU_WORKTREE`).
Kullanım: SK_SUNUCU_WORKTREE=Server-kunye-ucu-313 python3 tools/numbers/omegatsu_gosterim_mutasyon.py
"""
from __future__ import annotations

import os
import pathlib
import shutil
import subprocess
import sys
import tempfile

KOK = pathlib.Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools" / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

NOBET = KOK / "tools" / "numbers" / "omegatsu_gosterim_guard.py"
UYG = KOK / "CryptoHighway"
MODEL = UYG / "Model" / "LFAEquipment.swift"
VM = UYG / "ViewModel" / "LFAViewModel.swift"
KUNYE = UYG / "Components" / "Inventory" / "KunyeUcBlok.swift"
FORGE = UYG / "View" / "Main" / "Forge" / "QuantumForgeView.swift"
ANTEROOM = UYG / "Components" / "LFAGame" / "Anteroom" / "AnteroomShortlist.swift"
SRV_DOSYALAR = ("src/features/items/item.blueprint.ts", "src/features/lfa/lfa.service.ts",
                "src/features/lfa/lfa.redis.ts")
BP, SVC, REDIS = SRV_DOSYALAR

# (ad, hedef, eski, yeni, beklenen kırmızı). hedef: Path (iOS) ya da "srv:<göreli>".
MUTASYON = [
    ("M1 OMEGATSU taban 1'e döner («L+1»)", MODEL,
     "        case .omegatsuMaster: return 0\n", "        case .omegatsuMaster: return 1\n", True),
    ("M2 OMEGATSU minStat düşer (L0 = 0)", MODEL,
     "        case .omegatsuMaster: return 1\n        case .ultimateMaster, .apsMaster, .fireMaster, .atackMaster: return nil\n",
     "        case .omegatsuMaster: return nil\n        case .ultimateMaster, .apsMaster, .fireMaster, .atackMaster: return nil\n", True),
    ("M3 computeStat tabanı yok sayar", MODEL,
     "        return max(taban, deger)\n", "        _ = taban\n        return deger\n", True),
    ("M4 künye kendi formülüne döner", KUNYE,
     "        case .atackMaster, .apsMaster, .omegatsuMaster, .fireMaster, .ultimateMaster:\n",
     "        case .omegatsuMaster:\n            return max(1, lvl)\n        case .atackMaster, .apsMaster, .fireMaster, .ultimateMaster:\n", True),
    ("M5 LFAViewModel kendi «L+1» formülü", VM,
     "        return ItemBlueprint.omegatsuMaster.computeStat(level: level)\n",
     "        return Double(level + 1)\n", True),
    ("M6 Forge kazanç satırı taslağı okumaz", FORGE,
     "taslak.statDeltaMetni(from: preview.currentLevel,", "taslak.statDeltaMetni(from: preview.nextLevel - 1 + 0 * preview.currentLevel,", True),
    ("M7 Anteroom sırası başka formül", ANTEROOM,
     ".sorted { kind.computeStat(level: $0.level ?? 0) > kind.computeStat(level: $1.level ?? 0) }",
     ".sorted { ($0.level ?? 0) + 1 > ($1.level ?? 0) + 1 }", True),
    ("M8 FIRE komşusu kıpırdar (taban 1)", MODEL,
     "        case .fireMaster: return 0\n        case .atackMaster: return 0\n        }\n    }\n\n    var standardScaling",
     "        case .fireMaster: return 1\n        case .atackMaster: return 0\n        }\n    }\n\n    var standardScaling", True),
    ("M9 Server blueprint minStats düşer", "srv:" + BP,
     "    minStats: { omegatsuMultiplier: 1 },\n", "", True),
    ("M10 Server motoru «L+1» uygular", "srv:" + REDIS,
     "BigInt(Math.max(1, omegatsuItemMul))", "BigInt(omegatsuItemMul + 1)", True),
    ("M11 Server lfa.service ham seviye satırı değişir", "srv:" + SVC,
     "effects.mugetsuMultiplier = Math.max(effects.mugetsuMultiplier, level)",
     "effects.mugetsuMultiplier = Math.max(effects.mugetsuMultiplier, level + 1)", True),
    ("C1 yorumda «level + 1» serbest", MODEL,
     "    /// Stat TABANI", "    /// (eski: level + 1)\n    /// Stat TABANI", False),
    ("C2 Server blueprint yorumu serbest", "srv:" + BP,
     "  OMEGATSU_MASTER: {\n", "  // not: level + 1 eski gösterimdi\n  OMEGATSU_MASTER: {\n", False),
    ("C3 ölçek `1.0` yazımı serbest", MODEL,
     "        case .omegatsuMaster: return 0\n", "        case .omegatsuMaster: return 0.0\n", False),
]


def kos(srv_kopya: pathlib.Path) -> bool:
    env = {k: v for k, v in os.environ.items() if k not in ("SK_SUNUCU_WORKTREE", "CHW_SERVER")}
    env["CHW_SERVER"] = str(srv_kopya)
    env.setdefault("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env).returncode != 0


def main() -> int:
    kaynak = ortak_kok("ev")
    with tempfile.TemporaryDirectory(prefix="chw-omegatsu-mut-") as d:
        kopya = pathlib.Path(d)
        for g in SRV_DOSYALAR:
            (kopya / g).parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(kaynak / g, kopya / g)
        if kos(kopya):
            print("🔴 taban kırmızı — mutasyon koşulmaz")
            return 1
        hata, gecen = [], 0
        for ad, hedef, eski, yeni, kirmizi in MUTASYON:
            dosya = kopya / hedef[4:] if isinstance(hedef, str) else hedef
            asil = dosya.read_bytes()
            metin = asil.decode("utf-8")
            if metin.count(eski) != 1:
                hata.append(f"{ad}: çapa {metin.count(eski)} kez (1 olmalı)")
                continue
            try:
                dosya.write_text(metin.replace(eski, yeni), encoding="utf-8")
                sonuc = kos(kopya)
            finally:
                dosya.write_bytes(asil)
            if sonuc == kirmizi:
                gecen += 1
                print(f"  ✓ {ad} → {'🔴' if sonuc else '✅'}")
            else:
                hata.append(f"{ad}: beklenen {'🔴' if kirmizi else '✅'}, çıkan {'🔴' if sonuc else '✅'}")
        if kos(kopya):
            hata.append("geri alma sonrası nöbet kırmızı")
    kirmizi_n = sum(1 for m in MUTASYON if m[4])
    if hata:
        print(f"🔴 omegatsu_gosterim mutasyon {gecen}/{len(MUTASYON)}")
        for h in hata:
            print("   ·", h)
        return 1
    print(f"✅ omegatsu_gosterim mutasyon {gecen}/{len(MUTASYON)} "
          f"({kirmizi_n} kırmızı + {len(MUTASYON) - kirmizi_n} kontrol yeşil; geri alma sonrası ✅)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
