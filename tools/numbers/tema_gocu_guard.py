#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""TEMA GÖÇÜ — lansman Default; itilen ekran zeminsiz kalmaz; yeni sabit renk girmez.

═══ NİYE VAR (X95, 2026-11-10) ═══════════════════════════════════════════
Varsayılan tema `.pro`dan Default'a döndü (plan §0.3). Önce 97 ekran × EN/TR
Default'ta çekildi (`DENETIM-X95-TEMA-2026-11-10.md`): görünür kopukluk
zeminsiz itilen CH ekranlarıydı, pencerenin siyahı görünüyordu. Zemin
`SKItilenKabuk`ta tek yerden verildi. Kaynakta hâlâ temaya kör 1.900+ satır
var (asset renkleri, sabit hex, `.white/.black`, kör zemin kökleri); koyu
Default'ta görünür bozulma vermiyorlar ama açık temalara göçün yükü onlar.
Bu nöbet o yükün BÜYÜMESİNİ durdurur.

G1 · `TemaYonetici.varsayilanTema` = `.varsayilan` (Default).
G2 · `SKItilenKabuk` gövdesi tam ekran `rdlZemin` zemini çizer (saydam sayılmaz).
G3 · MANDAL: dosya başına temaya kör renk satırı tabanı AŞAMAZ; tabanda
     olmayan dosya 0 taşır. Taban `tools/numbers/tema_kor_taban.tsv`
     (`--yaz` ile yeniden üretilir; yalnız düşüşte yazılır).
G4 · VAKUM: kaynak, taban ya da iki çapa dosyası yoksa KIRMIZI.
G5 · T1 (View/Main), T4 (Components/Common, NewComponents/Common,
     Components/MainTab), T2 (NewComponents/Activity, NewComponents/Terminal,
     Components/CryptoMarket) ve T3 (Components/Auth, View/Auth,
     Components/Settings, NewComponents/Settings, Components/Signal,
     NewComponents/Sheets) göçü geri dönmez: oradaki dosyalarda CH asset'i
     (`brand`, `colorTextDark`, `colorTextMutedDark(2)`, `colorBackgroundDark`,
     `colorTabBar`, `colorError`, `colorPrimary1/2`, `colorBorder`) yalnız
     `etkinTema` dalında durabilir; yerleri `rdl*` / `rdl*CH` rolleri.
     İstisna `SideMenuView` (yalnız Classic çekmecesi; Classic teması hep Pro).
     Klasörlerden biri boşsa VAKUM.

