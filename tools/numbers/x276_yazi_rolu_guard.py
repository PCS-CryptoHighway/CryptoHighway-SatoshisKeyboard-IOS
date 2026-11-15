#!/usr/bin/env python3
"""X276 SIGNAL VE SOHBET YAZISI ROLDEN (2026-11-15) · mutasyon: x276_yazi_rolu_mutasyon.py

Bulgu (`TF-2017-kanit/elle-deneme-yeni-aday/EN-TURU.md` S-10 · S-5, kare 13–14 · 07): Signal sekmesi baştan sona
Inter (sans) çiziliyordu, kardeş sekmeler (Fun · Train · Keyboard · Pro) yazıyı ROLDEN alır (`.rdlYazi(.rol)`, aile
temadan: Default/Highway mono). Fun Chat'in SEND'i alanla aynı kutuda düz Inter amber metindi; SK·AI kartındaki SEND
`SKAksiyonTusu` birincil tuş — aynı rol, iki görünüm (plan §0.3 rol kuralları: aynı rol = aynı görünüm).

  Y1 SIGNAL AİLESİ — Signal ekranı (`Signal.swift`), bileşenleri (`Components/Signal/*`) ve Signal'den açılan sayfa
     (`ApplySignalSheet`, sıralama sayfası bileşenlerde): `.font(.inter(` / `.font(.interOlcekli(` YOK; `.font(.system(`
     yalnız SF Symbol glifinde (`Image(systemName:` üç satır içinde) ya da açık `design: .monospaced` ile.
  Y2 SOHBET AİLESİ — dünya sohbeti parçaları (`WorldChatParcalari`, SK FUN CHAT paneli + tam ekran) ve DM ekranı:
     aynı kural.
  Y3 SEND ROLÜ — iki sohbetin gönder tuşu SK·AI'nin tuşuyla aynı bileşen: `SKAksiyonTusu(etiket:
     AppLocale.t("chat.send"), renk: .rdlVeri,` + `bicim: .birincil, boy: .esnek(asgariYukseklik: 44)`; çıplak
     `Text(AppLocale.t("chat.send"))` yok.
  Y4 ROL ÇİVİLERİ — rolü kardeşten okunan yerler kayıp gitmesin: boş hâl başlığı `kartBasligi` · sebebi `satirMetni`
     (`SKYuzeyDurumu` emsali) · «Streak History» `kartBasligi` · «Trend Probability Indicator» `etiket` (iki ufuk) ·
     boş geçmiş kapısı `dugme` · sohbet alanları `satirMetni` (`SKAjanPaneli.girdiSatiri` emsali).
  V1 ÖLÇÜLEBİLİRLİK — dosyalar okunur; değilse ⚪ (çıkış 2).

Kök: `SK_X276_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X276_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
SIGNAL = UYG / "View" / "Main" / "Signal" / "Signal.swift"
BILESEN = UYG / "Components" / "Signal"
UYGULA = UYG / "NewComponents" / "Sheets" / "ApplySignalSheet.swift"
DUNYA = UYG / "View" / "Main" / "Chat" / "WorldChatParcalari.swift"
DM = UYG / "View" / "Main" / "Chat" / "DirectMessageView.swift"
YASALAR = ("Y1", "Y2", "Y3", "Y4", "V1")


def yorumsuz(s: str) -> str:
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


def oku(p: Path, yasa: dict) -> str:
    try:
        return yorumsuz(p.read_text(encoding="utf-8"))
    except OSError as e:
        yasa["V1"].append(f"{p.relative_to(KOK)} okunamadı: {e}")
        return ""


def aile_ihlalleri(p: Path, t: str) -> list[str]:
    L = t.split("\n")
    out = []
    for i, s in enumerate(L):
        if re.search(r"\.font\(\.inter(Olcekli)?\(", s):
            out.append(f"{p.relative_to(KOK)}:{i + 1} Inter: «{s.strip()[:70]}»")
        elif ".font(.system(" in s and "design: .monospaced" not in s:
            if not any("Image(systemName" in L[k] for k in range(max(0, i - 3), i + 1)):
                out.append(f"{p.relative_to(KOK)}:{i + 1} sistem yazısı: «{s.strip()[:70]}»")
    return out


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in YASALAR}

    # Y1 — Signal ailesi
    sig = oku(SIGNAL, yasa)
    uyg = oku(UYGULA, yasa)
    bilesenler = sorted(BILESEN.glob("*.swift")) if BILESEN.is_dir() else []
    if not bilesenler:
        yasa["V1"].append(f"{BILESEN.relative_to(KOK)} boş ya da yok")
    metinler = {SIGNAL: sig, UYGULA: uyg}
    for p in bilesenler:
        metinler[p] = oku(p, yasa)
    for p, t in metinler.items():
        if t:
            yasa["Y1"] += aile_ihlalleri(p, t)

    # Y2 — sohbet ailesi
    dunya, dm = oku(DUNYA, yasa), oku(DM, yasa)
    for p, t in ((DUNYA, dunya), (DM, dm)):
        if t:
            yasa["Y2"] += aile_ihlalleri(p, t)

    # Y3 — SEND rolü
    for p, t in ((DUNYA, dunya), (DM, dm)):
        if not t:
            continue
        ad = p.relative_to(KOK)
        if not re.search(r'SKAksiyonTusu\(etiket: AppLocale\.t\("chat\.send"\), renk: \.rdlVeri,\s*'
                         r'bicim: \.birincil, boy: \.esnek\(asgariYukseklik: 44\)', t):
            yasa["Y3"].append(f"{ad}: SEND, SK·AI'nin `SKAksiyonTusu` birincil · rdlVeri · 44 tuşu değil")
        if 'Text(AppLocale.t("chat.send"))' in t:
            yasa["Y3"].append(f"{ad}: çıplak `Text(chat.send)` duruyor")

    # Y4 — rol çivileri
    civiler = [
        (SIGNAL, sig, r'Text\(LocalizedStringKey\("signal\.empty\.title"\)\)\s*\.rdlYazi\(\.kartBasligi\)', 1,
         "boş hâl başlığı `kartBasligi` değil"),
        (SIGNAL, sig, r'Text\(LocalizedStringKey\("signal\.empty\.reason"\)\)\s*\.rdlYazi\(\.satirMetni\)', 1,
         "boş hâl sebebi `satirMetni` değil"),
        (BILESEN / "SignalHistorySection.swift", metinler.get(BILESEN / "SignalHistorySection.swift", ""),
         r'Text\(AppLocale\.t\("signal\.streakHistory"\)\)\s*\.rdlYazi\(\.kartBasligi\)', 1,
         "«Streak History» `kartBasligi` değil"),
        (BILESEN / "SignalHistorySection.swift", metinler.get(BILESEN / "SignalHistorySection.swift", ""),
         r'Text\(AppLocale\.t\("signal\.history\.empty\.cta"\)\)\s*\.rdlYazi\(\.dugme\)', 1,
         "boş geçmiş kapısı `dugme` değil"),
        (BILESEN / "Probabilities.swift", metinler.get(BILESEN / "Probabilities.swift", ""),
         r'Text\(AppLocale\.t\("signal\.trendProbability"\)\)\s*\.rdlYazi\(\.etiket\)', 2,
         "«Trend Probability Indicator» iki ufukta `etiket` değil"),
        (DUNYA, dunya, r'TextField\(AppLocale\.t\("chat\.placeholder"\)[^\n]*\n\s*\.rdlYazi\(\.satirMetni\)', 1,
         "dünya sohbeti alanı `satirMetni` değil"),
        (DM, dm, r'TextField\(AppLocale\.t\("chat\.placeholder"\)[^\n]*\n\s*\.rdlYazi\(\.satirMetni\)', 1,
         "DM alanı `satirMetni` değil"),
    ]
    for p, t, desen, adet, ne in civiler:
        if not t:
            if p not in metinler and p not in (DUNYA, DM):
                yasa["V1"].append(f"{p.relative_to(KOK)} okunamadı")
            continue
        if len(re.findall(desen, t)) != adet:
            yasa["Y4"].append(f"{p.relative_to(KOK)}: {ne}")

    print("X276 SIGNAL VE SOHBET YAZISI ROLDEN")
    for k in YASALAR:
        print(f"  {'✅' if not yasa[k] else ('⚪' if k == 'V1' else '🔴')} {k}")
        for b in yasa[k][:12]:
            print(f"      · {b}")
        if len(yasa[k]) > 12:
            print(f"      · … +{len(yasa[k]) - 12}")
    if yasa["V1"]:
        print("⚪ ÖLÇÜLEMEDİ — yeşil sayılmaz")
        return 2
    if any(yasa[k] for k in YASALAR):
        print("🔴 KIRMIZI")
        return 1
    print(f"✅ yeşil · Signal {len(metinler)} dosya + iki sohbet yazıyı rolden alır, SEND = SK·AI tuşu, rol çivileri yerinde")
    return 0


if __name__ == "__main__":
    sys.exit(main())
