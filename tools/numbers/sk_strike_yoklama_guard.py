#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
STRIKE YOKLAMA NÖBETİ — saniyede en çok 1 istek, tek sabit, bitişe hizalı son uyanış
(orkestra defteri madde 7 · 2026-09-28)

═══ NEDEN VAR ════════════════════════════════════════════════════════════════
Canlı strike `GET /sk/onboarding/strike/:id`i 250 ms'de bir yokluyordu (istek +
250 ms uyku ⇒ yerelde ölçülen hız ORKESTRA defterinde "~4/sn"). Sunucunun fiyatı
ise ≈ 500 ms'de bir değişir (`market:ticks:BTC:1s`, 2026-09-28 Redis'ten
okundu: aralıklar 500–1500 ms): dört isteğin en az ikisi aynı sayıyı getiriyordu.
KARAR (KARAR 16, dersler): 1/sn yoklama + sonuç anına hizalı son uyanış;
WS itmesi değil (yeni kanal + onarımdaki soket istemcisi = yeni kırılma noktası).
Kaynaklar `DURUM.md` › "Strike yoklaması 1/sn".

═══ YASALAR ══════════════════════════════════════════════════════════════════
  Y1 TEK SABİT — `SKUyanisStrikeServisi.swift`te `enum SKStrikeYoklama` içinde
     `static let aralikMs = 1000`; iOS kaynağında strike için başka yoklama
     sabiti (`SKStrikeServisi.yoklamaMs` vb.) YOK.
  Y2 DÖNGÜ SABİTTEN UYUR — `SKUyanisAkisi.swift` › `strikeKos(` gövdesindeki her
     `Task.sleep` `SKStrikeYoklama.sonrakiBeklemeMs(` üzerinden; sayı yazılmış
     uyku (`.milliseconds(250)`) ya da başka sabit YOK.
  Y3 HIZ + HİZA — `enum SKStrikeYoklama` bloğu söküp `sk_strike_yoklama_probe.swift`
     ile derlenir ve KOŞAR (≥ 10 iddia, 0 düşen): 15 sn strike'ta ≤ 16 istek,
     sonuç gecikmesi ≤ RTT (son uyanış `remainingMs`e hizalı), kalan ≤ 0 iken
     sıkı döngü yok.

⚠ ÖLÇÜLEMEDİ ≠ TEMİZ: dosya yoksa ya da swiftc çalışmazsa 2.
Mutasyon: `sk_strike_yoklama_mutasyon.py` (SK_STRIKE_YOKLAMA_SERVIS / _AKIS ile kopyaya bakar).
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
SERVIS = Path(os.environ.get("SK_STRIKE_YOKLAMA_SERVIS", KAYNAK / "SK/Uyanis/SKUyanisStrikeServisi.swift"))
AKIS = Path(os.environ.get("SK_STRIKE_YOKLAMA_AKIS", KAYNAK / "SK/Uyanis/SKUyanisAkisi.swift"))
PROBE = Path(__file__).resolve().parent / "sk_strike_yoklama_probe.swift"
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return re.sub(r"//[^\n]*", "", t)


def blok(t: str, imza: str) -> str:
    """`imza`dan başlayan bloğun tamamı (süslü parantez dengesiyle)."""
    i = t.find(imza)
    if i < 0:
        return ""
    j = t.find("{", i)
    derin = 0
    for k in range(j, len(t)):
        derin += {"{": 1, "}": -1}.get(t[k], 0)
        if derin == 0:
            return t[i:k + 1]
    return ""


def probe_kos(enum_blok: str) -> tuple[bool, str]:
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    with tempfile.TemporaryDirectory(prefix="sk-yoklama-") as d:
        kaynak = Path(d) / "SKStrikeYoklama.swift"
        kaynak.write_text(enum_blok + "\n", encoding="utf-8")
        cikti = Path(d) / "probe"
        derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(kaynak), str(PROBE), "-o", str(cikti)],
                               capture_output=True, text=True, env=env, timeout=240)
        if derle.returncode != 0:
            return False, "derlenmedi: " + ((derle.stderr.strip().splitlines() or ["?"])[-1])
        kos = subprocess.run([str(cikti)], capture_output=True, text=True, timeout=60)
    m = re.search(r"IDDIA (\d+) DUSEN (\d+)", kos.stdout)
    if kos.returncode != 0 or not m or m.group(2) != "0" or int(m.group(1)) < 10:
        dusen = [l.strip() for l in kos.stdout.splitlines() if l.strip().startswith("✕")]
        return False, f"fikstür düştü (çıkış {kos.returncode}): " + ("; ".join(dusen[:3]) or kos.stdout[-200:])
    olcum = [l.strip() for l in kos.stdout.splitlines() if l.strip().startswith("Y3 rtt=40")]
    return True, f"{m.group(1)} iddia · " + " · ".join(olcum)


def main() -> int:
    for p in (SERVIS, AKIS, PROBE):
        if not p.is_file():
            print(f"🔴 ÖLÇÜLEMEDİ: {p} yok")
            return 2
    kirmizi: list[str] = []
    s = yorumsuz(SERVIS.read_text(encoding="utf-8"))
    e = blok(s, "enum SKStrikeYoklama")
    if not e:
        kirmizi.append("Y1 SABİT YOK: `enum SKStrikeYoklama` bulunamadı")
    elif len(re.findall(r"static let aralikMs = 1000\b", e)) != 1:
        kirmizi.append("Y1 ARALIK 1000 DEĞİL: `static let aralikMs = 1000` tek kez yazılı değil")
    # Servis dosyasında `SKStrikeYoklama` dışında yoklama sabiti · hiçbir dosyada eski ad.
    ikinci = [SERVIS.name] if re.search(r"yoklamaMs\s*=", s.replace(e, "")) else []
    dosyalar = {p.resolve(): p for p in KAYNAK.rglob("*.swift")}
    dosyalar[(KAYNAK / "SK/Uyanis/SKUyanisStrikeServisi.swift").resolve()] = SERVIS
    dosyalar[(KAYNAK / "SK/Uyanis/SKUyanisAkisi.swift").resolve()] = AKIS
    ikinci += sorted(p.name for p in dosyalar.values()
                     if re.search(r"SKStrikeServisi\.yoklamaMs", yorumsuz(p.read_text(encoding="utf-8"))))
    if ikinci:
        kirmizi.append(f"Y1 İKİNCİ SABİT: strike yoklaması başka sabitten okunuyor: {', '.join(map(str, ikinci))}")
    a = yorumsuz(AKIS.read_text(encoding="utf-8"))
    g = blok(a, "private func strikeKos(")
    uykular = re.findall(r"Task\.sleep\([^\n]*", g)
    if not g or not uykular:
        kirmizi.append("Y2 DÖNGÜ YOK: `strikeKos(` ya da içindeki `Task.sleep` bulunamadı")
    for u in uykular:
        if "SKStrikeYoklama.sonrakiBeklemeMs(" not in u:
            kirmizi.append(f"Y2 SABİTSİZ UYKU: `strikeKos(` içinde `{u.strip()}`")
    if e:
        ok, olcum = probe_kos(e)
        if not ok:
            kirmizi.append(f"Y3 HIZ + HİZA: {olcum}")
    else:
        olcum = ""
    if kirmizi:
        print(f"🔴 STRIKE YOKLAMA: {len(kirmizi)} ihlal")
        for k in kirmizi:
            print(f"   ✕ {k}")
        return 1
    print(f"✅ STRIKE YOKLAMA: tek sabit 1000 ms · döngü sabitten uyur · {olcum}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
