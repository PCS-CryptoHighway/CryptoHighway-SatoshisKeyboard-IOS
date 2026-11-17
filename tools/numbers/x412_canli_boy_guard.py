#!/usr/bin/env python3
"""X412 · METİN BOYU CANLI DEĞİŞİM + ALT SEKME ORTAK ORAN + ROZET KAPSÜLÜ (2026-11-17 · TF 2017 son tarama ✗2 ✗3)

═══ NEDEN DOĞDU ══════════════════════════════════════════════════════════════
TF 2017 son tarama (aday 85860e80, `TF-2017-kanit/son-tarama-85860e80/RAPOR.md`):
  ✗2 AX1'de alt sekme çubuğu yazıları birbirine değiyor («Train KeyboardSignal») ve zil rozeti «9+» yerine «…».
     Kök: (a) beş dünya adı `skTekSatir`le HER BİRİ KENDİ oranında küçülüyordu — «Keyboard» 0,76'ya inerken
     komşuları tam boyda hücresini dolduruyordu (rol kuralı: aynı rol aynı boy); (b) zil rozeti 24'lük glif
     kutusunun OVERLAY'inde, overlay kutunun enini önerir, «9+» 0,76'da da sığmayınca «…» kesiliyordu.
  ✗3 Metin boyu uygulama açıkken değişince ekran «yarım uyuyor» (Signal kartları yan yana kalıyor, L'ye
     dönüşte Fun büyük kalıyor), yeniden açılınca düzeliyor. Kök: mono / sistem / glif puntosu
     (`Font.sinirliOlcek` → `UIFontMetrics`) gövde çizilirken bir kez hesaplanır; `rdlYazi`nin uygulayıcısı
     ve 25 doğrudan çağıran görünüm `@Environment(\\.dynamicTypeSize)` OKUMUYORDU → SwiftUI onları yeniden
     koşmuyordu (kendi verisi değişen yüzey yeni boya geçiyor, öteki eski boyda kalıyordu). `Font.swift` ve
     `RDLYazi.swift` başlığı kuralı yazıyordu («çağıran OKUMALIDIR»), ölçen nöbet yoktu.

═══ YASALAR ══════════════════════════════════════════════════════════════════
  C1 · ROL UYGULAYICISI   — `RDLYaziUygulayici` (bütün `rdlYazi` sitelerinin tek gövdesi)
                            `@Environment(\\.dynamicTypeSize)` okur.
  C2 · DOĞRUDAN ÇAĞIRAN   — `monoOlcekli` · `sistemOlcekli` · `glifOlcekli` · `rdlAile` · `rdlGovde` · `rdlBaslik`
                            çağıran her `View` / `ViewModifier` tipi `@Environment(\\.dynamicTypeSize)` okur; görünüm
                            dışı bir yardımcı (enum / statik işlev) çağırıyorsa o yardımcıyı çağıran görünümler okur.
                            Kapsam tüm `CryptoHighway/` (`Arsiv/` hariç); vakum: en az `ASGARI_CAGIRAN` tip.
  T1 · ALT SEKME ORAN     — `SKAltNavigator` dünya adı: `rdlYazi(.satirMetni)` + `.environment(\\.skYaziOlcegi,
                            etiketOrani)` + `skTekSatir()`; ölçek 1'deki gizli `fixedSize` kopya `SKSekmeAdiDogalEni`ne
                            (max) yazar; hücre eni `SKSekmeHucreEni`ne (min); `etiketOrani` =
                            `SKMetinSozlesmesi.ortakOran(dogal: etiketDogal, yuva: etiketYuva)`; dosyada
                            `minimumScaleFactor` yok (etiket başına ayrı oran yok).
  T2 · ORAN DAVRANIŞI     — gerçek `SKMetinSozlesmesi` (swiftc): sığan İLK basamak, sığmazsa taban, ölçü yoksa 1.
  S1 · SERİ ÇİPLERİ       — `SignalStreakBar` üç çipi (seri · seviye · XP) `SKSigmaMerdiveni` içinde yan yana; tabanda
                            da sığmazsa `tasarsa` aynı üç çip aynı sırayla `VStack` (alt alta); merdiven `.layoutPriority(1)`
                            (Onay 292 kalem 5; canlı AX1 karesinde «Lv… B…» kesiliyordu).
  Z1 · ROZET KAPSÜLÜ      — zil rozeti (`SKUstBar.zilRozeti`) ve `PulseMark` sayı çipi glifin overlay'inde
                            doğal eninde çizilir: zincirde `Capsule` zemininden ÖNCE `.fixedSize()`.
  Z2 · ROZET GLİFE BAĞLI  — 37. denetim KARAR (d): zil rozeti `.rdlYazi(.rozet)`ın hemen DIŞINDAN
                            `.environment(\\.skYaziOlcegi, rozetGlifOrani)` alır; oran = rolün tasarım puntosu ÷ ölçeklenmiş
                            hâli (`Font.sinirliOlcek(p, RDLYaziRolu.rozet.stil)`), swiftc vakaları; `SKUstBar` ortamı okur.
  V1 · ÖLÇÜLEMEDİ        — dosya okunamadı / çapa yok / swiftc yok / vakum.

Mutasyon: `python3 tools/numbers/x412_canli_boy_mutasyon.py`. Kök: `SK_X412_KOK` (mutasyon kopyası).
"""
from __future__ import annotations

