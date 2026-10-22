#!/usr/bin/env python3
"""
KAYDIRMA / DOKUNMA — Time Profiler izini XCUITest damgalarıyla adımlara böler
(Blok 219, 2026-10-15).

    python3 scripts/kaydirma-trace-oku.py <iz.trace> <damga.txt> [--json]

`damga.txt` = test günlüğündeki `=== KAYDIRMA219 <dil> <adım> t=<epoch> …`
satırları. İzin başlangıcı TOC'taki `start-date`; damga − başlangıç = iz
saniyesi. Her `<ad>-bas` / `<ad>-son` çifti bir pencere:
  • süre · ana thread ms/s · en uzun blok (ardışık örnek) · penceredeki hang
⚠ Sürükleme penceresinde "en uzun blok" ardışık kaydırma işini (her kare
  küçük iş, aralar ≤ 20 ms) TEK blok sayar → saniyeler çıkar; hang değildir.
  Hükmü Hangs tablosu + sınıf verir.
`dokun-son` satırının notu (dokunuş → Selected duvar süresi) aynen taşınır.
Hangs tablosu ve örnekler `acilis-trace-oku.py`nin okuyucusuyla alınır.
Blok 263: her hang için SEMBOL dökümü — yaprak (self) ilk 8 · uygulamanın
kendi ikilisindeki (`CryptoHighway`) en yakın çerçeve ilk 8 · conformance /
metadata / a11y payı. "Hangi tip ilk kuruluşta çözülüyor" sorusu buradan
okunur (tip adı = `…View.body.getter` çerçevesi).
Hitch simülatörde yoktur → yazılmaz. Ölçülemeyen "ÖLÇÜLEMEDİ".
"""
import datetime
import importlib.util
import json
import os
import re
import subprocess
import sys
import xml.etree.ElementTree as ET

_yol = os.path.join(os.path.dirname(os.path.abspath(__file__)), "acilis-trace-oku.py")
_spec = importlib.util.spec_from_file_location("acilis", _yol)
acilis = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(acilis)

DAMGA = re.compile(r"=== KAYDIRMA219 (\w+) (\S+) t=([\d.]+)(?: · (.*?))? ===")


def iz_baslangici(trace):
    r = subprocess.run(["xcrun", "xctrace", "export", "--input", trace, "--toc"],
                       env={**os.environ, "DEVELOPER_DIR": acilis.DEVELOPER_DIR},
                       capture_output=True, text=True)
    if r.returncode != 0:
        return None
    e = ET.fromstring(r.stdout).find(".//start-date")
    return datetime.datetime.fromisoformat(e.text).timestamp() if e is not None else None


def damgalar(yol):
    out = []
    for satir in open(yol, encoding="utf-8"):
        m = DAMGA.search(satir)
        if m:
            out.append({"dil": m.group(1), "adim": m.group(2), "t": float(m.group(3)), "not": m.group(4) or ""})
    return out


UYGULAMA_IKILISI = "CryptoHighway"


def ornekler2(trace):
    """`acilis.ornekler` ile aynı satırlar + her çerçevenin ikili (binary) adı:
    (t, w, frames, binaries). Dışa aktarma bir kez."""
    p = acilis.disari_aktar(trace, "time-profile")
    if not p:
        return None
    root = ET.parse(p).getroot()
    os.unlink(p)
    coz = acilis.Cozucu(root)
    rows = []
    for row in root.iter("row"):
        th = coz(row.find("thread"))
        if not th.attrib["fmt"].startswith("Main Thread"):
            continue
        t = int(coz(row.find("sample-time")).text) / 1e9
        w = int(coz(row.find("weight")).text) / 1e6
        bt = coz(row.find("tagged-backtrace"))
        frames, bins = [], []
        if bt is not None:
            for f in bt.findall("frame"):
                f = coz(f)
                frames.append(f.attrib.get("name", "?"))
                b = coz(f.find("binary"))
                bins.append(b.attrib.get("name", "") if b is not None else "")
        rows.append((t, w, frames, bins))
    rows.sort(key=lambda r: r[0])
    return rows


# Blok 365 · K4: pay dökümü eşiği (ms). Varsayılan 250 (263 davranışı); ablation
# ölçümünde hang 250'nin altına inince pay okunabilsin diye `SK_PAY_ESIK=100`.
PAY_ESIK = int(os.environ.get("SK_PAY_ESIK", "250"))


