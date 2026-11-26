"""
`x475_uygulama_dili_guard` — Signal bileşenlerinde sabit metin UYGULAMA dilinden çözülür (sk-orkestra #475 · #473).

Kök: `Text("Rank")` gibi çıplak bir dize `LocalizedStringKey` olur ve `Bundle.main` üzerinden TELEFONUN dilini okur;
uygulamanın seçili dilini (`AppLocale.code`) okumaz (`AppLocale.swift` başlık notu). Telefon İngilizce, uygulama
Türkçe iken başlık İngilizce kalır. Çözüm #473 biçimi: `Text(AppLocale.t("<aynı anahtar>"))` — yeni anahtar yok,
yeni TR baytı yok (`ONAY-PAKETI-2026-11-26.md` #475 tablosu).

  U1  Üç dosyada (SignalLeaderboardSheet · Probabilities · TruePositionCard) yorum dışında çıplak `Text("…")` 0 —
      harfsiz sabit de (`Text("0")` da `LocalizedStringKey`dir; alfa #475). Yalnız `\\(…)` araya sokmasından oluşan
      dize serbest (`Text("\\(entry.rank)")` sayıdır); `Text(verbatim:` serbest.
  U2  Sekiz yer `Text(AppLocale.t("<anahtar>"))` ile, beklenen dosyada beklenen sayıda.
  U3  Sekiz anahtar EN + TR tablosunda tek kez, kesin baytla (paketteki kaynak satırları).
  U4  MTPI / LTPI ders terimi: TR baytı EN ile aynı (çevrilmez; Crypto Investing kampüsü, paket notu).
  U5  Makro kartının dikey ekseni beş etiketin beşi de `Text(verbatim: SKSayi.sayi(…, dil: AppLocale.paraDili))`
      (1 · 0,5 · 0 · −0,5 · −1; aynı rol, aynı biçimleyici).
  U6  (#515) Signal klasörünün TÜM dosyalarında `Text("…\\(…)…")` 0 — `LocalizedStringKey` araya sokması sayıyı
      CİHAZ yereliyle biçimler (TR uygulama + EN cihaz → «1,234»). Sayı `Text(verbatim: SKSayi.sayi(…, dil:
      AppLocale.paraDili))` ile verilir (KARAR 52: dil = uygulamanın seçili dili). İstisna YOK
      (`ISTISNA` boş): SignalStreakBar seviye çipi `AppLocale.t("lfa.passive.level", SKSayi.sayi(…))` (mevcut
      anahtar «Lv %@» / «Seviye %@»; çıplak «Lv.» geri gelirse kırmızı).
  U7  (#515) Yedi sayı yeri `SKSayi.sayi(Double(<değer>), hane: 0, dil: AppLocale.paraDili)` ile, beklenen
      dosyada tam bir kez (TruePositionCard executeCount · Leaderboard rank + value · Reactions count ·
      StreakBar seri + XP + seviye).
  U8  (#517) LFA kombo (`LFAStore.formatCombo` → `displayCombo`: InstantComboView · LFAButton · LFAGame) uygulama
      dilinin kısa SAYI biçimi (KARAR 52 i; kombo tap sayacıdır, sanal $ değil): gövde tam bir kez
      `formatToShortNumber(value, dil: AppLocale.paraDili)`, yerel `floored`/sabit «B»/«M» yok; tek biçimleyici
      `tools/i18n/x517_kombo_probe.swift` ile derlenip vektör tablosuyla EN + TR bayt bayt sınanır
      (EN `1.2M` · TR `1,2\u00a0Mn`; AŞAĞI; `.0` düşer). swiftc yoksa kırmızı (ölçülemeyen yeşil sayılmaz).
      Sığma: LFAButton kombo dizesi `.skTekSatir()` + `.frame(maxWidth: normalize(56))`, InstantComboView
      `.skTekSatir()` (taban `SKMetinSozlesmesi.asgariOlcek` 0,76; kombo zincirinde 0,76 altı literal
      `minimumScaleFactor` yasak). Ölçü (CoreText SF Mono black 12): en uzun TR «999,9 Mnx» 66,8 pt → 0,839.
      Tek biçimleme: LFAGame kombo kutusu `LFAScoreView(score: lfaStore.rawCombo)` (ham sayı; LFAScoreView tek
      biçimleyiciyle biçimler) — hazır `displayCombo` LFAScoreView'e verilmez (çift biçimleme).

Mutasyon: `tools/i18n/x475_uygulama_dili_mutasyon.py`.
"""
from __future__ import annotations

