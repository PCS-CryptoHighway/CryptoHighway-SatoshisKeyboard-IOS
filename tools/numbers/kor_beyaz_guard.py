#!/usr/bin/env python3
"""KÖR BEYAZ — MANDAL. Temaya bağlanmayan açık ön plan (`.white`, `colorTextDark`,
`textBright`) dosya başına TABANI AŞAMAZ; yalnız düşer.

═══ NİYE VAR (M1-E · E-0, mimari notu §7.2) ════════════════════════════════
Simple/Focus açık temalarında bu yazılar beyaz zemine düşer (1,00–1,13:1).
M1-E tema kapısı (her ekran ≥ 4,5:1) bu satırları rollere (`rdlMetin`,
`rdlMetinYumusak`, `rdlSoluk`) taşır. Taşınan satır geri gelmesin, yeni
ekran kör beyazla doğmasın: taban `tools/numbers/kokler.tsv` sütunu
`korBeyaz` (üretici `kokler_uret.py`, yorum satırı sayılmaz).

K1 · Hiçbir dosyada güncel sayı > taban.
K2 · Tabloda olmayan dosya kör beyaz taşımaz.
K3 · Tablo yoksa KIRMIZI ("taban yok" yeşil sayılmaz).
K4 · Kaynak ağacı boşsa/kaymışsa KIRMIZI (vakum; kilit tabloyu sıfıra yazamaz).
Düşüş varsa ve iki mandalda da artış yoksa taban kilitlenir (tablo yazılır).
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import kokler_uret as k  # noqa: E402

OLCU = "korBeyaz"


def main() -> int:
    m = k.mandal()
    if m["yok"]:
        print(f"🔴 K3 · KÖR BEYAZ TABANI YOK — {k.TABLO.name} bulunamadı; üret: python3 tools/numbers/kokler_uret.py")
        return 1
    if m["vakum"]:
        print(f"🔴 K4 · VAKUM — {m['vakum']}")
        return 1
    artis = m["artis"][OLCU]
    if artis:
        for yol, a, b in artis[:12]:
            print(f"  🔴 {yol}: {a} → {b}")
        print(f"🔴 KÖR BEYAZ MANDALI KIRILDI — {len(artis)} dosyada `.white`/`colorTextDark`/`textBright` "
              f"tabanı aştı. Açık temada kaybolur → rol (`rdlMetin`/`rdlMetinYumusak`/`rdlSoluk`).")
        return 1
    toplam = sum(s.get(OLCU, 0) for s in m["guncel"].values())
    dus = m["dusus"][OLCU]
    kilit = k.kilitle_gerekirse(m)
    ek = f" · {len(dus)} dosyada düştü{', taban kilitlendi' if kilit else ''}" if dus else ""
    print(f"✅ KÖR BEYAZ MANDALI TUTUYOR — {toplam} satır / "
          f"{sum(1 for s in m['guncel'].values() if s.get(OLCU))} dosya ≤ taban{ek}")
    return 0


sys.exit(main())
