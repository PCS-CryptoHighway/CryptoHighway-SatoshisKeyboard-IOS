#!/usr/bin/env python3
"""MUTASYON — `kor_beyaz_guard` + `acik_tema_zemin_guard` gerçekten kırmızı yanıyor mu?

Geçici kopyada (`git worktree` değil, dosya kopyası + geri yükleme):
  M1 · bir ekrana `.foregroundColor(.white)` eklenir → kor_beyaz KIRMIZI.
  M2 · `rdl*` okuyan bir dosyaya `colorTabBar` zemini eklenir → acik_tema_zemin KIRMIZI.
  M3 · tablo silinir → ikisi de KIRMIZI (taban yok ≠ yeşil).
Her mutasyondan sonra dosya birebir geri yüklenir; sonda ikisi de YEŞİL olmalı.
"""
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
GUARDS = ["tools/numbers/kor_beyaz_guard.py", "tools/numbers/acik_tema_zemin_guard.py"]
HEDEF = KOK / "CryptoHighway/View/Main/Settings/Settings.swift"
TABLO = KOK / "tools/numbers/kokler.tsv"


def kos(g: str) -> int:
    return subprocess.run([sys.executable, str(KOK / g)], capture_output=True).returncode


def main() -> int:
    asil, tablo = HEDEF.read_text(encoding="utf-8"), TABLO.read_text(encoding="utf-8")
    sonuc = []
    try:
        HEDEF.write_text(asil + "\nprivate let _m1 = Text(\"x\").foregroundColor(.white)\n", encoding="utf-8")
        sonuc.append(("M1 kör beyaz eklendi → kor_beyaz", kos(GUARDS[0]) == 1))
        HEDEF.write_text(asil, encoding="utf-8")
        TABLO.write_text(tablo, encoding="utf-8")

        HEDEF.write_text(asil + "\nprivate let _m2a = Color.colorTabBar\nprivate let _m2b = Color.rdlMetin\n", encoding="utf-8")
        sonuc.append(("M2 kör zemin + rdl → acik_tema_zemin", kos(GUARDS[1]) == 1))
        HEDEF.write_text(asil, encoding="utf-8")
        TABLO.write_text(tablo, encoding="utf-8")

        TABLO.unlink()
        sonuc.append(("M3 tablo yok → kor_beyaz", kos(GUARDS[0]) == 1))
        sonuc.append(("M3 tablo yok → acik_tema_zemin", kos(GUARDS[1]) == 1))
    finally:
        HEDEF.write_text(asil, encoding="utf-8")
        TABLO.write_text(tablo, encoding="utf-8")
    sonuc.append(("geri yüklendi → iki nöbet yeşil", kos(GUARDS[0]) == 0 and kos(GUARDS[1]) == 0))
    for ad, ok in sonuc:
        print(("✅ " if ok else "🔴 ") + ad)
    return 0 if all(ok for _, ok in sonuc) else 1


if __name__ == "__main__":
    raise SystemExit(main())
