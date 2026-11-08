#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
WS TEK SOKET NÖBETİ — uygulama ömrü boyunca tek soket; devredilen oturum geri çalınmaz (X67 · 2026-11-08)

═══ NEDEN VAR ════════════════════════════════════════════════════════════════
X60 (547): Classic koşularının dakikalarında yerel API'de «WS old connection closed (replaced)» 1 → 93.
X67 ölçümü (sim klonu SK-543-x67, aynı misafir uid, yerel API):
  • TEK istemci, taban 55210f03: Classic 5,5 dk gezinti (LFA · Activity · Pro · kaydırma · Long sheet ·
    3× arka plan/ön plan) → istemci 1 soket, sunucu 0 replaced. Tek sim yeniden açılış = disconnected +
    connected, replaced DEĞİL.
  • AYNI UID'Lİ İKİ istemci: ikinci açılış 1 replaced; ilki `sessionReplaced` alıp susar — ama Classic'te
    her `onAppear` `RealTimeCenter.shared.connect()` (PositionsList · SignalPositionsList) devredilen
    oturumu GERİ ÇALAR → öteki istemci replaced → o da kendi ekranında geri çalar: ping-pong. X60'ta
    dört oturumun aynı uid'li sim klonları aynı anda Classic UI testleri koşuyordu.
  • Yan kusur: `handleFailureLocked` hatalı soketi iptal etmeden `task = nil` yapıyordu; soket canlıysa
    yenisi açılınca TEK uygulama da sunucuda replaced üretir.

═══ YASALAR ══════════════════════════════════════════════════════════════════
  T1 BAYRAK — `RealTimeService`te kalıcı `private var oturumDevredildi = false`.
  T2 KONUR — `case "sessionReplaced"` gövdesi `self.oturumDevredildi = true` yazar; dosyada başka `= true` yok.
  T3 TEK KAPI — `connectInternal` gövdesinin İLK guard'ı `guard !oturumDevredildi else { return }`
     (`isConnecting = true` ve `webSocketTask(`dan önce).
  T4 YALNIZ AÇIK NİYET TEMİZLER — `oturumDevredildi = false` tam üç fonksiyonda: `connect` (yalnız
     `if devral {` dalında), `disconnect`, `reconnect`. Başka yerde yok.
  T5 CONNECT SIRASI — `connect` gövdesinde `if devral` → `guard !self.oturumDevredildi` → `connectInternal()`.
  T6 YETİM SOKET YOK — `handleFailureLocked` içindeki her `task = nil` satırından hemen önce `task?.cancel(`.
  T7 TEK ÜRETİCİ — `CryptoHighway/` içinde `.webSocketTask(with:` tam 1 (connectInternal), `RealTimeService(`
     kurucusu tam 1 (`RealTimeCenter`).
  T8 DEVRAL YALNIZ GİRİŞTE — `connect(devral: true)` yalnız `ViewModel/AuthViewModel.swift`te; `RealTimeCenter`
     `connect(devral:)`i servise iletir.

⚠ ÖLÇÜLEMEDİ ≠ TEMİZ: dosya yoksa 2 döner. Mutasyon: `python3 tools/numbers/ws_tek_soket_x67_mutasyon.py`.
`SK_TRAIN_KOK=<kopya kökü>` ile gölge kopya ölçülür.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_TRAIN_KOK") or Path(__file__).resolve().parents[2])
KAYNAK = KOK / "CryptoHighway"
SERVIS = KAYNAK / "Service/RealTime/RealTimeService.swift"
AUTH = KAYNAK / "ViewModel/AuthViewModel.swift"


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return re.sub(r"//[^\n]*", "", t)


def govde(t: str, imza: str) -> str | None:
    i = t.find(imza)
    if i < 0:
        return None
    j = t.find("{", i)
    d = 0
    for k in range(j, len(t)):
        if t[k] == "{":
            d += 1
        elif t[k] == "}":
            d -= 1
            if d == 0:
                return t[j:k + 1]
    return None


