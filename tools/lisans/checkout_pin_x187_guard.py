#!/usr/bin/env python3
"""CHECKOUT PİN NÖBETİ — X187 (2026-11-13) · lisans üreteci yalnız pinin REVISION'ındaki checkout'u okur

═══ NEDEN ═════════════════════════════════════════════════════════════════
 `tools/lisans/uret.py › checkout_kok()` DerivedData'da paket klasörünü yalnız ADINA göre buluyordu: en yeni
 DerivedData başka sürümün checkout'unu taşıyorsa (ör. eski dal, yükseltme denemesi) lisans metni o sürümden
 okunur, kayıt yine «yeşil» olurdu (X179 bu yüzden `--checkouts` ile kendi dd'sini verdi).

═══ YASALAR (gerçek üreteç, gerçek git depoları — geçici klasörde) ═══════════
  C1 SEÇİM    — adları tutan iki aday: YENİ olan bir pakette başka commit'te, ESKİ olan bütün pinlerde → eski seçilir.
  C2 YOK      — tek aday ve uyuşmaz → kök None + «<paket>: checkout HEAD <kısa> ≠ pin <kısa> (<sürüm>)».
  C3 ELLE     — `--checkouts <uyuşmaz>` → kök None + aynı bulgu (elle verilen klasör de denetlenir) ·
                `--checkouts <uyumlu>` → o klasör · `--checkouts <yok>` → «klasör yok».
  C4 REVISION — pinde `state.revision` yoksa bulgu (sürüm adı yetmez) · checkout dalda (ayrık değil) → `rev-parse`.
  C5 UÇTAN UCA — üretecin KOPYASI `--resolved <geçici> --checkouts <uyuşmaz>` ile koşar: çıkış 1, 🔴 satırı uyuşmaz
                paketi adlandırır, HTML/kayıt YAZILMAZ.
  C0 AĞAÇ     — bu ağacın izlenen `Package.resolved`'ı üretecin `pinler()`iyle okunur: ≥ 1 pin, her pinin 40 hanelik
                `revision`ı var (yoksa üreteç o pinde 🔴 verir — gemideki pin sürüm adıyla değil commit'le çözülür).
  C6 SIZINTI  — dış ortam `GIT_DIR`/`GIT_WORK_TREE` başka bir depoyu gösterirken (pre-push kancası böyle koşar) dal HEAD'i
                yine checkout'un kendi commit'i, aday seçimi yine pin'e göre (üretecin git çağrıları `GIT_*` olmadan).
  V1 VAKUM    — git, üreteç ya da ağacın `Package.resolved`'ı yoksa YEŞİL DEMEZ (2).
Koşum: python3 tools/lisans/checkout_pin_x187_guard.py · Mutasyon: `checkout_pin_x187_mutasyon.py`.
"""
from __future__ import annotations

import importlib.util
import json
import os
import shutil
import subprocess
import sys
import tempfile
import time
from pathlib import Path

KOK = Path(os.environ.get("SK_X187_KOK") or Path(__file__).resolve().parents[2])
URET = KOK / "tools/lisans/uret.py"
RESOLVED = KOK / "CryptoHighway.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved"
YASALAR = ("C0", "C1", "C2", "C3", "C4", "C5", "C6", "V1")
GIT_ORTAM = {**os.environ, "GIT_CONFIG_GLOBAL": "/dev/null", "GIT_CONFIG_SYSTEM": "/dev/null",
             "GIT_AUTHOR_NAME": "x187", "GIT_AUTHOR_EMAIL": "x187@example.invalid",
             "GIT_COMMITTER_NAME": "x187", "GIT_COMMITTER_EMAIL": "x187@example.invalid"}
for _a in ("GIT_DIR", "GIT_WORK_TREE", "GIT_INDEX_FILE"):  # kanca içinden koşunca sızmasın
    GIT_ORTAM.pop(_a, None)


def git(d: Path, *a: str) -> str:
    return subprocess.run(["git", "-C", str(d), *a], capture_output=True, text=True, env=GIT_ORTAM, check=True).stdout.strip()


def depo(d: Path, metinler: list[str], dal: bool = False) -> list[str]:
    """Her metin bir commit (LICENSE); dönen: commit sha'ları. `dal=False` → son commit'te AYRIK HEAD (SPM gibi)."""
    d.mkdir(parents=True)
    git(d, "init", "-q", "-b", "ana")
    sha = []
    for m in metinler:
        (d / "LICENSE").write_text(m, encoding="utf-8")
        git(d, "add", "LICENSE")
        git(d, "commit", "-q", "-m", m[:20])
        sha.append(git(d, "rev-parse", "HEAD"))
    if not dal:
        git(d, "checkout", "-q", "--detach", sha[-1])
    return sha


