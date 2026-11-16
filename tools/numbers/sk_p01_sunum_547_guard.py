#!/usr/bin/env python3
"""P01 GÖRSEL ÇEKİRDEK NÖBETİ — iOS Brif 547 (R3 I5 · R3-PLAN 1.1/1.4/1.5/1.6; orkestra 938ef051)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 P01'in 10 tur izi, bilet çubuğu, tuş metin hâlleri ve geçen süresi saf sunum katmanında
 (`SKP01Parcalari.swift` › `SKP01Sunum`, P01-SAF:BAS…SON, yalnız Foundation) karar verir. Bu nöbet o
 kararları DAVRANIŞLA kanıtlar: blok swiftc'de probe ile derlenir, pilot P01-T024 kuralından ELLE yazılmış
 beklenen tabloyla birebir karşılaştırılır (emsal `sk_p05_sunum_546_guard` · `sk_defter_sunum_534_guard`).

═══ YASALAR ═══════════════════════════════════════════════════════════════
  D  DAVRANIŞ (swiftc) — tur izi (net > 0 kazanç, ≤ 0 kayıp — pilot `r.pnl>0?'w':'l'` · açık tur ilk boş yere ·
     `n`i aşan kapanış yok) · iz görünümü (kazanç veri dolu · kayıp zarar dolu · açık veri çerçeve + %30 ·
     boş çizgi; açık daire nabız dibi 0,25 — pilot `@keyframes nabiz{50%{opacity:.25}}`) · bilet (SL payı,
     giriş, fiyat kırpılır, SL < giriş < TP değilse yok) · tuş (açık tur önce · sefer bitti · hedef dolu ·
     CONNECTING · OFFLINE · 429 başlatır · kalıcı hata kapalı · sıra bitenTur + 1 · yalnız başlat basılır) ·
     geçen süre aşağı yuvarlanır, negatif 0.
  K  KABLO — `SKKalipTpSlTur` P01 kipi saf tabloyu çağırır (iz yalnız KAPANDI netlerinden · bilet üç kaynaktan ·
     tuş · büyük canlı fiyat OFFLINE soluk «—» · bekleyen karakter satırı); P05 kartı `SKP01` adını taşımaz;
     ekranın tek nabız SÜRÜCÜSÜ oynatıcının LIVE rozetidir: P01 parçaları sürücü kurmaz (`AmbientBreath(` ·
     `AmbientNabiz(` · `TimelineView(.animation)` · `repeatForever` · `.periodic(` · `EffectsSettings` ·
     `train.p01.iz.nabiz` yok); açık daire rozetin EŞİDİR (547-b): tek `AmbientNabizEsi(period:
     SKCanliRozeti.trainNabizPeriyodu, … dip: SKP01Sunum.nabizEnAz)`, yalnız `.acik` dalında; Train periyodu 1,4; tuş basılabilirliği saf tablodan; geçen süre `SKM3Bicim.gecen` (defter SÜRE ile tek).
  S  SÖZLÜK — dosyaların kullandığı her `sk.train.p01.*` anahtarı EN ve TR'de var, TR ≠ EN.
  R  SUNUCU — `tp-sl-tur.ts` P01 sonucu `entry` · `tp` · `sl` + ortak `cikis` · pozisyon `girisMs`; `train.schema.ts`
     `girisMs` · `hedefTur` · `bitenTur`; `kalip.arayuz.ts` `bitenTur` yalnız KAPANDI'da artar.
  V1 VAKUM — kaynaklar okunur, blok bulunur, swiftc koşar, Server kökü çözülür; yoksa ÖLÇÜLEMEDİ (2).
Server kökü `tools/ortak/sunucu_kok` (tek kapı). Koşum: python3 tools/numbers/sk_p01_sunum_547_guard.py
Mutasyon: `sk_p01_sunum_547_mutasyon.py` (nöbet değildir).
"""
from __future__ import annotations

import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

