#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""SAYI VEKTÖR NÖBETİ — K6 · I-K6-1 (2026-10-08, dal sk-k6-cekirdek).

═══ NEDEN DOĞDU ══════════════════════════════════════════════════════════════
TF 2009 K6: TR ekranda sanal $ `$29,92` (TR) ama fiyat `$83,240.01`, yüzde
`-0.33%`, kaldıraç `1.0x` (en-US) — iki biçim aynı ekranda. KARAR 52 (i) ve
KARAR 62 Server'da kuraldı (`sk-cekirdek/sayi.rules.ts`), iOS'ta yoktu.
`SKSayi` (SK/Cekirdek/SKSayi.swift) tek biçimleyicidir; bu nöbet Server'ın
ortak vektör tablosunu (`tests/icerik/sayi-vektorleri.json` v3) Swift'te
BİREBİR koşar. Kural sayının KESİN ikili değerini yarım yukarı yuvarlar
(JS `toFixed`); Swift `%.Nf` tam yarımı çifte yuvarlar (0.125 → `0.12`),
`(n·10^h).rounded` çarpımda kayar (0.000012345 → `…1235`) — ikisi de ölçüldü,
`SKSayi.kesin` FMA artığıyla karar verir. Süpürme bunu binlerce değerde sınar.

═══ YASALAR ══════════════════════════════════════════════════════════════════
  A  · AYNA      — yerel `tools/numbers/sayi-vektorleri.json` Server'ınkiyle
                   bayt bayt eşit. Server kopyası sırayla: köprü worktree'sinin
                   diski → `origin/sk` → `origin/sk-k6-sayi`. Hiçbirinde yoksa
                   ÖLÇÜLEMEDİ (yerel kopya tek başına kanıt değildir).
  N1 · SAYI      — `SKSayi.sayi/fiyatSayisi/yuzde/dize/eksen` EN + TR = tablo;
                   EK satırlar (eksi `$`dan önce, sıfır işaretsiz, `—`, bps,
                   gruplamasız girdi, Int64 üstü); SÜPÜRME: ≥ 4000 değer
                   (tam yarımlar, ikili-yarım kenarları, rastgele büyüklükler,
                   0…8 hane) Python `Decimal(float)` kesin değeriyle (ROUND_
                   HALF_UP) birebir; SARMALAYICI: `SKSanalDolar.fiyat/yuzde(…,
                   dil:)` ve `SKStrikeBicim.yuzde(…, dil:)` tabloyla aynı;
                   DEVİR: dilli eski adlar (`SKPiyasaBicim`, `SKUyanisFiyat`,
                   `SKArenaBicim`, `SKLfkBicim`, `SKLsaMetin`) gövdede `SKSayi`
                   çağırır (uygulama dosyaları tek başına derlenmez → kaynak).
  N2 · KALDIRAÇ  — `SKSayi.kaldirac/carpan` EN + TR = tablo (KARAR 62);
                   `SKKlavyeMerdiveni.kaldiracYazisi(…, dil:)` ve
                   `SKStrikeBicim.kaldirac(…, dil:)` tek haneli satırlarda aynı.
  Ö  · ÖZ-SINAV  — karşılaştırıcı bozuk beklentiyi yakalar; vakum: her bölüm
                   tabloda en az bugünkü satır sayısıyla, her satırda iki dil.

