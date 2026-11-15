#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — X277: Ayarlar sayfasının açılışı tek turda kurulmaz (TF 2017 öncesi, 2026-11-15)

Ölçüm (`TF-2017-kanit/X277-ayarlar/OLCUM.md`, Debug sim SK-ork-2017, xctrace Time Profiler + Hangs, a11y sorgusu yok):
sayfanın süreçteki ilk açılışı 224 / 233 ms (sakin yük) ve 250 / 251 ms (Instruments Microhang satırı) KESİNTİSİZ ana
thread koşusu; aynı süreçte ikinci açılış 130 ms. Pay tek bir görünümde değil: aynı turda itme (NavigationStack + UIKit
geçişi) + Ayarlar ağacının kuruluşu (ilk kez görülen tipler: `swift_conformsToProtocol` ≈ 45 ms, metadata ≈ 30 ms) +
bütün sayfanın yerleşimi (≈ 70 ms; izde `StarfieldBackdrop.body` altında görünür çünkü `GeometryReader` boyutu ilk o
soruyor — bant suçlu değil) + CA commit (≈ 35–45 ms). Onarım X256 emsali: içerik kademeli kurulur, kademeler arasında ana
thread GERÇEKTEN boşa düşer.

  K  KADEME — `Settings`: `@State private var kademe = 0` · `private static let sonKademe = 2` · `kademeIlerlet()` atlamayı
     `SKBosta.calistir {` ile yapar (`DispatchQueue.main.async` değil), `guard kademe < Self.sonKademe` ile durur; sayaç
     YALNIZ orada artar (`kademe += 1` bir kez, başka atama yok); kuruluş `kademeBasladi` ile bir kez başlar
     (`.onAppear { if !kademeBasladi { kademeBasladi = true; kademeIlerlet() } }`). `settingsContent()` içinde tam bir
     `if kademe >= 1 {` bloğu (rozet · kullanıcı kartı · Mode · Look · General) ve tam bir `if kademe >= 2 {` bloğu
     (Feedback: 3 `Toggle` · Visuals · Account · Legal · About · sürüm satırı). Kademe 0'da (iki bloğun dışı) yalnız zemin
     ve başlık: `DoctrineAtmosphere(` · `StarfieldBackdrop(` · `HeaderView(`; kart / başlık / satır / anahtar taşımaz.
  E  EKSİLTME YOK — sayfanın bütün parçaları yerinde: 8 `SettingsSectionTitle(` · 7 `SettingsSectionCard {` ·
     10 `SettingsSectionRow(` · 3 `Toggle(isOn:` · 6 `settings.section.*` anahtarı (general · feedback · visuals ·
     account · legal · about) birer kez · `UpgradeBadge(` · `UserCard(` · `SKKabukAnahtari(` · `SKGorunumSecici(` ·
     `localVersionDisplay` birer kez. Kademe bir kart düşürerek "hızlanamaz".
  B  BOŞA DÜŞME — `SKBosta`: run loop `beforeWaiting` / `afterWaiting` gözcüsü, uyku ≥ `enAzUyku` (5 ms), en geç `enGec`,
     iş tam bir kez (X256 ile ortak yardımcı; burada da çivili çünkü Ayarlar'ın kademesi ona dayanır).
  İ  İSKELE — ölçüm iskelesi (`-sk_x277`) hiçbir Swift dosyasında yok.
  V1 VAKUM — kaynaklar okunur, gövdeler bulunur; okunamayan / bulunamayan = 🔴.

Koşum: python3 tools/numbers/x277_ayarlar_perf_guard.py · Mutasyon: `x277_ayarlar_perf_mutasyon.py` (SK_X277_KOK=<kopya>).
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X277_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
AYAR = UYG / "View" / "Main" / "Settings" / "Settings.swift"
BOSTA = UYG / "Components" / "Common" / "SKBosta.swift"
SAYAC: dict[str, int] = {"swift": 0, "k1": 0, "k2": 0, "baslik": 0, "kart": 0, "satir": 0, "anahtar": 0}

BEKLENEN = {   # E · bütün dosyada (yorumsuz) geçiş sayısı
    "SettingsSectionTitle(": 8, "SettingsSectionCard {": 7, "SettingsSectionRow(": 10, "Toggle(isOn:": 3,
    "UpgradeBadge(": 1, "UserCard(": 1, "SKKabukAnahtari(": 1, "SKGorunumSecici(": 1, "localVersionDisplay": 1,
    "HeaderView(": 1, "StarfieldBackdrop(": 1, "DoctrineAtmosphere(": 1,
}
BOLUMLER = ("general", "feedback", "visuals", "account", "legal", "about")
K1_ICERIK = ("UpgradeBadge(", "UserCard(", "SKKabukAnahtari(", "SKGorunumSecici(", '"settings.section.general"')
K2_ICERIK = ('"settings.section.feedback"', '"settings.section.visuals"', '"settings.section.account"',
             '"settings.section.legal"', '"settings.section.about"', "localVersionDisplay")
AGIR = ("SettingsSectionCard {", "SettingsSectionTitle(", "SettingsSectionRow(", "Toggle(isOn:", "UpgradeBadge(", "UserCard(",
        "SKKabukAnahtari(", "SKGorunumSecici(")


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"okunamadı: {p} ({e})")
        return ""