import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_X412_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
RDL = UYG / "Extensions&Enums/RDLYazi.swift"
IKI = UYG / "SK/Bilgi/SKIkiKatman.swift"
NAV = UYG / "SK/Kabuk/SKAltNavigator.swift"
UST = UYG / "SK/Kabuk/SKUstBar.swift"
PULSE = UYG / "NewComponents/Common/PulseMark.swift"
SERI = UYG / "Components/Signal/SignalStreakBar.swift"
ASGARI_CAGIRAN = 35  # 2026-11-17 ölçüm 35 (37. denetim Ş1: 25 gevşekti); KARAR (d) ile SKUstBar → 36

YASALAR = {
    "C1": "rdlYazi uygulayıcısı metin boyunu okur",
    "C2": "ölçekli fontu çağıran her görünüm metin boyunu okur",
    "T1": "alt sekme adları ortak oran",
    "T2": "ortakOran davranışı (swiftc)",
    "S1": "seri çipleri ortak oran / alt alta",
    "Z1": "rozet kapsülü doğal eninde",
    "Z2": "zil rozeti glifine bağlı (KARAR d)",
}
CAGRI = re.compile(r"\.(monoOlcekli|sistemOlcekli|glifOlcekli|sinirliOlcek|rdlAile|rdlGovde|rdlBaslik|rdlEtiket)\(")
TIP = re.compile(r"^\s*(?:@\w+\s+)*(?:(?:private|fileprivate|public|internal|final)\s+)*"
                 r"(struct|enum|class|extension)\s+([\w.]+)([^{]*)\{")
OKUR = "@Environment(\\.dynamicTypeSize)"
HEAD = re.compile(r"^\s*(?:@\w+\s+)*(?:(?:private|fileprivate|public|internal|final)\s+)*(struct|enum|class|extension)\s+[\w.]+")


def kodsuz(t: str) -> str:
    """Yorumları atar, satır sayısını korur (yorumdaki eski kod yasaya girmez)."""
    t = re.sub(r"/\*.*?\*/", lambda m: "\n" * m.group(0).count("\n"), t, flags=re.S)
    return "\n".join(re.sub(r"//.*$", "", s) for s in t.splitlines())


def tipler(t: str) -> list[dict]:
    """Dosyadaki tipler: ad, tür, görünüm mü, gövde metni (iç içe tipler kendi gövdesinde de sayılır)."""
    sonuc, yigin, derin, bekleyen = [], [], 0, None
    satirlar = t.split("\n")
    for i, s in enumerate(satirlar):
        # Başlık birden çok satıra yayılabilir (`struct X:\n    View {` — 37. denetim kör noktası): `{` görülene dek
        # en çok 4 satır birleştirilir.
        bas = HEAD.match(s)
        if bas and "{" not in s:
            ek = s
            for j in range(i + 1, min(i + 5, len(satirlar))):
                ek += " " + satirlar[j].strip()
                if "{" in satirlar[j]:
                    break
            s_bas = ek
        else:
            s_bas = s
        m = TIP.match(s_bas)
        if m:
            bekleyen = {"tur": m.group(1), "ad": m.group(2),
                        "gorunum": bool(re.search(r"\b(View|ViewModifier)\b", m.group(3))), "bas": i}
        for ch in s:
            if ch == "{":
                derin += 1
                if bekleyen:
                    bekleyen["derin"] = derin
                    yigin.append(bekleyen)
                    bekleyen = None
            elif ch == "}":
                if yigin and yigin[-1]["derin"] == derin:
                    tip = yigin.pop()
                    tip["govde"] = "\n".join(satirlar[tip["bas"]:i + 1])
                    tip["ic"] = [y["ad"] for y in yigin]
                    sonuc.append(tip)
                derin -= 1
    return sonuc