import hashlib
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_X475_KOK") or Path(__file__).resolve().parents[2])
SIG = "CryptoHighway/Components/Signal"
LB = f"{SIG}/SignalLeaderboardSheet.swift"
PR = f"{SIG}/Probabilities.swift"
TP = f"{SIG}/TruePositionCard.swift"
EN = "CryptoHighway/Localization/en.lproj/Localizable.strings"
TR = "CryptoHighway/Localization/tr.lproj/Localizable.strings"

# (dosya, .strings anahtarı (kaçışlı yazım), EN bayt, TR bayt) — paket #475 + #473
CAPA = [
    (LB, "Rank", "Rank", "Sıralama"),
    (LB, "User", "User", "Kullanıcı"),
    (LB, "You", "You", "Sen"),
    (PR, r"Macro\nEnvironment", r"Macro\nEnvironment", r"Makro\nOrtam"),
    (PR, "Medium", "Medium", "Orta"),
    (PR, "MTPI", "MTPI", "MTPI"),
    (PR, "LTPI", "LTPI", "LTPI"),
    (TP, "Execute", "Execute", "Uygula"),
]
TERIM = ("MTPI", "LTPI")
SB = f"{SIG}/SignalStreakBar.swift"
RB = f"{SIG}/SignalReactionsBar.swift"
# (dosya, araya sokmalı Text içeriği) — #515: istisna kalmadı (Lv. artık lfa.passive.level)
ISTISNA = []
SAYI_YERI = [(TP, "executeCount"), (LB, "entry.rank"), (LB, "entry.value"), (RB, "count"),
             (SB, "s"), (SB, "progress.signalXp"), (SB, "progress.signalLevel")]

LS = "CryptoHighway/Model/LFAStore.swift"
KOMBO_KAYNAK = ["CryptoHighway/SK/Cekirdek/SKSanalDolar.swift", "CryptoHighway/SK/Cekirdek/SKSayi.swift",
                "CryptoHighway/Extensions&Enums/SymbolFormatting.swift", "CryptoHighway/Utils/BuyukHarf.swift",
                "tools/i18n/x517_kombo_probe.swift"]
KOMBO_GOVDE = "private func formatCombo(_ value: Int) -> String {\n        formatToShortNumber(value, dil: AppLocale.paraDili)\n    }"
N = "\u00a0"
# (kombo, EN, TR) — SANAL-DOLAR-ISTEMCI-KURALI.md harfleri (EN K M B T bitişik · TR U+00A0 + B Mn Mr Tn), yön AŞAĞI
KOMBO_VEKTOR = [
    (0, "0", "0"), (7, "7", "7"), (999, "999", "999"), (1000, "1K", f"1{N}B"), (1234, "1.2K", f"1,2{N}B"),
    (12999, "12.9K", f"12,9{N}B"), (100000, "100K", f"100{N}B"), (999999, "999.9K", f"999,9{N}B"),
    (1000000, "1M", f"1{N}Mn"), (1234567, "1.2M", f"1,2{N}Mn"), (1999999, "1.9M", f"1,9{N}Mn"),
    (1250000000, "1.2B", f"1,2{N}Mr"), (2000000000000, "2T", f"2{N}Tn"),
]
KOMBO_SIGMA = [
    (f"{SIG}/LFAButton.swift", (".skTekSatir()", ".frame(maxWidth: normalize(56))")),
    ("CryptoHighway/NewComponents/Activity/InstantComboView.swift", (".skTekSatir()",)),
]
ASGARI_OLCEK = 0.76
LG = "CryptoHighway/View/Main/Game/LFAGame.swift"
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")