def semboller(h, rows4, ust=8):
    """Her hang (≥ PAY_ESIK ms) için sembol dökümü: yaprak self ilk `ust` ·
    uygulama ikilisindeki en yakın çerçeve ilk `ust` · sınıf payları (ms)."""
    import collections
    out = []
    for x in h or []:
        if x["sure_ms"] < PAY_ESIK:
            continue
        a, b = x["baslangic_s"], x["baslangic_s"] + x["sure_ms"] / 1000
        yaprak, uyg, pay = collections.Counter(), collections.Counter(), collections.Counter()
        cagiran = collections.Counter()
        for t, w, f, bn in rows4:
            if not (a <= t <= b) or not f:
                continue
            yaprak[f[0]] += w
            yakin = next((q for q, k in zip(f, bn) if k == UYGULAMA_IKILISI), None)
            uyg[yakin or "(uygulama çerçevesi yok)"] += w
            leaf = f[0]
            if "swift_conformsToProtocol" in leaf:
                pay["conformance"] += w
                # Conformance taramasını KİM istedi: çalışma zamanı dışındaki ilk çerçeve
                # (SwiftUI/Combine/AG mekanizması — makeBody · DynamicPropertyCache · applyFields …)
                kim = next((q for q, k in zip(f, bn) if k not in ("libswiftCore.dylib", "libobjc.A.dylib", "libdyld.dylib", "dyld_sim", "libsystem_platform.dylib")), "?")
                cagiran[kim] += w
            elif any("DecodedMetadataBuilder" in q or "decodeMangledType" in q
                     or "swift_getGenericMetadata" in q or "swift_checkMetadataState" in q for q in f):
                pay["metadata"] += w
            elif any("AccessibilityCore" in q or "AccessibilityNode" in q for q in f):
                pay["a11y"] += w
            else:
                pay["öteki"] += w
        out.append({"bas_s": round(a, 1), "sure_ms": round(x["sure_ms"]),
                    "pay": {k: round(v) for k, v in pay.most_common()},
                    "yaprak": [(k, round(v)) for k, v in yaprak.most_common(ust)],
                    "uygulama": [(k, round(v)) for k, v in uyg.most_common(ust)],
                    "conformance_cagiran": [(k, round(v)) for k, v in cagiran.most_common(ust)]})
    return out


def sinifla(h, rows, d, t0):
    """Her hang (≥ 250 ms) için: ana thread'in pencerede KOŞTUĞU ms (örnek
    ağırlığı) · Swift tür metadata çözümü (ilk kurulum: `DecodedMetadataBuilder`)
    · erişilebilirlik metni (`AccessibilityCore` — XCUITest sorgusunun
    uygulamada yaptırdığı iş) · son damga.
    Koşan < %50 → ana thread çalışmaya hazır ama CPU almadı = Mac yükü,
    uygulamanın işi değil. ≥ %50 → uygulamanın kendi işi."""
    out = []
    for x in h or []:
        if x["sure_ms"] < PAY_ESIK:
            continue
        a, b = x["baslangic_s"], x["baslangic_s"] + x["sure_ms"] / 1000
        pen = [r for r in rows if a <= r[0] <= b]
        kos = sum(w for _, w, _ in pen)
        dem = sum(w for _, w, f in pen if any("DecodedMetadataBuilder" in q or "decodeMangledType" in q for q in f))
        ax = sum(w for _, w, f in pen if any("AccessibilityCore" in q or "AccessibilityNode" in q for q in f))
        once = [y for y in d if y["t"] - t0 <= a]
        oran = kos / x["sure_ms"]
        tur = ("YÜK (CPU yok)" if oran < 0.5 else
               "a11y (XCUITest sorgusu)" if ax > 0.4 * kos else
               "ilk kurulum (metadata)" if dem > 0.1 * kos else "uygulama")
        out.append({"bas_s": round(a, 1), "sure_ms": round(x["sure_ms"]), "kosan_ms": round(kos),
                    "kosan_yuzde": round(100 * oran), "metadata_ms": round(dem), "a11y_ms": round(ax),
                    "adim": once[-1]["adim"] if once else "?", "sinif": tur})
    return out