KOK = Path(os.environ.get("SK_TRAIN_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
PARCA = UYG / "SK/Train/SKP01Parcalari.swift"
TPSL = UYG / "SK/Train/Kalip/SKKalipTpSlTur.swift"
ROZET = UYG / "SK/Bilesen/SKCanliRozeti.swift"
PROBE = Path(__file__).resolve().parent / "sk_p01_sunum_547_probe.swift"
STRINGS = {d: UYG / f"Localization/{d}.lproj/Localizable.strings" for d in ("en", "tr")}
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
YASALAR = ("D", "K", "S", "R", "V1")

GIRDI = {
    "turIzi": [[10, [120, -80, 0], True], [10, [], False], [10, [1] * 10, True], [3, [5, 6, 7, 8], False],
               [0, [], True], [5, [-1], True]],
    "izGorunumu": ["bos", "kazanc", "kayip", "acik"],
    "bilet": [[100.0, 102.0, 99.0, 101.2], [100.0, 101.0, 98.0, 101.0], [100.0, 102.0, 99.0, 50.0],
              [100.0, 102.0, 99.0, None], [100.0, 99.0, 101.0, 100.0], [None, 102.0, 99.0, 100.0],
              [100.0, 102.0, 99.0, 200.0], [100.0, 100.0, 99.0, 100.0]],
    "tus": [
        dict(acik=True, biten=0, hedef=10, tur=False, girisMs=None, oniz="canli"),
        dict(acik=True, biten=3, hedef=10, tur=True, girisMs=1730000000000.0, oniz="bekleniyor"),
        dict(acik=False, biten=10, hedef=10, tur=False, girisMs=None, oniz="canli"),
        dict(acik=True, biten=10, hedef=10, tur=False, girisMs=None, oniz="canli"),
        dict(acik=True, biten=2, hedef=10, tur=False, girisMs=None, oniz="bekleniyor"),
        dict(acik=True, biten=2, hedef=10, tur=False, girisMs=None, oniz="fiyatYok"),
        dict(acik=True, biten=2, hedef=10, tur=False, girisMs=None, oniz="ulasilamadi"),
        dict(acik=True, biten=2, hedef=10, tur=False, girisMs=None, oniz="sinirli"),
        dict(acik=True, biten=0, hedef=10, tur=False, girisMs=None, oniz="kalici"),
        dict(acik=False, biten=9, hedef=10, tur=True, girisMs=None, oniz="ulasilamadi"),
        dict(acik=True, biten=50, hedef=None, tur=False, girisMs=None, oniz="canli"),
    ],
    "gecen": [[1000.0, 13900.0], [1000.0, 1000.0], [5000.0, 1000.0], [0.0, 3723999.0], [0.0, 59999.0]],
}

K, L, A, O = "kazanc", "kayip", "acik", "bos"
BEKLENEN = {
    "turIzi": [[K, L, L, A] + [O] * 6, [O] * 10, [K] * 10, [K, K, K], [], [L, A, O, O, O]],
    "izGorunumu": [[None, 0, "cizgi"], ["veri", 1, "veri"], ["zarar", 1, "zarar"], ["veri", 0.3, "veri"]],
    "sabit": [0.3, 0.25],
    "bilet": [[0.3333, 0.3333, 0.7333], [0.6667, 0.6667, 1], [0.3333, 0.3333, 0], [0.3333, 0.3333, None],
              None, None, [0.3333, 0.3333, 1], None],
    "tus": [["baslat", 1, True], ["acik", 4, 1730000000000, False], ["seferBitti", False], ["seferBitti", False],
            ["baglaniyor", False], ["cevrimdisi", False], ["cevrimdisi", False], ["baslat", 3, True],
            ["kapali", 1, False], ["acik", 10, None, False], ["baslat", 51, True]],
    "gecen": [12, 0, 0, 3723, 59],
}


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"{p.name} okunamadı: {e}")
        return ""


def yorumsuz(t: str) -> str:
    return "\n".join(re.sub(r"(^|\s)//.*$", "", s) for s in t.splitlines())


def govde(t: str, imza: str) -> str:
    """`imza`dan başlayan ilk süslü bloğun gövdesi (dengeli)."""
    i = t.find(imza)
    if i < 0:
        return ""
    j = t.find("{", i)
    d = 0
    for k in range(j, len(t)):
        d += {"{": 1, "}": -1}.get(t[k], 0)
        if d == 0:
            return t[j:k + 1]
    return ""


def davranis(yasa: dict[str, list[str]], parca: str) -> int:
    m = re.search(r"// P01-SAF:BAS\n(.*?)// P01-SAF:SON", parca, re.S)
    if not m:
        yasa["V1"].append("SKP01Parcalari: P01-SAF:BAS…SON bloğu yok")
        return 0
    blok = m.group(1)
    if re.search(r"\b(Color|View|SwiftUI|CGFloat|some View)\b", yorumsuz(blok)):
        yasa["K"].append("saf blok Foundation dışı tür taşıyor (Color/View/CGFloat)")
    with tempfile.TemporaryDirectory() as d:
        (Path(d) / "saf.swift").write_text("import Foundation\n" + blok, encoding="utf-8")
        (Path(d) / "girdi.json").write_text(json.dumps(GIRDI), encoding="utf-8")
        cikti = Path(d) / "p"
        try:
            r = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(Path(d) / "saf.swift"), str(PROBE), "-o", str(cikti)],
                               capture_output=True, text=True, env={**os.environ, "DEVELOPER_DIR": DEVELOPER_DIR}, timeout=600)
        except (OSError, subprocess.TimeoutExpired) as e:
            yasa["V1"].append(f"swiftc koşmadı: {e}")
            return 0
        if r.returncode != 0:
            yasa["D"].append("probe derlenmedi:\n" + r.stderr[-1500:])
            return 0
        k = subprocess.run([str(cikti), str(Path(d) / "girdi.json")], capture_output=True, text=True, timeout=60)
        if k.returncode != 0:
            yasa["D"].append("probe çöktü: " + k.stderr[-800:])
            return 0
        gercek = json.loads(k.stdout)
    for i, iz in enumerate(gercek.get("turIzi") or []):
        if iz.count("acik") > 1:
            yasa["D"].append(f"turIzi[{i}]: {iz.count('acik')} açık daire (açık tur tek: en çok 1)")
    vaka = 0
    for ad, bek in BEKLENEN.items():
        g = gercek.get(ad)
        if not isinstance(g, list) or len(g) != len(bek):
            yasa["D"].append(f"{ad}: {len(bek)} vaka beklendi, {g!r}")
            continue
        for i, (b, x) in enumerate(zip(bek, g)):
            vaka += 1
            if json.dumps(b, sort_keys=True) != json.dumps(x, sort_keys=True) and b != x:
                yasa["D"].append(f"{ad}[{i}]: beklenen {b!r} · gerçek {x!r}")
    return vaka


