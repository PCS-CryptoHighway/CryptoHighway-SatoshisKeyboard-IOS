#!/usr/bin/env python3
"""
AÇILIŞ TAKILMASI — Time Profiler izini okur (sk-acilis-perf, 2026-10-03).

    python3 scripts/acilis-trace-oku.py <a.trace> [<b.trace> ...] [--json]

Her iz için:
  • Hangs tablosu (≥ 250 ms microhang dahil): başlangıç · süre · tür.
  • TAKILMA TURU penceresi: splash biter bitmez ilk ağacın kurulduğu tur.
    Çapa simge istemez (Release'te uygulama çerçeveleri silik): ana thread'in
    ≥ 1 s boş kaldığı plato (splash) bulunur, platodan sonraki ilk dolu
    50 ms kovası pencerenin başıdır; pencere +1,5 s.
      - pencere ana thread ms (RUNNING, 1 ms örnekleme)
      - EN UZUN BLOK: ardışık örnekler (boşluk ≤ 2 ms) — hang eşiğiyle
        aynı cinsten, Hangs instrument'ı susunca da okunur
      - swift_conformsToProtocol self ms · WKWebView.init inclusive ms ·
        Normalize.computeUsableSize inclusive ms
  • KARARLI pencere (10–45 s): ana thread ms/s, hang sayısı.

`xctrace export` XML'ini okur (Instruments 27). Ölçülemeyeni "ÖLÇÜLEMEDİ"
yazar: plato yoksa pencere yok, tablo yoksa hang sayısı yok.
"""
import collections
import json
import os
import subprocess
import sys
import tempfile
import xml.etree.ElementTree as ET

DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")
PENCERE_S = 1.5
KOVA_S = 0.05
KARARLI = (10.0, 45.0)
PLATO_MIN_S = 1.0
PLATO_BASLANGIC_S = 2.5


def disari_aktar(trace, schema):
    out = tempfile.NamedTemporaryFile(suffix=f"-{schema}.xml", delete=False)
    out.close()
    xp = f'/trace-toc/run[@number="1"]/data/table[@schema="{schema}"]'
    r = subprocess.run(
        ["xcrun", "xctrace", "export", "--input", trace, "--xpath", xp, "--output", out.name],
        env={**os.environ, "DEVELOPER_DIR": DEVELOPER_DIR}, capture_output=True, text=True)
    if r.returncode != 0:
        os.unlink(out.name)
        return None
    return out.name


class Cozucu:
    def __init__(self, root):
        self.ids = {}
        for e in root.iter():
            if "id" in e.attrib:
                self.ids[e.attrib["id"]] = e

    def __call__(self, e):
        if e is not None and "ref" in e.attrib:
            return self.ids[e.attrib["ref"]]
        return e


def hanglar(trace):
    p = disari_aktar(trace, "potential-hangs")
    if not p:
        return None
    root = ET.parse(p).getroot()
    os.unlink(p)
    coz = Cozucu(root)
    satirlar = []
    for row in root.iter("row"):
        d = {c.tag: (coz(c).attrib.get("fmt") or coz(c).text) for c in row}
        st = coz(row.find("start-time"))
        satirlar.append({"baslangic_s": int(st.text) / 1e9, "sure_ms": float(d["duration"].split()[0]),
                         "tur": d["hang-type"]})
    return satirlar


def ornekler(trace):
    p = disari_aktar(trace, "time-profile")
    if not p:
        return None
    root = ET.parse(p).getroot()
    os.unlink(p)
    coz = Cozucu(root)
    rows = []
    for row in root.iter("row"):
        th = coz(row.find("thread"))
        if not th.attrib["fmt"].startswith("Main Thread"):
            continue
        t = int(coz(row.find("sample-time")).text) / 1e9
        w = int(coz(row.find("weight")).text) / 1e6
        bt = coz(row.find("tagged-backtrace"))
        frames = [coz(f).attrib.get("name", "?") for f in bt.findall("frame")] if bt is not None else []
        rows.append((t, w, frames))
    rows.sort(key=lambda r: r[0])
    return rows


def kovalar(rows):
    k = collections.Counter()
    for t, w, _ in rows:
        k[int(t / KOVA_S)] += w
    return k


