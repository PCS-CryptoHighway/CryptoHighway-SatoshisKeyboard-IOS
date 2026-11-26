#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""SANAL $ VEKTÖR NÖBETİ — KARAR 52 · I1 (2026-10-03, dal sk-dalga8).

═══ NEDEN DOĞDU ══════════════════════════════════════════════════════════════
Sanal $ biçimi dört depoda (Server · iOS · RN · web) aynı girdiyle aynı
çıktıyı vermeli (`SANAL-DOLAR-ISTEMCI-KURALI.md`, proje kökü, tek kaynak).
iOS `SKSanalDolar` `en_US_POSIX` sabitti: TR oyuncu `$10,000.00` okuyordu;
`formatToShortNumber` negatif tutarı 999.9'a kırpıyordu (-$999.950 →
`-$999.9K`, kaybı küçük gösterir). Bu nöbet ortak vektör tablosunu Swift'te
BİREBİR koşar: biçimleyici kayarsa kırmızı.

═══ NE ÖLÇÜLÜR ═══════════════════════════════════════════════════════════════
  V1 · METİN    — `SKSanalDolar.metin(p1x/100, dil:)` EN + TR = tablo (9 satır).
  V2 · İŞARETLİ — `isaretli` = metnin işaretli hâli (sıfırda `+`, `—` aynen).
  V5 · İŞARETLİ TABLO (v2 · #506) — `SKSanalDolar.isaretli(p1x/100, dil:)` EN + TR
                  = Server `isaretli` tablosu (6 satır; sıfırda `+`, kural dosyası).
  V6 · PNL TABLO (v2 · #506) — `SKSanalDolar.pnl(p1x/100, dil:)` EN + TR = Server
                  `pnl` tablosu (9 satır; cent'e sıfır yuvarlanan 0, ±0,4 P1X
                  İŞARETSİZ `$0.00`; ±0,5 → `±$0.01`). PnL yüzeyleri `pnl` okur.
  V3 · KISA     — `SKSanalDolar.kisa(p1x/100, dil:)` EN + TR = tablo (10 satır;
                  TR U+00A0 dahil, bayt bayt).
  V4 · GEÇİT    — paylaşılan `formatToShortNumber(Double)` negatifte kademe
                  atlar (-999.950 → "-1M"), pozitifte kırpar (999.999 →
                  "999.9K"), bedel yolu "1T"; `SKParaDili(kod:)` tr-TR → tr;
                  kural dosyasının tabloda olmayan satırları: -0 → `$0.00`,
                  cent'e sıfır yuvarlanan negatif işaretsiz (işaretlide `+`),
                  yarım cent sıfırdan uzağa (-0,005 → `-$0.01`).
  A  · AYNA     — yerel kopya `sanal-dolar-vektorleri.json` Server'ınkiyle bayt
                  bayt eşit. Server kopyası sırayla: köprü worktree'sinin
                  diski → `origin/sk` → `origin/sk-sanal-dolar`. Hiçbirinde
                  yoksa ÖLÇÜLEMEDİ (yerel kopya tek başına kanıt değildir).
  Ö  · ÖZ-SINAV — karşılaştırıcı sentetik bozuk beklentiyi yakalar; vakum:
                  metin ≥ 9, isaretli ≥ 6, pnl ≥ 9, kisa ≥ 10 satır, her
                  satırda iki dil.

Çıkış: 0 yeşil · 1 sapma · 2 ölçülemedi (ölçülemedi ≠ temiz).
Mutasyon sınavı: `python3 tools/numbers/sanal_dolar_vektor_mutasyon.py`.
"""
from __future__ import annotations

import hashlib
import json
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAKLAR = [KOK / "CryptoHighway/SK/Cekirdek/SKSanalDolar.swift",
             # K6 · I-K6-1: `fiyat/yuzde(…, dil:)` tek biçimleyici `SKSayi`ye devreder.
             KOK / "CryptoHighway/SK/Cekirdek/SKSayi.swift",
             KOK / "CryptoHighway/Extensions&Enums/SymbolFormatting.swift",
             # SymbolFormatting `buyukHarf(.kod)` çağırır (sk_cekirdek_guard ile aynı yan dosya).
             KOK / "CryptoHighway/Utils/BuyukHarf.swift"]
HARNESS = KOK / "tools/numbers/sanal-dolar/main.swift"
YEREL = KOK / "tools/numbers/sanal-dolar-vektorleri.json"
SUNUCU_YOL = "tests/icerik/sanal-dolar-vektorleri.json"
KOPRU = KOK / "tools/ortak/sunucu_koprusu.sh"
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")
METIN_ALT, KISA_ALT, ISARETLI_ALT, PNL_ALT = 9, 10, 6, 9
EK_BEKLENEN = {
    "formatToShortNumber(-999950)": "-1M",
    "formatToShortNumber(-1250)": "-1.3K",
    "formatToShortNumber(999999)": "999.9K",
    "formatCostToShortNumber(999902601522)": "1T",
    "SKParaDili(kod:tr-TR)": "tr",
    "SKParaDili(kod:en)": "en",
    "metin(-0.0,en)": "$0.00",
    "metin(-0.004,tr)": "$0,00",
    "isaretli(-0.004,en)": "+$0.00",
    "pnl(-0.004,en)": "$0.00",
    "pnl(-0.005,tr)": "-$0,01",
    "kisa(-0.0,tr)": "$0",
    "metin(-0.005,en)": "-$0.01",
    "metin(0.005,tr)": "$0,01",
}


def isaretli(m: str) -> str:
    return m if m == "—" or m.startswith("-") else "+" + m


def sunucu_kopyasi() -> tuple[bytes | None, str]:
    p = subprocess.run(["bash", str(KOPRU), "--yol"], capture_output=True, text=True,
                       cwd=KOK, stdin=subprocess.DEVNULL)
    if p.returncode != 0 or not p.stdout.strip():
        return None, "sunucu köprüsü çözülemedi"
    kok = Path(p.stdout.strip())
    disk = kok / SUNUCU_YOL
    if disk.is_file():
        return disk.read_bytes(), f"{kok.name}/{SUNUCU_YOL} (disk)"
    for ref in ("origin/sk", "origin/sk-sanal-dolar"):
        # Kanca içinde GIT_DIR/GIT_INDEX_FILE iOS deposunu gösterir; `-C` onu
        # ezmez → Server okunamaz. Git ortamı temizlenir (yalnız bu çağrıda).
        temiz = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
        g = subprocess.run(["git", "-C", str(kok), "show", f"{ref}:{SUNUCU_YOL}"],
                           capture_output=True, stdin=subprocess.DEVNULL, env=temiz)
        if g.returncode == 0:
            return g.stdout, f"{ref}:{SUNUCU_YOL}"
    return None, f"{SUNUCU_YOL} ne diskte ne origin/sk ne origin/sk-sanal-dolar'da"


def swift_olcumu() -> tuple[dict | None, str]:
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
    # Önbellek DERLEMEYİ atlar, DENETİMİ atlamaz (sk_cekirdek_guard deseni):
    # anahtar bütün girdilerin + swiftc sürümünün özeti; ikili her koşuda çalışır.
    ozet = hashlib.sha256()
    for k in KAYNAKLAR + [HARNESS]:
        ozet.update(k.read_bytes())
    ozet.update(subprocess.run([swiftc, "--version"], capture_output=True, text=True).stdout.encode())
    onbellek = Path(tempfile.gettempdir()) / f"sk-sanal-dolar-{ozet.hexdigest()[:16]}"
    if not onbellek.is_file():
        with tempfile.TemporaryDirectory() as td:
            gecici = Path(td) / "sd"
            d = subprocess.run([swiftc, *map(str, KAYNAKLAR), str(HARNESS), "-o", str(gecici)],
                               capture_output=True, text=True,
                               env={**os.environ, "DEVELOPER_DIR": DEVELOPER_DIR})
            if d.returncode != 0:
                return None, "swiftc derlemedi: " + (d.stderr.strip().splitlines() or [""])[-1]
            for eski in Path(tempfile.gettempdir()).glob("sk-sanal-dolar-*"):
                try:
                    eski.unlink()
                except OSError:
                    pass
            shutil.copy2(gecici, onbellek)
            onbellek.chmod(0o755)
    r = subprocess.run([str(onbellek), str(YEREL)], capture_output=True, text=True)
    if r.returncode != 0:
        return None, "harness çöktü: " + (r.stderr.strip().splitlines() or [""])[-1]
    try:
        return json.loads(r.stdout), ""
    except json.JSONDecodeError as e:
        return None, f"harness çıktısı JSON değil: {e}"


def karsilastir(tablo: dict, olcum: dict) -> list[str]:
    sapma = []
    for i, (b, o) in enumerate(zip(tablo["metin"], olcum["metin"])):
        for dil in ("en", "tr"):
            if o[dil] != b[dil]:
                sapma.append(f"V1 metin[{i}] p1x={b['p1x']} {dil}: {o[dil]!r} ≠ {b[dil]!r}")
            ik = "isaretli" + dil.capitalize()
            if o[ik] != isaretli(b[dil]):
                sapma.append(f"V2 isaretli[{i}] p1x={b['p1x']} {dil}: {o[ik]!r} ≠ {isaretli(b[dil])!r}")
    for i, (b, o) in enumerate(zip(tablo["kisa"], olcum["kisa"])):
        for dil in ("en", "tr"):
            if o[dil] != b[dil]:
                sapma.append(f"V3 kisa[{i}] p1x={b['p1x']} {dil}: {o[dil]!r} ≠ {b[dil]!r}")
    for yasa, ad in (("V5", "isaretli"), ("V6", "pnl")):
        for i, (b, o) in enumerate(zip(tablo[ad], olcum.get(ad, []))):
            for dil in ("en", "tr"):
                if o[dil] != b[dil]:
                    sapma.append(f"{yasa} {ad}[{i}] p1x={b['p1x']} {dil}: {o[dil]!r} ≠ {b[dil]!r}")
        if len(olcum.get(ad, [])) != len(tablo[ad]):
            sapma.append(f"{yasa} {ad}: ölçülen satır sayısı tabloyla eşit değil")
    if len(olcum["metin"]) != len(tablo["metin"]) or len(olcum["kisa"]) != len(tablo["kisa"]):
        sapma.append("V1/V3: ölçülen satır sayısı tabloyla eşit değil")
    for k, v in EK_BEKLENEN.items():
        if olcum.get("ek", {}).get(k) != v:
            sapma.append(f"V4 {k}: {olcum.get('ek', {}).get(k)!r} ≠ {v!r}")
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
        print(f"🔴 A AYNA: yerel kopya ≠ {kaynak} — `git -C ../Server show …` ile tazele, sonra biçimleyiciyi tabloya uydur")
        return 1
    tablo = json.loads(yerel)
    if len(tablo.get("metin", [])) < METIN_ALT or len(tablo.get("kisa", [])) < KISA_ALT or \
            len(tablo.get("isaretli", [])) < ISARETLI_ALT or len(tablo.get("pnl", [])) < PNL_ALT or \
            any(not {"en", "tr"} <= set(r) for r in tablo["metin"] + tablo["isaretli"] + tablo["pnl"] + tablo["kisa"]):
        print(f"🔴 ÖLÇÜLEMEDİ (Ö vakum): metin ≥ {METIN_ALT}, isaretli ≥ {ISARETLI_ALT}, pnl ≥ {PNL_ALT}, "
              f"kisa ≥ {KISA_ALT}, her satır en+tr")
        return 2
    olcum, hata = swift_olcumu()
    if olcum is None:
        print(f"🔴 ÖLÇÜLEMEDİ: {hata}")
        return 2
    # Ö — karşılaştırıcı kör değil: bir beklentiyi bozunca sapma çıkmalı.
    bozuk = json.loads(yerel)
    bozuk["kisa"][0]["tr"] += "x"
    bozuk["metin"][0]["en"] += "x"
    bozuk["isaretli"][0]["en"] += "x"
    bozuk["pnl"][0]["tr"] += "x"
    if len(karsilastir(bozuk, olcum)) < 4:
        print("🔴 ÖLÇÜLEMEDİ (Ö öz-sınav): karşılaştırıcı bozuk beklentiyi yakalamadı")
        return 2
    sapma = karsilastir(tablo, olcum)
    if sapma:
        print(f"🔴 SANAL $ SAPMA ({len(sapma)}) — tablo: {kaynak}")
        for s in sapma:
            print("  ·", s)
        return 1
    n = 2 * (len(tablo["metin"]) * 2 + len(tablo["isaretli"]) + len(tablo["pnl"]) + len(tablo["kisa"]))
    print(f"✅ SANAL $ VEKTÖRLERİ BİREBİR: {n} karşılaştırma (metin+isaretli {len(tablo['metin'])} · "
          f"isaretli tablo {len(tablo['isaretli'])} · pnl {len(tablo['pnl'])} · kisa {len(tablo['kisa'])} · EN+TR) "
          f"+ geçit {len(EK_BEKLENEN)} · ayna = {kaynak}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
