#!/usr/bin/env python3
"""VARSAYILAN TEMA — renk nöbetlerinin ölçtüğü tema = koddaki varsayılan.

═══ NİYE VAR (DENETIM-M1B #40 · M1-E · E-0) ═════════════════════════════════
`tools/ortak/rdl_tokenlari.py` `VARSAYILAN_TEMA`yı eskiden elle "pro" diye
taşıyordu; artık `TemaYonetici.swift` › `static let varsayilanTema` satırından
okuyor. Ama okuma kaybolursa (satır yeniden adlanır, dosya taşınır) bağımlı
beş nöbet (`kare_uyumu`, `*_icerik` ailesi) yine YEŞİL dönüyordu — ölçüldü
2026-09-28: satır bozulunca beşi de 0. Bu nöbet o körlüğü kapatır.

V1 · `TemaYonetici.swift`te varsayılan tema satırı okunur (yoksa VAKUM).
V2 · Okunan ad `SKTema.swift`te bir tema paleti olarak çözülür (boşsa VAKUM).
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
import rdl_tokenlari as r  # noqa: E402


def main() -> int:
    ad = r._koddaki_varsayilan()
    if not ad:
        print("🔴 V1 · VAKUM — `TemaYonetici.varsayilanTema` satırı okunamadı; renk nöbetleri hangi "
              "temayı ölçtüğünü bilmiyor.")
        return 1
    palet = r.tema_paleti(ad)
    if not palet:
        print(f"🔴 V2 · VAKUM — varsayılan tema `.{ad}` SKTema.swift'te palet olarak çözülemedi.")
        return 1
    print(f"✅ VARSAYILAN TEMA KODDAN — `.{ad}` · {len(palet)} rol; renk nöbetleri bu temayı ölçüyor")
    return 0


sys.exit(main())