def kablo(yasa: dict[str, list[str]], tpsl: str, parca: str) -> None:
    t = yorumsuz(tpsl)
    zorunlu = {
        "iz kartta": "SKP01TurIzi(izler: p01Izi)",
        "iz yalnız KAPANDI turlardan": ".filter { $0.kalip == .tpSlTur && $0.durum == .kapandi }",
        "iz sıra düzeninde, sunucunun neti": ".sorted { $0.sira < $1.sira }\n            .compactMap(\\.netP1x)",
        "iz uzunluğu sunucunun hedefTur'u": "guard let n = baglam.sefer.hedefTur else { return [] }",
        "iz saf tablodan": "return SKP01Sunum.turIzi(n: n, kapananNetler: netler, acikVar: surenTur != nil)",
        "bilet açık turda sunucunun fiyatları": "return SKP01Sunum.bilet(giris: g?.giris, tp: g?.tp, sl: g?.sl, fiyat: g?.canli?.fiyat)",
        "bilet tur öncesi önizlemeden, işaretsiz": "                                    fiyat: nil)",
        "bilet kapanan turda sonuçtan + çıkış": 'return SKP01Sunum.bilet(giris: s["entry"]?.sayi, tp: s["tp"]?.sayi, sl: s["sl"]?.sayi, fiyat: s["cikis"]?.sayi)',
        "tuş saf tablodan": "return SKP01Sunum.tus(seferAcik: baglam.sefer.durum == .acik, bitenTur: baglam.sefer.bitenTur,",
        "geçen süre sunucunun girisMs'inden": "girisMs: t.flatMap { SKTrainTpSlGorunurDurumu($0.gorunurDurum)?.girisMs },",
        "tuş kartta": "SKP01Tusu(tus: p01Tus, mesgul: mesgul) {",
        "önizleme fiyatsız = OFFLINE": "if let o = onizleme { return o.canli == nil || o.atr == nil ? .fiyatYok : .canli }",
        "önizleme yok = CONNECTING": "case nil: return .bekleniyor",
        "429 ayrı": "case .sinirli?: return .sinirli",
        "büyük fiyat OFFLINE soluk": ".foregroundStyle(f == nil ? Color.rdlSoluk : Color.rdlMetin)",
        "büyük fiyat «—»": 'Text(verbatim: f.map { SKSanalDolar.fiyat($0, dil: AppLocale.paraDili) } ?? "—")',
        "büyük fiyat yalnız P01": "if case .p01? = kip {\n                p01CanliFiyat",
        "bekleyen karakter satırı (KARAR 141 tek bileşen)": 'SKKarakterSatiri(metin: AppLocale.t("sk.train.p01.karakter.bekliyor",',
        "karakter yalnız cümle yokken": '(baglam.sefer.karne ?? baglam.sefer.araKarne)?["cumle"]?.dizi.isEmpty ?? true,',
    }
    for ad, c in zorunlu.items():
        if t.count(c) != 1:
            yasa["K"].append(f"SKKalipTpSlTur {ad}: çapa {t.count(c)} (1 olmalı) — {c[:70]}")
    if t.count("if let b = p01Bileti { SKP01BiletCubugu(bilet: b) }") != 2:
        yasa["K"].append("SKKalipTpSlTur bilet çubuğu açık turda + tur öncesinde değil")
    fy = govde(t, "private var p01CanliFiyat:")
    if ".rdlYazi(.buyukDeger)" not in fy:
        yasa["K"].append("büyük canlı fiyat `.buyukDeger` rolünde değil (1.4, pilot .big.ekran)")
    p01 = govde(t, "private func p01Karti(")
    if "sk.m3.piyasa.bilet.longAc" in p01 or "SKAksiyonTusu(" in p01.replace("katTusu", ""):
        yasa["K"].append("P01 kartı ikinci bir aksiyon tuşu taşıyor (tuş tek: SKP01Tusu)")
    p05 = govde(t, "private var p05Karti:")
    if not p05:
        yasa["V1"].append("p05Karti gövdesi bulunamadı")
    elif "SKP01" in p05:
        yasa["K"].append("P05 kartı SKP01 parçası çağırıyor (546 sınırı)")
    p = yorumsuz(parca)
    for ad, c in {
        "açık daire rozetin eşi (ortak periyot, pilot dibi)": "if iz == .acik {\n                    AmbientNabizEsi(surucu: \"train.oynatici.nabiz\", period: SKCanliRozeti.trainNabizPeriyodu, renk: .rdlVeri,\n                                    dolgu: SKP01Sunum.acikDolgu, cizgi: 1, dip: SKP01Sunum.nabizEnAz)\n                        .frame(width: normalize(Self.cap), height: normalize(Self.cap))\n                } else {\n                    daire(iz)\n                }",
        "iz 14 pt": "static let cap: CGFloat = 14",
        "SL payı zarar %35": ".fill(SKTrainRolSunum.renk(.sl).opacity(0.35))",
        "TP payı amber %35": ".fill(SKTrainRolSunum.renk(.tp).opacity(0.35))",
        "giriş işareti veri 2 pt": "isaret(w * bilet.giris, genislik: 2, renk: SKTrainRolSunum.renk(.giris), h: h)",
        "fiyat işareti metin 3 pt": "isaret(w * f, genislik: 3, renk: .rdlMetin, h: h)",
        "geçen süre saniyelik (tek kadans yardımcısı)": "SKSayacTakvimi(CountdownSchedule(deadline: nil, saniyelik: true))",
        "geçen süre saf tablodan": "let saniye = TimeInterval(SKP01Sunum.gecenSaniye(girisMs: girisMs, simdiMs: an.date.timeIntervalSince1970 * 1000))",
        "geçen süre tek biçimleyici (aşağı)": "SKM3Bicim.gecen(saniye)",
        "tuş yalnız başlatta basılır": "acik: tus.basilir && !mesgul",
    }.items():
        if p.count(c) != 1:
            yasa["K"].append(f"SKP01Parcalari {ad}: çapa {p.count(c)} (1 olmalı) — {c[:70]}")
    # EKRANIN TEK NABZI (543-T8 dersi · 547 iniş D1: oynatıcı başlığı LIVE rozeti `train.oynatici.nabiz` zaten bir
    # AmbientBreath; P01 ikincisini kuramaz). Ürün yolunda P01 izi bir kez kurulur, önizleme kartın YERİNE geçer.
    if t.count("SKP01TurIzi(") != 1:
        yasa["K"].append(f"SKKalipTpSlTur SKP01TurIzi {t.count('SKP01TurIzi(')} kez kuruluyor (tek iz: 1)")
    if t.count("if SKP01Onizleme.acik { SKP01Onizleme() } else { p01Karti(izgara) }") != 1 or t.count("SKP01Onizleme()") != 1:
        yasa["K"].append("P01 fikstür önizlemesi kartın yerine geçmiyor (ekranda iki P01 izi)")
    diger = [f.name for f in UYG.rglob("*.swift") if '"train.p01.iz.nabiz"' in yorumsuz(f.read_text(encoding="utf-8", errors="ignore"))]
    if diger:
        yasa["K"].append(f"P01 iz nabız anahtarı geri geldi (ekranın tek nabzı LIVE rozeti): {diger}")
    for yasak in ("AmbientBreath(", "AmbientNabiz(", "repeatForever", "TimelineView(.animation", ".periodic(", "EffectsSettings"):
        if yasak in p:
            yasa["K"].append(f"SKP01Parcalari {yasak} taşıyor (ekranın tek nabız sürücüsü LIVE rozeti; açık daire yalnız eş)")
    if p.count("AmbientNabizEsi(") != 1:
        yasa["K"].append(f"SKP01Parcalari nabız eşi {p.count('AmbientNabizEsi(')} kez (tam 1: açık daire)")
    roz = yorumsuz(ROZET.read_text(encoding="utf-8")) if ROZET.is_file() else ""
    if "static let trainNabizPeriyodu: Double = 1.4" not in roz:
        yasa["K"].append("Train nabız periyodu pilotun 1,4 s'si değil (`SKCanliRozeti.trainNabizPeriyodu`)")


