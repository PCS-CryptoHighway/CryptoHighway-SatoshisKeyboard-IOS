#!/usr/bin/env python3
"""X233 İSTEMCİ WS KAPATMA ANAHTARI — yalnız DEBUG (2026-11-14) · mutasyon: x233_ws_anahtari_mutasyon.py

Kök (X227 raporu): yedek fiyat kipinin iki hâli («istemci soketi kopuk, Server canlı» → yedekle LIVE · «Server akışı
ölü» → OFFLINE) simde kareye alınamıyordu; canlı 3000'in akışı kapatılamaz. Ölçüm aracı: `-sk_ws_kapali` başlatma
argümanı istemci soketini açtırmaz. Bu anahtar Release'e sızarsa oyuncunun soketi hiç açılmayabilir → kırmızı.

  A1 DOSYA DEBUG — `SKWSKapatmaAnahtari.swift`in bütün kodu `#if DEBUG … #endif` içinde (ilk kod satırı `#if DEBUG`,
     son `#endif`); argüman adı yalnız orada tanımlı.
  A2 HER GEÇİŞ DEBUG — `CryptoHighway/` altındaki her `SKWSKapatmaAnahtari` / `-sk_ws_kapali` geçişi (yorum dışı)
     `#if DEBUG` bloğunun içinde.
  A3 KAPI YERİ — `RealTimeService.connectInternal` gövdesi anahtarı `guard !SKWSKapatmaAnahtari.acik else { return }`
     ile, `webSocketTask(with:` kurulmadan ÖNCE ve `statePublisher.send(.connecting)`ten ÖNCE okur (durum
     `.disconnected` kalır, CONNECTING'de asılı kalmaz).
  A4 KALICI DEĞİL — anahtar yalnız `ProcessInfo…arguments`ten okunur (UserDefaults / @AppStorage / environment yok);
     paylaşılan şemada `-sk_ws_kapali` açık argüman olarak durmaz (her Debug koşusu soketsiz kalmasın).
  V1 ÖLÇÜLEBİLİRLİK — dosyalar okunur, çıpalar bulunur; değilse ⚪ (çıkış 2).

Kök: `SK_X233_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X233_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
ANAHTAR = UYG / "Service" / "RealTime" / "SKWSKapatmaAnahtari.swift"
SERVIS = UYG / "Service" / "RealTime" / "RealTimeService.swift"
SEMALAR = KOK / "CryptoHighway.xcodeproj" / "xcshareddata" / "xcschemes"
ARGUMAN = "-sk_ws_kapali"
AD = "SKWSKapatmaAnahtari"
YASALAR = ("A1", "A2", "A3", "A4", "V1")


def yorumsuz(s: str) -> str:
    """`//` ve `/* */` yorumlarını boşlukla örter; dize içi korunur; satır yapısı korunur."""
    out, i, n, dize = [], 0, len(s), False
    while i < n:
        c = s[i]
        if dize:
            out.append(c)
            if c == "\\" and i + 1 < n:
                out.append(s[i + 1]); i += 2; continue
            if c in '"\n':
                dize = False
            i += 1
        elif c == '"':
            dize = True; out.append(c); i += 1
        elif s.startswith("//", i):
            j = s.find("\n", i); j = n if j < 0 else j
            out.append(" " * (j - i)); i = j
        elif s.startswith("/*", i):
            j = s.find("*/", i + 2); j = n if j < 0 else j + 2
            out.append(re.sub(r"[^\n]", " ", s[i:j])); i = j
        else:
            out.append(c); i += 1
    return "".join(out)


def debug_icinde(metin: str, konum: int) -> bool:
    """`konum` bir `#if DEBUG … #endif` bloğunun içinde mi (iç içe sayılır; `#else` DEBUG dalını kapatır)."""
    yigin: list[bool] = []
    for m in re.finditer(r"^\s*#(if\b.*|elseif\b.*|else\b|endif\b)", metin[:konum], re.M):
        g = m.group(1)
        if g.startswith("if"):
            yigin.append(bool(re.match(r"if\s+DEBUG\s*$", g.strip())))
        elif g.startswith("else") and yigin:
            yigin[-1] = False
        elif g.startswith("endif") and yigin:
            yigin.pop()
    return any(yigin)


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


def oku(p: Path, yasa: dict) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"{p.relative_to(KOK)} okunamadı: {e}")
        return ""


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in YASALAR}
    anahtar = oku(ANAHTAR, yasa)
    servis = oku(SERVIS, yasa)
    if not UYG.is_dir():
        yasa["V1"].append("CryptoHighway/ yok")

    # A1 — dosyanın bütün kodu DEBUG içinde
    if anahtar:
        kod = [l.strip() for l in yorumsuz(anahtar).splitlines() if l.strip()]
        if not kod or kod[0] != "#if DEBUG" or kod[-1] != "#endif":
            yasa["A1"].append("SKWSKapatmaAnahtari.swift'in ilk kod satırı `#if DEBUG`, sonuncusu `#endif` değil")
        if f'"{ARGUMAN}"' not in yorumsuz(anahtar):
            yasa["V1"].append(f"argüman `{ARGUMAN}` anahtar dosyasında bulunamadı")
        if not re.search(rf"enum\s+{AD}\b", yorumsuz(anahtar)):
            yasa["V1"].append(f"`enum {AD}` bulunamadı")

    # A2 — her geçiş DEBUG içinde
    gecis = 0
    for p in sorted(UYG.rglob("*.swift")):
        t = yorumsuz(p.read_text(encoding="utf-8", errors="replace"))
        for m in re.finditer(rf"{AD}\b|{re.escape(ARGUMAN)}\b", t):
            gecis += 1
            if not debug_icinde(t, m.start()):
                satir = t[:m.start()].count("\n") + 1
                yasa["A2"].append(f"{p.relative_to(KOK)}:{satir} `{m.group(0)}` `#if DEBUG` dışında (Release'e sızar)")
    if gecis < 2:
        yasa["V1"].append(f"anahtar geçişi {gecis} (≥ 2 beklenir: tanım · argüman; kapı A3'te)")

    # A3 — kapı yeri
    if servis:
        g = govde(yorumsuz(servis), "private func connectInternal()")
        if g is None:
            yasa["V1"].append("RealTimeService.connectInternal bulunamadı")
        else:
            m = re.search(rf"guard\s+!\s*{AD}\.acik\s+else\s*\{{\s*return\s*\}}", g)
            gorev = g.find("webSocketTask(with:")
            baglaniyor = g.find("statePublisher.send(.connecting)")
            if gorev < 0 or baglaniyor < 0:
                yasa["V1"].append("connectInternal'da `webSocketTask(with:` / `statePublisher.send(.connecting)` çıpası yok")
            elif not m:
                yasa["A3"].append("connectInternal anahtarı `guard !SKWSKapatmaAnahtari.acik else { return }` ile okumuyor")
            elif m.start() > gorev or m.start() > baglaniyor:
                yasa["A3"].append("anahtar kapısı soket görevi / CONNECTING yayınından SONRA (soket açılır ya da asılı kalır)")

    # A4 — kalıcı değil
    if anahtar:
        t = yorumsuz(anahtar)
        if not re.search(r"ProcessInfo\.processInfo\.arguments\.contains\(\s*\"-sk_ws_kapali\"\s*\)", t):
            yasa["A4"].append("anahtar `ProcessInfo.processInfo.arguments.contains(\"-sk_ws_kapali\")`tan okunmuyor")
        for yasak in ("UserDefaults", "@AppStorage", ".environment["):
            if yasak in t:
                yasa["A4"].append(f"anahtar dosyası `{yasak}` okuyor (kalıcı/çevresel anahtar Release'te de açılabilir)")
    if SEMALAR.is_dir():
        for s in sorted(SEMALAR.glob("*.xcscheme")):
            for m in re.finditer(r"<CommandLineArgument\s+argument\s*=\s*\"([^\"]*)\"\s+isEnabled\s*=\s*\"YES\"", s.read_text(encoding="utf-8")):
                if ARGUMAN in m.group(1):
                    yasa["A4"].append(f"{s.name} şeması `{ARGUMAN}`i açık argüman olarak taşıyor")
    else:
        yasa["V1"].append("paylaşılan şema klasörü yok")

    print("X233 İSTEMCİ WS KAPATMA ANAHTARI (yalnız DEBUG)")
    for k in YASALAR:
        print(f"  {'✅' if not yasa[k] else ('⚪' if k == 'V1' else '🔴')} {k}" + ("" if not yasa[k] else ""))
        for b in yasa[k]:
            print(f"      · {b}")
    if yasa["V1"]:
        print("⚪ ÖLÇÜLEMEDİ — yeşil sayılmaz")
        return 2
    if any(yasa[k] for k in YASALAR):
        print("🔴 KIRMIZI")
        return 1
    print(f"✅ yeşil · {gecis} geçiş, hepsi #if DEBUG içinde")
    return 0


if __name__ == "__main__":
    sys.exit(main())