def main() -> int:
    if not SERVIS.exists() or not AUTH.exists():
        print(f"⚠ ÖLÇÜLEMEDİ: {SERVIS} / {AUTH} yok")
        return 2
    s = yorumsuz(SERVIS.read_text(encoding="utf-8"))
    hata: list[str] = []

    # T1
    if not re.search(r"private var oturumDevredildi\s*=\s*false\b", s):
        hata.append("T1 kalıcı `oturumDevredildi` bayrağı yok")

    # T2
    i = s.find('case "sessionReplaced":')
    blok = s[i:s.find("case ", i + 10)] if i >= 0 else ""
    if "self.oturumDevredildi = true" not in blok:
        hata.append("T2 sessionReplaced bayrağı kalıcı kurmuyor")
    if len(re.findall(r"oturumDevredildi\s*=\s*true", s)) != 1:
        hata.append("T2 `oturumDevredildi = true` tam 1 olmalı")

    # T3
    ci = govde(s, "private func connectInternal()")
    if not ci:
        hata.append("T3 connectInternal bulunamadı")
    else:
        guardlar = re.findall(r"guard\s+([^\n{]*?)\s*else", ci)
        if not guardlar or guardlar[0].strip() != "!oturumDevredildi":
            hata.append(f"T3 connectInternal'ın ilk guard'ı devir kapısı değil: {guardlar[:1]}")
        g = ci.find("!oturumDevredildi")
        for son in ("isConnecting = true", "webSocketTask("):
            if g < 0 or ci.find(son) < 0 or ci.find(son) < g:
                hata.append(f"T3 devir kapısı `{son}`dan önce değil")

    # T4 + T5
    temiz = [m.start() for m in re.finditer(r"(?<!var )oturumDevredildi\s*=\s*false\b", s)]
    sahip = {}
    for ad, imza in (("connect", "public func connect(devral: Bool = false)"),
                     ("disconnect", "public func disconnect()"), ("reconnect", "public func reconnect()")):
        b = govde(s, imza)
        if not b:
            hata.append(f"T4 `{imza}` yok")
            continue
        bas = s.find(b)
        sahip[ad] = (bas, bas + len(b), b)
    icinde = sum(1 for p in temiz if any(a <= p < z for a, z, _ in sahip.values()))
    if len(temiz) != 3 or icinde != 3:
        hata.append(f"T4 `oturumDevredildi = false` {len(temiz)} yerde, açık niyet fonksiyonlarında {icinde} (3/3 olmalı)")
    for ad in ("disconnect", "reconnect"):
        if ad in sahip and "oturumDevredildi = false" not in sahip[ad][2]:
            hata.append(f"T4 `{ad}` bayrağı temizlemiyor")
    if "connect" in sahip:
        b = sahip["connect"][2]
        if not re.search(r"if devral \{\s*self\.oturumDevredildi = false\s*\}", b):
            hata.append("T4 connect bayrağı yalnız `if devral {` dalında temizlemeli")
        a, g, c = b.find("if devral"), b.find("guard !self.oturumDevredildi"), b.find("self.connectInternal()")
        if not (0 <= a < g < c):
            hata.append("T5 connect sırası: if devral → guard !self.oturumDevredildi → connectInternal()")

    # T6
    hf = govde(s, "private func handleFailureLocked(")
    if not hf:
        hata.append("T6 handleFailureLocked yok")
    else:
        satirlar = [x.strip() for x in hf.splitlines() if x.strip()]
        for k, x in enumerate(satirlar):
            if x == "task = nil" and (k == 0 or not satirlar[k - 1].startswith("task?.cancel(")):
                hata.append("T6 handleFailureLocked: `task = nil` öncesinde `task?.cancel(` yok (yetim soket)")
        if hf.count("task = nil") < 2:
            hata.append("T6 handleFailureLocked iki dalı bekleniyordu")

    # T7 + T8
    uret = kurucu = 0
    devral_yerleri = []
    for p in KAYNAK.rglob("*.swift"):
        t = yorumsuz(p.read_text(encoding="utf-8", errors="replace"))
        uret += t.count(".webSocketTask(with:")
        kurucu += len(re.findall(r"=\s*RealTimeService\(", t))
        if "connect(devral: true)" in t:
            devral_yerleri.append(str(p.relative_to(KAYNAK)))
    if uret != 1:
        hata.append(f"T7 `.webSocketTask(with:` {uret} (1 olmalı)")
    if kurucu != 1:
        hata.append(f"T7 `RealTimeService(` kurucusu {kurucu} (1 olmalı)")
    if devral_yerleri != ["ViewModel/AuthViewModel.swift"]:
        hata.append(f"T8 `connect(devral: true)` yerleri {devral_yerleri} (yalnız AuthViewModel)")
    if "public func connect(devral: Bool = false) { service.connect(devral: devral) }" not in s:
        hata.append("T8 RealTimeCenter `connect(devral:)`i servise iletmiyor")

    for h in hata:
        print("🔴", h)
    print(f"{'✅' if not hata else '🔴'} ws_tek_soket_x67: {8 - len({h[:2] for h in hata})}/8 yasa")
    return 1 if hata else 0


if __name__ == "__main__":
    sys.exit(main())
