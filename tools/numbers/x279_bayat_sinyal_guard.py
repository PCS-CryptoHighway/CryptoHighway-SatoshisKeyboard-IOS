#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
X279 BAYAT SİNYAL KARTI NÖBETİ — iOS `signal:update` dürtüsünü dinler (sk-orkestra #279, 2026-11-19)

═══ NEDEN DOĞDU ══════════════════════════════════════════════════════════════
Server `3b1d01ef` sinyal değişince `{type:'signal:update', payload:{kind,signalId,ts}}`
karesini basıyor (`src/features/mission/signal.channel.ts`). iOS bu kareyi
tanımıyordu (`RealTimeService` switch'inde case yok, `default: break`) ve sinyal
önbelleği 24 saatti (`SignalRepository.signalTTL`): oyuncu bir güne kadar eski
sinyal kartı görebiliyordu.

═══ YASALAR ══════════════════════════════════════════════════════════════════
  Y1 · KARE      — `RealTimeService.handleText` içinde `case "signal:update":` var;
                   `SignalUpdateEnvelope.coz(data)` ile çözer ve `signalUpdates.send(` yayar.
  Y2 · FORWARD   — `RealTimeCenter.signalUpdates` servisin yayıncısını iletir.
  Y3 · ABONE     — `SignalViewModel` `RealTimeCenter.shared.signalUpdates`a abone olup
                   `sinyalDegisti()` çağırır; o da `invalidateCurrent()` + `forceRefresh: true`.
  Y4 · TTL       — `SignalRepository.signalTTL` literal ≤ 300 sn; `24 * 60 * 60` yok;
                   önbellek süresi `signalTTL`den yazılır.
  Y5 · BAĞLANMA  — `statePublisher` `.connected` geçişi (`dropFirst`) `sinyalDegisti()` çağırır.
  Y6 · SESSİZ    — dürtü tazelemesi `sessiz: true`; `getCurrentSignal` kart varken
                   `isSignalLoading`i açmaz (titreme yok) ve düşen sessiz okuma kartı silmez.
  D  · ÇEKİRDEK  — `SignalUpdate` + `SignalUpdateEnvelope` kaynaktan kesilip probe ile
                   swiftc'de derlenir; 8 vakanın hepsi tutar.
  V1 · VAKUM     — kaynak okunamazsa / kesilemezse / derlenemezse 🔴.
Kök: `SK_X279_KOK` (yoksa betiğin deposu). Mutasyon: `x279_bayat_sinyal_mutasyon.py`.
"""
from __future__ import annotations

import hashlib
import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_X279_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
RTS = UYG / "Service/RealTime/RealTimeService.swift"
REPO = UYG / "Service/Repository/SignalRepository.swift"
VM = UYG / "ViewModel/SignalViewModel.swift"
PROBE = Path(__file__).resolve().with_name("x279_bayat_sinyal_probe.swift")
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
VAKA = 8
TTL_AZAMI = 300


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return re.sub(r"//[^\n]*", "", t)


def blok(t: str, imza: str) -> str | None:
    i = t.find(imza)
    if i < 0:
        return None
    j = t.find("{", i)
    d = 0
    for k in range(j, len(t)):
        d += t[k] == "{"
        d -= t[k] == "}"
        if d == 0:
            return t[i:k + 1]
    return None


def case_govdesi(t: str, etiket: str) -> str | None:
    i = t.find(etiket)
    if i < 0:
        return None
    m = re.search(r'\n\s*(case\s+"|default\s*:)', t[i + len(etiket):])
    return t[i:i + len(etiket) + (m.start() if m else 0)]


def derle(kaynaklar: list[str], hata: list[str]) -> Path | None:
    h = hashlib.sha256("".join(kaynaklar).encode()).hexdigest()[:16]
    onbellek = Path(tempfile.gettempdir()) / f"sk-x279-{h}"
    if onbellek.is_file():
        return onbellek
    with tempfile.TemporaryDirectory(prefix="sk-x279-") as d:
        dosyalar = []
        for n, k in enumerate(kaynaklar):
            p = Path(d) / f"k{n}.swift"
            p.write_text(k, encoding="utf-8")
            dosyalar.append(str(p))
        cikti = Path(d) / "probe"
        try:
            r = subprocess.run(["xcrun", "swiftc", "-parse-as-library", *dosyalar, "-o", str(cikti)],
                               capture_output=True, text=True, timeout=900,
                               env=dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR))
        except (OSError, subprocess.TimeoutExpired) as e:
            hata.append(f"V1 VAKUM: swiftc koşmadı: {e}")
            return None
        if r.returncode != 0:
            hl = [l for l in r.stderr.splitlines() if "error:" in l] or ["?"]
            hata.append(f"D ÇEKİRDEK: probe derlenmedi: {hl[0][-220:]}")
            return None
        cikti.replace(onbellek)
    return onbellek


def main() -> int:
    for p in (RTS, REPO, VM, PROBE):
        if not p.is_file():
            print(f"🔴 V1 VAKUM: {p} yok")
            return 1
    rts_ham = RTS.read_text(encoding="utf-8")
    rts, repo, vm = (yorumsuz(p.read_text(encoding="utf-8")) for p in (RTS, REPO, VM))
    h: list[str] = []

    # Y1
    c = case_govdesi(rts, 'case "signal:update":')
    if c is None:
        h.append('Y1 KARE: `case "signal:update":` yok — kare `default`a düşüp atılıyor')
    elif "SignalUpdateEnvelope.coz(data)" not in c or "signalUpdates.send(" not in c:
        h.append("Y1 KARE: `signal:update` case'i kareyi çözüp `signalUpdates`a yaymıyor")

    # Y2
    if not re.search(r"public var signalUpdates: PassthroughSubject<SignalUpdate, Never> \{ service\.signalUpdates \}", rts):
        h.append("Y2 FORWARD: `RealTimeCenter.signalUpdates` iletilmiyor")

    # Y3
    init = blok(vm, "    init() {") or ""
    # Zincir kendi içinde: abonelik, sonraki `statePublisher` zincirinin `sinyalDegisti()`ine yaslanamaz (M4).
    if not re.search(r"RealTimeCenter\.shared\.signalUpdates\s*\.receive\(on: DispatchQueue\.main\)\s*"
                     r"\.sink \{ \[weak self\] _ in self\?\.sinyalDegisti\(\) \}", init):
        h.append("Y3 ABONE: `SignalViewModel.init` `signalUpdates`a abone olup `sinyalDegisti()` çağırmıyor")
    sd = blok(vm, "func sinyalDegisti()") or ""
    if "SignalRepository.shared.invalidateCurrent()" not in sd or "forceRefresh: true" not in sd:
        h.append("Y3 ABONE: `sinyalDegisti()` önbelleği düşürüp zorla çekmiyor")

    # Y4
    m = re.search(r"static let signalTTL: TimeInterval = ([\d\s\*\.]+)\n", repo)
    if not m:
        h.append("Y4 TTL: `static let signalTTL: TimeInterval = <literal>` okunamadı")
    else:
        try:
            deger = eval(m.group(1), {"__builtins__": {}})  # yalnız rakam ve * (desen süzdü)
        except Exception:
            deger = None
        if deger is None or deger > TTL_AZAMI:
            h.append(f"Y4 TTL: signalTTL {m.group(1).strip()} > {TTL_AZAMI} sn")
    if re.search(r"24\s*\*\s*60\s*\*\s*60", repo):
        h.append("Y4 TTL: 24 saatlik süre hâlâ depoda")
    if "expiry: Date().addingTimeInterval(self.signalTTL)" not in repo:
        h.append("Y4 TTL: önbellek süresi `signalTTL`den yazılmıyor")

    # Y5
    if not re.search(r"statePublisher[\s\S]{0,200}?\.connected[\s\S]{0,200}?dropFirst\(\)[\s\S]{0,200}?sinyalDegisti\(\)", init):
        h.append("Y5 BAĞLANMA: yeniden bağlanınca (`.connected`, `dropFirst`) tazeleme yok")

    # Y6
    if "sessiz: true" not in sd:
        h.append("Y6 SESSİZ: dürtü tazelemesi sessiz değil (kart yükleme hâline geçer)")
    g = blok(vm, "func getCurrentSignal(") or ""
    if not re.search(r"let kartKalir = sessiz && signalData != nil\s*\n\s*if !kartKalir \{[^}]*isSignalLoading = true", g):
        h.append("Y6 SESSİZ: `isSignalLoading` kart varken de açılıyor")
    if not re.search(r"if kartKalir \{ return \}", g):
        h.append("Y6 SESSİZ: düşen sessiz okuma eldeki kartı siliyor")

    # D
    zarf = [blok(rts_ham, "public struct SignalUpdate: Equatable"), blok(rts_ham, "struct SignalUpdateEnvelope: Decodable")]
    if None in zarf:
        h.append("V1 VAKUM: `SignalUpdate` / `SignalUpdateEnvelope` kaynaktan kesilemedi")
    else:
        b = derle(["import Foundation\n\n" + "\n\n".join(zarf) + "\n", PROBE.read_text(encoding="utf-8")], h)
        if b is not None:
            k = subprocess.run([str(b)], capture_output=True, text=True, timeout=120)
            try:
                v = json.loads(k.stdout)
            except json.JSONDecodeError:
                v = None
            if k.returncode != 0 or v is None:
                h.append(f"D ÇEKİRDEK: probe çöktü ({k.returncode})")
            else:
                if len(v) != VAKA:
                    h.append(f"D ÇEKİRDEK: {len(v)} vaka · beklenen {VAKA}")
                for x in v:
                    if not x["tuttu"]:
                        h.append(f"D ÇEKİRDEK: tutmadı — {x['ad']}")

    if h:
        print(f"🔴 x279_bayat_sinyal_guard — {len(h)} ihlal")
        for x in h:
            print("  🔴 " + x)
        return 1
    print(f"✅ X279 BAYAT SİNYAL: signal:update dinleniyor · önbellek ≤ {TTL_AZAMI} sn · yeniden bağlanınca tazelenir · "
          f"sessiz tazeleme · çekirdek {VAKA}/{VAKA}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