def yukle(yol: Path):
    spec = importlib.util.spec_from_file_location("uret_x187", yol)
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    return m


def main() -> int:
    yasa: dict[str, list[str]] = {y: [] for y in YASALAR}
    vaka = 0

    def esit(y: str, ad: str, beklenen, gercek) -> None:
        nonlocal vaka
        vaka += 1
        if beklenen != gercek:
            yasa[y].append(f"{ad}: beklenen {beklenen!r} · gerçek {gercek!r}")

    if not URET.is_file() or not shutil.which("git") or not RESOLVED.is_file():
        yasa["V1"].append(f"üreteç ({URET}), git ya da ağacın Package.resolved'ı ({RESOLVED}) yok")
    else:
        agac = yukle(URET).pinler(str(RESOLVED))
        esit("C0", "ağacın Package.resolved'ında pin var", True, len(agac) > 0)
        esit("C0", "ağacın her pini 40 hanelik revision taşır", [],
             [p["kimlik"] for p in agac if not (len(p.get("revizyon", "")) == 40 and all(c in "0123456789abcdef" for c in p["revizyon"]))])
        with tempfile.TemporaryDirectory(prefix="sk-x187-") as t:
            T = Path(t)
            uret = yukle(URET)
            # Paket kaynakları: pkgone iki sürüm (v1 · v2), PkgTwo tek sürüm.
            dd = T / "DerivedData"
            eski = dd / "Eski/SourcePackages/checkouts"
            yeni = dd / "Yeni/SourcePackages/checkouts"
            r1, r2 = depo(eski / "pkgone", ["MIT v1", "MIT v2"])
            git(eski / "pkgone", "checkout", "-q", "--detach", r1)
            (t2,) = depo(eski / "PkgTwo", ["Apache two"])
            depo(yeni / "pkgone", ["MIT v1 · yeni", "MIT v2 · yeni"])  # yeni dd: başka commit'te — adı tutar, sürümü tutmaz
            y2 = git(yeni / "pkgone", "rev-parse", "HEAD")
            depo(yeni / "PkgTwo", ["Apache two · yeni"])
            os.utime(eski, (time.time() - 3600,) * 2)
            os.utime(yeni, None)
            resolved = {"pins": [
                {"identity": "pkgone", "kind": "remoteSourceControl", "location": "https://example.invalid/a/pkgone.git",
                 "state": {"revision": r1, "version": "1.0.0"}},
                {"identity": "pkgtwo", "kind": "remoteSourceControl", "location": "https://example.invalid/b/PkgTwo",
                 "state": {"revision": t2, "version": "2.0.0"}},
            ], "version": 3}
            rp = T / "Package.resolved"
            rp.write_text(json.dumps(resolved), encoding="utf-8")
            pins = uret.pinler(str(rp))
            esit("C4", "pin revizyonu Package.resolved'dan okunur", [r1, t2], [p.get("revizyon") for p in pins])

            sys_argv = sys.argv
            try:
                sys.argv = ["uret.py"]
                k, b = uret.checkout_kok(pins, dd_koku=str(dd))
                esit("C1", "yeni dd adla tutar sürümle tutmaz → eski (uyumlu) dd seçilir", (str(eski), []), (k, b))
                shutil.rmtree(eski.parent.parent)
                k, b = uret.checkout_kok(pins, dd_koku=str(dd))
                esit("C2", "uyumlu dd yok → kök None", None, k)
                esit("C2", "bulgu uyuşmaz paketi ve iki commit'i adlandırır", True,
                     any(f"pkgone: checkout HEAD {y2[:12]} ≠ pin {r1[:12]} (1.0.0)" in x for x in b))
                sys.argv = ["uret.py", "--checkouts", str(yeni)]
                k, b = uret.checkout_kok(pins)
                esit("C3", "--checkouts uyuşmaz → kök None", None, k)
                esit("C3", "--checkouts bulgusu paketi adlandırır", True, any("pkgone: checkout HEAD" in x for x in b))
                # Uyumlu elle klasör: yeni dd'yi pine çek (pkgone → v1; PkgTwo pini yeni depo sha'sına).
                git(yeni / "pkgone", "checkout", "-q", "--detach", git(yeni / "pkgone", "rev-list", "--max-parents=0", "HEAD"))
                p2 = [dict(p) for p in pins]
                p2[0]["revizyon"] = git(yeni / "pkgone", "rev-parse", "HEAD")
                p2[1]["revizyon"] = git(yeni / "PkgTwo", "rev-parse", "HEAD")
                esit("C3", "--checkouts uyumlu → o klasör", (str(yeni), []), uret.checkout_kok(p2))
                sys.argv = ["uret.py", "--checkouts", str(T / "yok")]
                k, b = uret.checkout_kok(p2)
                esit("C3", "--checkouts klasörü yok → None + «klasör yok»", (None, True), (k, any("klasör yok" in x for x in b)))
                sys.argv = ["uret.py"]
                p3 = [dict(p) for p in p2]
                p3[1]["revizyon"] = ""
                esit("C4", "pinde revision yok → bulgu", ["pkgtwo: Package.resolved pininde revision yok"], uret.pin_uyusmazliklari(str(yeni), p3))
                # Dalda (ayrık değil) checkout: `.git/HEAD` ref → rev-parse ile çözülür.
                dal = T / "dal/checkouts"
                (d1,) = depo(dal / "pkgone", ["MIT v1"], dal=True)
                esit("C4", "dal HEAD'i rev-parse ile okunur", d1, uret.checkout_head(str(dal / "pkgone")))
                # C6 · kanca ortamı: GIT_DIR/GIT_WORK_TREE başka bir depoyu gösterir (X187-b, 11-13 iniş kancası).
                (dis,) = depo(T / "dis", ["dış depo"])
                once = {k: os.environ.get(k) for k in ("GIT_DIR", "GIT_WORK_TREE")}
                os.environ["GIT_DIR"] = str(T / "dis" / ".git")
                os.environ["GIT_WORK_TREE"] = str(T / "dis")
                try:
                    esit("C6", "GIT_DIR sızarken dal HEAD'i checkout'un kendisi", d1, uret.checkout_head(str(dal / "pkgone")))
                    esit("C6", "GIT_DIR sızarken uyumlu --checkouts yine uyumlu", [], uret.pin_uyusmazliklari(str(yeni), p2))
                finally:
                    for k, v in once.items():
                        if v is None:
                            os.environ.pop(k, None)
                        else:
                            os.environ[k] = v
            finally:
                sys.argv = sys_argv

            # C5 · uçtan uca: üretecin KOPYASI (KOK = kopya ağacı) — gerçek depoya hiçbir şey yazılamaz.
            kopya = T / "kopya"
            (kopya / "tools/lisans").mkdir(parents=True)
            shutil.copyfile(URET, kopya / "tools/lisans/uret.py")
            shutil.copytree(KOK / "tools/lisans/sabit", kopya / "tools/lisans/sabit")
            r = subprocess.run([sys.executable, str(kopya / "tools/lisans/uret.py"), "--resolved", str(rp), "--checkouts", str(yeni)],
                               capture_output=True, text=True, timeout=120)
            # yeni dd'nin pkgone'u v1'de ama pin (rp) eski dd'nin r1'i → farklı depo, farklı sha → uyuşmaz.
            esit("C5", "uyuşmaz checkout → üreteç çıkış 1", 1, r.returncode)
            esit("C5", "🔴 satırı uyuşmaz paketi adlandırır", True, "🔴 --checkouts" in r.stdout and "pkgone: checkout HEAD" in r.stdout)
            esit("C5", "HTML/kayıt yazılmadı", [False, False],
                 [(kopya / "CryptoHighway/Resources/Lisanslar/lisanslar.html").exists(), (kopya / "tools/lisans/kayit.json").exists()])

    kirmizi = [(y, m) for y in YASALAR for m in yasa[y]]
    if kirmizi:
        for y, m in kirmizi:
            print(f"  ✕ {y} · {m}")
        vakum = any(y == "V1" for y, _ in kirmizi)
        print(f"{'⚪ ÖLÇÜLEMEDİ' if vakum else '🔴'} checkout_pin_x187: {len(kirmizi)} ihlal")
        return 2 if vakum else 1
    print(f"✅ checkout_pin_x187: {vaka} vaka · C0 ağacın pinleri revision'lı · C1 seçim pinle · C2 uyumsuz → 🔴 · C3 --checkouts denetlenir · C4 revision · C5 üreteç yazmaz · C6 GIT_DIR sızıntısı okumaz")
    return 0


if __name__ == "__main__":
    sys.exit(main())