def kodsuz(t: str) -> str:
    """Yorum satırları düşer (`//`), kod kalır."""
    return "\n".join(l for l in t.splitlines() if not l.strip().startswith("//"))


def blok_araligi(t: str, bas: int) -> tuple[int, int]:
    """`bas` konumundan sonraki ilk `{`'den eşleşen `}`'e: (gövde başı, gövde sonu). Dize ve satır sonu yorumu sayılmaz."""
    i = t.index("{", bas)
    derinlik, k, n = 0, i, len(t)
    while k < n:
        c = t[k]
        if c == '"':
            k += 1
            while k < n and t[k] != '"':
                k += 2 if t[k] == "\\" else 1
        elif c == "/" and t[k:k + 2] == "//":
            while k < n and t[k] != "\n":
                k += 1
        elif c == "{":
            derinlik += 1
        elif c == "}":
            derinlik -= 1
            if derinlik == 0:
                return i + 1, k
        k += 1
    return i + 1, n


def bloklar(t: str, baslik: str) -> list[tuple[int, int]]:
    return [blok_araligi(t, m.start()) for m in re.finditer(re.escape(baslik), t)]


def kademe(yasa: dict[str, list[str]], ayar: str) -> None:
    if not ayar:
        return
    t = kodsuz(ayar)
    for parca, ad in (("@State private var kademe = 0", "`kademe` sayacı"),
                      ("@State private var kademeBasladi = false", "`kademeBasladi` bayrağı"),
                      ("private static let sonKademe = 2", "`sonKademe = 2`")):
        if parca not in t:
            yasa["K"].append(f"Settings {ad} yok (`{parca}`)")
    ilerlet = bloklar(t, "private func kademeIlerlet()")
    if len(ilerlet) != 1:
        yasa["K"].append(f"Settings `private func kademeIlerlet()` {len(ilerlet)} kez (1 olmalı)")
    else:
        g = t[ilerlet[0][0]:ilerlet[0][1]]
        if "SKBosta.calistir {" not in g:
            yasa["K"].append("Settings `kademeIlerlet` atlamayı `SKBosta.calistir {` ile yapmıyor (turlar ardışık koşar)")
        if "DispatchQueue.main.async" in g:
            yasa["K"].append("Settings `kademeIlerlet` içinde `DispatchQueue.main.async` (uyku beklemeyen atlama)")
        if "guard kademe < Self.sonKademe else { return }" not in g:
            yasa["K"].append("Settings `kademeIlerlet` son kademede durmuyor (`guard kademe < Self.sonKademe else { return }`)")
        if not re.search(r"SKBosta\.calistir \{\s*kademe \+= 1\s*kademeIlerlet\(\)\s*\}", g):
            yasa["K"].append("Settings `kademeIlerlet` gövdesi `kademe += 1` + `kademeIlerlet()` değil")
    n_artis = len(re.findall(r"\bkademe\s*\+=", t))
    n_atama = len(re.findall(r"\bkademe\s*=[^=]", t))   # yalnız `@State private var kademe = 0`
    if n_artis != 1 or n_atama != 1:
        yasa["K"].append(f"Settings `kademe` {n_artis} yerde artıyor, {n_atama} yerde atanıyor (1 artış · yalnız ilk değer)")
    n_basla = t.count(".onAppear { if !kademeBasladi { kademeBasladi = true; kademeIlerlet() } }")
    if n_basla != 1 or t.count("kademeIlerlet()") != 3:
        yasa["K"].append(f"Settings kademeli kuruluş bir kez başlamıyor (`.onAppear {{ if !kademeBasladi … }}` {n_basla} kez · "
                         f"`kademeIlerlet()` {t.count('kademeIlerlet()')} kez; 1 ve 3 olmalı)")
    icerik = bloklar(t, "private func settingsContent() -> some View")
    if len(icerik) != 1:
        yasa["V1"].append(f"Settings `settingsContent()` gövdesi bulunamadı ({len(icerik)})")
        return
    g = t[icerik[0][0]:icerik[0][1]]
    b1 = bloklar(g, "if kademe >= 1 {")
    b2 = bloklar(g, "if kademe >= 2 {")
    if len(bloklar(t, "if kademe >= 1 {")) != 1 or len(b1) != 1:
        yasa["K"].append(f"Settings `if kademe >= 1 {{` bloğu tam bir tane ve `settingsContent()` içinde değil ({len(bloklar(t, 'if kademe >= 1 {'))} · {len(b1)})")
    if len(bloklar(t, "if kademe >= 2 {")) != 1 or len(b2) != 1:
        yasa["K"].append(f"Settings `if kademe >= 2 {{` bloğu tam bir tane ve `settingsContent()` içinde değil ({len(bloklar(t, 'if kademe >= 2 {'))} · {len(b2)})")
    if re.search(r"if\s+kademe\s*(?:>=\s*0|>\s*-|<|==|!=)", t) or re.search(r"if\s+(?:true|false)\s*\{\s*//\s*X277", ayar):
        yasa["K"].append("Settings kademe koşulu `if kademe >= 1 {` / `if kademe >= 2 {` dışında bir biçimde")
    if len(b1) != 1 or len(b2) != 1:
        return
    g1, g2 = g[b1[0][0]:b1[0][1]], g[b2[0][0]:b2[0][1]]
    if not (b1[0][1] < b2[0][0]):
        yasa["K"].append("Settings kademe 2 bloğu kademe 1 bloğundan sonra değil (iç içe ya da ters sıra)")
    for p in K1_ICERIK:
        if p not in g1:
            yasa["K"].append(f"Settings kademe 1 bloğu `{p}` taşımıyor")
    for p in K2_ICERIK:
        if p not in g2:
            yasa["K"].append(f"Settings kademe 2 bloğu `{p}` taşımıyor")
    if g2.count("Toggle(isOn:") != 3 or "Toggle(isOn:" in g1:
        yasa["K"].append(f"Settings üç `Toggle` kademe 2'de değil (kademe 2: {g2.count('Toggle(isOn:')} · kademe 1: {g1.count('Toggle(isOn:')})")
    for p in K2_ICERIK:
        if p in g1:
            yasa["K"].append(f"Settings kıvrımın altı (`{p}`) kademe 1'e taşınmış")
    disari = g[:b1[0][0]] + g[b1[0][1]:b2[0][0]] + g[b2[0][1]:]
    for p in AGIR:
        if p in disari:
            yasa["K"].append(f"Settings kademe 0 (blokların dışı) `{p}` taşıyor — içerik ilk turda kurulur")
    if "HeaderView(" not in disari:
        yasa["K"].append("Settings `HeaderView(` kademe 0'da değil (Classic üst çubuğu ilk turda gelmeli)")
    govde = bloklar(t, "var body: some View")
    b0 = t[govde[0][0]:govde[0][1]] if govde else ""
    for p in ("DoctrineAtmosphere(", "StarfieldBackdrop(", "settingsContent()"):
        if p not in b0:
            yasa["K"].append(f"Settings `body` `{p}` taşımıyor (zemin kademe 0'da olmalı)")
    SAYAC["k1"] = g1.count("SettingsSectionCard {") + g1.count("SKGorunumSecici(")
    SAYAC["k2"] = g2.count("SettingsSectionCard {")


