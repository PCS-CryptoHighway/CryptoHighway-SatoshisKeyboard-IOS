#!/usr/bin/env python3
"""MUTASYON KURU KOŞUSU — mutant çapası çürümesini nöbet koşmadan tarar (sk-capa-onar, 2026-11-02).

⚠ Bu bir NÖBET DEĞİLDİR, bir ARAÇTIR: keşif deseni (main çağrısının doğrudan çıkış olarak sarılması) kasten
  taşınmaz, yoksa `nobetler.sh` bunu nöbet sanar. Sınavı: `mutasyon_kuru_kosu_sinavi.py`.

═══ NEDEN ═════════════════════════════════════════════════════════════════
 Mutasyon betikleri kaynağı TAM satır çapasıyla bozar. Kod değişince çapa sessizce kopar: mutant uygulanmaz, betik
 «ÇAPA 0» der ya da hiç demez ve kalan sayı «n/n» gibi görünür (2026-11-02: nefes N5 · 543 T9 M3 · 544b M29 —
 haftalarca kırmızıydı, kimse koşmadığı için görülmedi). Tam koşu saatler sürer; bu araç bir dakikada tarar.

═══ YÖNTEM ════════════════════════════════════════════════════════════════
 Her betik kendi sürecinde `runpy` ile koşar; nöbet / derleme çağrıları (`*_guard.py`, `nobetler.sh`, araç `.sh`,
 python alt süreci, `xcodebuild`, `swiftc`) anında «🔴 kuru koşu · çıkış 1» döndüren sahteyle karşılanır: çapa
 GERÇEKTEN uygulanır, nöbet koşmaz. İki ölçüt:
   Ç1 ÇAPA  — betiğin kendi satırı «ÇAPA 0/2 · çapa n kez · uygulanamadı» → KIRMIZI (çıkış 1).
   Ç2 BOŞ   — iki nöbet çağrısı arasında hiçbir var olan dosya içerik değiştirmedi (etkisiz mutant). BİLGİ: kontrol
              koşuları (M0/K0), salt-okur sınavları, mutasyonu ortam değişkeni · dosya silme · ekleme kipiyle veren
              mutantlar da böyle görünür; satır satır elle eşlenir (DURUM 2026-11-02 sk-capa-onar).
 Ölçülemez: mutasyonu dosyaya yazmadan bellekte veren betikte Ç2 kördür (Ç1 yine geçer).

═══ AĞAÇ ══════════════════════════════════════════════════════════════════
 Betikler rapor/karne dosyası yazar. Araç yalnız TEMİZ ağaçta başlar (`git status --porcelain` boş) ve bitince
 koşunun değiştirdiği her şeyi geri alır (izlenen → `git checkout`, yeni → silinir). Kirli ağaçta ÖLÇÜLEMEDİ (2).

Koşum: python3 tools/ortak/mutasyon_kuru_kosu.py [betik …]   (betiksiz: deponun bütün `*mutasyon*.py`leri)
Çıkış: 0 temiz · 1 Ç1 isabeti · 2 ölçülemedi.
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
BU = Path(__file__).resolve()
KENDI = {BU.name, "mutasyon_kuru_kosu_sinavi.py"}
# «ÇAPA YOK» yalnız BÜYÜK harfle (betik hükmü); küçük «çapa yok edildi» mutant ADIdır (durust_seri M6), isabet değil.
CAPA = re.compile(r"(?i:çapa [02-9]\b|uygulanamad)|ÇAPA YOK")
SURE_SN = 180


# ─── İç kip: tek betiği sahte nöbetlerle koşar (alt süreçte) ─────────────────

def ic_kip(betik: str) -> None:
    import builtins
    import pathlib
    import runpy

    gercek_run, gercek_co, gercek_call = subprocess.run, subprocess.check_output, subprocess.call
    durum = {"cagri": 0, "degisen": 0, "bos": []}

    def nobet_mi(args) -> bool:
        a = [str(x) for x in (args if isinstance(args, (list, tuple)) else [args])]
        s = " ".join(a)
        return (any(x.endswith("_guard.py") or x.endswith("nobetler.sh") or ("/tools/" in x and x.endswith(".sh")) for x in a)
                or (bool(a) and a[0] == sys.executable and any(x.endswith(".py") for x in a[1:]))
                or "xcodebuild" in s or "swiftc" in s)

    def cagri() -> None:
        if durum["cagri"] > 0 and durum["degisen"] == 0:
            durum["bos"].append(durum["cagri"])
        print(f"«KURU-ÇAĞRI #{durum['cagri']} değişen={durum['degisen']}»", flush=True)
        durum["cagri"] += 1
        durum["degisen"] = 0

    cikti = "🔴 kuru koşu · çıkış 1\n"

    def run(args, *k, **kw):
        if nobet_mi(args):
            cagri()
            metin = kw.get("text") or kw.get("universal_newlines") or kw.get("encoding")
            return subprocess.CompletedProcess(args, 1, stdout=cikti if metin else cikti.encode(), stderr="" if metin else b"")
        return gercek_run(args, *k, **kw)

    def call(args, *k, **kw):
        if nobet_mi(args):
            cagri()
            return 1
        return gercek_call(args, *k, **kw)

    def co(args, *k, **kw):
        if nobet_mi(args):
            cagri()
            raise subprocess.CalledProcessError(1, args, output=cikti if kw.get("text") else cikti.encode())
        return gercek_co(args, *k, **kw)

    subprocess.run, subprocess.call, subprocess.check_output = run, call, co

    def say(yol, veri) -> None:
        try:
            y = os.path.abspath(str(yol))
            if "/reports/" in y or not os.path.isfile(y):
                return
            with gercek_open(y, "rb") as f:
                mevcut = f.read()
            if mevcut != (veri.encode("utf-8") if isinstance(veri, str) else veri):
                durum["degisen"] += 1
        except Exception:
            pass

    wt, wb = pathlib.Path.write_text, pathlib.Path.write_bytes

    def write_text(self, data, *a, **k):
        say(self, data)
        return wt(self, data, *a, **k)

    def write_bytes(self, data):
        say(self, data)
        return wb(self, data)

    pathlib.Path.write_text, pathlib.Path.write_bytes = write_text, write_bytes
    gercek_open = builtins.open

    class Yazici:
        def __init__(self, yol, f):
            self.yol, self.f, self.parca = yol, f, []

        def write(self, x):
            self.parca.append(x)
            return len(x)

        def writelines(self, xs):
            for x in xs:
                self.write(x)

        def close(self):
            veri = "".join(self.parca) if not self.parca or isinstance(self.parca[0], str) else b"".join(self.parca)
            if "b" in getattr(self.f, "mode", "") and isinstance(veri, str):
                veri = veri.encode()
            say(self.yol, veri)
            self.f.write(veri)
            self.f.close()

        def __enter__(self):
            return self

        def __exit__(self, *e):
            self.close()

        def __getattr__(self, a):
            return getattr(self.f, a)

    def open_(file, mode="r", *a, **k):
        if isinstance(file, (str, os.PathLike)) and mode.startswith("w") and os.path.isfile(str(file)):
            return Yazici(file, gercek_open(file, mode, *a, **k))
        return gercek_open(file, mode, *a, **k)

    builtins.open = open_
    sys.argv = [betik]
    sys.path.insert(0, os.path.dirname(os.path.abspath(betik)))
    try:
        runpy.run_path(betik, run_name="__main__")
    except SystemExit:
        pass
    finally:
        print(f"«KURU-ÖZET çağrı={durum['cagri']} boş={durum['bos']}»", flush=True)


# ─── Dış kip: betikleri tarar, ağacı geri alır ──────────────────────────────

def git(*a: str) -> str:
    return subprocess.run(["git", "-C", str(KOK), *a], capture_output=True, text=True).stdout


def geri_al() -> None:
    """Koşunun yazdığı her şeyi geri alır (başlangıç temizdi): izlenen değişiklik → checkout, yeni dosya → sil."""
    ustler: set[Path] = set()
    for satir in git("status", "--porcelain", "--untracked-files=all").splitlines():
        durum, yol = satir[:2], satir[3:]
        if durum == "??":
            (KOK / yol).unlink(missing_ok=True)
            ustler.add((KOK / yol).parent)
        else:
            subprocess.run(["git", "-C", str(KOK), "checkout", "--", yol], capture_output=True)
    # Yalnız bu koşunun sildiği dosyaların boşalan üst klasörleri (köke kadar); önceden boş klasöre dokunulmaz.
    for d in sorted(ustler, key=lambda p: -len(p.parts)):
        while d != KOK and d.is_dir() and not any(d.iterdir()):
            d.rmdir()
            d = d.parent


def tara(betikler: list[Path]) -> tuple[list[tuple[str, list[str]]], list[tuple[str, list[int]]]]:
    capa, bos = [], []
    for b in betikler:
        try:
            r = subprocess.run([sys.executable, str(BU), "--ic", str(b)], cwd=KOK, capture_output=True, text=True, timeout=SURE_SN)
            cikti = r.stdout + r.stderr
        except subprocess.TimeoutExpired:
            capa.append((str(b.relative_to(KOK)), [f"süre aşıldı ({SURE_SN} sn) — ölçülemedi"]))
            continue
        isabet = sorted({l.strip()[:200] for l in cikti.splitlines() if CAPA.search(l) and "KURU-" not in l})
        if isabet:
            capa.append((str(b.relative_to(KOK)), isabet))
        m = re.search(r"«KURU-ÖZET çağrı=(\d+) boş=(\[.*?\])»", cikti)
        if m and m.group(2) != "[]":
            bos.append((str(b.relative_to(KOK)), [int(x) for x in re.findall(r"\d+", m.group(2))]))
    return capa, bos


def main() -> int:
    if len(sys.argv) > 2 and sys.argv[1] == "--ic":
        ic_kip(sys.argv[2])
        return 0
    if git("status", "--porcelain"):
        print("⚪ ÖLÇÜLEMEDİ — ağaç temiz değil (araç koşunun yazdıklarını geri alır; önce commit ya da geri al)")
        return 2
    istenen = [Path(a).resolve() for a in sys.argv[1:]]
    betikler = istenen or sorted(p for p in (KOK / "tools").rglob("*mutasyon*.py") if p.name not in KENDI)
    if not betikler:
        print("⚪ ÖLÇÜLEMEDİ — mutasyon betiği bulunamadı")
        return 2
    try:
        capa, bos = tara(betikler)
    finally:
        geri_al()
    for ad, satirlar in capa:
        print(f"🔴 Ç1 {ad}")
        for s in satirlar[:5]:
            print(f"     {s}")
    for ad, cagrilar in bos:
        print(f"ⓘ Ç2 {ad} — boş nöbet çağrısı #{', #'.join(map(str, cagrilar))} (kontrol / salt-okur / ortam kipi olabilir; elle eşle)")
    kalan = git("status", "--porcelain")
    if kalan:
        print("⚪ ağaç geri alınamadı:\n" + kalan)
        return 2
    print(f"{'🔴' if capa else '✅'} MUTASYON KURU KOŞUSU: {len(betikler)} betik · Ç1 çapa {len(capa)} · Ç2 boş çağrılı {len(bos)} · ağaç temiz")
    return 1 if capa else 0


if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