def dogrudan(govde: str, ic_tipler: list[dict]) -> str:
    """Tipin KENDİ gövdesi (iç tiplerin gövdeleri çıkarılmış)."""
    for t in ic_tipler:
        govde = govde.replace(t["govde"], "")
    return govde


def c2_tara() -> tuple[list[str], int]:
    hata, sayac = [], 0
    yardimci: list[tuple[str, str]] = []   # (TipAdı, işlevAdı) — görünüm dışı çağıran
    uzatilan: list[tuple[str, str]] = []   # (UzatılanTip, dosya) — extension gövdesinde çağıran
    dosyalar = [p for p in sorted(UYG.rglob("*.swift")) if "Arsiv" not in p.parts]
    metin = {p: kodsuz(p.read_text(encoding="utf-8", errors="replace")) for p in dosyalar}
    for p, t in metin.items():
        if not CAGRI.search(t):
            continue
        tl = tipler(t)
        for tip in tl:
            icler = [u for u in tl if u is not tip and u["bas"] > tip["bas"] and u["govde"] in tip["govde"]]
            g = dogrudan(tip["govde"], icler)
            if not CAGRI.search(g):
                continue
            if tip["ad"] == "Font" and tip["tur"] == "extension":
                continue   # yardımcıların kendisi (rdlAile → monoOlcekli)
            rel = p.relative_to(KOK)
            if tip["gorunum"]:
                sayac += 1
                if OKUR not in g:
                    hata.append(f"{rel}: `{tip['ad']}` ölçekli font çağırıyor, metin boyunu okumuyor")
            elif tip["tur"] == "extension" and re.search(r"\b(var|func) \w+[^\n]*some View", g):
                # 37. denetim kör noktası: `extension Gorunum { var x: some View {…} }` gövdesi. Gövde, uzatılan görünüm
                # tipinin gövdesi sayılır; o tip ortamı okumalı (yoksa ya da `extension View` ise ortam okunamaz).
                uzatilan.append((tip["ad"], str(rel)))
            else:
                for m in re.finditer(r"static func (\w+)\(", g):
                    fg = g[m.start():]
                    j = fg.find("{")
                    if j < 0:
                        continue
                    d, k = 0, j
                    for k in range(j, len(fg)):
                        d += fg[k] == "{"
                        d -= fg[k] == "}"
                        if d == 0:
                            break
                    if CAGRI.search(fg[:k + 1]):
                        yardimci.append((tip["ad"], m.group(1)))
    for ad, rel in uzatilan:
        okuyan = None
        for p, t in metin.items():
            for tip in tipler(t):
                if tip["ad"] == ad and tip["tur"] in ("struct", "class") and tip["gorunum"]:
                    okuyan = OKUR in tip["govde"]
        sayac += 1
        if okuyan is None:
            hata.append(f"{rel}: `extension {ad}` ölçekli font çağırıyor; `{ad}` bir görünüm tipi değil, ortam okunamaz")
        elif not okuyan:
            hata.append(f"{rel}: `extension {ad}` ölçekli font çağırıyor, `{ad}` metin boyunu okumuyor")
    for tad, fad in yardimci:
        kalip = re.compile(rf"\b{re.escape(tad)}\.{re.escape(fad)}\(")
        bulundu = 0
        for p, t in metin.items():
            if not kalip.search(t):
                continue
            tl = tipler(t)
            for tip in tl:
                icler = [u for u in tl if u is not tip and u["bas"] > tip["bas"] and u["govde"] in tip["govde"]]
                g = dogrudan(tip["govde"], icler)
                if kalip.search(g) and tip["gorunum"]:
                    bulundu += 1
                    sayac += 1
                    if OKUR not in g:
                        hata.append(f"{p.relative_to(KOK)}: `{tip['ad']}` `{tad}.{fad}` ile ölçekli font çiziyor, "
                                    "metin boyunu okumuyor")
        if not bulundu:
            hata.append(f"yardımcı `{tad}.{fad}` ölçekli font çağırıyor, çağıran görünüm bulunamadı")
    return hata, sayac


