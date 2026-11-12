#!/usr/bin/env python3
"""İŞ TUTAMACI SIFIRLANIR NÖBETİ — kapılı görev tutamacı iptalle birlikte `nil`e çekilir (Blok 571b, 2026-11-13)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 Arena `SKArenaViewModel.kapat` kuyruk yoklamasının görevini iptal ediyor ama tutamacı (`kuyrukIsi`) dolu bırakıyordu.
 `kuyruguKur` döngüyü `guard kuyrukIsi == nil` kapısıyla kurar: ekrandan çıkıp dönen ve hâlâ sırada olan oyuncunun kuyruk
 yoklaması bir daha hiç başlamıyordu (eşleşme ancak WS karesiyle görülür). Royale (`lobiIsi = nil`) doğru desendi.
 Rol taraması (571b): `CryptoHighway/**` içinde `== nil` kapılı üç tutamaç var — `kuyrukIsi` (hata, onarıldı) ·
 `strikeGorevi` (Uyanış; kendi temizliyordu, iptal yeri yine `nil`e çekildi) · `SKPiyasaNabzi.bekleyen` (iptal edilmez,
 kendi temizler — doğru).

═══ YASALAR ═══════════════════════════════════════════════════════════════
  K1 ROL — `CryptoHighway/**` içinde `== nil` / `!= nil` kapısı taşıyan HER `var X: Task<…>?` için her `X?.cancel()`
     satırını izleyen iki kod satırından biri `X = nil` ya da `X = Task` olur (iptal edilen tutamaç kapıyı kilitlemez).
  D1 DAVRANIŞ — Arena `kapat` · `kuyruguKur` · `kuyruguBirak` ve Royale `kapat` · `lobiyiKur` kaynaktan kesilir, probe
     koşumunda swiftc ile derlenip koşar: kur → okur · kapat → tutamaç nil, okuma durur · yeniden aç + kur → okuma
     YENİDEN başlar · sıradan düşüş durdurur · ikinci kur ikinci döngü açmaz.
  V1 VAKUM — kapılı tutamaç sayısı ≥ ASGARI_KAPILI · işlev/derleyici yoksa kırmızı (ölçülemedi ≠ yeşil).

═══ NASIL YANILIR ═════════════════════════════════════════════════════════
 · K1 yalnız `Task<…>?` tipli, adıyla kapılanan tutamaçları görür; bayrakla (`Bool`) kapılanan iş bu nöbetin dışında.
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

BURASI = Path(__file__).resolve().parent
KOK = BURASI.parent.parent
PROBE = BURASI / "sk_is_tutamaci_probe.swift"
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
ASGARI_KAPILI = 3
ASGARI_IDDIA = 14
YASALAR = ("K1", "D1", "V1")
ARENA = "SK/Arena/SKArenaViewModel.swift"
ROYALE = "SK/Arena/SKArenaRoyaleViewModel.swift"
ARENA_ISLEV = ("func kapat()", "private func kuyruguKur(_ q: SKArenaKuyrukDTO?)", "private func kuyruguBirak()")
ROYALE_ISLEV = ("func kapat()", "private func lobiyiKur()")


def uyg() -> Path:
    o = os.environ.get("SK_TRAIN_KOK")
    return Path(o) / "CryptoHighway" if o else KOK / "CryptoHighway"


def govde(kod: str, imza: str) -> str | None:
    if kod.count(imza) != 1:
        return None
    i = kod.index(imza)
    j = kod.index("{", i)
    d = 0
    for k in range(j, len(kod)):
        if kod[k] == "{":
            d += 1
        elif kod[k] == "}":
            d -= 1
            if d == 0:
                return kod[i:k + 1]
    return None


def kod_satiri(x: str) -> bool:
    return bool(x.strip()) and not x.strip().startswith("//")


def k1(yasa: dict[str, list[str]], kok: Path) -> int:
    n = 0
    for p in sorted(kok.rglob("*.swift")):
        kod = p.read_text(encoding="utf-8", errors="ignore")
        satirlar = kod.splitlines()
        for m in re.finditer(r"var\s+(\w+)\s*:\s*Task<[^>]*>\?", kod):
            ad = m.group(1)
            if not re.search(rf"\b{ad}\s*[!=]=\s*nil", kod):
                continue
            n += 1
            for i, x in enumerate(satirlar):
                if not re.search(rf"\b{ad}\?\.cancel\(\)", x) or not kod_satiri(x):
                    continue
                sonra = [y for y in satirlar[i + 1:i + 8] if kod_satiri(y)][:2]
                if not any(re.search(rf"\b{ad}\s*=\s*(nil|Task)\b", y) for y in sonra):
                    yasa["K1"].append(f"{p.relative_to(kok)}:{i + 1} `{ad}` iptal edildi, `nil`e çekilmedi — `{ad} == nil` kapısı yeniden başlatmayı kilitler")
    if n < ASGARI_KAPILI:
        yasa["V1"].append(f"kapılı tutamaç {n} < {ASGARI_KAPILI} (vakum)")
    return n


def kes(yasa: dict[str, list[str]], kok: Path, dosya: str, imzalar: tuple[str, ...]) -> str:
    p = kok / dosya
    if not p.is_file():
        yasa["V1"].append(f"{dosya} yok")
        return ""
    kod = p.read_text(encoding="utf-8")
    parca = []
    for imza in imzalar:
        g = govde(kod, imza)
        if g is None:
            yasa["V1"].append(f"{dosya} › `{imza}` bulunamadı ya da tekil değil")
            continue
        parca.append(g.replace("private func", "func", 1))
    return "\n\n".join(parca)


def d1(yasa: dict[str, list[str]], kok: Path) -> int:
    if not PROBE.is_file():
        yasa["V1"].append("probe dosyası yok")
        return 0
    kaynak = PROBE.read_text(encoding="utf-8")
    if kaynak.count("    // ARENA-ISLEVLER") != 1 or kaynak.count("    // ROYALE-ISLEVLER") != 1:
        yasa["V1"].append("probe işaret satırları tekil değil")
        return 0
    kaynak = kaynak.replace("    // ARENA-ISLEVLER", kes(yasa, kok, ARENA, ARENA_ISLEV)) \
                   .replace("    // ROYALE-ISLEVLER", kes(yasa, kok, ROYALE, ROYALE_ISLEV))
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    with tempfile.TemporaryDirectory() as d:
        dosya, cikti = Path(d) / "probe.swift", Path(d) / "probe"
        dosya.write_text(kaynak, encoding="utf-8")
        try:
            derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(dosya), "-o", str(cikti)],
                                   capture_output=True, text=True, env=env, timeout=600)
        except Exception as e:  # noqa: BLE001
            yasa["V1"].append(f"swiftc koşmadı: {e}")
            return 0
        if derle.returncode != 0:
            h = [x for x in derle.stderr.splitlines() if "error" in x] or [derle.stderr]
            yasa["D1"].append(f"probe derlenmedi: {h[0][-220:]}")
            return 0
        kos = subprocess.run([str(cikti)], capture_output=True, text=True, timeout=120)
    hukum = re.search(r"HUKUM iddia=(\d+) kirmizi=(\d+)", kos.stdout)
    if not hukum:
        yasa["D1"].append(f"probe hüküm satırı yok (çıkış {kos.returncode}): {kos.stderr.strip()[-200:]}")
        return 0
    for x in kos.stdout.splitlines():
        if x.startswith("D1 "):
            yasa["D1"].append(x[3:])
    n = int(hukum.group(1))
    if n < ASGARI_IDDIA:
        yasa["V1"].append(f"probe {n} iddia < {ASGARI_IDDIA} (vakum)")
    return n


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in YASALAR}
    kok = uyg()
    if not kok.is_dir():
        print(f"🔴 sk_is_tutamaci_guard: {kok} yok (ölçülemedi)")
        return 1
    n_kapili = k1(yasa, kok)
    n_iddia = d1(yasa, kok)
    kirmizi = sum(len(v) for v in yasa.values())
    if kirmizi:
        print(f"🔴 sk_is_tutamaci_guard: {kirmizi} bulgu")
        for k in YASALAR:
            for satir in yasa[k]:
                print(f"  {k} {satir}")
        return 1
    print(f"✅ sk_is_tutamaci_guard: {len(YASALAR)} yasa yeşil · {n_kapili} kapılı tutamaç · probe {n_iddia} iddia")
    return 0


if __name__ == "__main__":
    sys.exit(main())
