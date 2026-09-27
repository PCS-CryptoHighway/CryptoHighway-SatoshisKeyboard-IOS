#!/usr/bin/env python3
"""MUTASYON — DENETIM-M1B #41: "taban yazıldı" desenli 9 nöbet, taban dosyası
yokken KIRMIZI mı? Her biri için taban geçici saklanır, nöbet koşulur (çıkış 1
beklenir), dosya birebir geri konur ve nöbetin yeniden YEŞİL (0) olduğu ölçülür.
"""
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
CIFTLER = [
    ("tools/yesil_kapsami_guard.py", "tools/yesil_kapsami_taban.txt"),
    ("tools/numbers/kanon_disi_hex_guard.py", "tools/numbers/kanon_disi_hex_taban.txt"),
    ("tools/numbers/kanon_hex_guard.py", "tools/numbers/kanon_hex_taban.txt"),
    ("tools/numbers/tus_grameri_guard.py", "tools/numbers/tus_grameri_taban.txt"),
    ("tools/numbers/renk_rolu_guard.py", "tools/numbers/renk_rolu_taban.txt"),
    ("tools/numbers/haptik_ayari_guard.py", "tools/numbers/haptik_ayari_taban.txt"),
    ("tools/numbers/kap_zemini_guard.py", "tools/numbers/kap_zemini_taban.txt"),
    ("tools/numbers/hareket_dili_guard.py", "tools/numbers/hareket_dili_taban.txt"),
    ("tools/numbers/bicim_dili_guard.py", "tools/numbers/bicim_dili_taban.txt"),
]


def kos(g: str) -> int:
    return subprocess.run([sys.executable, str(KOK / g)], capture_output=True, cwd=KOK).returncode


def main() -> int:
    tamam = True
    for g, t in CIFTLER:
        tp = KOK / t
        if not tp.exists():
            print(f"🔴 {t} bulunamadı — mutasyon ölçülemedi"); tamam = False; continue
        asil = tp.read_bytes()
        try:
            tp.unlink()
            kirmizi = kos(g) == 1
            yazdi = tp.exists()
        finally:
            tp.write_bytes(asil)
        yesil = kos(g) == 0
        ok = kirmizi and not yazdi and yesil
        tamam &= ok
        print(("✅ " if ok else "🔴 ") + f"{Path(g).name}: taban yok → {'KIRMIZI' if kirmizi else 'yeşil'}"
              f"{' (taban YAZDI)' if yazdi else ''} · geri konunca {'yeşil' if yesil else 'KIRMIZI'}")
    return 0 if tamam else 1


if __name__ == "__main__":
    raise SystemExit(main())