def pencere_bul(rows):
    """Splash platosundan sonraki ilk dolu kova → pencere başı."""
    k = kovalar(rows)
    if not k:
        return None
    son = max(k)
    bos_sayac = 0
    plato_bitti = False
    for i in range(int(PLATO_BASLANGIC_S / KOVA_S), son + 1):
        ms = k.get(i, 0)
        if ms < 10:
            bos_sayac += 1
            if bos_sayac * KOVA_S >= PLATO_MIN_S:
                plato_bitti = True
        else:
            if plato_bitti and ms >= 30:
                return i * KOVA_S
            bos_sayac = 0
    return None


def en_uzun_blok(rows, t0, t1):
    en = 0.0
    bas = None
    onceki = None
    for t, w, _ in rows:
        if t < t0 or t > t1:
            continue
        # Örnekleyici sim'de ara verir (çekirdek baskısı); 20 ms'ye kadar
        # boşluk aynı blok sayılır. Yine de Hangs tablosu asıl ölçüdür.
        if onceki is None or t - onceki > 0.020 + w / 1000:
            bas = t
        onceki = t
        en = max(en, t - bas + w / 1000)
    return en * 1000


def olc(trace):
    sonuc = {"iz": os.path.basename(trace)}
    h = hanglar(trace)
    sonuc["hangs"] = h if h is not None else "ÖLÇÜLEMEDİ"
    rows = ornekler(trace)
    if rows is None:
        sonuc["pencere"] = "ÖLÇÜLEMEDİ"
        return sonuc
    t0 = pencere_bul(rows)
    if t0 is None:
        sonuc["pencere"] = "ÖLÇÜLEMEDİ (splash platosu bulunamadı)"
    else:
        t1 = t0 + PENCERE_S
        pen = [r for r in rows if t0 <= r[0] <= t1]
        toplam = sum(w for _, w, _ in pen)
        conf = sum(w for _, w, f in pen if f and "swift_conformsToProtocol" in f[0])
        web = sum(w for _, w, f in pen if any("WKWebView.init" in x for x in f))
        norm = sum(w for _, w, f in pen if any("computeUsableSize" in x for x in f))
        sonuc["pencere"] = {
            "baslangic_s": round(t0, 3), "bitis_s": round(t1, 3),
            "ana_thread_ms": round(toplam), "en_uzun_blok_ms": round(en_uzun_blok(rows, t0, t1)),
            "conformance_self_ms": round(conf), "wkwebview_init_ms": round(web),
            "normalize_ms": round(norm),
            "hang_turda": [x for x in (h or []) if t0 - 0.3 <= x["baslangic_s"] <= t1] if h is not None else "ÖLÇÜLEMEDİ",
        }
    k0, k1 = KARARLI
    kar = [r for r in rows if k0 <= r[0] <= k1]
    sonuc["kararli"] = {
        "ms_s": round(sum(w for _, w, _ in kar) / (k1 - k0), 1),
        "hang": (len([x for x in h if k0 <= x["baslangic_s"] <= k1]) if h is not None else "ÖLÇÜLEMEDİ"),
    }
    return sonuc


def yaz(s):
    print(f"\n== {s['iz']}")
    h = s["hangs"]
    if isinstance(h, list):
        print("  hangs:", ", ".join(f"{x['baslangic_s']:.2f}s {x['sure_ms']:.0f} ms {x['tur']}" for x in h) or "0")
    else:
        print("  hangs:", h)
    p = s["pencere"]
    if isinstance(p, dict):
        print(f"  takılma turu {p['baslangic_s']:.2f}–{p['bitis_s']:.2f} s: ana thread {p['ana_thread_ms']} ms · "
              f"en uzun blok {p['en_uzun_blok_ms']} ms · conformance {p['conformance_self_ms']} ms · "
              f"WKWebView.init {p['wkwebview_init_ms']} ms · Normalize {p['normalize_ms']} ms · "
              f"turda hang {len(p['hang_turda']) if isinstance(p['hang_turda'], list) else p['hang_turda']}")
    else:
        print("  takılma turu:", p)
    k = s["kararli"]
    print(f"  kararlı 10–45 s: {k['ms_s']} ms/s · hang {k['hang']}")


def main(argv):
    js = "--json" in argv
    izler = [a for a in argv if a != "--json"]
    if not izler:
        print(__doc__)
        return 2
    hepsi = [olc(i) for i in izler]
    if js:
        print(json.dumps(hepsi, ensure_ascii=False, indent=1))
    else:
        for s in hepsi:
            yaz(s)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