Çıkış: 0 yeşil · 1 sapma · 2 ölçülemedi (ölçülemedi ≠ temiz).
Mutasyon sınavı: `python3 tools/numbers/sk_sayi_vektor_mutasyon.py`.
"""
from __future__ import annotations

import hashlib
import json
import math
import os
import random
import re
import shutil
import struct
import subprocess
import sys
import tempfile
from decimal import ROUND_HALF_UP, Decimal, localcontext
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
KAYNAKLAR = [UYG / "SK/Cekirdek/SKSayi.swift",
             UYG / "SK/Cekirdek/SKSanalDolar.swift",
             UYG / "SK/Cekirdek/SKKlavyeMerdiveni.swift",
             UYG / "SK/Uyanis/SKStrikeBicim.swift",
             UYG / "Extensions&Enums/SymbolFormatting.swift",
             UYG / "Utils/BuyukHarf.swift"]
HARNESS = KOK / "tools/numbers/sayi/main.swift"
YEREL = KOK / "tools/numbers/sayi-vektorleri.json"
SUNUCU_YOL = "tests/icerik/sayi-vektorleri.json"
KOPRU = KOK / "tools/ortak/sunucu_koprusu.sh"
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")
# v3 tablosunun bugünkü satır sayıları (vakum tabanı; yalnız yukarı).
ALT = {"sayi": 11, "fiyat": 6, "yuzde": 5, "dize": 5, "eksen": 5, "kaldirac": 6, "carpan": 4}
N2_BOLUMLER = ("kaldirac", "carpan")
SUPURME_ALT = 4000
EK_BEKLENEN = {
    "fiyat(-5,tr)": "-$5,00",  # KARAR 154 (a)
    "fiyat(-0.000000001,en)": "$0.00000000",
    "fiyat(nan,en)": "—",
    "yuzdeGovde(2.345,tr)": "2,35",
    "yuzde(-0.004,tr)": "%0,00",
    "yuzde(6.3,0...2,tr)": "+%6,3",
    "bps(10,en)": "0.1%",
    "bps(10,tr)": "%0,1",
    "bps(100,tr)": "%1",
    "bps(150,0...1,en)": "1.5%",
    "sayi(0.3,0...8,gruplamasiz,tr)": "0,3",
    "sayi(12345.5,0...2,gruplamasiz,en)": "12345.5",
    "sayi(0.999,2,en)": "1.00",
    "sayi(9.995,2,en)": "9.99",
    "sayi(1e19,0,en)": "10,000,000,000,000,000,000",
    "sayi(0.5,0,en)": "1",
    "sayi(inf,2,tr)": "—",
    "kaldirac(nan,tr)": "—",
    "dize(007.50,tr)": "7,50",
    "dize(1.2.3,tr)": "1.2.3",
    "yuzdeYonu(-0.004)": "0",
    "yuzdeYonu(-0.005)": "-1",
}
# DEVİR: (dosya, dilli imza deseni) — gövde `SKSayi.` çağırmalı.
DEVIR = [
    ("SK/Bilesen/SKPiyasaBicim.swift", r"static func (fiyat|dolarFiyat|adet|oranYuzde|bps)\([^)]*dil: SKParaDili"),
    ("SK/Uyanis/SKUyanisRoot.swift", r"static func metin\(_ fiyat: Double\?, dil: SKParaDili"),
    ("SK/Arena/SKArenaBicim.swift", r"static func (tam|gold|yuzde)\([^)]*dil: SKParaDili"),
    ("SK/Lfk/SKLfkBicim.swift", r"static func (tam|gold|deger)\([^)]*(dil: SKParaDili|_ dil: SKParaDili)"),
    ("SK/Lsa/SKLsaMetin.swift", r"static func (tam|gold)\([^)]*dil: SKParaDili"),
]
DEVIR_ALT = {"SK/Bilesen/SKPiyasaBicim.swift": 5, "SK/Uyanis/SKUyanisRoot.swift": 1,
             "SK/Arena/SKArenaBicim.swift": 3, "SK/Lfk/SKLfkBicim.swift": 3, "SK/Lsa/SKLsaMetin.swift": 2}


def dolarli(s: str) -> str:
    return s if s == "—" else ("-$" + s[1:] if s.startswith("-") else "$" + s)


# ── KESİN DEĞER KURALI (Python) ─────────────────────────────────────────────
def kural_sayi(n: float, mn: int, mx: int) -> str:
    """Server `sayiMetni` EN: kesin ikili değer, yarım yukarı (`toFixed`)."""
    if not math.isfinite(n):
        return "—"
    with localcontext() as c:
        c.prec = 1200
        q = Decimal(abs(n)).quantize(Decimal(1).scaleb(-mx), rounding=ROUND_HALF_UP)
    tam, _, kesir = format(q, "f").partition(".")
    kesir = kesir.ljust(mx, "0") if mx else ""
    while len(kesir) > mn and kesir.endswith("0"):
        kesir = kesir[:-1]
    sifir = set(tam + kesir) <= {"0"}
    isaret = "" if sifir else ("-" if n < 0 else "")
    return isaret + f"{int(tam):,}" + ("." + kesir if kesir else "")


def komsu(x: float, yon: int) -> float:
    b = struct.unpack("<q", struct.pack("<d", x))[0]
    return struct.unpack("<d", struct.pack("<q", b + yon))[0]


def supurme_girdisi() -> list[list]:
    """Deterministik: tam yarımlar, ikili-yarım kenarları, komşular, rastgele."""
    r = random.Random(20261008)
    g: list[list] = []
    for h in range(0, 9):
        for _ in range(160):
            k = r.randrange(0, 10 ** r.randrange(1, 7))
            x = (k + 0.5) / 10 ** h            # ondalık yarım (çoğu ikilide yarım değil)
            for v in (x, komsu(x, 1), komsu(x, -1)):
                g.append([v, h, h])
                g.append([-v, h, h])
    for j in range(1, 12):                     # ikilide TAM yarımlar: m/2^j
        for m in range(1, 2 ** min(j, 6) * 3, 2):
            v = m / 2 ** j
            for h in range(0, min(j, 9)):
                g.append([v, h, h])
    for _ in range(1200):                      # rastgele büyüklük, değişken hane
        v = 10 ** r.uniform(-9, 12) * (1 if r.random() < 0.7 else -1)
        mn = r.randrange(0, 5)
        g.append([v, mn, r.randrange(mn, 9)])
    for v in (1.005, 0.000012345, 0.125, 2.5, 1e15 + 0.5, 4503599627370495.5, 9.0e18, 1e-300, 5e-324):
        g.append([v, 2, 2]); g.append([v, 0, 8])
    return g


def sunucu_kopyasi() -> tuple[bytes | None, str]:
    p = subprocess.run(["bash", str(KOPRU), "--yol"], capture_output=True, text=True,
                       cwd=KOK, stdin=subprocess.DEVNULL)
    if p.returncode != 0 or not p.stdout.strip():
        return None, "sunucu köprüsü çözülemedi"
    kok = Path(p.stdout.strip())
    disk = kok / SUNUCU_YOL
    if disk.is_file():
        return disk.read_bytes(), f"{kok.name}/{SUNUCU_YOL} (disk)"
    for ref in ("origin/sk", "origin/sk-k6-sayi"):
        # Kanca içinde GIT_* iOS deposunu gösterir; yalnız bu çağrıda temizlenir.
        temiz = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
        g = subprocess.run(["git", "-C", str(kok), "show", f"{ref}:{SUNUCU_YOL}"],
                           capture_output=True, stdin=subprocess.DEVNULL, env=temiz)
        if g.returncode == 0:
            return g.stdout, f"{ref}:{SUNUCU_YOL}"
    return None, f"{SUNUCU_YOL} ne diskte ne origin/sk ne origin/sk-k6-sayi'da"


def bitler(x: float) -> str:
    return "%016x" % struct.unpack("<Q", struct.pack("<d", float(x)))[0]


def harness_girdisi(tablo: dict, supurme: list[list]) -> dict:
    """Tablo + süpürme; her `n` bit deseni (Python `float()` kesin ayrıştırır)."""
    g = {b: [{**r, "n": bitler(r["n"])} if "n" in r else dict(r) for r in tablo[b]] for b in ALT}
    g["supurme"] = [[bitler(v), mn, mx] for v, mn, mx in supurme]
    return g


def swift_olcumu(tablo: dict, supurme: list[list]) -> tuple[dict | None, str]:
    swiftc = shutil.which("swiftc")
    if not swiftc:
        p = subprocess.run(["xcrun", "-f", "swiftc"], capture_output=True, text=True,
                           env={**os.environ, "DEVELOPER_DIR": DEVELOPER_DIR})
        swiftc = p.stdout.strip() if p.returncode == 0 else None
    if not swiftc:
        return None, "swiftc bulunamadı (DEVELOPER_DIR?)"
    eksik = [str(k) for k in KAYNAKLAR + [HARNESS] if not k.is_file()]
    if eksik:
        return None, f"kaynak yok: {eksik}"
    # Önbellek DERLEMEYİ atlar, DENETİMİ atlamaz: ikili her koşuda çalışır.
    ozet = hashlib.sha256()
    for k in KAYNAKLAR + [HARNESS]:
        ozet.update(k.read_bytes())
    ozet.update(subprocess.run([swiftc, "--version"], capture_output=True, text=True).stdout.encode())
    onbellek = Path(tempfile.gettempdir()) / f"sk-sayi-{ozet.hexdigest()[:16]}"
    if not onbellek.is_file():
        with tempfile.TemporaryDirectory() as td:
            gecici = Path(td) / "sayi"
            d = subprocess.run([swiftc, *map(str, KAYNAKLAR), str(HARNESS), "-o", str(gecici)],
                               capture_output=True, text=True,
                               env={**os.environ, "DEVELOPER_DIR": DEVELOPER_DIR})
            if d.returncode != 0:
                hata = [l for l in d.stderr.splitlines() if "error:" in l] or d.stderr.strip().splitlines() or [""]
                return None, "swiftc derlemedi: " + hata[0]
            for eski in Path(tempfile.gettempdir()).glob("sk-sayi-*"):
                try:
                    eski.unlink()
                except OSError:
                    pass
            shutil.copy2(gecici, onbellek)
            onbellek.chmod(0o755)
    with tempfile.NamedTemporaryFile("w", suffix=".json", delete=False) as f:
        json.dump(harness_girdisi(tablo, supurme), f)
        girdi = f.name
    try:
        r = subprocess.run([str(onbellek), girdi], capture_output=True, text=True)
    finally:
        os.unlink(girdi)
    if r.returncode != 0:
        return None, "harness çöktü: " + (r.stderr.strip().splitlines() or [""])[-1]
    try:
        return json.loads(r.stdout), ""
    except json.JSONDecodeError as e:
        return None, f"harness çıktısı JSON değil: {e}"


def karsilastir(tablo: dict, olcum: dict, supurme: list[list]) -> list[str]:
    sapma: list[str] = []
    for bolum in ALT:
        yasa = "N2" if bolum in N2_BOLUMLER else "N1"
        bek, olc = tablo.get(bolum, []), olcum.get(bolum, [])
        if len(bek) != len(olc):
            sapma.append(f"{yasa} {bolum}: ölçülen {len(olc)} satır ≠ tablo {len(bek)}")
            continue
        for i, (b, o) in enumerate(zip(bek, olc)):
            for dil in ("en", "tr"):
                if o.get(dil) != b[dil]:
                    girdi = b.get("n", b.get("s"))
                    sapma.append(f"{yasa} {bolum}[{i}] {girdi!r} {dil}: {o.get(dil)!r} ≠ {b[dil]!r}")
    sar = olcum.get("sar", {})
    beklenen_sar = {
        "SKSanalDolar.fiyat": ("N1", [{d: dolarli(r[d]) for d in ("en", "tr")} for r in tablo["fiyat"]]),
        "SKSanalDolar.yuzde": ("N1", tablo["yuzde"]),
        "SKStrikeBicim.yuzde": ("N1", tablo["yuzde"]),
        "SKKlavyeMerdiveni.kaldiracYazisi": ("N2", [r for r in tablo["kaldirac"] if r["hane"] == 1]),
        "SKStrikeBicim.kaldirac": ("N2", [r for r in tablo["kaldirac"] if r["hane"] == 1]),
    }
    for ad, (yasa, bek) in beklenen_sar.items():
        olc = sar.get(ad, [])
        if len(olc) != len(bek) or not bek:
            sapma.append(f"{yasa} sarmalayıcı {ad}: {len(olc)} satır ≠ {len(bek)}")
            continue
        for i, (b, o) in enumerate(zip(bek, olc)):
            for dil in ("en", "tr"):
                if o.get(dil) != b[dil]:
                    sapma.append(f"{yasa} sarmalayıcı {ad}[{i}] {dil}: {o.get(dil)!r} ≠ {b[dil]!r}")
    for k, v in EK_BEKLENEN.items():
        if olcum.get("ek", {}).get(k) != v:
            sapma.append(f"N1 ek {k}: {olcum.get('ek', {}).get(k)!r} ≠ {v!r}")
    olc_s = olcum.get("supurme", [])
    if len(olc_s) != len(supurme):
        sapma.append(f"N1 süpürme: {len(olc_s)} ölçüm ≠ {len(supurme)} girdi")
    else:
        dusen = [(g, o, kural_sayi(*g)) for g, o in zip(supurme, olc_s) if o != kural_sayi(*g)]
        for g, o, b in dusen[:6]:
            sapma.append(f"N1 süpürme {g[0]!r} hane {g[1]}…{g[2]}: {o!r} ≠ kesin {b!r}")
        if len(dusen) > 6:
            sapma.append(f"N1 süpürme: … toplam {len(dusen)} sapma")
    return sapma


def devir_denetimi() -> list[str]:
    sapma: list[str] = []
    for yol, desen in DEVIR:
        p = UYG / yol
        if not p.is_file():
            sapma.append(f"N1 DEVİR: {yol} yok")
            continue
        t = re.sub(r"//[^\n]*", "", p.read_text(encoding="utf-8"))
        bulunan = 0
        for m in re.finditer(desen, t):
            # İmzadan sonraki ilk gövde: bir sonraki `static func`a kadar.
            son = t.find("static func", m.end())
            govde = t[m.end(): son if son != -1 else len(t)]
            bulunan += 1
            if "SKSayi." not in govde:
                sapma.append(f"N1 DEVİR: {yol} `{m.group(0)[:60]}…` gövdesi `SKSayi`ye devretmiyor")
        if bulunan < DEVIR_ALT[yol]:
            sapma.append(f"N1 DEVİR: {yol} {bulunan} dilli imza < {DEVIR_ALT[yol]} (vakum)")
    return sapma


def main() -> int:
    if not YEREL.is_file():
        print(f"🔴 ÖLÇÜLEMEDİ: yerel vektör kopyası yok ({YEREL.relative_to(KOK)})")
        return 2
    yerel = YEREL.read_bytes()
    sunucu, kaynak = sunucu_kopyasi()
    if sunucu is None:
        print(f"🔴 ÖLÇÜLEMEDİ (A ayna): {kaynak}")
        return 2
    if sunucu != yerel:
        print(f"🔴 A AYNA: yerel kopya ≠ {kaynak} — Server'dan bayt bayt tazele, sonra `SKSayi`yı tabloya uydur")
        return 1
    tablo = json.loads(yerel)
    if any(len(tablo.get(b, [])) < n for b, n in ALT.items()) or \
            any(not {"en", "tr"} <= set(r) for b in ALT for r in tablo.get(b, [])):
        print(f"🔴 ÖLÇÜLEMEDİ (Ö vakum): bölüm tabanları {ALT}, her satır en+tr")
        return 2
    supurme = supurme_girdisi()
    if len(supurme) < SUPURME_ALT:
        print(f"🔴 ÖLÇÜLEMEDİ (Ö vakum): süpürme {len(supurme)} < {SUPURME_ALT}")
        return 2
    olcum, hata = swift_olcumu(tablo, supurme)
    if olcum is None:
        print(f"🔴 ÖLÇÜLEMEDİ: {hata}")
        return 2
    # Ö — karşılaştırıcı kör değil: bozuk beklenti sapma doğurmalı.
    bozuk = json.loads(yerel)
    bozuk["sayi"][0]["tr"] += "x"
    bozuk["kaldirac"][0]["en"] += "x"
    oz = karsilastir(bozuk, olcum, supurme)
    if not any(s.startswith("N1 sayi[0]") for s in oz) or not any(s.startswith("N2 kaldirac[0]") for s in oz) \
            or kural_sayi(0.125, 2, 2) != "0.13" or kural_sayi(1.005, 2, 2) != "1.00":
        print("🔴 ÖLÇÜLEMEDİ (Ö öz-sınav): karşılaştırıcı ya da Python kesin kuralı kör")
        return 2
    sapma = karsilastir(tablo, olcum, supurme) + devir_denetimi()
    if sapma:
        print(f"🔴 SAYI SAPMA ({len(sapma)}) — tablo: {kaynak}")
        for s in sapma:
            print("  ·", s)
        return 1
    n1 = sum(len(tablo[b]) for b in ALT if b not in N2_BOLUMLER) * 2
    n2 = sum(len(tablo[b]) for b in N2_BOLUMLER) * 2
    print(f"✅ SAYI VEKTÖRLERİ BİREBİR: N1 {n1} + N2 {n2} karşılaştırma (EN+TR) · sarmalayıcı 5 · "
          f"ek {len(EK_BEKLENEN)} · süpürme {len(supurme)} (kesin değer) · devir · ayna = {kaynak}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
