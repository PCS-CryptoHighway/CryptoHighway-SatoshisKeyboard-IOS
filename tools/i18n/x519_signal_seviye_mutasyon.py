"""
`x519_signal_seviye_guard` mutasyon sınavı (#519 · #525).

Kaynağı GEÇİCİ bir kopyaya alır (Signal klasörü + Color.swift + iki tablo + sunucunun tek dosyası; çalışma ağacına
yazmaz), her mutasyonu tek tek uygular ve nöbetin KIRMIZI döndüğünü ölçer. Mutasyonsuz kopya YEŞİL olmalı;
kontrol mutantı (yorum içi literal) YEŞİL kalmalı. Çapa tek değilse «KURULAMADI».
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

KOK = Path(__file__).resolve().parents[2]
SIG = "CryptoHighway/Components/Signal"
SB = f"{SIG}/SignalStreakBar.swift"
CL = "CryptoHighway/Extensions&Enums/Color.swift"
EN = "CryptoHighway/Localization/en.lproj/Localizable.strings"
TR = "CryptoHighway/Localization/tr.lproj/Localizable.strings"
SV = "sunucu/src/features/mission/mission.progress.service.ts"
DOSYALAR = tuple(sorted(f"{SIG}/{p.name}" for p in (KOK / SIG).glob("*.swift"))) + (CL, EN, TR)

MUTASYONLAR = [
    ("M1 #519 seviye 3 sabit «Gold»a döner (S1 · S2)", SB, 'case 3: return AppLocale.t("signal.level.name.3")',
     'case 3: return "Gold"'),
    ("M2 #519 seviye 1 sabit «Bronze» (S1)", SB, 'case 1: return AppLocale.t("signal.level.name.1")',
     'case 1: return "Bronze"'),
    ("M3 #519 seviye 3 para birimi «Gold» anahtarına bağlanır (S2)", SB,
     'case 3: return AppLocale.t("signal.level.name.3")', 'case 3: return AppLocale.t("Gold")'),
    ("M4 #525 seviye 4 dalı silinir (S2)", SB, '        case 4: return AppLocale.t("signal.level.name.4")\n', ''),
    ("M5 #525 default sessizce Bronze adına düşer (S5)", SB, "default: return nil\n        }\n    }\n\n    private var levelColor",
     'default: return AppLocale.t("signal.level.name.1")\n        }\n    }\n\n    private var levelColor'),
    ("M6 #525 renk 4 bronza düşer (S4)", CL, "case 4: return tierUltimate", "case 4: return madalyaBronz"),
    ("M7 #525 renk default bronz (S5)", CL, "case 1: return madalyaBronz\n        default: return nil",
     "case 1: return madalyaBronz\n        default: return madalyaBronz"),
    ("M8 levelColor nötr yerine bronza düşer (S4 · S5)", SB, "?? Color.rdlSoluk", "?? Color.madalyaBronz"),
    ("M9 çip adı koşulsuz (S5)", SB, "if let levelName {\n                Text(levelName)",
     "do {\n                Text(levelName ?? \"\")"),
    ("M10 TR seviye 2 çevrilir (S3 TR = EN)", TR, '"signal.level.name.2" = "Silver";', '"signal.level.name.2" = "Gümüş";'),
    ("M11 EN seviye 4 anahtarı silinir (S3)", EN, '"signal.level.name.4" = "Ultimate";\n', ''),
    ("M12 TR seviye 1 çift kayıt (S3)", TR, '"signal.level.name.1" = "Bronze";\n',
     '"signal.level.name.1" = "Bronze";\n"signal.level.name.1" = "Bronze";\n'),
    ("M13 Signal'in başka dosyasına «Ultimate» literali (S1)", f"{SIG}/SignalStreakBar.swift",
     'Text(levelName)', 'Text(levelName + "Ultimate")'),
    ("M14 sunucu seviye 5 üretir (S6 parite)", SV, "if (paidTier === 4) return 4;",
     "if (paidTier === 5) return 5;\n  if (paidTier === 4) return 4;"),
    ("M15 sunucu Ultimate dalı kalkar (S6 parite)", SV, "if (paidTier === 4) return 4;", ""),
]
KONTROLLER = [
    ("K1 yorum içi «Bronze» literali serbest", SB, "    private var levelColor: Color {",
     '    // eski: "Bronze"\n    private var levelColor: Color {'),
]


def uygula(gecici: Path, rel: str, eski: str, yeni: str) -> str | None:
    p = gecici / rel
    asil = p.read_text(encoding="utf-8")
    if asil.count(eski) != 1:
        return None
    p.write_text(asil.replace(eski, yeni), encoding="utf-8")
    return asil


def kos(gecici: Path) -> int:
    ortam = dict(os.environ, SK_X519_KOK=str(gecici), CHW_SERVER=str(gecici / "sunucu"))
    ortam.pop("SK_SUNUCU_WORKTREE", None)
    r = subprocess.run([sys.executable, str(gecici / "tools/i18n/x519_signal_seviye_guard.py")],
                       env=ortam, capture_output=True, text=True, timeout=60)
    return r.returncode


def main() -> int:
    sunucu = ortak_kok("ev") / "src/features/mission/mission.progress.service.ts"
    if not sunucu.is_file():
        print(f"🔴 MUTASYON SINAVI: sunucu dosyası yok ({sunucu}) — ölçülemedi")
        return 1
    with tempfile.TemporaryDirectory() as g:
        gecici = Path(g)
        for rel in DOSYALAR:
            (gecici / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(KOK / rel, gecici / rel)
        (gecici / SV).parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(sunucu, gecici / SV)
        shutil.copytree(KOK / "tools/ortak", gecici / "tools/ortak")
        (gecici / "tools/i18n").mkdir(parents=True, exist_ok=True)
        shutil.copy2(KOK / "tools/i18n/x519_signal_seviye_guard.py", gecici / "tools/i18n")
        if kos(gecici) != 0:
            print("🔴 MUTASYON SINAVI: mutasyonsuz kopya kırmızı — sınav geçersiz")
            return 1
        oldu, kalan = 0, []
        for ad, rel, eski, yeni in MUTASYONLAR:
            asil = uygula(gecici, rel, eski, yeni)
            if asil is None:
                kalan.append(f"{ad}: KURULAMADI (çapa tek değil)")
                continue
            try:
                if kos(gecici) == 1:
                    oldu += 1
                else:
                    kalan.append(f"{ad}: YAŞADI (nöbet yeşil kaldı)")
            finally:
                (gecici / rel).write_text(asil, encoding="utf-8")
        for ad, rel, eski, yeni in KONTROLLER:
            asil = uygula(gecici, rel, eski, yeni)
            if asil is None:
                kalan.append(f"{ad}: KURULAMADI")
                continue
            try:
                if kos(gecici) != 0:
                    kalan.append(f"{ad}: kontrol KIRMIZI (yanlış alarm)")
            finally:
                (gecici / rel).write_text(asil, encoding="utf-8")
        if kalan:
            print(f"🔴 MUTASYON {oldu}/{len(MUTASYONLAR)}:")
            for k in kalan:
                print(f"   ✕ {k}")
            return 1
        print(f"✅ MUTASYON {oldu}/{len(MUTASYONLAR)} kırmızı + {len(KONTROLLER)} kontrol yeşil: "
              f"her mutasyon x519_signal_seviye_guard'ı düşürdü")
        return 0


# Mutasyon betiği nöbet DEĞİLDİR: keşif deseni tek parça yazılmaz. Elle koşum:
#   python3 tools/i18n/x519_signal_seviye_mutasyon.py
if __name__ == '__main__':
    _kod = main()
    sys.exit(_kod)
