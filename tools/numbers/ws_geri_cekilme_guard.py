#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
WS GERİ ÇEKİLME NÖBETİ — kesinti ne kadar uzarsa uzasın terminal CANLI'ya döner
(M1-D onarım A1 · DENETIM-M1D-E2E-2026-09-28)

═══ NEDEN VAR ════════════════════════════════════════════════════════════════
E2E denetimi: sunucu 53 s kapalı kaldı; uygulama 1-2-4-8-16 s denedi ve
00:51:34'ten sonra DURDU (`cfg.maxReconnectAttempts = 5`, 1.3 mirası). Sunucu
döndü, terminal sonsuza dek ÇEVRİMDIŞI kaldı; ön plana gelmek de kurtarmadı.
Açık pozisyonlu oyuncu CLOSE'a basamıyor, gözcünün kapanışını görmüyordu.

═══ YASALAR ══════════════════════════════════════════════════════════════════
  W1 SONSUZ — `RealTimeCenter` yapılandırması `maxReconnectAttempts`e SAYI
     yazmaz (`WSGeriCekilme.azamiDeneme` = nil); `CryptoHighway/` içinde
     `maxReconnectAttempts = <rakam>` satırı yok.
  W2 TEK FORMÜL — `nextBackoff` gecikmeyi `WSGeriCekilme.gecikme(` ile alır;
     merkez tavanı `WSGeriCekilme.tavan`.
  W3 ÖN PLAN — servis `willEnterForegroundNotification` dinler; `onPlanaGeldi`
     gövdesi `connectInternal()`den ÖNCE `reconnectAttempt = 0` yazar.
  W5 SERVİS DE DÖNER — `SKTerminalServisi` soket `.connected` olunca kapalı
     servisi (`acik != true`) `yenile()` ile yeniden yükler (canlı ölçüldü 09-28
     06:04: soket bağlandı, kotasyon "—" kaldı — "Henüz canlı kaynak yok").
  W6 KOTASYON UYANIR — `SKEmirPaneli` kotasyon görevinin kimliği `servis.acik`i
     taşır; servis açılınca yazılı teminat kotasyon alır.
  W4 GERÇEK ZAMAN — `WSGeriCekilme.swift` + `ws_geri_cekilme_probe.swift` swiftc
     ile derlenir ve KOŞAR (≥ 11 iddia, 0 düşen): tavan 30–60 s, sınır yok,
     kesinti 31/60/120/600/3600 s → dönüşten sonra CANLI ≤ tavan + 5 s; kontrol:
     eski sınır 5 ile 60 s kesinti ASLA dönmez; 1–3600 s taramasında en kötü
     dönüş ≤ tavan + 5 s.

⚠ ÖLÇÜLEMEDİ ≠ TEMİZ: swiftc yoksa ya da dosya bulunamazsa 2 döner.
Mutasyon: `python3 tools/numbers/ws_geri_cekilme_mutasyon.py` (gölge kopyada).
Elle: `--politika <yol> --servis <yol>` ile gölge kopya ölçülür.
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
KAYNAK = KOK / "CryptoHighway"
POLITIKA = KAYNAK / "Service/RealTime/WSGeriCekilme.swift"
SERVIS = KAYNAK / "Service/RealTime/RealTimeService.swift"
TERMINAL_SERVISI = KAYNAK / "SK/Terminal/SKTerminalServisi.swift"
EMIR_PANELI = KAYNAK / "SK/Terminal/SKEmirPaneli.swift"
PROBE = Path(__file__).resolve().parent / "ws_geri_cekilme_probe.swift"
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return re.sub(r"//[^\n]*", "", t)


def govde(t: str, imza: str) -> str:
    i = t.find(imza)
    if i < 0:
        return ""
    j = t.find("\n    }\n", i)
    return t[i:j] if j > 0 else t[i:]


