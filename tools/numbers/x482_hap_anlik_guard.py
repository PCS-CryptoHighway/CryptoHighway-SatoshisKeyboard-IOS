#!/usr/bin/env python3
"""X482 HAP ANLIK — TF 2017 tarama 13 (2026-11-23) · mutasyon: x482_hap_anlik_mutasyon.py

Kaynak: sk-orkestra #482 · `TF-2017-kanit/son-tarama-13-2a4d4c9c/{tr,en}/w*-L-x474-hizli-dizi/` · ölçüm
`TF-2017-kanit/482-kare/`. Hızlı FUN ↔ RANKED dizisinde ~4–5 sn hiçbir hap seçili görünmedi, dokunuşlar birikti.
Ölçülen kök (Debug, `X482` geçici günlüğü + hap piksel sayımı):
  1. Pil dokunuşu `durum.sec`i DOĞRUDAN yazıyordu: seçim ağır güncellemenin içindeydi; ana iş parçacığı geçiş başına
     2,3–3,7 sn durdu (yük 600–880), eski hap duruş boyunca seçili kaldı, yeni hap ancak duruştan sonra çizildi;
     duruşta gelen dokunuşlar kuyrukta bekleyip her biri ayrı bir duruş açtı.
  2. Seçim animasyonluydu: `.plain` düğme stilinin bırakış animasyonu etiketteki dolgu + yazı rengi değişimini
     de taşıdı; duruşlu iş parçacığında ilk kare «yeni hap basılı-soluk, eski hap seçimsiz» = iki hap da seçilisiz
     (önce 6 geçişte 10 kare), dolgu ~1 sn'de belirdi.
Düzeltme (`SKRaySatiri`): dokunuş yalnız HAFİF yerel seçimi (`hapSecimi`, animasyonsuz) yazar — hap o karede seçili;
ağır `durum.sec` ertelenir, önceki bekleyen iptal edilir (son dokunuş kazanır); etiket katmanında animasyon yok.

  H1 ÇİZİLEN DEĞER — pil `secili` hesabı `gorunenPil` (`hapSecimi ?? pilDegeri`) okur; doğrudan `pilDegeri` değil.
  H2 HAFİF ÖNCE — `pilSec` gövdesi `disablesAnimations = true` işlemiyle `hapSecimi = anahtar` yazar ve bunu ağır
     uygulamadan ÖNCE yapar; `pilSec` içinde `Task` dışında `durum.sec(` / `cipGit(` / `pilUygula(` YOK.
  H3 SON DOKUNUŞ KAZANIR — `pilSec` önceki bekleyeni iptal eder (`hapUygulama?.cancel()`), yeni `Task` `Task.sleep`
     ile bekler ve `guard !Task.isCancelled` ile düşer; ardından `pilUygula(anahtar)` ve `hapSecimi = nil`.
  H4 AĞIR YARI AYNEN — `pilUygula` eski gövdeyi taşır: Pro'da `durum.sec(.pro, anahtar)` + `return`; öteki
     dünyalarda `durum.sec(dunya, anahtar)` + rayın ilk çipine `cipGit(ilk)` (M0 `pill click`, eksiltme yok).
  H5 ANİMASYONSUZ SEÇİM — pil etiketinde `.transaction { $0.animation = nil }` (dolgu + yazı rengi animasyonla
     solup belirmez); aynı rolde ray çipi etiketinde de; erteleme ≤ 150 ms (içerik «ardından», gecikme hissedilmez).
  V1 ÖLÇÜLEBİLİRLİK — dosya okunur; değilse ⚪ (çıkış 2).

Kök: `SK_X482_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X482_KOK") or Path(__file__).resolve().parents[2])
RAY = "CryptoHighway/SK/Kabuk/SKRaySatiri.swift"
YASALAR = ["H1", "H2", "H3", "H4", "H5", "V1"]


def yorumsuz(t: str) -> str:
    """Satır yorumlarını (`//` sonrası) atar; bu dosyada dize içi `//` çapaları etkilemez."""
    return "\n".join(s.split("//", 1)[0] for s in t.splitlines())


def blok(t: str, bas: str) -> str:
    """`bas` ile başlayan ilk süslü bloğun gövdesi (yoksa boş)."""
    i = t.find(bas)
    if i < 0:
        return ""
    j = t.find("{", i)
    if j < 0:
        return ""
    d = 0
    for k in range(j, len(t)):
        if t[k] == "{":
            d += 1
        elif t[k] == "}":
            d -= 1
            if d == 0:
                return t[j + 1:k]
    return ""


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in YASALAR}
    try:
        ham = (KOK / RAY).read_text(encoding="utf-8")
    except OSError:
        yasa["V1"].append(f"{RAY} okunamadı")
        return rapor(yasa)
    s = yorumsuz(ham)

    pil = blok(s, "private var pil: some View")
    sec = blok(s, "private func pilSec(_ anahtar: String)")
    uyg = blok(s, "private func pilUygula(_ anahtar: String)")
    if not pil or not sec or not uyg:
        yasa["V1"].append("`pil` / `pilSec` / `pilUygula` gövdesi bulunamadı")
        return rapor(yasa)

    # H1
    if not re.search(r"private var gorunenPil: String \{\s*hapSecimi \?\? pilDegeri\s*\}", s):
        yasa["H1"].append("`gorunenPil` = `hapSecimi ?? pilDegeri` değil")
    if "let secili = secenek.anahtar == gorunenPil" not in pil:
        yasa["H1"].append("pil `secili` hesabı `gorunenPil` okumuyor (seçim yine ağır güncellemeyi bekler)")
    if re.search(r"==\s*pilDegeri\b", pil):
        yasa["H1"].append("pil gövdesinde doğrudan `== pilDegeri` karşılaştırması var")
    if not re.search(r"@State private var hapSecimi: String\?", s):
        yasa["H1"].append("`@State private var hapSecimi: String?` yok (hafif seçim satırın kendi durumu olmalı)")

    # H2
    ix_task = sec.find("Task {")
    ix_hafif = sec.find("withTransaction(t) { hapSecimi = anahtar }")
    if "t.disablesAnimations = true" not in sec or ix_hafif < 0:
        yasa["H2"].append("`pilSec` hafif seçimi animasyonsuz işlemle yazmıyor")
    elif ix_task >= 0 and ix_hafif > ix_task:
        yasa["H2"].append("hafif seçim ağır uygulama görevinden SONRA yazılıyor")
    disari = sec if ix_task < 0 else sec.replace(blok(sec[ix_task:], "Task {"), "", 1)
    for yasak in ("durum.sec(", "cipGit(", "pilUygula("):
        if yasak in disari:
            yasa["H2"].append(f"`pilSec` içinde görev dışında `{yasak}` — ağır yarı dokunuşun karesinde koşar")

    # H3
    if ix_task < 0:
        yasa["H3"].append("`pilSec` ağır uygulamayı ertelemiyor (`Task {` yok)")
    else:
        ic = blok(sec[ix_task:], "Task {")
        if "hapUygulama?.cancel()" not in sec[:ix_task]:
            yasa["H3"].append("önceki bekleyen uygulama iptal edilmiyor (`hapUygulama?.cancel()`) — dokunuşlar birikir")
        if not re.search(r"hapUygulama = Task\b", sec):
            yasa["H3"].append("yeni görev `hapUygulama`ya yazılmıyor (iptal edilecek tutamak yok)")
        if "Task.sleep(for: Self.hapErteleme)" not in ic:
            yasa["H3"].append("görev `Task.sleep(for: Self.hapErteleme)` ile beklemiyor (hafif kare çizilmeden ağır yarı)")
        if "guard !Task.isCancelled else { return }" not in ic:
            yasa["H3"].append("iptal edilen görev düşmüyor (`guard !Task.isCancelled`) — eski dokunuş da uygulanır")
        i_u, i_n = ic.find("pilUygula(anahtar)"), ic.find("hapSecimi = nil")
        if i_u < 0 or i_n < 0 or i_n < i_u:
            yasa["H3"].append("görev `pilUygula(anahtar)` sonra `hapSecimi = nil` sırasını taşımıyor")

    # H4
    if not re.search(r"if dunya == \.pro \{\s*durum\.sec\(\.pro, anahtar\)\s*return\s*\}", uyg):
        yasa["H4"].append("`pilUygula`: Pro piyasa dalı (`durum.sec(.pro, anahtar)` + `return`) değişti")
    if not re.search(r"durum\.sec\(dunya, anahtar\)\s*if let ilk = dunya\.ray\(anahtar\)\.first \{\s*cipGit\(ilk\)\s*\}", uyg):
        yasa["H4"].append("`pilUygula`: `durum.sec(dunya, anahtar)` + rayın köküne `cipGit(ilk)` aynen değil")

    # H5
    if ".transaction { $0.animation = nil }" not in pil:
        yasa["H5"].append("pil etiketinde `.transaction { $0.animation = nil }` yok — seçim `.plain` bırakış animasyonuyla solar")
    if ".transaction { $0.animation = nil }" not in blok(s, "private func cipDugmesi(_ cip: SKCip)"):
        yasa["H5"].append("ray çipi etiketinde `.transaction { $0.animation = nil }` yok — aynı rol (seçim göstergesi) solar")
    m = re.search(r"static let hapErteleme: Duration = \.milliseconds\((\d+)\)", s)
    if not m:
        yasa["H5"].append("`hapErteleme` sabiti (`Duration = .milliseconds(N)`) yok")
    elif not (1 <= int(m.group(1)) <= 150):
        yasa["H5"].append(f"`hapErteleme` {m.group(1)} ms — 1…150 dışında")

    return rapor(yasa)


def rapor(yasa: dict[str, list[str]]) -> int:
    print("X482 HAP ANLIK (TF 2017 tarama 13)")
    for k in YASALAR:
        print(f"  {'✅' if not yasa[k] else ('⚪' if k == 'V1' else '🔴')} {k}")
        for b in yasa[k]:
            print(f"      · {b}")
    if yasa["V1"]:
        print("⚪ ÖLÇÜLEMEDİ — yeşil sayılmaz")
        return 2
    if any(yasa[k] for k in YASALAR):
        print("🔴 KIRMIZI")
        return 1
    print("✅ yeşil · hap dokunuşun karesinde seçili (hafif, animasyonsuz) · ağır uygulama ertelenir · son dokunuş kazanır")
    return 0


if __name__ == "__main__":
    sys.exit(main())
