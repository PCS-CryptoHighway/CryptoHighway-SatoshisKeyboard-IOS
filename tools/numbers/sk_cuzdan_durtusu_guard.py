#!/usr/bin/env python3
"""
`sk:wallet` DÜRTÜSÜ NÖBETİ (M4 · I5-d eki, 2026-10-01)

═══ NEDEN VAR ════════════════════════════════════════════════════════════════
Server M2 bakiye değişince kişiye `{ type: 'sk:wallet', payload: { reason } }`
gönderir (`cuzdan.socket.ts`). Dürtü bakiye TAŞIMAZ; istemci okumazsa paket,
forge, streak sonrası üst çubuk eski sayıyı gösterir ve hiçbir şey kırmızı
yanmaz (09-30 itibarıyla iOS bu kareyi hiç işlemiyordu — RN emsali
`cuzdanDurtusu.ts`, dal `sk-ws-cuzdan`).

═══ YASALAR ══════════════════════════════════════════════════════════════════
  C1 KARE İŞLENİR — `RealTimeService.handleText` `case "sk:wallet"` dalında
     `SKCuzdanDurtusu.sebep(` çağırır ve `skWalletNudges.send(` yayınlar.
  C2 BAĞ KURULU — `RealTimeCenter` kurulurken `SKCuzdanDurtusu.bagla(` çağrılır.
  C3 ÜÇ OKUMA — bağ `getUserWallet(forceRefresh: true)` · `fetchGoldItem(
     forceRefresh: true)` · `getUserItems(forceRefresh: true)` çağırır (RN'in
     üç sorgusu: cüzdan · item-by-code · items).
  C4 SEBEP AYNASI — `SKCuzdanDurtusu.sebepler` = sunucunun `SkCuzdanDurtuSebebi`
     birleşimi (sıra dahil).
  C5 SAF KURAL KOŞAR — `SKCuzdanDurtusu.swift` + probe swiftc ile derlenir ve
     koşar (≥ 8 iddia, 0 düşen): sebep okunur · başka tür dürtü değildir ·
     sayı okunmaz · bozuk JSON düşer.

⚠ ÖLÇÜLEMEDİ ≠ TEMİZ: dosya, sunucu ya da swiftc yoksa 2 döner.
Mutasyon: `python3 tools/numbers/sk_cuzdan_durtusu_mutasyon.py`.
"""
from __future__ import annotations

import argparse
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
K = KOK / "CryptoHighway/Service/RealTime"
KURAL = K / "SKCuzdanDurtusu.swift"
BAG = K / "SKCuzdanDurtusuBagi.swift"
SERVIS = K / "RealTimeService.swift"
PROBE = Path(__file__).resolve().parent / "sk_cuzdan_durtusu_probe.swift"
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return re.sub(r"//[^\n]*", "", t)


def sunucu_sebepleri() -> list[str] | None:
    r = subprocess.run(["bash", str(KOK / "tools/ortak/sunucu_koprusu.sh"), "--yol"], capture_output=True, text=True)
    if r.returncode != 0:
        return None
    p = Path(r.stdout.strip()) / "src/features/sk-cuzdan/cuzdan.socket.ts"
    if not p.is_file():
        return None
    m = re.search(r"export type SkCuzdanDurtuSebebi\s*=(.*?);", p.read_text(encoding="utf-8"), flags=re.S)
    return re.findall(r"'([A-Za-z]+)'", m.group(1)) if m else None


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--kural", type=Path, default=KURAL)
    ap.add_argument("--bag", type=Path, default=BAG)
    ap.add_argument("--servis", type=Path, default=SERVIS)
    a = ap.parse_args()
    for p in (a.kural, a.bag, a.servis, PROBE):
        if not p.is_file():
            print(f"🔴 ÖLÇÜLEMEDİ: {p} yok")
            return 2
    kirmizi: list[str] = []
    s = yorumsuz(a.servis.read_text(encoding="utf-8"))
    i = s.find('case "sk:wallet":')
    dal = s[i:s.find("case \"", i + 10)] if i >= 0 else ""
    if not dal or "SKCuzdanDurtusu.sebep(" not in dal or "skWalletNudges.send(" not in dal:
        kirmizi.append('C1 KARE İŞLENMİYOR: `case "sk:wallet"` `SKCuzdanDurtusu.sebep(` → `skWalletNudges.send(` yapmıyor')
    if "SKCuzdanDurtusu.bagla(" not in s:
        kirmizi.append("C2 BAĞ KURULMAMIŞ: `RealTimeCenter` `SKCuzdanDurtusu.bagla(` çağırmıyor — dürtü kimseye ulaşmaz")
    b = yorumsuz(a.bag.read_text(encoding="utf-8"))
    for c in ("getUserWallet(forceRefresh: true)", "fetchGoldItem(forceRefresh: true)", "getUserItems(forceRefresh: true)"):
        if c not in b:
            kirmizi.append(f"C3 OKUMA EKSİK: bağ `{c}` çağırmıyor")
    sunucu = sunucu_sebepleri()
    if not sunucu:
        print("🔴 ÖLÇÜLEMEDİ: sunucunun `SkCuzdanDurtuSebebi` birleşimi okunamadı")
        return 2
    k = a.kural.read_text(encoding="utf-8")
    m = re.search(r"static let sebepler: \[String\] = \[(.*?)\]", k, flags=re.S)
    ios = re.findall(r'"([A-Za-z]+)"', m.group(1)) if m else []
    if ios != sunucu:
        kirmizi.append(f"C4 SEBEP AYNASI AYRIŞTI: iOS {ios} ≠ sunucu {sunucu}")
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    with tempfile.TemporaryDirectory(prefix="sk-cuzdan-") as d:
        cikti = Path(d) / "probe"
        derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(a.kural), str(PROBE), "-o", str(cikti)],
                               capture_output=True, text=True, env=env, timeout=240)
        if derle.returncode != 0:
            print("🔴 ÖLÇÜLEMEDİ: probe derlenmedi: " + ((derle.stderr.strip().splitlines() or ["?"])[-1]))
            return 2
        kos = subprocess.run([str(cikti)], capture_output=True, text=True, timeout=60)
    mm = re.search(r"IDDIA (\d+) DUSEN (\d+)", kos.stdout)
    if not mm or int(mm.group(1)) < 8 or mm.group(2) != "0" or kos.returncode != 0:
        dusen = [l.strip() for l in kos.stdout.splitlines() if l.startswith("✕")]
        kirmizi.append("C5 SAF KURAL DÜŞTÜ: " + ("; ".join(dusen[:3]) or kos.stdout[-200:]))
    if kirmizi:
        for x in kirmizi:
            print("🔴 " + x)
        return 1
    print(f"✅ sk:wallet: kare işlenir · bağ kurulu · üç okuma · {len(sunucu)} sebep aynası · {mm.group(1)} iddia")
    return 0


if __name__ == "__main__":
    sys.exit(main())