def olc(trace, damga_yolu):
    t0 = iz_baslangici(trace)
    d = damgalar(damga_yolu)
    sonuc = {"iz": os.path.basename(trace), "damga": len(d)}
    if t0 is None or not d:
        sonuc["hata"] = "ÖLÇÜLEMEDİ (iz başlangıcı ya da damga yok)"
        return sonuc
    h = acilis.hanglar(trace)
    rows4 = ornekler2(trace)
    sonuc["hangs_toplam"] = h if h is not None else "ÖLÇÜLEMEDİ"
    if rows4 is None:
        sonuc["hata"] = "ÖLÇÜLEMEDİ (time-profile tablosu yok)"
        return sonuc
    rows = [(t, w, f) for t, w, f, _ in rows4]
    basla = {}
    pencereler = []
    notlar = {}
    for x in d:
        s = x["t"] - t0
        if x["adim"].endswith("-bas"):
            basla[x["adim"][:-4]] = s
        elif x["adim"].endswith("-son") and x["adim"][:-4] in basla:
            ad = x["adim"][:-4]
            a = basla.pop(ad)
            pen = [r for r in rows if a <= r[0] <= s]
            sure = max(s - a, 1e-3)
            hh = [y for y in h if a <= y["baslangic_s"] <= s] if h is not None else "ÖLÇÜLEMEDİ"
            pencereler.append({
                "adim": ad, "bas_s": round(a, 2), "sure_s": round(sure, 2),
                "ms_s": round(sum(w for _, w, _ in pen) / sure, 1),
                "en_uzun_blok_ms": round(acilis.en_uzun_blok(rows, a, s)),
                "hang": hh, "not": x["not"],
            })
        elif x["not"]:
            notlar[x["adim"]] = x["not"]
    sonuc["pencereler"] = pencereler
    sonuc["siniflar"] = sinifla(h, rows, d, t0) if h is not None else "ÖLÇÜLEMEDİ"
    sonuc["semboller"] = semboller(h, rows4) if h is not None else "ÖLÇÜLEMEDİ"
    sonuc["notlar"] = notlar
    # Açılış dışı (acilis-son → son damga) toplam
    ac = next((x["t"] - t0 for x in d if x["adim"] == "acilis-son"), None)
    son = d[-1]["t"] - t0
    if ac is not None and h is not None:
        sonuc["acilis_disi_hang"] = [y for y in h if ac <= y["baslangic_s"] <= son]
        sonuc["acilis_disi_s"] = round(son - ac, 1)
    return sonuc


def yaz(s):
    print(f"\n== {s['iz']} · damga {s['damga']}")
    if "hata" in s:
        print("  ", s["hata"])
        return
    for p in s["pencereler"]:
        hang = p["hang"] if isinstance(p["hang"], str) else (
            ", ".join(f"{y['sure_ms']:.0f} ms" for y in p["hang"]) or "0")
        print(f"  {p['adim']:<28} {p['sure_s']:>6.1f} s · {p['ms_s']:>6.1f} ms/s · en uzun blok "
              f"{p['en_uzun_blok_ms']:>4} ms · hang {hang}" + (f" · {p['not']}" if p["not"] else ""))
    for k, v in s["notlar"].items():
        print(f"  not {k}: {v}")
    if "acilis_disi_hang" in s:
        hs = s["acilis_disi_hang"]
        print(f"  AÇILIŞ DIŞI {s['acilis_disi_s']} s: hang {len(hs)}"
              + (" — " + ", ".join(f"{y['baslangic_s']:.1f}s {y['sure_ms']:.0f} ms {y['tur']}" for y in hs) if hs else ""))
    if isinstance(s.get("siniflar"), list):
        print("  hang sınıfı (koşan % < 50 = Mac yükü):")
        for c in s["siniflar"]:
            print(f"    {c['bas_s']:6.1f}s {c['sure_ms']:4} ms · koşan {c['kosan_ms']:4} ms ({c['kosan_yuzde']:3}%) · "
                  f"metadata {c['metadata_ms']:4} · a11y {c['a11y_ms']:4} · {c['sinif']:<24} · {c['adim']}")
    if isinstance(s.get("semboller"), list):
        for c in s["semboller"]:
            pay = " · ".join(f"{k} {v}" for k, v in c["pay"].items())
            print(f"  hang {c['bas_s']}s {c['sure_ms']} ms · pay (ms): {pay}")
            print("    yaprak (self):")
            for k, v in c["yaprak"]:
                print(f"      {v:5} ms  {k[:110]}")
            print("    uygulama çerçevesi (yaprağa en yakın CryptoHighway):")
            for k, v in c["uygulama"]:
                print(f"      {v:5} ms  {k[:110]}")
            if c.get("conformance_cagiran"):
                print("    conformance çağıranı (çalışma zamanı dışındaki ilk çerçeve):")
                for k, v in c["conformance_cagiran"]:
                    print(f"      {v:5} ms  {k[:110]}")
    ht = s["hangs_toplam"]
    if isinstance(ht, list):
        print("  izin tamamı hang:", ", ".join(f"{y['baslangic_s']:.1f}s {y['sure_ms']:.0f} ms" for y in ht) or "0")


def main(argv):
    js = "--json" in argv
    a = [x for x in argv if x != "--json"]
    if len(a) != 2:
        print(__doc__)
        return 2
    s = olc(a[0], a[1])
    print(json.dumps(s, ensure_ascii=False, indent=1)) if js else yaz(s)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
