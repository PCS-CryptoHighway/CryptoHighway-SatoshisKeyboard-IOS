#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
ÇARPAN KASA NÖBETİ — büyük harfli rolde kaldıraç `1,0x` küçük x kalır
(K6 · I-K6-7, KARAR 62 b · 2026-10-08)

═══ NEDEN DOĞDU ══════════════════════════════════════════════════════════════
KARAR 62: kaldıraç ve çarpan sayı + KÜÇÜK ASCII x, sonda (`1,0x` · `250x`).
`.etiket` `.rozet` `.dugme` `.tus` `.bolum` `.satir` `.eylem` `.istem`
rolleri `.textCase(.uppercase)` taşır ve metnin TAMAMINI büyütür: karede
`1,0x` → `1,0X` ölçüldü (orkestra, TF karesi). SwiftUI parça başına kasa
tanımaz (ImageRenderer ile ölçüldü: verbatim · AttributedString · Text + Text
üçü de `X`); içteki `.textCase(nil)` dıştakini yener. Tek yol
`RDLCarpanliMetin` (`Extensions&Enums/RDLKasa.swift`): metni uygulama diliyle
önceden büyütür, `sayı + x` küçük kalır; rol aynen dışarıda.

═══ YASALAR ══════════════════════════════════════════════════════════════════
  K1 · PROB  — `RDLKasa.buyut` swiftc ile tek başına derlenir ve vektörlerde
               EN/TR birebir: `kombo 1,0x` → `KOMBO 1,0x`, `seviye` → `SEVİYE`,
               `0x1f` → `0X1F` (sayı + x değil), `MAX` dokunulmaz.
  K2 · YOL   — `RDLCarpanliMetin` metni `RDLKasa.buyut`tan geçirir ve kasayı
               `.appBuyukHarf(nil)` ile kapatır (tek kasa yardımcısı).
  K3 · KAYIT — 2026-10-08 taramasında (I-K6-7 raporu) büyük harfli rolde
               çarpan taşıyan her yer `RDLCarpanliMetin` kullanır. Liste
               yalnız büyür.
  K4 · TARAMA — yeni yer: aynı satırda çarpan üreticisi (`kaldiracYazisi`,
               `SKSayi.kaldirac/carpan`, `SKStrikeBicim.kaldirac`, `SKM3Bicim.kat`,
               `SKArcadeBicim.kat`, `SeferCarpanMetni.carpan`, `KunyeSayi.kat`)
               taşıyan `Text(` ve zincirinde büyük harfli rol → kırmızı.
  K5 · SABİT X — kodda sayıdan sonra büyük `X` literali (`"\\(n)X"`, `"5X"`)
               yok (KARAR 62 b: küçük x).
  V  · VAKUM — kayıt ≥ 20 yer ve taranan üretici satırı ≥ 20; K4 dedektörü
               kendi çıpasında ihlali görür.