Tanım dosyaları (Color.swift, SKTema.swift, TemaYonetici.swift) sayılmaz:
renk orada doğar. Yorum satırı ve `weight: .black` sayılmaz.
Mutasyon: `tools/numbers/tema_gocu_mutasyon.py`.
"""
import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("TEMA_GOCU_KOK") or Path(__file__).resolve().parents[2])
KAYNAK = KOK / "CryptoHighway"
YONETICI = KAYNAK / "Extensions&Enums/TemaYonetici.swift"
KABUK = KAYNAK / "SK/Kabuk/SKKabuk.swift"
TABAN = KOK / "tools/numbers/tema_kor_taban.tsv"
TANIM = {"Color.swift", "SKTema.swift", "TemaYonetici.swift"}
KOR_ZEMIN = r"DoctrineAtmosphere|FocusChamberEnvironment|StarfieldBackdrop|ThresholdBackdrop"


def yorumsuz(s: str) -> str:
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    return re.sub(r"(?m)(?<![:\"])//.*$", "", s)


def desenler(dosyalar):
    sabit, asset = set(), set()
    for metin in dosyalar.values():
        sabit.update(re.findall(r"(?m)^\s*static let (\w+)\s*(?::\s*Color)?\s*=\s*Color\(", metin))
    for d in KAYNAK.rglob("*.colorset"):
        asset.add(re.sub(r"[-_ ]+(\w)", lambda m: m.group(1).upper(), d.name[:-9]))
    ad = lambda k: "|".join(sorted(k, key=len, reverse=True)) or "(?!x)x"
    return [
        re.compile(r"(?<![\w])(?:Color\.|\.)(%s)\b" % ad(asset)),
        re.compile(r"(?<![\w])(?:Color\.|\.)(%s)\b" % ad(sabit)),
        re.compile(r"Color\(\s*hex:\s*\"[0-9A-Fa-f]{6}"),
        re.compile(r"Color\(\s*(?:red|\.sRGB|white):"),
        re.compile(r"(?<!weight: )(?:Color\.|(?<=[(,\s])\.)(?:white|black)\b"),
        re.compile(KOR_ZEMIN),
        re.compile(r"etkinTema\s*==\s*\.pro"),
    ]


def say() -> dict:
    dosyalar = {p: yorumsuz(p.read_text(encoding="utf-8", errors="ignore")) for p in KAYNAK.rglob("*.swift")}
    rx = desenler(dosyalar)
    sonuc = {}
    for p, metin in dosyalar.items():
        if p.name in TANIM:
            continue
        n = sum(len(r.findall(metin)) for r in rx)
        if n:
            sonuc[str(p.relative_to(KOK))] = n
    return sonuc


def main() -> int:
    if not YONETICI.is_file() or not KABUK.is_file() or not any(KAYNAK.rglob("*.swift")):
        print("🔴 G4 · VAKUM — kaynak ya da çapa dosyası (TemaYonetici / SKKabuk) yok.")
        return 1
    guncel = say()
    if "--yaz" in sys.argv:
        TABAN.write_text("# dosya\ttemaya kör renk satırı (X95 mandalı; yalnız düşer)\n"
                         + "".join(f"{k}\t{v}\n" for k, v in sorted(guncel.items())), encoding="utf-8")
        print(f"taban yazıldı: {sum(guncel.values())} / {len(guncel)} dosya")
        return 0
    hata = []
    m = re.search(r"static\s+let\s+varsayilanTema\s*:\s*SKTema\s*=\s*\.(\w+)", yorumsuz(YONETICI.read_text(encoding="utf-8")))
    if not m:
        print("🔴 G4 · VAKUM — `varsayilanTema` satırı okunamadı.")
        return 1
    if m.group(1) != "varsayilan":
        hata.append(f"G1 varsayılan tema `.{m.group(1)}` — lansman Default (`.varsayilan`)")
    k = yorumsuz(KABUK.read_text(encoding="utf-8"))
    i = k.find("struct SKItilenKabuk")
    govde = k[i : k.find("\nstruct ", i + 1)] if i >= 0 else ""
    if not re.search(r"\.background\(\s*Color\.rdlZemin\s*(?:\)|\.ignoresSafeArea\(\)\s*\))", govde):
        hata.append("G2 SKItilenKabuk tam ekran rdlZemin çizmiyor — zeminsiz itilen ekran pencere siyahını gösterir")
    if not TABAN.is_file():
        print(f"🔴 G4 · VAKUM — {TABAN.name} yok; üret: python3 tools/numbers/tema_gocu_guard.py --yaz")
        return 1
    taban = {}
    for satir in TABAN.read_text(encoding="utf-8").splitlines():
        if satir and not satir.startswith("#"):
            a, b = satir.split("\t")
            taban[a] = int(b)
    if not taban:
        print("🔴 G4 · VAKUM — taban boş.")
        return 1
    artis = [(f, taban.get(f, 0), n) for f, n in guncel.items() if n > taban.get(f, 0)]
    for f, a, b in sorted(artis)[:12]:
        hata.append(f"G3 {f}: temaya kör renk {a} → {b} — rdl* rolü kullan")
    GOC_KLASOR = ("View/Main", "Components/Common", "NewComponents/Common", "Components/MainTab",
                  "NewComponents/Activity", "NewComponents/Terminal", "Components/CryptoMarket",
                  "Components/Auth", "View/Auth", "Components/Settings", "NewComponents/Settings",
                  "Components/Signal", "NewComponents/Sheets")
    GOC_ISTISNA = {"SideMenuView.swift"}  # yalnız Classic çekmecesi (MainTabView); Classic teması hep Pro
    t1_dosya = []
    for k in GOC_KLASOR:
        bulunan = [d for d in (KAYNAK / k).rglob("*.swift") if d.name not in GOC_ISTISNA]
        if not bulunan:
            print(f"🔴 G4 · VAKUM — {k} boş; T1–T4 göçü ölçülemez.")
            return 1
        t1_dosya += bulunan
    t1_rx = re.compile(r"(?<![\w.])(?:Color)?\.(brand|colorTextDark|colorTextMutedDark2?|colorBackgroundDark|"
                       r"colorTabBar|colorError|colorPrimary[12]|colorBorder)\b")
    for d in t1_dosya:
        for no, satir in enumerate(yorumsuz(d.read_text(encoding="utf-8")).split("\n"), 1):
            if "etkinTema" in satir:
                continue
            m = t1_rx.search(satir)
            if m:
                hata.append(f"G5 {d.relative_to(KOK)}:{no} `.{m.group(1)}` — T1–T4'te rol kullan (rdl* / rdl*CH)")
    if hata:
        for h in hata:
            print(f"  🔴 {h}")
        print(f"🔴 TEMA GÖÇÜ KIRILDI — {len(hata)} ihlal.")
        return 1
    dus = sum(1 for f, n in taban.items() if guncel.get(f, 0) < n)
    print(f"✅ TEMA GÖÇÜ TUTUYOR — varsayılan Default · itilen ekran zemini var · temaya kör "
          f"{sum(guncel.values())} satır / {len(guncel)} dosya ≤ taban {sum(taban.values())} · T1–T4 asset 0"
          + (f" · {dus} dosyada düştü (`--yaz` ile kilitle)" if dus else ""))
    return 0


sys.exit(main())