def fikstur_kos(politika: Path) -> tuple[bool, str]:
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    with tempfile.TemporaryDirectory(prefix="sk-ws-") as d:
        cikti = Path(d) / "probe"
        derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(politika), str(PROBE),
                                "-o", str(cikti)], capture_output=True, text=True, env=env, timeout=240)
        if derle.returncode != 0:
            return False, "derlenmedi: " + ((derle.stderr.strip().splitlines() or ["?"])[-1])
        kos = subprocess.run([str(cikti)], capture_output=True, text=True, timeout=60)
    m = re.search(r"IDDIA (\d+) DUSEN (\d+)", kos.stdout)
    if kos.returncode != 0 or not m or m.group(2) != "0" or int(m.group(1)) < 11:
        dusen = [l.strip() for l in kos.stdout.splitlines() if l.strip().startswith("✕")]
        return False, f"fikstür düştü (çıkış {kos.returncode}): " + ("; ".join(dusen[:3]) or kos.stdout[-200:])
    g5 = [l.strip("✓ ").strip() for l in kos.stdout.splitlines() if "G5 kesinti 60 s" in l or "G7" in l]
    return True, f"{m.group(1)} iddia · " + " · ".join(g5)


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--politika", type=Path, default=POLITIKA)
    ap.add_argument("--servis", type=Path, default=SERVIS)
    ap.add_argument("--terminal", type=Path, default=TERMINAL_SERVISI)
    ap.add_argument("--emir", type=Path, default=EMIR_PANELI)
    a = ap.parse_args()
    for p in (a.politika, a.servis, a.terminal, a.emir, PROBE):
        if not p.is_file():
            print(f"🔴 ÖLÇÜLEMEDİ: {p} yok")
            return 2
    kirmizi: list[str] = []
    s = yorumsuz(a.servis.read_text(encoding="utf-8"))
    # W1 — servis dosyası gölge olabilir; öteki kaynak dosyalar yalnız gerçek ağaçtan.
    dosyalar = [(a.servis, s)] + [(p, yorumsuz(p.read_text(encoding="utf-8")))
                                  for p in KAYNAK.rglob("*.swift") if p.resolve() != SERVIS.resolve()]
    for p, t in dosyalar:
        if re.search(r"maxReconnectAttempts\s*=\s*\d", t):
            kirmizi.append(f"W1 SINIRLI DENEME: {p.name} `maxReconnectAttempts = <sayı>` yazıyor — kesinti uzarsa WS kalıcı ölür")
    if "cfg.maxReconnectAttempts = WSGeriCekilme.azamiDeneme" not in s:
        kirmizi.append("W1 MERKEZ POLİTİKAYI OKUMUYOR: `cfg.maxReconnectAttempts = WSGeriCekilme.azamiDeneme` yok")
    if "WSGeriCekilme.gecikme(" not in govde(s, "private func nextBackoff("):
        kirmizi.append("W2 İKİ FORMÜL: `nextBackoff` `WSGeriCekilme.gecikme(` çağırmıyor")
    if "cfg.maxReconnectDelay = WSGeriCekilme.tavan" not in s:
        kirmizi.append("W2 TAVAN DIŞARIDA: merkez `cfg.maxReconnectDelay = WSGeriCekilme.tavan` yazmıyor")
    if "UIApplication.willEnterForegroundNotification" not in s or "onPlanaGeldi()" not in s:
        kirmizi.append("W3 ÖN PLAN DİNLENMİYOR: `willEnterForegroundNotification` → `onPlanaGeldi()` yok")
    g = govde(s, "private func onPlanaGeldi(")
    if not g or "reconnectAttempt = 0" not in g or "connectInternal()" not in g \
            or g.find("reconnectAttempt = 0") > g.find("connectInternal()"):
        kirmizi.append("W3 ÖN PLANDA SAYAÇ: `onPlanaGeldi` `connectInternal()`den önce `reconnectAttempt = 0` yazmıyor")
    ts = yorumsuz(a.terminal.read_text(encoding="utf-8"))
    init = govde(ts, "private init()")
    if not init or ".filter { $0 == .connected }" not in init or "yenile()" not in init \
            or "self.acik != true" not in init:
        kirmizi.append("W5 SERVİS DÖNMÜYOR: `SKTerminalServisi.init` soket `.connected` olunca kapalı servisi `yenile()` etmiyor")
    em = yorumsuz(a.emir.read_text(encoding="utf-8"))
    m = re.search(r'\.task\(id: "([^"]*)"\) \{ await kotasyonIste\(\) \}', em)
    if not m or "servis.acik" not in m.group(1) or "durum.kotasyonAnahtari" not in m.group(1):
        kirmizi.append("W6 KOTASYON UYANMIYOR: `SKEmirPaneli` kotasyon görevinin kimliğinde `servis.acik` yok")
    ok, fikstur = fikstur_kos(a.politika)
    if not ok:
        kirmizi.append(f"W4 GERÇEK ZAMAN: {fikstur}")
    if kirmizi:
        print(f"🔴 WS GERİ ÇEKİLME: {len(kirmizi)} ihlal")
        for k in kirmizi:
            print(f"   ✕ {k}")
        return 1
    print(f"✅ WS GERİ ÇEKİLME: {fikstur} · sınır yok · tek formül · ön planda sayaç sıfır + hemen dene · servis ve kotasyon soketle döner")
    return 0


if __name__ == "__main__":
    sys.exit(main())