Mutasyon: `python3 tools/numbers/carpan_kasa_mutasyon.py`.
"""
from __future__ import annotations

import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from ortak.derleyici import on_kontrol  # noqa: E402

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
KASA = UYG / "Extensions&Enums/RDLKasa.swift"
BUYUK = UYG / "Utils/BuyukHarf.swift"

UST = ("bolum", "satir", "eylem", "etiket", "rozet", "dugme", "tus", "istem")
ROL_UST = re.compile(r"\.rdlYazi\(\.(?:" + "|".join(UST) + r")\b")
URETICI = re.compile(r"kaldiracYazisi|SKSayi\.(?:kaldirac|carpan)\(|SKStrikeBicim\.kaldirac\(|"
                     r"SKM3Bicim\.kat\(|SKArcadeBicim\.kat\(|SeferCarpanMetni\.carpan\(|KunyeSayi\.kat\(")
SABIT_X = re.compile(r'(?:\)|(?<![A-Za-z\d%])\d+)X"')

# K3 · 2026-10-08 taraması (kayıt: DURUM I-K6-7). (dosya, satırda geçen çapa,
# ardından 4 satır içinde aranan bağlam ya da None)
KAYIT = [
    ("SK/Terminal/SKEmirPaneli.swift", "RDLCarpanliMetin(durum.kusanilanKaldirac(servis.acikPozisyonlar).map", None),
    ("SK/Uyanis/SKUyanisStrikeSahnesi.swift", 'RDLCarpanliMetin(SKUyanisMetin.t("uyanis.strike.deneme") + " " + SKStrikeBicim.kaldirac(', None),
    ("SK/Uyanis/SKUyanisStrikeSahnesi.swift", 'RDLCarpanliMetin(SKUyanisMetin.t("uyanis.strike.deneme"))', None),
    ("SK/Uyanis/SKUyanisStrikeSahnesi.swift", "RDLCarpanliMetin(akis.kombo >= 3", None),
    ("SK/Uyanis/SKUyanisStrikeSahnesi.swift", 'RDLCarpanliMetin(String(format: SKUyanisMetin.t("uyanis.sonuc.baslik")', None),
    ("SK/Ors/SKOrsKlavyeSecici.swift", "RDLCarpanliMetin(SKOrsMetin.altSatir(n))", None),
    ("SK/Ors/SKKademeMerdiveni.swift", "RDLCarpanliMetin(araligi(b))", None),
    ("SK/Ors/SKOrsVurusu.swift", "RDLCarpanliMetin(kademeSatiri)", None),
    ("SK/Ekranlar/Arcade/SKArcadeBilesenleri.swift", 'RDLCarpanliMetin(String(format: AppLocale.t("sk.arcade.serix"', None),
    ("SK/Lsa/SKLsaEkrani.swift", "RDLCarpanliMetin(a.metin)", None),
    ("SK/MergeFall/SKMergeFallKuyusu.swift", "RDLCarpanliMetin(b.metin)", None),
    ("SK/Ekranlar/SKCaravanOfficial.swift", 'RDLCarpanliMetin(AppLocale.t("sk.caravan.official.alindi"', None),
    ("SK/Bilesen/SKAksiyonTusu.swift", "RDLCarpanliMetin(altYazi)", None),
    ("SK/Bilesen/SKRozet.swift", "RDLCarpanliMetin(metin)", None),
    ("NewComponents/Activity/DailyChallengeActivityCard.swift", 'RDLCarpanliMetin(String(format: AppLocale.t("daily.ch.rewardScale")', None),
    ("View/Main/Games/FightArena/FightBoutView.swift", "RDLCarpanliMetin(comboBanner)", None),
    ("View/Main/Games/FightArena/FightBoutView.swift", 'RDLCarpanliMetin(String(format: AppLocale.t("fight.bout.bestChain")', None),
    ("Components/LFAGame/LFAItemEquipSection.swift", "RDLCarpanliMetin(guc)", None),
    ("NewComponents/Terminal/MarketProvenanceLine.swift", "RDLCarpanliMetin(text)", None),
    ("Components/LFAGame/Loadout/TasinanYuk.swift", "RDLCarpanliMetin(kadran.ciplak", None),
    ("Components/Inventory/InventoryPageItem.swift", "RDLCarpanliMetin(", 'AppLocale.t("item.reforged.count")'),  # Blok 155: KARAR 57 f · Onay 287 (8c) tabloya
    # 3. dalga birleşimi (piyasa I-K6-6 kaldıraç/adet SKSayi'ya geçti, rol `.etiket`)
    ("SK/Ekranlar/Manipulation/SKManipBileti.swift", "RDLCarpanliMetin(SKSayi.kaldirac(p.leverage", None),
    ("SK/Ekranlar/Manipulation/SKManipulationEkrani.swift", "RDLCarpanliMetin(SKSayi.carpan(Double(r.trades)", None),
    # Onay 293 kalem 2 (2026-11-17): Item Terminal nabız şeridi `.rdlYazi(.bolum)` — «98 HAZIR — BİLDİRİMLER 98x».
    ("NewComponents/Common/PulseCollectStrip.swift", "RDLCarpanliMetin(stripLabel)", None),
]

# K1 · (dil, girdi, beklenen)
VEKTOR = [
    ("en", "combo 12.5x", "COMBO 12.5x"), ("en", "1.0x", "1.0x"), ("en", "250x · level 3", "250x · LEVEL 3"),
    ("tr", "kombo 1,0x", "KOMBO 1,0x"), ("tr", "seviye 1.250x", "SEVİYE 1.250x"), ("tr", "deneme 1,0x", "DENEME 1,0x"),
    ("en", "max 0x1f", "MAX 0X1F"), ("en", "1x2 grid", "1X2 GRID"), ("en", "up 3x", "UP 3x"), ("en", "trial", "TRIAL"),
    ("tr", "2X aktif", "2x AKTİF"), ("en", "box", "BOX"), ("en", "v10x", "V10X"), ("tr", "zanshin 5x", "ZANSHİN 5x"), ("en", "zanshin 5x", "ZANSHIN 5x"),
    # birlesim-6 tur 15 · RN Blok 82 (sk-rn-carpan-x) aynası: manip etiketi + sayı/harf komşulu x.
    ("en", "50.0x · $500.00", "50.0x · $500.00"), ("tr", "50,0x · 500,00 $", "50,0x · 500,00 $"),
    ("en", "4x4 b2x x2", "4X4 B2X X2"),
    # Onay 293 kalem 2 · nabız şeridi kesin baytları (okur dosyası sha 7080c7bbc681 · f6ddea338760 · d65fff963a7c · 27bb4531a4e2).
    ("tr", "98 HAZIR — BİLDİRİMLER 98x", "98 HAZIR — BİLDİRİMLER 98x"),
    ("en", "102 READY — NOTICES 102x", "102 READY — NOTICES 102x"),
    ("tr", "3 HAZIR — GÜNLÜK DÖNÜŞ, GÜNLÜK GÖREVLER 2x", "3 HAZIR — GÜNLÜK DÖNÜŞ, GÜNLÜK GÖREVLER 2x"),
    ("en", "3 READY — DAILY RETURN, DAILY QUESTS 2x", "3 READY — DAILY RETURN, DAILY QUESTS 2x"),
]

K4_CIPA = 'Text(verbatim: SKKlavyeMerdiveni.kaldiracYazisi(k, dil: d))\n    .rdlYazi(.etiket)\n'
K5_CIPA = 'Text("\\(combo)X")\n'


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", lambda m: "\n" * m.group(0).count("\n"), t, flags=re.S)
    return re.sub(r"(?<!:)//.*$", "", t, flags=re.M)


def k4_tara(ad: str, t: str) -> list[str]:
    h = []
    L = yorumsuz(t).splitlines()
    for i, s in enumerate(L):
        if "Text(" not in s or "RDLCarpanliMetin(" in s or not URETICI.search(s):
            continue
        for j in range(i, min(len(L), i + 8)):
            z = L[j].strip()
            if j > i and not (z.startswith(".") or z.startswith(")")):
                break
            if ROL_UST.search(z):
                h.append(f"K4 · {ad}:{i + 1} çarpan büyük harfli rolde `Text(` ile — `RDLCarpanliMetin(` kullan: {s.strip()[:110]}")
                break
    return h


def k5_tara(ad: str, t: str) -> list[str]:
    return [f"K5 · {ad}:{i} sabit büyük X: {s.strip()[:110]}"
            for i, s in enumerate(yorumsuz(t).splitlines(), 1) if SABIT_X.search(s)]


def k1_prob() -> list[str]:
    swiftc = shutil.which("swiftc")
    if not swiftc:
        p = subprocess.run(["xcrun", "-f", "swiftc"], capture_output=True, text=True)
        swiftc = p.stdout.strip() if p.returncode == 0 else None
    if not swiftc:
        return ["K1 · ÖLÇÜLEMEDİ: swiftc bulunamadı (DEVELOPER_DIR?)"]
    satirlar = ",\n".join(f'("{d}", "{g}", "{b}")' for d, g, b in VEKTOR)
    harness = f'''import Foundation
@main struct P {{ static func main() {{
  let v: [(String, String, String)] = [
{satirlar}]
  for (d, g, b) in v {{
    UserDefaults.standard.set(d, forKey: "app_language")
    let c = RDLKasa.buyut(g)
    print(c == b ? "OK" : "FARK \\(d) «\\(g)» → «\\(c)» beklenen «\\(b)»")
  }}
  UserDefaults.standard.removeObject(forKey: "app_language")
}} }}
'''
    with tempfile.TemporaryDirectory(prefix="carpan-kasa-") as d:
        h = Path(d) / "harness.swift"
        h.write_text(harness, encoding="utf-8")
        exe = Path(d) / "prob"
        c = subprocess.run([swiftc, "-parse-as-library", str(KASA), str(BUYUK), str(h), "-o", str(exe)],
                           capture_output=True, text=True)
        if c.returncode != 0:
            return ["K1 · prob DERLENMEDİ: " + ((c.stderr or c.stdout).strip().splitlines() or ["?"])[0][:160]]
        r = subprocess.run([str(exe)], capture_output=True, text=True)
        cikti = r.stdout.strip().splitlines()
        if len(cikti) != len(VEKTOR):
            return [f"K1 · prob {len(cikti)}/{len(VEKTOR)} satır döndü"]
        return [f"K1 · {s}" for s in cikti if s != "OK"]


def main() -> int:
    k = on_kontrol("ÇARPAN KASA")
    if k is not None:
        return k
    if not KASA.exists() or not BUYUK.exists():
        print("🔴 VAKUM: RDLKasa.swift ya da BuyukHarf.swift yok")
        return 1
    if len(k4_tara("çıpa", K4_CIPA)) != 1 or len(k5_tara("çıpa", K5_CIPA)) != 1:
        print("🔴 VAKUM: K4/K5 dedektörü kendi çıpasında ihlali görmedi — kör")
        return 1

    kirmizi = k1_prob()

    kasa = yorumsuz(KASA.read_text(encoding="utf-8"))
    if not re.search(r"Text\(verbatim:\s*RDLKasa\.buyut\(metin\)\)\.appBuyukHarf\(nil\)", kasa):
        kirmizi.append("K2 · `RDLCarpanliMetin` metni `RDLKasa.buyut`tan geçirip `.appBuyukHarf(nil)` ile kasayı kapatmıyor")
    if "s.buyukHarf(.dil)" not in kasa:
        kirmizi.append("K2 · `RDLKasa.buyut` uygulama diliyle büyütmüyor (`buyukHarf(.dil)`)")

    for dosya, capa, baglam in KAYIT:
        p = UYG / dosya
        if not p.exists():
            kirmizi.append(f"K3 · {dosya} yok — kayıt bayat")
            continue
        L = yorumsuz(p.read_text(encoding="utf-8")).splitlines()
        bulundu = any(capa in s and (baglam is None or any(baglam in z for z in L[i:i + 4]))
                      for i, s in enumerate(L))
        if not bulundu:
            kirmizi.append(f"K3 · {dosya}: `{capa}`{' + ' + baglam if baglam else ''} yok — büyük harfli rolde çarpan yine `Text(`")

    uretici = 0
    for p in sorted(UYG.rglob("*.swift")):
        t = p.read_text(encoding="utf-8")
        ad = str(p.relative_to(KOK))
        uretici += sum(1 for s in yorumsuz(t).splitlines() if URETICI.search(s))
        kirmizi += k4_tara(ad, t)
        kirmizi += k5_tara(ad, t)

    if len(KAYIT) < 20 or uretici < 20:
        print(f"🔴 VAKUM: kayıt {len(KAYIT)} (≥ 20) · üretici satırı {uretici} (≥ 20)")
        return 2
    if kirmizi:
        for s in kirmizi:
            print(f"🔴 {s}")
        print(f"🔴 ÇARPAN KASA — {len(kirmizi)} ihlal: büyük harfli rolde `1,0x` → `1,0X` (KARAR 62 b)")
        return 1
    print(f"✅ ÇARPAN KASA: prob {len(VEKTOR)}/{len(VEKTOR)} (EN+TR) · tek yol RDLCarpanliMetin · "
          f"kayıt {len(KAYIT)}/{len(KAYIT)} · tarama {uretici} üretici satırı, büyük harfli rolde Text 0 · sabit X 0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