def eksiltme(yasa: dict[str, list[str]], ayar: str) -> None:
    if not ayar:
        return
    t = kodsuz(ayar)
    for p, n in BEKLENEN.items():
        k = t.count(p)
        if k != n:
            yasa["E"].append(f"Settings `{p}` {k} kez ({n} olmalı)")
    for b in BOLUMLER:
        k = t.count(f'"settings.section.{b}"')
        if k != 1:
            yasa["E"].append(f'Settings bölüm başlığı `settings.section.{b}` {k} kez (1 olmalı)')
    SAYAC["baslik"] = t.count("SettingsSectionTitle(")
    SAYAC["kart"] = t.count("SettingsSectionCard {")
    SAYAC["satir"] = t.count("SettingsSectionRow(")
    SAYAC["anahtar"] = t.count("Toggle(isOn:")


def bosta(yasa: dict[str, list[str]], kaynak: str) -> None:
    if not kaynak:
        return
    b = kodsuz(kaynak)
    for parca, ad in (("CFRunLoopActivity.beforeWaiting.rawValue | CFRunLoopActivity.afterWaiting.rawValue", "run loop gözcüsü"),
                      ("} else if kutu.uykuBasi > 0, simdi - kutu.uykuBasi >= enAzUyku {", "uyku eşiği"),
                      ("static let enAzUyku: CFTimeInterval = 0.005", "`enAzUyku` 5 ms"),
                      ("DispatchQueue.main.asyncAfter(deadline: .now() + enGec) { kos() }", "en geç koşu"),
                      ("guard !kutu.bitti else { return }", "tek koşu")):
        if parca not in b:
            yasa["B"].append(f"SKBosta: {ad} yok (`{parca[:60]}`)")


