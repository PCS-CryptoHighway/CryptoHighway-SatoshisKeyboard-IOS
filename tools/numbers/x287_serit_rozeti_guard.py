#!/usr/bin/env python3
"""X287 PİYASALAR ROZETİ ŞERİDİ ANLATIR (2026-11-15, KARAR 161 c · X253) · mutasyon: x287_serit_rozeti_mutasyon.py

Kök (`TF-2017-kanit/pozisyon-akisi-2/AYRISTIRMA-B92-B108.md` § X253): SK Terminal PİYASALAR kartının rozeti seçili coini
okuyordu (`SKPazarListesi.swift:36-37`, `SKTerminalBeslemeOkuyucu(sembol: durum.sembol)`); seçili coin grafik başlığının
rozetiyle zaten anlatılıyordu → seçili coin iki rozetle, şeridin bütünü hiçbiriyle. Pilot (`MarketList.tsx:35-42`) ve web
(`MarketList.tsx:45-53`) rozeti şerit için hesaplar. KARAR 161 (c): bir coin çevrimdışıysa sayısıyla («{{n}} OFFLINE», web
`feed.offlineCount` baytı aynen), hepsi canlı ya da sessizse CANLI (sessiz coin canlı akışta sayılır), değilse BAĞLANIYOR.

  S1 SAF KURAL (swiftc) — `SKSeritRozeti.hal` dört coinin 4⁴ = 256 hâl birleşiminde web kuralıyla birebir + boş liste.
  B1 ŞERİT — PİYASALAR başlığı `SKPazarSeritRozeti(semboller: Self.semboller)` çizer; başlıkta seçili coin okuyucusu yok;
     ⓘ `terminal.feed` düğmesi yerinde; her çip kendi soluk fiyatını + yaşını taşır (`sonGorulen` · `SKGecenSure.kisa`).
  B2 AYNI HESAP — rozet `SKTerminalSeritOkuyucu`dan (SKTerminalBesleme.swift) okur, kendi zamanlayıcısı yok; okuyucu her coinin
     hâlini kartlarla aynı girdilerden `SKTerminalBesleme.durum(` ile kurar (adres · soket ·
     tik · son tik yaşı · akış yaşı · bağlanma süresi), kadans `SKTerminalTazelik.denetimMs`.
  G1 GRAFİK BAŞLIĞI — grafik başlığının rozeti seçili coini okumaya devam eder (`SKTerminalBeslemeOkuyucu(sembol: sembol)`
     + `SKCanliRozeti(durum:`), dokunulmadı.
  L1 SÖZ — `sk.rozet.cevrimdisiSayisi` EN «%@ OFFLINE» · TR «%@ ÇEVRİMDIŞI» (Server kataloğundan aynalandı, X286; web `{{n}}` → `%@`; web dosyası okunabiliyorsa
     onunla da karşılaştırılır); OFFLINE rozeti aynı görünüm, sayı yokken bugünkü `sk.rozet.cevrimdisi`; CANLI / BAĞLANIYOR
     mevcut `sk.rozet.canli` / `sk.rozet.baglaniyor`.
  V1 ÖLÇÜLEBİLİRLİK — dosyalar okunur, bloklar bulunur, swiftc koşar; değilse ⚪ (çıkış 2).

Kök: `SK_X287R_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import hashlib
import itertools
import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

DEPO = Path(__file__).resolve().parents[2]
KOK = Path(os.environ.get("SK_X287R_KOK") or DEPO)
UYG = KOK / "CryptoHighway"
LISTE = UYG / "SK" / "Terminal" / "SKPazarListesi.swift"
ROZET = UYG / "SK" / "Bilesen" / "SKCanliRozeti.swift"
BASLIK_ADAY = UYG / "SK" / "Terminal"
BESLEME = UYG / "SK" / "Terminal" / "SKTerminalBesleme.swift"
EN = UYG / "Localization" / "en.lproj" / "Localizable.strings"
TR = UYG / "Localization" / "tr.lproj" / "Localizable.strings"
WEB = DEPO.parent / "CryptoHighwayApp-inis-tmp" / "src" / "i18n"
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
YASALAR = ("S1", "B1", "B2", "G1", "L1", "V1")
SOZ = {"en": "%@ OFFLINE", "tr": "%@ ÇEVRİMDIŞI"}
HALLER = ("canli", "cevrimdisi", "baglaniyor", "sonIslem")

STUB = "enum SKBeslemeDurumu: Equatable { case canli, cevrimdisi, baglaniyor, sonIslem }\n"
PROBE = r"""
@main struct Probe {
    static func yaz(_ h: SKSeritRozeti.Hal) -> String {
        switch h { case .canli: return "C"; case .baglaniyor: return "B"; case .cevrimdisi(let n): return "O\(n)" }
    }
    static func main() {
        let t: [SKBeslemeDurumu] = [.canli, .cevrimdisi, .baglaniyor, .sonIslem]
        var r: [String] = []
        for a in t { for b in t { for c in t { for d in t { r.append(yaz(SKSeritRozeti.hal([a, b, c, d]))) } } } }
        r.append(yaz(SKSeritRozeti.hal([])))
        print(r.joined(separator: ","))
    }
}
"""


def beklenen() -> str:
    r = []
    for k in itertools.product(HALLER, repeat=4):
        o = k.count("cevrimdisi")
        if o:
            r.append(f"O{o}")
        else:
            r.append("C" if all(x in ("canli", "sonIslem") for x in k) else "B")
    r.append("B")
    return ",".join(r)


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


def govde(s: str, bas: str) -> str | None:
    i = s.find(bas)
    if i < 0:
        return None
    j = s.find("{", i)
    if j < 0:
        return None
    d = 0
    for k in range(j, len(s)):
        if s[k] == "{":
            d += 1
        elif s[k] == "}":
            d -= 1
            if d == 0:
                return s[j:k + 1]
    return None


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError:
        yasa["V1"].append(f"{p.name} okunamadı")
        return ""


def serit(yasa: dict[str, list[str]], s: str) -> None:
    y = yorumsuz(s)
    liste = govde(y, "struct SKPazarListesi: View")
    kart = govde(y, "struct SKPazarKarti: View")
    rozet = govde(y, "struct SKPazarSeritRozeti: View")
    if liste is None or kart is None or rozet is None:
        yasa["V1"].append("SKPazarListesi: `SKPazarListesi` / `SKPazarKarti` / `SKPazarSeritRozeti` gövdesi yok")
        return
    if liste.count("SKPazarSeritRozeti(semboller: Self.semboller)") != 1:
        yasa["B1"].append("PİYASALAR başlığı şerit rozetini çizmiyor")
    if "SKTerminalBeslemeOkuyucu(" in liste or "durum.sembol)" in liste.split("ScrollView")[0]:
        yasa["B1"].append("PİYASALAR başlığı seçili coini okuyor (rozet seçili coini anlatır)")
    if 'SKBilgiDugmesi(kimlik: "terminal.feed")' not in liste:
        yasa["B1"].append("ⓘ terminal.feed düğmesi yok")
    if not ("let sonGorulen = (d == .cevrimdisi || d == .sonIslem) && tik != nil && yasMs != nil" in kart
            and "SKGecenSure.kisa(Double(yasMs ?? 0) / 1000, dil: AppLocale.paraDili)" in kart
            and "SKTerminalBeslemeOkuyucu(sembol: sembol)" in kart):
        yasa["B1"].append("çip kendi soluk fiyatını + yaşını taşımıyor")
    for c, ne in (("SKTerminalSeritOkuyucu(semboller: semboller) { durumlar in", "dört coinin okuyucusu"),
                  ("switch SKSeritRozeti.hal(durumlar) {", "saf kural"),
                  ("case .canli: SKCanliRozeti(durum: .canli)", "CANLI"),
                  ("case .baglaniyor: SKCanliRozeti(durum: .baglaniyor)", "BAĞLANIYOR"),
                  ("case .cevrimdisi(let n): SKCanliRozeti(durum: .cevrimdisi, cevrimdisiSayisi: n)", "N ÇEVRİMDIŞI")):
        if c not in rozet:
            yasa["B2"].append(f"şerit rozeti: {ne} yok")
    if "TimelineView" in rozet:
        yasa["B2"].append("şerit rozeti kendi zamanlayıcısını kuruyor (okuyucu tek)")


def okuyucu(yasa: dict[str, list[str]], b: str) -> None:
    y = yorumsuz(b)
    o = govde(y, "struct SKTerminalSeritOkuyucu")
    if o is None:
        yasa["V1"].append("SKTerminalBesleme: `SKTerminalSeritOkuyucu` yok")
        return
    for c, ne in (("TimelineView(.periodic(from: .now, by: Double(SKTerminalTazelik.denetimMs) / 1000))", "kadans (kartlarla aynı)"),
                  ("let durumlar = semboller.map {", "her sembol"),
                  ("let tik = fiyatlar.tickers[temiz] ?? fiyatlar.tickers[temiz + \"USDT\"]", "tik (kartla aynı anahtar)"),
                  ("SKTerminalBesleme.durum(\n                    adresVar: APIConfig.adres != nil, soket: soket, tikVar: tik != nil,\n"
                   "                    sonTikYasiMs: saat.yasMs(temiz, simdi: simdi),\n"
                   "                    akisYasiMs: saat.akisYasiMs(simdi: simdi),\n"
                   "                    baglanmaSuresiMs: saat.baglanmaSuresiMs(simdi: simdi))", "aynı girdiler"),
                  ("icerik(durumlar)", "dört hâl"),
                  (".onReceive(RealTimeCenter.shared.service.statePublisher", "soket hâli")):
        if c not in o:
            yasa["B2"].append(f"şerit okuyucusu: {ne} yok")


def rozet_bileseni(yasa: dict[str, list[str]], s: str) -> None:
    y = yorumsuz(s)
    if "var cevrimdisiSayisi: Int? = nil\n" not in y:
        yasa["L1"].append("SKCanliRozeti: `cevrimdisiSayisi` yok ya da varsayılanı nil değil")
    c = y.find("case .cevrimdisi:")
    dal = y[c:c + 700] if c >= 0 else ""
    if not re.search(r'Text\(cevrimdisiSayisi\.map \{ AppLocale\.t\("sk\.rozet\.cevrimdisiSayisi", SKSayi\.sayi\(Double\(\$0\), hane: 0, dil: AppLocale\.paraDili\)\) \}\s*'
                     r'\?\? AppLocale\.t\("sk\.rozet\.cevrimdisi", value: "OFFLINE"\)\)', dal):
        yasa["L1"].append("OFFLINE rozeti sayılı sözü (yoksa bugünkü sözü) basmıyor")
    if ".foregroundStyle(Color.rdlAmber)" not in dal:
        yasa["L1"].append("sayılı OFFLINE rozeti OFFLINE görünümünde değil")
    for k, ne in (('AppLocale.t("sk.rozet.canli", value: "LIVE")', "CANLI"),
                  ('AppLocale.t("sk.rozet.baglaniyor", value: "CONNECTING")', "BAĞLANIYOR")):
        if k not in y:
            yasa["L1"].append(f"{ne} mevcut anahtarla değil")


def soz(yasa: dict[str, list[str]], en: str, tr: str) -> None:
    for dil, metin in (("en", en), ("tr", tr)):
        m = re.findall(r'^"sk\.rozet\.cevrimdisiSayisi" = "([^"]*)";$', metin, re.M)
        if m != [SOZ[dil]]:
            yasa["L1"].append(f"{dil}: `sk.rozet.cevrimdisiSayisi` {m!r} ≠ «{SOZ[dil]}»")
        w = WEB / dil / "terminalScreen.json"
        if w.is_file():
            try:
                web = json.loads(w.read_text(encoding="utf-8")).get("feed.offlineCount", "")
            except (OSError, ValueError):
                web = ""
            if web.replace("{{n}}", "%@") != SOZ[dil]:
                yasa["L1"].append(f"{dil}: web `feed.offlineCount` «{web}» iOS sözüyle aynı değil")


def baslik(yasa: dict[str, list[str]]) -> None:
    bulundu = 0
    for p in sorted(BASLIK_ADAY.glob("*.swift")):
        y = yorumsuz(p.read_text(encoding="utf-8"))
        g = govde(y, "struct SKGrafikBasligi")
        if g is None:
            continue
        bulundu += 1
        if not re.search(r"SKTerminalBeslemeOkuyucu\(sembol: sembol\)", g) or "SKCanliRozeti(durum:" not in g:
            yasa["G1"].append(f"{p.name}: grafik başlığının rozeti seçili coini okumuyor")
    if bulundu != 1:
        yasa["V1"].append(f"SKGrafikBasligi {bulundu} kez bulundu (beklenen 1)")


def saf(yasa: dict[str, list[str]], s: str) -> None:
    m = re.search(r"// SERIT-ROZETI-SAF:BAS\n(.*?)// SERIT-ROZETI-SAF:SON", s, re.S)
    if not m:
        yasa["V1"].append("SKPazarListesi: SERIT-ROZETI-SAF bloğu yok")
        return
    kesim = STUB + m.group(1)
    ozet = hashlib.sha256((kesim + PROBE).encode()).hexdigest()[:16]
    onbellek = Path(tempfile.gettempdir()) / f"sk-x287r-{ozet}"
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    with tempfile.TemporaryDirectory(prefix="sk-x287r-") as d:
        if not onbellek.is_file():
            (Path(d) / "saf.swift").write_text(kesim, encoding="utf-8")
            (Path(d) / "probe.swift").write_text(PROBE, encoding="utf-8")
            cikti = Path(d) / "probe"
            try:
                r = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(Path(d) / "saf.swift"),
                                    str(Path(d) / "probe.swift"), "-o", str(cikti)],
                                   capture_output=True, text=True, env=env, timeout=600)
            except (OSError, subprocess.TimeoutExpired) as e:
                yasa["V1"].append(f"swiftc koşmadı: {e}")
                return
            if r.returncode != 0:
                h = [l for l in r.stderr.splitlines() if "error:" in l] or r.stderr.strip().splitlines() or ["?"]
                yasa["S1"].append(f"probe derlenmedi: {h[0][-220:]}")
                return
            cikti.replace(onbellek)
        try:
            k = subprocess.run([str(onbellek)], capture_output=True, text=True, timeout=60)
        except (OSError, subprocess.TimeoutExpired) as e:
            yasa["V1"].append(f"probe koşmadı: {e}")
            return
    if k.returncode != 0:
        yasa["S1"].append(f"probe çöktü ({k.returncode})")
        return
    c, b = k.stdout.strip().split(","), beklenen().split(",")
    if c != b:
        yanlis = [i for i, (x, y) in enumerate(zip(c, b)) if x != y]
        yasa["S1"].append(f"tablo: {len(yanlis) or 'uzunluk'} vaka yanlış (ilk {yanlis[:4]})")


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in YASALAR}
    s, r, en, tr, bs = (oku(x, yasa) for x in (LISTE, ROZET, EN, TR, BESLEME))
    if yasa["V1"]:
        return rapor(yasa)
    serit(yasa, s)
    okuyucu(yasa, bs)
    rozet_bileseni(yasa, r)
    soz(yasa, en, tr)
    baslik(yasa)
    saf(yasa, s)
    return rapor(yasa)


def rapor(yasa: dict[str, list[str]]) -> int:
    print("X287 PİYASALAR ROZETİ ŞERİDİ ANLATIR (KARAR 161 c)")
    for k in YASALAR:
        print(f"  {'✅' if not yasa[k] else ('⚪' if k == 'V1' else '🔴')} {k}" + ("" if not yasa[k] else ": " + " · ".join(yasa[k])))
    if yasa["V1"]:
        print("⚪ ÖLÇÜLEMEDİ")
        return 2
    if any(yasa[k] for k in YASALAR):
        print("🔴 KIRMIZI")
        return 1
    print("✅ YEŞİL · S1 swiftc 257 vaka (4⁴ + boş) · söz web baytıyla aynı")
    return 0


if __name__ == "__main__":
    sys.exit(main())