def sozluk(yasa: dict[str, list[str]], *kaynaklar: str) -> int:
    anahtarlar = set()
    for k in kaynaklar:
        anahtarlar |= set(re.findall(r'"(sk\.train\.p01\.[A-Za-z.]+)"', k))
    tablo = {}
    for d, p in STRINGS.items():
        t = oku(p, yasa)
        tablo[d] = dict(re.findall(r'^"([^"]+)"\s*=\s*"((?:[^"\\]|\\.)*)";', t, re.M))
    for a in sorted(anahtarlar):
        en, tr = tablo["en"].get(a), tablo["tr"].get(a)
        if en is None or tr is None:
            yasa["S"].append(f"{a}: EN {'var' if en is not None else 'YOK'} · TR {'var' if tr is not None else 'YOK'}")
        elif en == tr and not re.fullmatch(r"[%@\s·:$0-9A-Z/]*", en):
            yasa["S"].append(f"{a}: TR = EN ({en!r})")
    return len(anahtarlar)


def sunucu(yasa: dict[str, list[str]]) -> None:
    try:
        kok = Path(ortak_kok())
    except Exception as e:  # noqa: BLE001
        yasa["V1"].append(f"Server kökü çözülmedi: {e}")
        return
    tp = oku(kok / "src/features/sk-train/kalip/tp-sl-tur.ts", yasa)
    ts = oku(kok / "src/features/sk-train/train.schema.ts", yasa)
    ka = oku(kok / "src/features/sk-train/kalip.arayuz.ts", yasa)
    if "...ortak, ders: 'P01', res: c.neden, entry: d.giris, atr: d.atr, a: pl.a, b: pl.b, tp: d.tp, sl: d.sl," not in tp:
        yasa["R"].append("tp-sl-tur.ts P01 sonucu entry/tp/sl taşımıyor")
    if not re.search(r"const ortak = \{ cikis: c\.fiyat,", tp):
        yasa["R"].append("tp-sl-tur.ts kapanış sonucu `cikis` taşımıyor")
    if "faz: 'pozisyon', ders: 'P01'" not in tp or "girisMs: canli.zamanMs, giris: canli.fiyat" not in tp:
        yasa["R"].append("tp-sl-tur.ts P01 pozisyonu girisMs'i canlı fiyatın anından yazmıyor")
    for a in (r"girisMs:\s*ms\.nullable\(\)", r"hedefTur:\s*z\.number\(\)\.int\(\)\.nullable\(\)", r"bitenTur:\s*z\.number\(\)\.int\(\)"):
        if not re.search(a, ts):
            yasa["R"].append(f"train.schema.ts `{a}` yok")
    if not re.search(r"if \(adim\.durum === 'KAPANDI'\) \{\s*tur\.netP1x = adim\.netP1x!\s*sefer\.bakiyeP1x \+= adim\.netP1x!\s*sefer\.bitenTur \+= 1", ka):
        yasa["R"].append("kalip.arayuz.ts bitenTur yalnız KAPANDI'da artmıyor (iz VOID'i sayar mı?)")
    model = oku(UYG / "SK/Train/SKTrainModelleri.swift", yasa)
    if 'girisMs = h["girisMs"]?.sayi' not in model:
        yasa["R"].append("SKTrainModelleri girisMs Server alan adıyla okunmuyor")


def main() -> int:
    yasa: dict[str, list[str]] = {y: [] for y in YASALAR}
    parca, tpsl = oku(PARCA, yasa), oku(TPSL, yasa)
    vaka = davranis(yasa, parca) if parca else 0
    kablo(yasa, tpsl, parca)
    n = sozluk(yasa, parca, tpsl)
    sunucu(yasa)
    if yasa["V1"]:
        print("⚪ sk_p01_sunum_547: ÖLÇÜLEMEDİ")
        for s in yasa["V1"]:
            print("   V1 · " + s)
        return 2
    kirmizi = [(y, s) for y in YASALAR for s in yasa[y]]
    if kirmizi:
        print(f"🔴 sk_p01_sunum_547: {len(kirmizi)} ihlal")
        for y, s in kirmizi:
            print(f"   {y} · {s}")
        return 1
    print(f"✅ sk_p01_sunum_547: D swiftc {vaka} vaka · K kablo · S {n} anahtar EN+TR · R Server P01 sonucu + girisMs + bitenTur")
    return 0


if __name__ == "__main__":
    sys.exit(main())