T2_VAKALAR = [
    (60.0, 70.0, 1.0),     # L: «Keyboard» sığar
    (70.0, 70.0, 1.0),     # tam sınır
    (75.0, 70.0, 0.92),
    (83.0, 70.0, 0.84),
    (90.0, 70.0, 0.76),    # AX1 «Keyboard» (kare ölçümü ≈ 90 pt doğal / 70 pt hücre)
    (92.0, 70.0, 0.76),    # taban sınırı (92 × 0,76 = 69,92)
    (120.0, 70.0, 0.76),   # tabanda da sığmaz → taban (tek satır sözleşmesi gerisini taşır)
    (0.0, 70.0, 1.0),      # ölçü gelmedi → tam boy
    (90.0, 0.0, 1.0),
    (-1.0, 50.0, 1.0),
]
T2_HARNESS = """
import Foundation
import CoreGraphics
let vakalar: [(CGFloat, CGFloat)] = [%s]
for (d, y) in vakalar { print("VAKA|\\(d)|\\(y)|\\(SKMetinSozlesmesi.ortakOran(dogal: d, yuva: y))") }
"""


def t2_kos(iki: str) -> list[str]:
    soz = re.search(r"\nenum SKMetinSozlesmesi \{.*?\n\}", iki, re.S)
    if not soz or "ORTAK-ORAN:BAS" not in soz.group(0):
        raise RuntimeError("SKMetinSozlesmesi / ORTAK-ORAN bloğu bulunamadı")
    swiftc = shutil.which("swiftc")
    if not swiftc:
        raise RuntimeError("swiftc yok")
    vakalar = ", ".join(f"({d}, {y})" for d, y, _ in T2_VAKALAR)
    with tempfile.TemporaryDirectory(prefix="sk-x412-") as tmp:
        yol = Path(tmp)
        (yol / "Oran.swift").write_text("import Foundation\nimport CoreGraphics\n" + soz.group(0) + "\n", encoding="utf-8")
        (yol / "main.swift").write_text(T2_HARNESS % vakalar, encoding="utf-8")
        d = subprocess.run([swiftc, "-o", str(yol / "n"), str(yol / "main.swift"), str(yol / "Oran.swift")],
                           capture_output=True, text=True, timeout=300)
        if d.returncode != 0:
            raise RuntimeError("derlenmedi: " + (d.stderr or "")[-800:])
        k = subprocess.run([str(yol / "n")], capture_output=True, text=True, timeout=60)
    satir = [s.split("|") for s in k.stdout.splitlines() if s.startswith("VAKA|")]
    if len(satir) != len(T2_VAKALAR):
        raise RuntimeError(f"{len(T2_VAKALAR)} vaka beklendi, {len(satir)} okundu")
    return [f"girdi {v[:-1]} → {c[3]} (beklenen {v[-1]})"
            for v, c in zip(T2_VAKALAR, satir) if abs(float(c[3]) - v[-1]) > 1e-6]


Z2_VAKALAR = [(10.0, 10.0, 1.0), (10.0, 18.0, 10.0 / 18.0), (10.0, 8.0, 1.25), (0.0, 5.0, 1.0), (10.0, 0.0, 1.0)]


def z2_kos(ust: str) -> list[str]:
    blok = re.search(r"// ZIL-ROZET-ORANI:BAS\n(.*?)// ZIL-ROZET-ORANI:SON", ust, re.S)
    if not blok:
        raise RuntimeError("ZIL-ROZET-ORANI bloğu yok")
    swiftc = shutil.which("swiftc")
    if not swiftc:
        raise RuntimeError("swiftc yok")
    vak = ", ".join(f"({a}, {b})" for a, b, _ in Z2_VAKALAR)
    with tempfile.TemporaryDirectory(prefix="sk-x412z-") as tmp:
        yol = Path(tmp)
        (yol / "Oran.swift").write_text("import Foundation\nimport CoreGraphics\nstruct SKUstBar {\n" + blok.group(1) + "}\n",
                                        encoding="utf-8")
        (yol / "main.swift").write_text(
            "import Foundation\nimport CoreGraphics\nlet v: [(CGFloat, CGFloat)] = [%s]\n"
            "for (a, b) in v { print(\"VAKA|\\(SKUstBar.zilRozetOrani(tasarim: a, olcekli: b))\") }\n" % vak, encoding="utf-8")
        d = subprocess.run([swiftc, "-o", str(yol / "n"), str(yol / "main.swift"), str(yol / "Oran.swift")],
                           capture_output=True, text=True, timeout=300)
        if d.returncode != 0:
            raise RuntimeError("derlenmedi: " + (d.stderr or "")[-600:])
        k = subprocess.run([str(yol / "n")], capture_output=True, text=True, timeout=60)
    cik = [s.split("|")[1] for s in k.stdout.splitlines() if s.startswith("VAKA|")]
    if len(cik) != len(Z2_VAKALAR):
        raise RuntimeError("vaka sayısı tutmadı")
    return [f"girdi {v[:2]} → {c} (beklenen {v[2]:.4f})" for v, c in zip(Z2_VAKALAR, cik) if abs(float(c) - v[2]) > 1e-4]


