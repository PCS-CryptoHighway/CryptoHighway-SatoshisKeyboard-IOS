#!/usr/bin/env python3
"""
MUTASYON SINAVI — sk_iptal_571_guard.py (Blok 571, 2026-11-13)

  R1–R23 K2 · ROSTER'daki her görev yolunun iptal koruması söküldü (iptal yine OFFLINE/silme yazar)
  P1, P2 K2 · Paket / Caravan iptalde önceki hâli geri yazmıyor (kapı `.yukleniyor`da kalır)
  A1     K3 · Arena kuyruk yoklaması eşleşmede tam okumayı iptal edilmiş kendi görevinde koşar
  S1     K1 · ortak istemci `SKM3Istemci.ilkDeger` iptali yine -1017 yapar
  S2     K1 · Örs `ilkDeger` iptali yine -1017 yapar
  S3     D1 · metin yerinde ama etkisiz (`if false { try Task.checkCancellation() }`) — davranışı yalnız probe yakalar
  S4     D1 · iptalsiz boş akış da iptal sayılır (`throw CancellationError()`) — gerçek «çözülemeyen cevap» kaybolur

Her mutasyon: kaynağı geçici değiştir → nöbeti koş → çıkış 1 + beklenen yasanın satırı → `finally` içinde BAYT BAYT
geri yaz. Sonunda nöbet yeşil, `git status --porcelain` başlangıçtakiyle aynı.

⚠ Bu dosya nöbet DEĞİLDİR: kaynağı YAZAR, süite paralel giremez; koşarken bu ağaçta düzenleme yapılmaz.
"""
from __future__ import annotations

import importlib.util
import subprocess
import sys
from pathlib import Path

BURASI = Path(__file__).resolve().parent
KOK = BURASI.parent.parent
SK = KOK / "CryptoHighway" / "SK"
NOBET = BURASI / "sk_iptal_571_guard.py"

_spec = importlib.util.spec_from_file_location("sk_iptal_571_guard", NOBET)
G = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(G)  # type: ignore[union-attr]


def roster_mutantlari() -> list[tuple[str, Path, str, str, str]]:
    """Her ROSTER satırı için: çapanın üstündeki koruma satırı (yorum değil) silinir."""
    out = []
    for i, (dosya, imza, capa, _ek) in enumerate(G.ROSTER, 1):
        p = SK / dosya
        kod = p.read_text(encoding="utf-8")
        g = G.govde(kod, imza)
        assert g is not None, (dosya, imza)
        c = g.index(capa)
        satir = next(x for x in reversed(g[:c].splitlines(keepends=True))
                     if G.ISARET.search(x) and not x.strip().startswith("//"))
        bas = g.rindex(satir, 0, c)
        yeni = g[:bas] + g[bas + len(satir):]           # işlev gövdesi dosyada tekil (imza tekil): parça değil gövde çapadır
        out.append((f"R{i}-{Path(dosya).stem}-{imza.split('(')[0].split()[-1]}", p, g, yeni, "K2"))
    return out


SABIT: list[tuple[str, Path, str, str, str]] = [
    ("P1-paket-onceki", SK / "Paket/SKPaketServisi.swift",
     "if Task.isCancelled { durum = onceki; return }", "if Task.isCancelled { return }", "K2"),
    ("P2-caravan-onceki", SK / "Ekranlar/SKCaravanOfficial.swift",
     "if Task.isCancelled { durum = onceki; return }", "if Task.isCancelled { return }", "K2"),
    ("A1-arena-ayni-gorev", SK / "Arena/SKArenaViewModel.swift",
     "                Task { await self.yenile() }\n", "                await yenile()\n", "K3"),
    ("S1-m3-istemci-1017", SK / "Servis/SKM3Istemci.swift",
     "        try Task.checkCancellation()\n", "", "K1"),
    ("S2-ors-1017", SK / "Ors/SKOrsServisi.swift",
     "        try Task.checkCancellation()\n", "", "K1"),
    ("S3-etkisiz-kontrol", SK / "Servis/SKM3Istemci.swift",
     "        try Task.checkCancellation()\n", "        if false { try Task.checkCancellation() }\n", "D1"),
    ("S4-bos-akis-iptal-sayilir", SK / "Terminal/SKTerminalServisi.swift",
     "        try Task.checkCancellation()\n        throw URLError(.cannotParseResponse)",
     "        try Task.checkCancellation()\n        throw CancellationError()", "D1"),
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
    mutantlar = roster_mutantlari() + SABIT
    hata = 0
    for ad, dosya, eski, yeni, yasa in mutantlar:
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
    n = len(mutantlar)
    print(f"{'✅' if hata == 0 else '🔴'} MUTASYON {max(0, n - hata)}/{n}")
    return 0 if hata == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())
