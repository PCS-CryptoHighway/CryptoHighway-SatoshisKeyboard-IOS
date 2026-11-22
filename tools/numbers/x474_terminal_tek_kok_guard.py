#!/usr/bin/env python3
"""X474 TERMINAL TEK KÖK — TF 2017 son tarama 12 (2026-11-23) · mutasyon: x474_terminal_tek_kok_mutasyon.py

Kaynak: sk-orkestra #474 · `TF-2017-kanit/son-tarama-12-5168837e/RAPOR.md` (#474 satırı) · ölçüm
`TF-2017-kanit/474-kare/`. SK Terminal'de FUN ↔ RANKED geçişinde ~3 sn hiçbir hap seçili değildi, fiyat akarken
«ÇEVRİMDIŞI» ve LONG / SHORT soluk göründü. Ölçüm (`X474` günlüğü, Debug): `SKDunyaKoku`nun iki ayrı `case`i
(`(.terminal, "fun")` · `(.terminal, "ranked")`) iki ayrı yapısal kimlikti; her basışta bütün terminal ağacı
(grafik «Grafik yükleniyor…», paneller, `sk.terminal.canli` nabzı) sıfırdan kuruldu, ana iş parçacığı geçiş başına
~1–3 sn durdu (hızlı üç basışta art arda ~7 sn), BTC tikleri ana kuyrukta bekledi (BTC «son işlem 5–6 s»,
uzarsa ÇEVRİMDIŞI), nabız sürücüsü bir an iki kez kayıtlıydı (`sk.terminal.canli` 1 → 2 → 1).
Düzeltme: iki mod TEK dalda, tek kök (mimari notu §2 «iki mod tek kök, mod parametre»); mod değişimi kökü
yeniden kurmaz, yeni kökün doğuşta yaptığı iki şeyi (`ajanAcik`, tepeye animasyonsuz) `onChange(of: mod)` yapar.

  T1 TEK KURULUM — depoda (yorumlar hariç) tam bir `SKTerminalKoku(`; o da `SKDunyaKoku.swift`te.
  T2 TEK DAL — terminal dalı `case (.terminal, let deger) where SKMod(rawValue: deger) != nil:`; moda göre ayrı
     `case (.terminal, "fun")` / `case (.terminal, "ranked")` yok.
  T3 MOD DEĞİŞİMİ — `SKTerminalKoku` gövdesinde `.onChange(of: mod)`; içinde `ajanAcik = yeni == .fun` ve
     `disablesAnimations = true` ile `okuyucu.scrollTo(Self.tepe, anchor: .top)`.
  T4 DOĞUŞ AYNEN — `init` hâlâ `_ajanAcik = State(initialValue: mod == .fun)`; Ranked'e özgü kulvar ve Fun'a
     özgü ajan/tahta/sohbet panelleri `mod` parametresiyle kalır (eksiltme yok).
  T6 MODA BAĞLI GÖREV — kök artık modda yeniden kurulmadığından `SK/Terminal` altında `let mod: SKMod` taşıyıp
     sunucuya modu yollayan (`mod.rawValue`) her görünümün her `.task(id: "…")` kimliği `mod.rawValue` içerir ve böyle bir dosyada çıplak `.task {` yoktur
     (denetci-3 RET: `SKEmirPaneli` kotasyon görevi Fun modunu Ranked'de tazelemeyi sürdürüyordu). Kotasyon görevi
     ayrıca çivili: kimliği `durum.kotasyonAnahtari` + `mod.rawValue` + `servis.acik`. `onChange(of: mod)` eski
     modun kotasyonunu ve bandını düşürür (`durum.kotasyonDustu()` · `durum.kotasyonBandiniSil()`).
  T5 KAPI GEVŞEMEDİ — `SKCanliRozeti` anahtarı `"sk.terminal.canli"`; `AmbientGate` denetimi hâlâ
     `assert((activeKeys[key] ?? 0) <= 1`.
  V1 ÖLÇÜLEBİLİRLİK — dosyalar okunur; değilse ⚪ (çıkış 2).

Kök: `SK_X474_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X474_KOK") or Path(__file__).resolve().parents[2])
DUNYA = "CryptoHighway/SK/Kabuk/SKDunyaKoku.swift"
TERM = "CryptoHighway/SK/Terminal/SKTerminalKoku.swift"
ROZET = "CryptoHighway/SK/Bilesen/SKCanliRozeti.swift"
EMIR = "CryptoHighway/SK/Terminal/SKEmirPaneli.swift"
TERM_KLASOR = "CryptoHighway/SK/Terminal"
AMB = "CryptoHighway/Utils/AmbientBreath.swift"
KAYNAK = "CryptoHighway"

YASALAR = ["T1", "T2", "T3", "T4", "T5", "T6", "V1"]
KUR = "SKTerminalKoku("
DAL = "case (.terminal, let deger) where SKMod(rawValue: deger) != nil:"


def oku(yol: str, yasa: dict[str, list[str]]) -> str:
    try:
        return (KOK / yol).read_text(encoding="utf-8")
    except OSError:
        yasa["V1"].append(f"{yol} okunamadı")
        return ""


def yorumsuz(t: str) -> str:
    """Satır yorumlarını (`//` sonrası) atar; bu dosyalarda dize içi `//` çapaları etkilemez."""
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
    dunya, term, rozet, amb, emir = (oku(y, yasa) for y in (DUNYA, TERM, ROZET, AMB, EMIR))
    if yasa["V1"]:
        return rapor(yasa)
    d, t = yorumsuz(dunya), yorumsuz(term)

    # T1
    n = d.count(KUR)
    if n != 1:
        yasa["T1"].append(f"SKDunyaKoku'da {n} `SKTerminalKoku(` — iki mod TEK kök (her kurulum ayrı kimlik)")
    disarida = []
    kd = KOK / KAYNAK
    if kd.is_dir():
        for p in sorted(kd.rglob("*.swift")):
            rel = p.relative_to(KOK).as_posix()
            if rel == DUNYA:
                continue
            try:
                if KUR in yorumsuz(p.read_text(encoding="utf-8")):
                    disarida.append(rel)
            except OSError:
                pass
    if disarida:
        yasa["T1"].append("SKTerminalKoku( başka yerde de kuruluyor: " + ", ".join(disarida))

    # T2
    if d.count(DAL) != 1:
        yasa["T2"].append("terminal dalı tek `case (.terminal, let deger) where SKMod(rawValue: deger) != nil:` değil")
    for eski in ('case (.terminal, "fun")', 'case (.terminal, "ranked")'):
        if eski in d:
            yasa["T2"].append(f"moda göre ayrı dal geri geldi: `{eski}` (geçişte kök yeniden kurulur)")
    if DAL in d:
        sonrasi = d.split(DAL, 1)[1].split("case ", 1)[0]
        if KUR not in sonrasi:
            yasa["T2"].append("tek dalın gövdesi `SKTerminalKoku(` kurmuyor")

    # T3
    oc = blok(t, ".onChange(of: mod)")
    if not oc:
        yasa["T3"].append("`SKTerminalKoku`'da `.onChange(of: mod)` yok — mod değişimi yeni kökün doğuşunu taşımıyor")
    else:
        if "ajanAcik = yeni == .fun" not in oc:
            yasa["T3"].append("`onChange(of: mod)` SK·AI panelini moda göre kurmuyor (`ajanAcik = yeni == .fun`)")
        if "disablesAnimations = true" not in oc or "okuyucu.scrollTo(Self.tepe, anchor: .top)" not in oc:
            yasa["T3"].append("`onChange(of: mod)` tepeye ANİMASYONSUZ dönmüyor")

    # T4
    if "_ajanAcik = State(initialValue: mod == .fun)" not in t:
        yasa["T4"].append("init doğuşu değişti: `_ajanAcik = State(initialValue: mod == .fun)` yok")
    for parca in ("if mod == .ranked { SKKulvarPaneli()", "if mod == .fun {", "SKAjanPaneli(mod: mod",
                  "SKTahtaPaneli()", "SKSohbetPaneli()"):
        if parca not in t:
            yasa["T4"].append(f"moda özgü parça eksik: `{parca}` (eksiltme yasak)")

    # T6
    if oc and ("durum.kotasyonDustu()" not in oc or "durum.kotasyonBandiniSil()" not in oc):
        yasa["T6"].append("`onChange(of: mod)` eski modun kotasyonunu / bandını düşürmüyor")
    e = yorumsuz(emir)
    km = re.search(r'\.task\(id: "([^"]*)"\) \{ await kotasyonIste\(\) \}', e)
    if not km:
        yasa["T6"].append("`SKEmirPaneli` kotasyon görevi `.task(id: \"…\") { await kotasyonIste() }` bulunamadı")
    elif not all(p in km.group(1) for p in ("durum.kotasyonAnahtari", "mod.rawValue", "servis.acik")):
        yasa["T6"].append(f"kotasyon görevinin kimliği `{km.group(1)}` — mod (`mod.rawValue`) ya da girdi eksik")
    kd2 = KOK / TERM_KLASOR
    for p in sorted(kd2.glob("*.swift")) if kd2.is_dir() else []:
        try:
            m = yorumsuz(p.read_text(encoding="utf-8"))
        except OSError:
            continue
        if not re.search(r"\blet mod: SKMod\b", m) or "mode: mod.rawValue" not in m:
            continue  # moda göre istek atmayan görünüm (ör. kök `yukle()`, yalnız rozet basan kart)
        ad = p.name
        for kimlik in re.findall(r'\.task\(id: "([^"]*)"\)', m):
            if "mod.rawValue" not in kimlik:
                yasa["T6"].append(f"{ad}: moda bağlı görünümde `.task(id: \"{kimlik}\")` modu içermiyor")
        if re.search(r"\.task\s*\{", m):
            yasa["T6"].append(f"{ad}: moda bağlı görünümde çıplak `.task {{` — mod değişince yeniden başlamaz")

    # T5
    if 'var nabizAnahtari = "sk.terminal.canli"' not in yorumsuz(rozet):
        yasa["T5"].append("SKCanliRozeti nabız anahtarı `sk.terminal.canli` değil")
    if "(activeKeys[key] ?? 0) <= 1," not in amb or "auditPersistentDuplicate(key)" not in amb:
        yasa["T5"].append("AmbientGate tekillik denetimi gevşedi (çözüm assert'i kapatmak değil)")

    return rapor(yasa)


def rapor(yasa: dict[str, list[str]]) -> int:
    print("X474 TERMINAL TEK KÖK (TF 2017 son tarama 12)")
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
    print("✅ yeşil · FUN ↔ RANKED tek kök, mod parametre · tek `sk.terminal.canli` sürücüsü · moda bağlı görevler modla yeniden başlar")
    return 0


if __name__ == "__main__":
    sys.exit(main())
