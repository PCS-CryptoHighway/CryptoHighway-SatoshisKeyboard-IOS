#!/usr/bin/env python3
"""#480 UYGULA SESSİZ DÜŞMEZ — Signal › Uygula › «Onayla ve Uygula» (2026-11-23) · mutasyon: x480_uygula_geri_bildirim_mutasyon.py

Kök (tarama 13, `TF-2017-kanit/son-tarama-13-2a4d4c9c/kayit/x459-sunucu-execute-gunlugu.txt`): sunucu USDT %100
satış sinyalini emir sanıp düşürdü ve `200` döndü; FAILED satırının `error` alanı nesneydi → iOS
`ExecuteResult.error: String?` çözemedi → VM hata yoluna girdi, üç-duyu tostu KÖK katmanda çizildi ve açık
`ApplySignalSheet` onu ÖRTTÜ: oyuncu çarkın durduğunu gördü, hiçbir söz görmedi.

  Y1 SAYFA SÖYLER — `ApplySignalSheet` `signalVM.executeError`ı okur (`if let hata = signalVM.executeError`),
     başlık mevcut anahtar `signal.execute.failTitle`, gövde `Text(hata)`; `.onAppear` eski hatayı siler
     (`signalVM.executeError = nil`).
  Y2 KISMİ SESSİZ DEĞİL — `showExecuteToast` `results[].status == "FAILED"` satırlarını sayar ve
     `.showInAppToast` ile `signal.execute.failTitle` başlıklı tost atar.
  Y3 SÖZLEŞME — `ExecuteResult.error` `String?` (Server #480: yalnız hata KODU dizesi).
  V1 ÖLÇÜLEBİLİRLİK — dosyalar okunur, çıpalar bulunur; değilse ⚪ (çıkış 2).

Kök: `SK_X480_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X480_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
SAYFA = UYG / "NewComponents" / "Sheets" / "ApplySignalSheet.swift"
VM = UYG / "ViewModel" / "SignalViewModel.swift"
MODEL = UYG / "Model" / "ApplySignalData.swift"


def yorumsuz(s: str) -> str:
    """`//` ve `/* */` yorumlarını boşlukla örter (dize içi korunur)."""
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
    try:
        sayfa = yorumsuz(SAYFA.read_text(encoding="utf-8"))
        vm = yorumsuz(VM.read_text(encoding="utf-8"))
        model = yorumsuz(MODEL.read_text(encoding="utf-8"))
    except OSError as e:
        print(f"  ⚪ V1 dosya okunamadı: {e}")
        print("⚪ X480 ÖLÇÜLEMEDİ")
        return 2
    tost = govde(vm, "private func showExecuteToast(")
    sonuc = govde(model, "struct ExecuteResult")
    if tost is None or sonuc is None or "var body: some View" not in sayfa:
        print("  ⚪ V1 çıpa yok (showExecuteToast / ExecuteResult / body)")
        print("⚪ X480 ÖLÇÜLEMEDİ")
        return 2

    hatalar: list[str] = []
    y1 = (re.search(r"if\s+let\s+(\w+)\s*=\s*signalVM\.executeError", sayfa)
          and 'AppLocale.t("signal.execute.failTitle")' in sayfa)
    if y1:
        ad = re.search(r"if\s+let\s+(\w+)\s*=\s*signalVM\.executeError", sayfa).group(1)
        y1 = re.search(rf"Text\(\s*{ad}\s*\)", sayfa) is not None
    acilis = govde(sayfa, ".onAppear")
    if not (y1 and acilis and re.search(r"signalVM\.executeError\s*=\s*nil", acilis)):
        hatalar.append("🔴 Y1 sayfa executeError'ı göstermiyor ya da açılışta silmiyor")
    if not (re.search(r'\.status\s*==\s*"FAILED"', tost) and ".showInAppToast" in tost
            and 'AppLocale.t("signal.execute.failTitle")' in tost):
        hatalar.append("🔴 Y2 kısmi başarısızlık (FAILED satırı) sessiz")
    if not re.search(r"let\s+error\s*:\s*String\?", sonuc):
        hatalar.append("🔴 Y3 ExecuteResult.error String? değil")

    for h in hatalar:
        print(f"  {h}")
    if hatalar:
        print(f"🔴 X480 UYGULA GERİ BİLDİRİMİ KIRIK — {len(hatalar)} ihlal")
        return 1
    failed_dali = len(re.findall(r'\.status\s*==\s*"FAILED"', tost))
    hata_okuma = sayfa.count("signalVM.executeError")
    print(f"✅ X480 UYGULA GERİ BİLDİRİMİ TUTUYOR — 3 yasa · 3 dosya · FAILED dalı {failed_dali} · "
          f"sayfa hata okuması {hata_okuma}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