def iskele(yasa: dict[str, list[str]]) -> None:
    for p in UYG.rglob("*.swift"):
        SAYAC["swift"] += 1
        if "-sk_x277" in p.read_text(encoding="utf-8", errors="ignore"):
            yasa["İ"].append(f"{p.relative_to(UYG)}: ölçüm iskelesi `-sk_x277` repoda")
    if SAYAC["swift"] < 500:
        yasa["V1"].append(f"yalnız {SAYAC['swift']} Swift dosyası tarandı (≥ 500 beklenir) — tarama daralmış")


def main() -> int:
    yasa: dict[str, list[str]] = {"K": [], "E": [], "B": [], "İ": [], "V1": []}
    ayar = oku(AYAR, yasa)
    kaynak = oku(BOSTA, yasa)
    kademe(yasa, ayar)
    eksiltme(yasa, ayar)
    bosta(yasa, kaynak)
    iskele(yasa)
    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        print("🔴 x277_ayarlar_perf:")
        for k, v in kirmizi.items():
            for s in v:
                print(f"   {k}  {s}")
        return 1
    print(f"✅ x277_ayarlar_perf: K Ayarlar içeriği kademeli (kademe 0→2, atlama SKBosta: gerçek uyku; kademe 0 zemin + başlık · "
          f"kademe 1 {SAYAC['k1']} kart (rozet · kullanıcı · Mode · Look · General) · kademe 2 {SAYAC['k2']} kart + sürüm satırı) · "
          f"E eksiltme yok ({SAYAC['baslik']} bölüm başlığı · {SAYAC['kart']} kart · {SAYAC['satir']} satır · {SAYAC['anahtar']} anahtar) · "
          f"B SKBosta uyku gözcüsü · İ ölçüm iskelesi repoda yok ({SAYAC['swift']} Swift dosyası tarandı)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
