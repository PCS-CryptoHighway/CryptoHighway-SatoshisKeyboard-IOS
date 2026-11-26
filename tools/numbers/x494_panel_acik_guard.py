#!/usr/bin/env python3
"""X494 PANEL AÇILIŞ YARIŞI — TF 2017 son tarama 14 (2026-11-26) · mutasyon: x494_panel_acik_mutasyon.py

Kaynak: sk-orkestra #494 · `TF-2017-kanit/son-tarama-14-4c6582cf/kayit/notlar.txt` W3: TR L'de Ranked kulvar kartı
açılıştan ~20 sn sonra hâlâ «Kulvarlar yükleniyor…» (EN L'de W2'de yüklenmişti). Kök dilde değil: `kulvarYukle` /
`akisYukle` / `tahtaYukle` servis açılmadan (`SKTerminalServisi.acik == nil`, terminalin ilk `yukle()`i uçuşta)
`guard acik == true else { return }` ile ağa çıkmadan döner. Paneller çıplak `.task { while … { yükle; 60 sn uyu } }`
taşıyordu: kart, açılış isteği bitmeden kurulursa (LazyVStack · `-sk_terminal_kaydir` · yük altında yavaş açılış)
ilk tur boşa gider, kart 60 sn «yükleniyor…» kalır. Sunucu `/sk/terminal/lanes` dil okumaz
(`kulvarHandler` → `kulvar(uid)`), TR/EN aynı istek.
Düzeltme: üç panelin görevi `.task(id: servis.acik)` — servis açılınca (ya da kapanınca) döngü hemen yeniden kurulur
(emsal `SKEmirPaneli` kotasyon görevi kimliğinde `servis.acik == true`). Açılış düşerse `acik = false` + `neden`
panelin tek satırında okunur (ÇEVRİMDIŞI / hata sözü, yeni metin yok); istek süresi `APIConfig.timeout` ile sınırlı.

  A1 KİMLİK — üç panelin (Kulvar · Akış · Tahta) yükleyicisini çağıran görevi `.task(id: servis.acik)`; panelde
     tam bir `.task(`.
  A2 ÇIPLAK GÖREV YOK — `CryptoHighway/` altında (yorumlar hariç) `kulvarYukle()` · `akisYukle()` · `tahtaYukle()`
     çağıran her `.task` kimliğinde `servis.acik` geçer; çıplak `.task {` içinde çağrı yok.
  A3 KADANS AYNEN — döngü `while !Task.isCancelled` + `Task.sleep(for: .seconds(60))` (istek_seli defteri
     `sabit-kadans` 1 satır; döngü sayısı değişmez).
  A4 DÜRÜST DÜŞÜŞ — panelin boş dalı önce panel hatasını, sonra servis `neden`ini, en son «bekliyor» anahtarını okur;
     servis yükleyicileri `guard acik == true` kapısını taşır (kapalı servise ağ yok).
  A5 SÜRE SINIRI — `APIConfig.timeout` ≤ 15 sn (asılı istek kartı «yükleniyor…»da tutmaz; düşüş `neden` olur).
  V1 ÖLÇÜLEBİLİRLİK — dosyalar okunur; değilse ⚪ (çıkış 2).

Kök: `SK_X494_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X494_KOK") or Path(__file__).resolve().parents[2])
SERVIS = "CryptoHighway/SK/Terminal/SKTerminalServisi.swift"
API = "CryptoHighway/Service/Core/APIClient.swift"
KAYNAK = "CryptoHighway"
PANELLER = {
    "CryptoHighway/SK/Terminal/SKKulvarPaneli.swift": ("kulvarYukle", "kulvarHatasi", "sk.terminal.kulvar.bekliyor"),
    "CryptoHighway/SK/Terminal/SKAkisPaneli.swift": ("akisYukle", "akisHatasi", "sk.terminal.akis.bekliyor"),
    "CryptoHighway/SK/Terminal/SKTahtaPaneli.swift": ("tahtaYukle", "tahtaHatasi", "sk.terminal.tahta.bekliyor"),
}
YUKLEYICILER = ("kulvarYukle", "akisYukle", "tahtaYukle")
YASALAR = ["A1", "A2", "A3", "A4", "A5", "V1"]


def oku(yol: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return yol.read_text(encoding="utf-8")
    except OSError:
        yasa["V1"].append(f"{yol.relative_to(KOK) if yol.is_relative_to(KOK) else yol} okunamadı")
        return ""


def yorumsuz(t: str) -> str:
    return "\n".join(s.split("//", 1)[0] for s in t.splitlines())


def gorevler(t: str) -> list[tuple[str | None, str]]:
    """Her `.task` için (kimlik ifadesi ya da None, süslü gövde)."""
    out = []
    for m in re.finditer(r"\.task\s*(\(([^)]*)\))?\s*\{", t):
        kimlik = m.group(2)
        j = m.end() - 1
        d = 0
        for k in range(j, len(t)):
            if t[k] == "{":
                d += 1
            elif t[k] == "}":
                d -= 1
                if d == 0:
                    out.append((kimlik, t[j + 1:k]))
                    break
    return out


def main() -> int:
    yasa: dict[str, list[str]] = {y: [] for y in YASALAR}

    for yol, (fn, hata, bekliyor) in PANELLER.items():
        t = yorumsuz(oku(KOK / yol, yasa))
        if not t:
            continue
        ad = Path(yol).stem
        gl = gorevler(t)
        if len(gl) != 1:
            yasa["A1"].append(f"{ad}: {len(gl)} `.task` (1 beklenir)")
        ilgili = [(k, g) for k, g in gl if f"servis.{fn}()" in g]
        if len(ilgili) != 1:
            yasa["A1"].append(f"{ad}: `servis.{fn}()` çağıran görev {len(ilgili)} (1 beklenir)")
        for k, g in ilgili:
            if (k or "").strip() != "id: servis.acik":
                yasa["A1"].append(f"{ad}: görev kimliği `{k}` (beklenen `id: servis.acik`)")
            if "while !Task.isCancelled" not in g or "Task.sleep(for: .seconds(60))" not in g:
                yasa["A3"].append(f"{ad}: döngü/kadans değişti")
        zincir = re.compile(
            rf"servis\.{hata}\?\.\w+\s*\?\?\s*servis\.neden\?\.\w+\s*\?\?\s*\"{re.escape(bekliyor)}\"")
        if not zincir.search(t):
            yasa["A4"].append(f"{ad}: boş dal `{hata} ?? neden ?? \"{bekliyor}\"` sırası yok")

    s = yorumsuz(oku(KOK / SERVIS, yasa))
    for fn in YUKLEYICILER:
        m = re.search(rf"func {fn}\(\) async \{{\s*guard acik == true else {{ return }}", s)
        if s and not m:
            yasa["A4"].append(f"SKTerminalServisi.{fn}: `guard acik == true` kapısı yok")

    kaynak = KOK / KAYNAK
    if kaynak.is_dir():
        for p in sorted(kaynak.rglob("*.swift")):
            t = yorumsuz(oku(p, yasa))
            if not any(f in t for f in YUKLEYICILER):
                continue
            for k, g in gorevler(t):
                if any(f"{f}()" in g for f in YUKLEYICILER) and "servis.acik" not in (k or ""):
                    yasa["A2"].append(f"{p.relative_to(KOK)}: yükleyici `.task{'(' + k + ')' if k else ''}` içinde, "
                                      "kimlikte `servis.acik` yok")
    else:
        yasa["V1"].append(f"{KAYNAK}/ okunamadı")

    a = yorumsuz(oku(KOK / API, yasa))
    if a:
        m = re.search(r"static let timeout: TimeInterval = (\d+(?:\.\d+)?)", a)
        if not m:
            yasa["A5"].append("APIConfig.timeout bulunamadı")
        elif float(m.group(1)) > 15:
            yasa["A5"].append(f"APIConfig.timeout {m.group(1)} sn > 15")

    if yasa["V1"]:
        for n in yasa["V1"]:
            print(f"⚪ V1 {n}")
        print("X494 panel açılış: ÖLÇÜLEMEDİ")
        return 2
    kirmizi = [(y, n) for y in YASALAR for n in yasa[y]]
    for y, n in kirmizi:
        print(f"🔴 {y} {n}")
    if kirmizi:
        print(f"X494 panel açılış: {len(kirmizi)} ihlal")
        return 1
    print(f"✅ X494 panel açılış: {len(PANELLER)} panel `.task(id: servis.acik)` · çıplak görev 0 · kadans 60 sn · "
          f"düşüş `neden` · {len(YUKLEYICILER)} servis kapısı · süre {m.group(1)} sn ≤ 15")
    return 0


if __name__ == "__main__":
    sys.exit(main())
