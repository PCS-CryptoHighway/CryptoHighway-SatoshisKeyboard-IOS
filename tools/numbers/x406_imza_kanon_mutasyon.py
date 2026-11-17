#!/usr/bin/env python3
"""
MUTASYON SINAVI — `x406_imza_kanon_guard.py` (X406, 2026-11-17)

  M1 · istemci eski eşlemeye döner (`SKMod(rawValue:)?.prototipAdi ?? t.mode`, Y-B1'in kökü) → P (vektör) + K1
  M2 · `kanonModu` Classic'i aynen bırakır (`classic`)                                       → P
  M3 · `kanonModu` bilinmeyeni `play`e yuvarlar (uydurma eşleme)                             → P
  M4 · `kanonik` mod alanını düşürür                                                         → P
  M5 · `kanonikKayit` modu kapıdan değil elle kurar (`t.mode == "ranked" ? …`)               → K1
  M6 · sunucu Classic'i `classic` imzalar (`skdenMod` değişir; sunucu kopyasında)            → S
  M7 · sunucu DTO modu adı değişir (`modAdi` 'classic' → 'pro'; sunucu kopyasında)           → S

İstemci mutasyonları dosyayı GERÇEKTEN değiştirir ve her koşudan sonra bayt bayt geri konur. Sunucu mutasyonları
yalnız geçici KOPYADA yapılır (`CHW_SERVER`); sunucu ağacına yazılmaz.
"""
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
U = KOK / "CryptoHighway"
NOBET = KOK / "tools/numbers/x406_imza_kanon_guard.py"
DOGRULAMA = U / "SK/Terminal/SKIslemDogrulama.swift"
KAYIT = U / "SK/Cekirdek/SKIslemKaydi.swift"
KORUNAN = [NOBET, DOGRULAMA, KAYIT]
ADAPTER = "src/features/sk-terminal/terminal.adapter.ts"
SERVIS = "src/features/sk-terminal/terminal.service.ts"

MUT = [
    ("M1 eski eşleme", DOGRULAMA, "let mod = SKIslemKaydi.kanonModu(t.mode)", "let mod = SKMod(rawValue: t.mode)?.prototipAdi ?? t.mode", "P"),
    ("M2 classic aynen", KAYIT, 'if dtoModu == "classic" { return SKMod.fun.prototipAdi }', 'if dtoModu == "classic" { return dtoModu }', "P"),
    ("M3 bilinmeyen play", KAYIT, "return SKMod(rawValue: dtoModu)?.prototipAdi ?? dtoModu", 'return SKMod(rawValue: dtoModu)?.prototipAdi ?? "play"', "P"),
    ("M4 kanonda mod yok", KAYIT, '["mode=\\(t.mode)", "waived=\\(t.waived)"', '["waived=\\(t.waived)"', "P"),
    ("M5 elle eşleme", DOGRULAMA, "let mod = SKIslemKaydi.kanonModu(t.mode)", 'let mod = t.mode == "ranked" ? "craft" : "play"', "K1"),
]
SUNUCU_MUT = [
    ("M6 sunucu classic imzalar", ADAPTER, "(m === 'RANKED' ? 'craft' : 'play')", "(m === 'RANKED' ? 'craft' : m === 'FUN' ? 'play' : 'classic')", "S"),
    ("M7 sunucu DTO adı", SERVIS, "m === 'FUN' ? 'fun' : 'classic')", "m === 'FUN' ? 'fun' : 'pro')", "S"),
]


def kos(env=None):
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=str(KOK), timeout=900, env=env)
    return r.returncode, r.stdout + r.stderr


def sunucu_yolu() -> Path:
    sys.path.insert(0, str(KOK / "tools/ortak"))
    from sunucu_kok import ortak_kok
    return ortak_kok()


def main():
    yedek = {p: p.read_bytes() for p in KORUNAN}

    def geri():
        for p, b in yedek.items():
            p.write_bytes(b)

    sonuc = []
    try:
        rc, cikti = kos()
        print(f"TABAN rc={rc} {'🟢' if rc == 0 else '🔴 taban kırmızı — mutasyon anlamsız'}")
        if rc != 0:
            print(cikti)
            return 1
        for ad, p, eski, yeni, iz in MUT:
            t = p.read_text(encoding="utf-8")
            if t.count(eski) != 1:
                print(f"✕ {ad}: çıpa tek değil ({t.count(eski)}) — sınav bayat")
                sonuc.append(False)
                continue
            p.write_text(t.replace(eski, yeni, 1), encoding="utf-8")
            rc, cikti = kos()
            geri()
            yakaladi = rc != 0 and f"{iz} ·" in cikti
            print(f"{'✓' if yakaladi else '✕'} {ad}: rc={rc} iz={iz} {'yakalandı' if yakaladi else 'KAÇTI'}")
            sonuc.append(yakaladi)
        asil = sunucu_yolu()
        with tempfile.TemporaryDirectory(prefix="x406-sunucu-") as d:
            for ad, rel, eski, yeni, iz in SUNUCU_MUT:
                for r in (ADAPTER, SERVIS):
                    (Path(d) / r).parent.mkdir(parents=True, exist_ok=True)
                    shutil.copyfile(asil / r, Path(d) / r)
                hedef = Path(d) / rel
                t = hedef.read_text(encoding="utf-8")
                if t.count(eski) != 1:
                    print(f"✕ {ad}: çıpa tek değil ({t.count(eski)}) — sınav bayat")
                    sonuc.append(False)
                    continue
                hedef.write_text(t.replace(eski, yeni, 1), encoding="utf-8")
                env = {k: v for k, v in os.environ.items() if k != "SK_SUNUCU_WORKTREE"}
                env["CHW_SERVER"] = d
                rc, cikti = kos(env)
                yakaladi = rc != 0 and f"{iz} ·" in cikti
                print(f"{'✓' if yakaladi else '✕'} {ad}: rc={rc} iz={iz} {'yakalandı' if yakaladi else 'KAÇTI'}")
                sonuc.append(yakaladi)
    finally:
        geri()
    rc, _ = kos()
    print(f"{'✅' if all(sonuc) and rc == 0 else '🔴'} X406 İMZA KANON MUTASYON {sum(sonuc)}/{len(sonuc)} · geri yüklemede nöbet "
          f"{'YEŞİL' if rc == 0 else 'KIRMIZI'}")
    return 0 if all(sonuc) and rc == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())
