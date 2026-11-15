#!/usr/bin/env python3
"""X287 GRAFİK BOŞLUK SONRASI MUM (2026-11-15, B102) · mutasyon: x287_grafik_bosluk_mutasyon.py

Kök (TF 2017 pozisyon akışı 2, `TF-2017-kanit/pozisyon-akisi-2/AYRISTIRMA-B92-B108.md` § B102, kareler AD 09 · 10): SK
Terminal grafiği ekran dışındayken (`LazyVStack`, `onDisappear` → `gorunur = false`) canlı tik uygulanmaz. Geri gelişte
ilk tik yeni dakikada mum açar ve açılışı O TİKTİR (64.520,15; dakikanın gerçek açılışı ≈ 64.45); geri gelişin yeniden
okuması Server `klines` önbelleğinden (TTL = aralık / 2) o dakikayı içermeyebilir, `gecmisBirlestir` yanlış açılışlı yerel
mumu korur → mum ≈ 25 sn yanlış kalır. KARAR 97: grafik yalnız gerçek veri çizer. Aynı rol: Train grafikleri aynı `tik` ve
`gecmisBirlestir`i kullanır (`SKTrainGrafigi`, aynı görünürlük kapısı) → aynı kusur, aynı onarım.

Onarım (ayrıştırmanın en dar yolu, seçenek A): mum, beslemenin kesintisiz başladığı andan (`etkinlesme`: görünür + önde
oluş · soketin yeniden bağlanışı) ÖNCE başlamış bir dilimde açıldıysa dilimin başı + aralık / 2 + 1 sn'de TEK yeniden okuma
(`uyandirma += 1`, mevcut geri çekilmeli yükleyici); yanıt o mumu taşıyınca bekleyen okuma düşer. Sahte mum yok.

  S1 SAF KURAL (swiftc) — `boslukDuzeltmesi` · `duzeltmeKarsilandi` vaka tablosu + B102 senaryosu `tik` →
     `gecmisBirlestir` ile: bayat yanıt yanlış açılışı korur, düzeltme anındaki yanıt gerçek açılışı yazar; kesintisiz
     akışta düzeltme yok.
  B1 TERMINAL — `SKFiyatGrafigi`: `@State etkinlesme` + `duzeltme`; `onChange(of: etkin)` açılınca `etkinlesme`; soket
     bağlanınca `etkinlesme`; `.task(id: duzeltme)` düzeltme anına dek uyur, `if etkin { uyandirma += 1 }`; yükleme yeni
     piyasada ya da yanıt mumu taşıyınca düşürür; `.yeniMum` yalnız `kaynak == .mum`da düzeltme kurar.
  B2 TRAIN — `SKTrainGrafigi`: aynı kablolama (yeni anahtarda düşer; `.yeniMum` her kaynakta kurar).
  K1 KORUMA — X267 `lockVisibleTimeRangeOnResize` (TradingChart) ve X272 açılış bayrağı satırları yerinde; yükleme görevi
     ilk `.task(id:)` olarak `IstekGeriCekilme.kos(` çağırır (istek seli S3).
  P1 PERF — iki dosyada yeni `Timer` / `.publish(every` / `asyncAfter` / `TimelineView` yok; düzeltme görevinde döngü yok.
  V1 ÖLÇÜLEBİLİRLİK — dosyalar okunur, gövdeler bulunur, swiftc koşar; değilse ⚪ (çıkış 2).

Kök: `SK_X287_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import hashlib
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_X287_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
FIYAT = UYG / "SK" / "Terminal" / "SKFiyatGrafigi.swift"
TRAIN = UYG / "SK" / "Train" / "SKTrainGrafigi.swift"
CHART = UYG / "NewComponents" / "Crypto" / "TradingChart.swift"
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
YASALAR = ("S1", "B1", "B2", "K1", "P1", "V1")

PROBE = r"""
@main struct Probe {
    static func d(_ x: SKTrainGrafikSunum.Duzeltme?) -> String { x.map { "\(Int($0.mum)):\(Int($0.an))" } ?? "nil" }
    static func main() {
        var r: [String] = []
        let S = SKTrainGrafikSunum.self
        // Tablo: (mum açılışı, etkinleşme, aralık)
        r.append(d(S.boslukDuzeltmesi(yeniMum: 3840, etkinlesme: 3880, aralikSn: 60)))     // boşlukta: 3840+30+1
        r.append(d(S.boslukDuzeltmesi(yeniMum: 3900, etkinlesme: 3880, aralikSn: 60)))     // kesintisiz: nil
        r.append(d(S.boslukDuzeltmesi(yeniMum: 3880, etkinlesme: 3880, aralikSn: 60)))     // dilim tam etkinleşmede: nil
        r.append(d(S.boslukDuzeltmesi(yeniMum: 9000, etkinlesme: 9300, aralikSn: 900)))    // 15m: 9000+450+1
        r.append(d(S.boslukDuzeltmesi(yeniMum: 3840, etkinlesme: 3880, aralikSn: 0)))      // bozuk aralık
        r.append(d(S.boslukDuzeltmesi(yeniMum: .nan, etkinlesme: 3880, aralikSn: 60)))     // bozuk
        r.append(d(S.boslukDuzeltmesi(yeniMum: 3840, etkinlesme: 0, aralikSn: 60)))        // hiç etkinleşmedi: nil
        let dz = SKTrainGrafikSunum.Duzeltme(mum: 3840, an: 3871)
        r.append(S.duzeltmeKarsilandi(dz, yanitAcilislari: [3720, 3780, 3840]) ? "1" : "0")
        r.append(S.duzeltmeKarsilandi(dz, yanitAcilislari: [3720, 3780]) ? "1" : "0")
        r.append(S.duzeltmeKarsilandi(nil, yanitAcilislari: [3840]) ? "1" : "0")
        // B102 senaryosu (1m): 3780 dakikası görünürken; grafik 3790'da gizlendi, 3880'de geri geldi.
        typealias M = SKTrainGrafikSunum.Mum
        var yerel = [M(acilis: 3720, open: 64400, high: 64430, low: 64390, close: 64420, hacim: 5, kapanis: 3779.999),
                     M(acilis: 3780, open: 64420, high: 64440, low: 64410, close: 64425, hacim: 2, kapanis: 3839.999)]
        // Geri gelişin okuması BAYAT (önbellek 3835'te dolmuş): 3840 dakikası yok.
        let bayat = [M(acilis: 3720, open: 64400, high: 64430, low: 64390, close: 64420, hacim: 5, kapanis: 3779.999),
                     M(acilis: 3780, open: 64420, high: 64460, low: 64400, close: 64440, hacim: 9, kapanis: 3839.999)]
        yerel = S.gecmisBirlestir(yerel: yerel, yeni: bayat, n: 40)
        let etkin = 3880.0
        guard case .yeniMum(let acilan) = S.tik(son: yerel.last, fiyat: 64520.15, simdi: 3881, aralikSn: 60) else { print("tik?"); return }
        yerel.append(acilan)
        r.append("acilan:\(Int(acilan.acilis)):\(acilan.open)")
        let dz2 = S.boslukDuzeltmesi(yeniMum: acilan.acilis, etkinlesme: etkin, aralikSn: 60)
        r.append(d(dz2))
        // Bayat okuma tekrar gelse yanlış açılış kalır (kusurun kendisi): birleşim yerel mumu korur.
        let korunan = S.gecmisBirlestir(yerel: yerel, yeni: bayat, n: 40)
        r.append("bayat:\(korunan.last!.open):\(S.duzeltmeKarsilandi(dz2, yanitAcilislari: bayat.map(\.acilis)) ? 1 : 0)")
        // Düzeltme anı (3871 ≤ şimdi): önbellek ≥ 3841'de dolmuş → 3840 dakikası gerçek açılışıyla.
        let taze = bayat + [M(acilis: 3840, open: 64450.0, high: 64530, low: 64440, close: 64516, hacim: 4, kapanis: 3899.999)]
        let duzelen = S.gecmisBirlestir(yerel: yerel, yeni: taze, n: 40)
        r.append("taze:\(duzelen.last!.open):\(duzelen.count):\(S.duzeltmeKarsilandi(dz2, yanitAcilislari: taze.map(\.acilis)) ? 1 : 0)")
        // Kesintisiz akış: bir sonraki dakikanın ilk tiki düzeltme istemez.
        guard case .yeniMum(let sonraki) = S.tik(son: duzelen.last, fiyat: 64519, simdi: 3900.2, aralikSn: 60) else { print("tik2?"); return }
        r.append(d(S.boslukDuzeltmesi(yeniMum: sonraki.acilis, etkinlesme: etkin, aralikSn: 60)))
        print(r.joined(separator: "|"))
    }
}
"""

BEKLENEN = "|".join([
    "3840:3871", "nil", "nil", "9000:9451", "nil", "nil", "nil",
    "1", "0", "0",
    "acilan:3840:64520.15", "3840:3871", "bayat:64520.15:0", "taze:64450.0:3:1", "nil",
])


def yorumsuz(s: str) -> str:
    """`//` ve `/* */` yorumlarını boşlukla örter; dize içi korunur; satır yapısı korunur."""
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
    """`bas` ile başlayan bildirimin `{ … }` gövdesi (süslü sayımı)."""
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


DUZELTME_GOREVI = (
    ".task(id: duzeltme) {\n"
    "                guard let d = duzeltme else { return }\n"
    "                let bekle = d.an - Date().timeIntervalSince1970\n"
    "                if bekle > 0 { try? await Task.sleep(for: .seconds(bekle)) }\n"
    "                guard !Task.isCancelled, duzeltme == d else { return }\n"
    "                duzeltme = nil\n"
    "                if etkin { uyandirma += 1 }\n"
    "            }"
)


def kablo(yasa: dict[str, list[str]], k: str, ad: str, s: str, tik_fn: str, ilk: str, aralik: str, terminal: bool) -> None:
    y = yorumsuz(s)
    for c, ne in (("@State private var etkinlesme: Double = 0\n", "`@State etkinlesme` yok"),
                  ("@State private var duzeltme: SKTrainGrafikSunum.Duzeltme?\n", "`@State duzeltme` yok"),
                  (".onChange(of: etkin) { _, e in if e { etkinlesme = Date().timeIntervalSince1970 } }",
                   "görünür + önde olunca boşluk bitmiyor (`etkinlesme`)"),
                  ("if baglandi { etkinlesme = Date().timeIntervalSince1970 }", "soket bağlanınca boşluk bitmiyor"),
                  (DUZELTME_GOREVI, "düzeltme görevi (anına dek uyu · tek okuma · yalnız görünürken) yok")):
        if y.count(c) != 1:
            yasa[k].append(f"{ad}: {ne}")
    yk = govde(y, "private func yukle() async")
    tf = govde(y, f"private func {tik_fn}(")
    if yk is None or tf is None:
        yasa["V1"].append(f"{ad}: `yukle` / `{tik_fn}` gövdesi yok")
        return
    if not re.search(rf"if {ilk} \|\| SKTrainGrafikSunum\.duzeltmeKarsilandi\(duzeltme, yanitAcilislari: yeni\.map\(\\\.openTime\)\) \{{\n"
                     r"\s*duzeltme = nil\n\s*\}", yk):
        yasa[k].append(f"{ad}: yükleme düzeltmeyi düşürmüyor (yeni piyasa / yanıt mumu taşıyor)")
    ym = tf.find("case .yeniMum(let m):")
    if ym < 0:
        yasa["V1"].append(f"{ad}: `.yeniMum` dalı yok")
        return
    dal = tf[ym:tf.find("case .yok", ym)]
    kosul = ("if kaynak == .mum, let d = SKTrainGrafikSunum.boslukDuzeltmesi(yeniMum: m.acilis, etkinlesme: etkinlesme,"
             if terminal else
             "if let d = SKTrainGrafikSunum.boslukDuzeltmesi(yeniMum: m.acilis, etkinlesme: etkinlesme, aralikSn: aralikSn) {")
    if kosul not in dal or "duzeltme = d" not in dal or (terminal and f"aralikSn: {aralik})" not in dal):
        yasa[k].append(f"{ad}: `.yeniMum` boşluk düzeltmesini kurmuyor" + (" (yalnız `.mum`)" if terminal else ""))
    if len(re.findall(r"\bduzeltme = d\b", y)) != 1:
        yasa[k].append(f"{ad}: düzeltme `.yeniMum` dışında da kuruluyor")
    if len(re.findall(r"etkinlesme = ", y)) != 2:
        yasa[k].append(f"{ad}: `etkinlesme` yalnız etkinleşme + bağlanışta yazılmıyor")


def koruma(yasa: dict[str, list[str]], fg: str, tr: str, ch: str) -> None:
    if "lockVisibleTimeRangeOnResize" not in ch:
        yasa["K1"].append("TradingChart: X267 `lockVisibleTimeRangeOnResize` yok")
    for ad, s in (("SKFiyatGrafigi", fg), ("SKTrainGrafigi", tr)):
        y = yorumsuz(s)
        if ".onChange(of: etkin) { _, e in if e, canliTikUygulandi { canliTikUygulandi = false } }" not in y:
            yasa["K1"].append(f"{ad}: X272 açılış bayrağı satırı yok")
        m = re.search(r"\.task\(\s*id:", y)
        if not m or "IstekGeriCekilme.kos(" not in y[m.start():m.start() + 400]:
            yasa["K1"].append(f"{ad}: ilk `.task(id:)` yükleme döngüsü değil (istek seli S3)")
        for desen in (r"\bTimer\.", r"\.publish\(every", r"asyncAfter", r"TimelineView"):
            if re.search(desen, y):
                yasa["P1"].append(f"{ad}: {desen} (yeni periyodik iş)")
        g = y.find(".task(id: duzeltme)")
        if g >= 0 and re.search(r"\bwhile\b", y[g:g + len(DUZELTME_GOREVI) + 40]):
            yasa["P1"].append(f"{ad}: düzeltme görevinde döngü")


def saf(yasa: dict[str, list[str]], tr: str) -> None:
    m = re.search(r"// TRAIN-GRAFIK-SAF:BAS\n(.*?)// TRAIN-GRAFIK-SAF:SON", tr, re.S)
    if not m:
        yasa["V1"].append("SKTrainGrafigi: TRAIN-GRAFIK-SAF bloğu yok")
        return
    kesim = "import Foundation\n" + m.group(1)
    ozet = hashlib.sha256((kesim + PROBE).encode()).hexdigest()[:16]
    onbellek = Path(tempfile.gettempdir()) / f"sk-x287-{ozet}"
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    with tempfile.TemporaryDirectory(prefix="sk-x287-") as d:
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
    cikan = k.stdout.strip().split("|")
    bek = BEKLENEN.split("|")
    if cikan != bek:
        yanlis = [f"#{i}: {a!r} ≠ {b!r}" for i, (a, b) in enumerate(zip(cikan, bek)) if a != b] or [f"uzunluk {len(cikan)} ≠ {len(bek)}"]
        yasa["S1"].append("vaka: " + " · ".join(yanlis[:4]))


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in YASALAR}
    fg, tr, ch = (oku(x, yasa) for x in (FIYAT, TRAIN, CHART))
    if yasa["V1"]:
        return rapor(yasa)
    kablo(yasa, "B1", "SKFiyatGrafigi", fg, "sonMumuGuncelle", "yukluSembol != sembol", "SKFiyatGrafikSunum.aralikSn", True)
    kablo(yasa, "B2", "SKTrainGrafigi", tr, "tikUygula", "yukluAnahtar != anahtar", "aralikSn", False)
    koruma(yasa, fg, tr, ch)
    saf(yasa, tr)
    return rapor(yasa)


def rapor(yasa: dict[str, list[str]]) -> int:
    print("X287 GRAFİK BOŞLUK SONRASI MUM (B102)")
    for k in YASALAR:
        print(f"  {'✅' if not yasa[k] else ('⚪' if k == 'V1' else '🔴')} {k}" + ("" if not yasa[k] else ": " + " · ".join(yasa[k])))
    if yasa["V1"]:
        print("⚪ ÖLÇÜLEMEDİ")
        return 2
    if any(yasa[k] for k in YASALAR):
        print("🔴 KIRMIZI")
        return 1
    print(f"✅ YEŞİL · S1 swiftc {len(BEKLENEN.split('|'))} vaka (B102 senaryosu dahil) · Terminal + Train kablolaması")
    return 0


if __name__ == "__main__":
    sys.exit(main())