def zincir(t: str, bas: int, son_kalip: str) -> str:
    """`bas` konumundan `son_kalip` ilk görülene dek."""
    j = t.find(son_kalip, bas)
    return t[bas:j + len(son_kalip)] if j >= 0 else ""


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in [*YASALAR, "V1"]}
    try:
        rdl = kodsuz(RDL.read_text(encoding="utf-8"))
        iki = IKI.read_text(encoding="utf-8")
        nav = kodsuz(NAV.read_text(encoding="utf-8"))
        ust = kodsuz(UST.read_text(encoding="utf-8"))
        pulse = kodsuz(PULSE.read_text(encoding="utf-8"))
        seri = kodsuz(SERI.read_text(encoding="utf-8"))
    except OSError as e:
        print(f"⚪ V1 ÖLÇÜLEMEDİ — {e}")
        return 2

    # C1
    u = next((t for t in tipler(rdl) if t["ad"] == "RDLYaziUygulayici"), None)
    if not u:
        yasa["V1"].append("RDLYaziUygulayici bulunamadı")
    elif OKUR not in u["govde"]:
        yasa["C1"].append("RDLYaziUygulayici `@Environment(\\.dynamicTypeSize)` okumuyor — boy değişince punto donar")
    elif ".font(.rdlAile(" not in u["govde"]:
        yasa["V1"].append("RDLYaziUygulayici fontu rdlAile'den kurmuyor (çapa)")

    # C2
    h, n = c2_tara()
    yasa["C2"].extend(h)
    if n < ASGARI_CAGIRAN:
        yasa["V1"].append(f"vakum: {n} çağıran görünüm (asgari {ASGARI_CAGIRAN}) — kalıp çürümüş")

    # T1
    i = nav.find("Text(AppLocale.t(d.dilAnahtari(mod: mod), value: d.etiket(mod: mod)))")
    if i < 0:
        yasa["V1"].append("SKAltNavigator dünya adı bulunamadı")
    else:
        z = nav[i:nav.find(".foregroundStyle(secili", i)]
        gorunen = z.split(".background {")[0]
        gizli = z.split(".background {")[1] if ".background {" in z else ""
        for parca, ne in [(".rdlYazi(.satirMetni)", "rol"), (".environment(\\.skYaziOlcegi, etiketOrani)", "ortak oran"),
                          (".lineLimit(1)", "tek satır")]:
            if parca not in gorunen:
                yasa["T1"].append(f"görünen ad {ne} taşımıyor (`{parca}`)")
        if ".skTekSatir()" in gorunen:
            yasa["T1"].append("görünen ad `skTekSatir` taşıyor — her ada ayrı `minimumScaleFactor` (emsal yalnız `lineLimit(1)`)")
        if gorunen.find(".rdlYazi(.satirMetni)") > gorunen.find(".environment(\\.skYaziOlcegi, etiketOrani)") >= 0:
            yasa["T1"].append("ortak oran rolün İÇİNE değil dışına yazılmış (rdlYazi oranı görmez)")
        for parca in (".rdlYazi(.satirMetni)", ".environment(\\.skYaziOlcegi, 1)", ".lineLimit(1)", ".fixedSize()",
                      ".hidden()", "SKSekmeAdiDogalEni.self"):
            if parca not in gizli:
                yasa["T1"].append(f"ölçü kopyası eksik: `{parca}`")
    if "SKSekmeHucreEni.self, value: g.size.width" not in nav:
        yasa["T1"].append("hücre eni ölçülmüyor")
    for parca in (".onPreferenceChange(SKSekmeAdiDogalEni.self) { etiketDogal = $0 }",
                  ".onPreferenceChange(SKSekmeHucreEni.self) { etiketYuva = $0 }",
                  "SKMetinSozlesmesi.ortakOran(dogal: etiketDogal, yuva: etiketYuva)",
                  "value = max(value, nextValue())", "value = min(value, nextValue())"):
        if parca not in nav:
            yasa["T1"].append(f"ölçü / oran zinciri eksik: `{parca}`")
    if "minimumScaleFactor" in nav:
        yasa["T1"].append("SKAltNavigator'da etiket başına `minimumScaleFactor` var")
    if re.search(r"skYaziOlcegi,\s*0\.\d", nav):
        yasa["T1"].append("sabit oran yazılmış")

    # T2
    try:
        yasa["T2"].extend(t2_kos(iki))
    except RuntimeError as e:
        yasa["V1"].append(f"T2: {e}")

    # S1
    b = seri.find("var body: some View")
    g = seri[b:seri.find("private var streakPill", b)] if b >= 0 else ""
    if not g:
        yasa["V1"].append("SignalStreakBar gövdesi bulunamadı")
    else:
        sade = re.sub(r"\s+", " ", g)
        yan = re.search(r"SKSigmaMerdiveni \{ HStack\(spacing: normalizeWidth\(12\)\) \{ streakPill levelBadge xpPill \} \}", sade)
        alt = re.search(r"\} tasarsa: \{ VStack\(alignment: \.leading, spacing: normalizeHeight\(8\)\) \{ streakPill levelBadge xpPill \} \} \.layoutPriority\(1\)", sade)
        if not yan:
            yasa["S1"].append("üç çip ortak oranlı merdivende yan yana değil (her çip kendi oranında kesilir)")
        if not alt:
            yasa["S1"].append("tabanda sığmayınca aynı üç çip alt alta değil / merdiven layoutPriority(1) taşımıyor")

    # Z1
    j = ust.find("private var zilRozeti")
    zr = zincir(ust, j, ".background(Capsule()") if j >= 0 else ""
    if not zr:
        yasa["V1"].append("SKUstBar.zilRozeti zinciri bulunamadı")
    elif ".fixedSize()" not in zr or "RozetSayisi.metin(" not in zr:
        yasa["Z1"].append("zil rozeti glif kutusunun önerisiyle kesiliyor (Capsule'dan önce `.fixedSize()` yok)")
    k = pulse.find("Text(verbatim: RozetSayisi.metin(count")
    pz = zincir(pulse, k, ".background(Capsule()") if k >= 0 else ""
    if not pz:
        yasa["V1"].append("PulseMark sayı çipi bulunamadı")
    elif ".fixedSize()" not in pz:
        yasa["Z1"].append("PulseMark sayı çipi glif kutusunun önerisiyle kesiliyor (`.fixedSize()` yok)")

    # Z2
    ham_ust = UST.read_text(encoding="utf-8")
    if not re.search(r"\.rdlYazi\(\.rozet\)\n\s*\.environment\(\\\.skYaziOlcegi, rozetGlifOrani\)", zr):
        yasa["Z2"].append("zil rozeti glif oranını rolün hemen dışından almıyor")
    if "let p = normalize(RDLYaziRolu.rozet.punto)" not in ust or \
            "Self.zilRozetOrani(tasarim: p, olcekli: Font.sinirliOlcek(p, RDLYaziRolu.rozet.stil))" not in ust:
        yasa["Z2"].append("rozet oranı rolün tasarım puntosu ÷ ölçekli hâli değil")
    sb = next((x for x in tipler(ust) if x["ad"] == "SKUstBar"), None)
    if not sb or OKUR not in sb["govde"]:
        yasa["Z2"].append("SKUstBar metin boyunu okumuyor (rozet oranı donar)")
    try:
        yasa["Z2"].extend(z2_kos(ham_ust))
    except RuntimeError as e:
        yasa["V1"].append(f"Z2: {e}")

    kirmizi = [k for k, v in yasa.items() if v and k != "V1"]
    for k in YASALAR:
        if yasa[k]:
            print(f"🔴 {k} {YASALAR[k]}")
            for s in yasa[k]:
                print(f"     · {s}")
        else:
            print(f"✓ {k} {YASALAR[k]}")
    if yasa["V1"]:
        print("⚪ V1 ÖLÇÜLEMEDİ")
        for s in yasa["V1"]:
            print(f"     · {s}")
        return 2
    print(f"🟢 x412_canli_boy temiz ({n} çağıran görünüm metin boyunu okur · alt sekme ortak oran · swiftc "
          f"{len(T2_VAKALAR)} vaka · rozet kapsülü · zil rozeti glife bağlı)" if not kirmizi else "🔴 x412_canli_boy KIRMIZI")
    return 1 if kirmizi else 0


if __name__ == "__main__":
    sys.exit(main())