def kombo_olcumu() -> tuple[dict | None, str]:
    swiftc = shutil.which("swiftc")
    if not swiftc:
        p = subprocess.run(["xcrun", "-f", "swiftc"], capture_output=True, text=True, timeout=60,
                           env={**os.environ, "DEVELOPER_DIR": DEVELOPER_DIR})
        swiftc = p.stdout.strip() if p.returncode == 0 else None
    if not swiftc:
        return None, "swiftc bulunamadı (DEVELOPER_DIR?)"
    yollar = [KOK / k for k in KOMBO_KAYNAK]
    eksik = [str(y) for y in yollar if not y.is_file()]
    if eksik:
        return None, f"kaynak yok: {eksik}"
    # Önbellek derlemeyi atlar, denetimi atlamaz: anahtar girdilerin + swiftc sürümünün özeti.
    ozet = hashlib.sha256()
    for y in yollar:
        ozet.update(y.read_bytes())
    ozet.update(subprocess.run([swiftc, "--version"], capture_output=True, text=True, timeout=60).stdout.encode())
    ikili = Path(tempfile.gettempdir()) / f"sk-x517-kombo-{ozet.hexdigest()[:16]}"
    if not ikili.is_file():
        with tempfile.TemporaryDirectory() as td:
            gecici = Path(td) / "kombo"
            d = subprocess.run([swiftc, "-parse-as-library", *map(str, yollar), "-o", str(gecici)],
                               capture_output=True, text=True, timeout=300,
                               env={**os.environ, "DEVELOPER_DIR": DEVELOPER_DIR})
            if d.returncode != 0:
                return None, "swiftc derlemedi: " + (d.stderr.strip().splitlines() or [""])[-1]
            for eski in Path(tempfile.gettempdir()).glob("sk-x517-kombo-*"):
                try:
                    eski.unlink()
                except OSError:
                    pass
            shutil.copy2(gecici, ikili)
            ikili.chmod(0o755)
    r = subprocess.run([str(ikili), *[str(v) for v, _, _ in KOMBO_VEKTOR]], capture_output=True, text=True,
                       timeout=60)
    if r.returncode != 0:
        return None, "probe çöktü: " + (r.stderr.strip().splitlines() or [""])[-1]
    out = {}
    for s in r.stdout.split("\n"):
        p = s.split("\t")
        if len(p) == 3:
            out[int(p[0])] = (p[1], p[2])
    return out, ""


CIPLAK = re.compile(r'\bText\(\s*"((?:[^"\\]|\\.)*)"')


def yorumsuz(metin: str) -> str:
    metin = re.sub(r"/\*.*?\*/", lambda m: "\n" * m.group(0).count("\n"), metin, flags=re.S)
    satirlar = []
    for s in metin.split("\n"):
        # dize içindeki `//` korunur: satırı dize/yorum ayrımıyla tara
        cikti, i, dizede = [], 0, False
        while i < len(s):
            c = s[i]
            if dizede:
                cikti.append(c)
                if c == "\\" and i + 1 < len(s):
                    cikti.append(s[i + 1]); i += 2; continue
                if c == '"':
                    dizede = False
            else:
                if s.startswith("//", i):
                    break
                cikti.append(c)
                if c == '"':
                    dizede = True
            i += 1
        satirlar.append("".join(cikti))
    return "\n".join(satirlar)


def sabit_var(dize: str) -> bool:
    # `\(...)` araya sokmalarını at (iç içe parantez sayılır)
    out, i = [], 0
    while i < len(dize):
        if dize.startswith("\\(", i):
            d, i = 1, i + 2
            while i < len(dize) and d:
                d += {"(": 1, ")": -1}.get(dize[i], 0); i += 1
            continue
        out.append(dize[i]); i += 1
    return "".join(out).strip() != ""


