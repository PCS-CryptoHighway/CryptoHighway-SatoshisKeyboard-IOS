#!/usr/bin/env python3
"""
MUTASYON SINAVI — sk_is_tutamaci_guard.py (Blok 571b, 2026-11-13)

  M1 D1 · Arena `kapat` kuyruk tutamacını yine dolu bırakır (kapat → yeniden aç → yoklama başlamaz)
  M2 K1 · aynı mutant rol yasasında da kırmızı
  M3 D1 · Arena `kapat` vade tutamacını dolu bırakır
  M4 K1 · Uyanış `terminaliAc` `strikeGorevi`ni dolu bırakır
  M5 D1 · Royale `kapat` lobi tutamacını dolu bırakır (doğru desen bozulur)
  M6 D1 · Arena `kuyruguBirak` tutamacı dolu bırakır (sıradan düşüp yeniden girince yoklama başlamaz)
  M7 D1 · Arena `kuyruguKur` tek-döngü kapısı söküldü (ikinci kur ikinci döngü açar)

Her mutasyon: kaynağı geçici değiştir → nöbeti koş → çıkış 1 + beklenen yasanın satırı → `finally` içinde BAYT BAYT
geri yaz. Sonunda nöbet yeşil, `git status --porcelain` başlangıçtakiyle aynı.

⚠ Bu dosya nöbet DEĞİLDİR: kaynağı YAZAR, süite paralel giremez; koşarken bu ağaçta düzenleme yapılmaz.
"""
from __future__ import annotations

import subprocess
import sys
from pathlib import Path

BURASI = Path(__file__).resolve().parent
KOK = BURASI.parent.parent
NOBET = BURASI / "sk_is_tutamaci_guard.py"
SK = KOK / "CryptoHighway" / "SK"
ARENA = SK / "Arena/SKArenaViewModel.swift"
ROYALE = SK / "Arena/SKArenaRoyaleViewModel.swift"
UYANIS = SK / "Uyanis/SKUyanisAkisi.swift"

# (ad, dosya, eski, yeni, beklenen yasa)
MUTANTLAR = [
    ("M1-arena-kapat-kuyruk", ARENA, "        kuyrukIsi?.cancel()\n        kuyrukIsi = nil\n        vadeIsi?.cancel()",
     "        kuyrukIsi?.cancel()\n        vadeIsi?.cancel()", "D1"),
    ("M2-arena-kapat-kuyruk-rol", ARENA, "        kuyrukIsi?.cancel()\n        kuyrukIsi = nil\n        vadeIsi?.cancel()",
     "        kuyrukIsi?.cancel()\n        vadeIsi?.cancel()", "K1"),
    ("M3-arena-kapat-vade", ARENA, "        vadeIsi?.cancel()\n        vadeIsi = nil\n        RealTimeCenter",
     "        vadeIsi?.cancel()\n        RealTimeCenter", "D1"),
    ("M4-uyanis-strike", UYANIS, "        strikeGorevi?.cancel()\n        strikeGorevi = nil\n", "        strikeGorevi?.cancel()\n", "K1"),
    ("M5-royale-kapat-lobi", ROYALE, "        lobiIsi?.cancel()\n        lobiIsi = nil\n        RealTimeCenter",
     "        lobiIsi?.cancel()\n        RealTimeCenter", "D1"),
    ("M6-arena-birak", ARENA, "        kuyrukIsi?.cancel()\n        kuyrukIsi = nil\n    }", "        kuyrukIsi?.cancel()\n    }", "D1"),
    ("M7-arena-tek-dongu", ARENA, "        guard kuyrukIsi == nil else { return }\n", "", "D1"),
]


def kos() -> subprocess.CompletedProcess:
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, timeout=900)


def git_durum() -> str:
    return subprocess.run(["git", "status", "--porcelain"], cwd=KOK, capture_output=True, text=True).stdout


def main() -> int:
    bas = git_durum()
    r = kos()
    if r.returncode != 0:
        print("🔴 bozulmamış ağaçta nöbet yeşil değil:\n" + r.stdout[-800:])
        return 1
    hata = 0
    for ad, dosya, eski, yeni, yasa in MUTANTLAR:
        ham = dosya.read_bytes()
        metin = ham.decode("utf-8")
        if metin.count(eski) != 1:
            print(f"🔴 {ad}: çapa {metin.count(eski)} kez (1 olmalı) — {dosya.name}")
            hata += 1
            continue
        try:
            dosya.write_text(metin.replace(eski, yeni, 1), encoding="utf-8")
            r = kos()
        finally:
            dosya.write_bytes(ham)
        if r.returncode == 1 and f"  {yasa} " in r.stdout:
            print(f"✅ {ad} → çıkış 1 · {yasa}")
        else:
            print(f"🔴 {ad} SAĞ KALDI (çıkış {r.returncode}, beklenen yasa {yasa})\n{r.stdout[-600:]}")
            hata += 1
    r = kos()
    if r.returncode != 0:
        print("🔴 geri yazımdan sonra nöbet yeşil değil")
        hata += 1
    if git_durum() != bas:
        print("🔴 git status başlangıçtakiyle aynı değil")
        hata += 1
    n = len(MUTANTLAR)
    print(f"{'✅' if hata == 0 else '🔴'} MUTASYON {max(0, n - hata)}/{n}")
    return 0 if hata == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())