def tablo(rel: str) -> dict[str, list[str]]:
    d: dict[str, list[str]] = {}
    for s in (KOK / rel).read_text(encoding="utf-8").split("\n"):
        m = re.match(r'^"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)";', s)
        if m:
            d.setdefault(m.group(1), []).append(m.group(2))
    return d


def main() -> int:
    hata: list[str] = []
    ciplak_toplam = 0
    kaynak = {}
    for rel in (LB, PR, TP):
        p = KOK / rel
        if not p.is_file():
            hata.append(f"U0 {rel} okunamadı")
            continue
        kaynak[rel] = yorumsuz(p.read_text(encoding="utf-8"))
        for no, s in enumerate(kaynak[rel].split("\n"), 1):
            for m in CIPLAK.finditer(s):
                if sabit_var(m.group(1)):
                    ciplak_toplam += 1
                    hata.append(f'U1 {rel}:{no} çıplak Text("{m.group(1)}") — telefon dilini okur; '
                                f'Text(AppLocale.t("…")) ya da Text(verbatim:) olmalı')
    for rel, anahtar, _, _ in CAPA:
        if rel not in kaynak:
            continue
        cagri = f'Text(AppLocale.t("{anahtar}"))'
        if kaynak[rel].count(cagri) != 1:
            hata.append(f"U2 {rel}: {cagri} {kaynak[rel].count(cagri)} kez (beklenen 1)")
    istisna_say = {i: 0 for i in ISTISNA}
    sig_kaynak = {}
    for p in sorted((KOK / SIG).glob("*.swift")):
        rel = f"{SIG}/{p.name}"
        sig_kaynak[rel] = kaynak.get(rel) or yorumsuz(p.read_text(encoding="utf-8"))
        for no, s in enumerate(sig_kaynak[rel].split("\n"), 1):
            for m in CIPLAK.finditer(s):
                if "\\(" not in m.group(1):
                    continue
                if (rel, m.group(1)) in istisna_say:
                    istisna_say[(rel, m.group(1))] += 1
                    continue
                hata.append(f'U6 {rel}:{no} Text("{m.group(1)}") — LocalizedStringKey araya sokması sayıyı cihaz '
                            f'yereliyle biçimler; Text(verbatim: SKSayi.sayi(…, dil: AppLocale.paraDili)) olmalı')
    if not sig_kaynak:
        hata.append(f"U6 {SIG} okunamadı")
    for (rel, icerik), n in istisna_say.items():
        if n != 1:
            hata.append(f'U6 istisna {rel} Text("{icerik}") {n} kez (beklenen 1) — eridiyse tablodan sil')
    for rel, deger in SAYI_YERI:
        c = f"SKSayi.sayi(Double({deger}), hane: 0, dil: AppLocale.paraDili)"
        n = sig_kaynak.get(rel, "").count(c)
        if n != 1:
            hata.append(f"U7 {rel}: {c} {n} kez (beklenen 1)")
    en, tr = tablo(EN), tablo(TR)
    for _, anahtar, eb, tb in CAPA:
        for ad, t, b in (("EN", en, eb), ("TR", tr, tb)):
            v = t.get(anahtar, [])
            if v != [b]:
                hata.append(f'U3 {ad} "{anahtar}" = {v or "YOK"} (beklenen ["{b}"])')
    for k in TERIM:
        if en.get(k) != tr.get(k):
            hata.append(f"U4 {k} ders terimi çevrilmez: EN {en.get(k)} ≠ TR {tr.get(k)}")
    eksen = ["1.0, hane: 0", "0.5, hane: 1", "0.0, hane: 0", "-0.5, hane: 1", "-1.0, hane: 0"]
    if PR in kaynak:
        for e in eksen:
            c = f"Text(verbatim: SKSayi.sayi({e}, dil: AppLocale.paraDili))"
            if kaynak[PR].count(c) != 1:
                hata.append(f"U5 {PR}: eksen etiketi {c} {kaynak[PR].count(c)} kez (beklenen 1)")
    lp = KOK / LS
    if not lp.is_file():
        hata.append(f"U8 {LS} okunamadı")
    else:
        lk = "\n".join(x.rstrip() for x in yorumsuz(lp.read_text(encoding="utf-8")).split("\n"))
        if lk.count(KOMBO_GOVDE) != 1:
            hata.append(f"U8 {LS}: formatCombo gövdesi `formatToShortNumber(value, dil: AppLocale.paraDili)` değil "
                        f"({lk.count(KOMBO_GOVDE)} kez) — kombo uygulama dilinin tek kısa sayı biçimleyicisinden")
        for yasak in ("floored(", '"M")', '"B")', '"K")'):
            if yasak in lk:
                hata.append(f"U8 {LS}: yerel kısaltıcı izi `{yasak}` — ikinci biçimleyici yasak")
    kombo_metin = 'Text(verbatim: "\\(lfaStore.displayCombo)x")'
    for rel, zincir in KOMBO_SIGMA:
        yp = KOK / rel
        if not yp.is_file():
            hata.append(f"U8 {rel} okunamadı")
            continue
        yk = yorumsuz(yp.read_text(encoding="utf-8"))
        i = yk.find(kombo_metin)
        govde = yk[i:i + 900] if i >= 0 else ""
        govde = govde[:govde.find("\n", govde.find("Text(", 10)) if govde.find("Text(", 10) > 0 else len(govde)]
        for z in zincir:
            if z not in govde:
                hata.append(f"U8 {rel}: kombo dizesinde `{z}` yok — uzun TR biçimi dar alanda kesilir/sarılır")
        for m in re.finditer(r"\.minimumScaleFactor\(\s*([0-9.]+)\s*\)", govde):
            if float(m.group(1)) < ASGARI_OLCEK:
                hata.append(f"U8 {rel}: kombo dizesi minimumScaleFactor({m.group(1)}) < okunurluk tabanı "
                            f"{ASGARI_OLCEK} (SKMetinSozlesmesi.asgariOlcek)")
    gp = KOK / LG
    if not gp.is_file():
        hata.append(f"U8 {LG} okunamadı")
    else:
        gk = yorumsuz(gp.read_text(encoding="utf-8"))
        if gk.count("score: lfaStore.rawCombo") != 1:
            hata.append(f"U8 {LG}: kombo kutusu `score: lfaStore.rawCombo` {gk.count('score: lfaStore.rawCombo')} kez "
                        f"(beklenen 1) — LFAScoreView ham sayı alır")
        if "score: lfaStore.displayCombo" in gk:
            hata.append(f"U8 {LG}: LFAScoreView'e hazır displayCombo verilmiş — çift biçimleme")
    olcum, neden = kombo_olcumu()
    if olcum is None:
        hata.append(f"U8 kombo vektörü ölçülemedi: {neden}")
    else:
        for v, eb, tb in KOMBO_VEKTOR:
            if olcum.get(v) != (eb, tb):
                hata.append(f"U8 kombo {v}: ölçülen {olcum.get(v)} (beklenen EN {eb!r} · TR {tb!r})")
    if hata:
        print("🔴 x475_uygulama_dili_guard")
        for h in hata:
            print("   " + h)
        return 1
    print(f"✅ x475_uygulama_dili_guard — U1 3 dosyada çıplak Text 0 · U2 {len(CAPA)} yer AppLocale.t · "
          f"U3 {len(CAPA)} anahtar EN+TR bayt · U4 MTPI/LTPI terim EN = TR · U5 eksen 5/5 verbatim SKSayi · "
          f"U6 Signal {len(sig_kaynak)} dosyada araya sokmalı LocalizedStringKey 0 (istisna {len(ISTISNA)}) · "
          f"U7 {len(SAYI_YERI)} sayı yeri SKSayi uygulama dili · "
          f"U8 kombo uygulama dili {len(KOMBO_VEKTOR)}×2 vektör (EN 1.2M · TR 1,2 Mn)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
