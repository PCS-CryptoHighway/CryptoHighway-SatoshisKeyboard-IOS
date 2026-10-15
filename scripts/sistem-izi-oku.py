#!/usr/bin/env python3
"""
SİSTEM İZİ — ana thread'in dokunuş penceresinde NEYİ BEKLEDİĞİ (Blok 301, 2026-10-16).

    python3 scripts/sistem-izi-oku.py <iz.trace> <damga.txt> [--json] [--pencere dunya-pro,pro-activity]

263'ün Time Profiler izi yalnız KOŞAN thread'i örnekler; Pro'da hang'in ~%45'i
örneksizdi ("bekliyor" ama ne beklediği ölçülemedi). Bu okuyucu `kaydirma-olc.sh`
`SK_IZ_MODU=sistem` kipinin izini (Thread Activity + System Call Trace +
Virtual Memory Trace + Time Profiler + Hangs, `--attach`) okur:

  • `thread-state`  — ana thread'in pencerede durum başına ms: Running ·
    Runnable (CPU bekliyor = Mac yükü) · Preempted · Blocked (bir şeyi bekliyor)
    · Interrupted; Blocked aralıkları ≥ 1 ms ayrıca listelenir, uyandıranla
    (`made-runnable-by`: hangi süreç/thread).
  • `syscall`       — ana thread'in bekleyen sistem çağrıları: çağrı + çağıran
    çerçeve (çekirdek/dispatch dışı ilk) + uygulama çerçevesi + framework;
    `waittime` toplamı ve sayı. "Kilit mi, XPC mi, dosya mı, dispatch_sync mi"
    buradan okunur (`__ulock_wait`/`psynch_mutexwait` = kilit · `mach_msg2_trap`
    = XPC/port · `read`/`pread`/`open` = dosya · `workq_kernreturn` = iş kuyruğu).
  • `virtual-memory` — ana thread'in sayfa hataları (dosya destekli sayfa
    getirme = ikili/metadata okuması) ms + sayı + en yakın çerçeve.
  • `potential-hangs` — aynı izdeki Hangs tablosu (263 okuyucusuyla aynı).

Pencere = damga `<ad>-dokun-bas` … `<ad>-dokun-son` (263 testinin dokunuş
penceresi, 2,5 s); izin kapsamadığı pencere "ÖLÇÜLEMEDİ (iz penceresi dışında)".
Sahte sayı yok; tablo yoksa "ÖLÇÜLEMEDİ (tablo yok)".
"""
import collections
import importlib.util
import json
import os
import sys
import xml.etree.ElementTree as ET

_yol = os.path.join(os.path.dirname(os.path.abspath(__file__)), "kaydirma-trace-oku.py")
_spec = importlib.util.spec_from_file_location("kaydirma", _yol)
kaydirma = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(kaydirma)
acilis = kaydirma.acilis

UYGULAMA = "CryptoHighway"
CEKIRDEK = ("libsystem_kernel.dylib", "libsystem_pthread.dylib", "libdispatch.dylib",
            "libsystem_platform.dylib", "libsystem_c.dylib", "libsystem_malloc.dylib")
PENCERE_VARSAYILAN = ["dunya-pro", "pro-activity", "pro-itemterminal", "pro-liveevents",
                      "dunya-train", "dunya-keyboard", "dunya-signal", "dunya-fun", "fun-events"]


def tablo(trace, schema):
    p = acilis.disari_aktar(trace, schema)
    if not p:
        return None
    root = ET.parse(p).getroot()
    os.unlink(p)
    return root, acilis.Cozucu(root)


def ana_thread_mi(th):
    f = th.attrib.get("fmt", "")
    return f.startswith("Main Thread") and f"({UYGULAMA}, pid:" in f


def cerceveler(coz, bt):
    if bt is None or bt.tag == "sentinel":
        return []
    out = []
    for f in bt.findall("frame"):
        f = coz(f)
        b = f.find("binary")
        b = coz(b) if b is not None else None
        out.append((f.attrib.get("name", "?"), b.attrib.get("name", "?") if b is not None else "?"))
    return out


def cagiran(fr):
    """Çekirdek/dispatch dışındaki ilk çerçeve · ilk uygulama çerçevesi · ilk
    framework çerçevesi (SwiftUI/UIKitCore/WebKit/Combine/Foundation…)."""
    dis = next((n for n, b in fr if b not in CEKIRDEK), "?")
    uyg = next((n for n, b in fr if b == UYGULAMA), "-")
    fw = next((f"{b}:{n}" for n, b in fr if b not in CEKIRDEK and b != UYGULAMA
               and not b.startswith("libswift") and b != "libobjc.A.dylib"), "-")
    return dis, uyg, fw


def thread_durumlari(trace):
    t = tablo(trace, "thread-state")
    if not t:
        return None
    root, coz = t
    rows = []
    for row in root.iter("row"):
        ch = [coz(c) for c in row]
        if not ana_thread_mi(ch[1]):
            continue
        bas = int(ch[0].text) / 1e9
        sure = int(ch[3].text) / 1e6
        uyandiran = ch[11].attrib.get("fmt") if ch[11].tag != "sentinel" else None
        onalan = ch[12].attrib.get("fmt") if ch[12].tag != "sentinel" else None
        rows.append({"bas": bas, "son": bas + sure / 1000, "ms": sure, "durum": ch[2].text,
                     "uyandiran": uyandiran, "onalan": onalan})
    rows.sort(key=lambda r: r["bas"])
    return rows


def sistem_cagrilari(trace):
    t = tablo(trace, "syscall")
    if not t:
        return None
    root, coz = t
    rows = []
    for row in root.iter("row"):
        ch = [coz(c) for c in row]
        if not ana_thread_mi(ch[1]):
            continue
        bas = int(ch[0].text) / 1e9
        sure = int(ch[3].text) / 1e6
        bekle = int(ch[6].text) / 1e6 if ch[6].tag != "sentinel" else 0.0
        fr = cerceveler(coz, ch[13])
        rows.append({"bas": bas, "son": bas + sure / 1000, "ms": sure, "bekle_ms": bekle,
                     "cagri": ch[2].attrib.get("fmt", ch[2].text), "cerceve": fr})
    rows.sort(key=lambda r: r["bas"])
    return rows


def sayfa_hatalari(trace):
    t = tablo(trace, "virtual-memory")
    if not t:
        return None
    root, coz = t
    rows = []
    for row in root.iter("row"):
        ch = [coz(c) for c in row]
        if not ana_thread_mi(ch[1]):
            continue
        bas = int(ch[0].text) / 1e9
        sure = int(ch[3].text) / 1e6
        rows.append({"bas": bas, "ms": sure, "op": ch[2].attrib.get("fmt", ch[2].text),
                     "cerceve": cerceveler(coz, ch[9])})
    rows.sort(key=lambda r: r["bas"])
    return rows


def kirp(r, a, b):
    """Aralığın [a,b] içindeki ms payı."""
    return max(0.0, (min(r["son"], b) - max(r["bas"], a)) * 1000)


def pencere_ozeti(a, b, ts, sc, vm, ust=10):
    o = {"bas_s": round(a, 2), "sure_ms": round((b - a) * 1000)}
    pen_ts = [r for r in ts if r["son"] > a and r["bas"] < b]
    if not pen_ts:
        o["durum"] = "ÖLÇÜLEMEDİ (iz penceresi dışında)"
        return o
    durum = collections.Counter()
    for r in pen_ts:
        durum[r["durum"]] += kirp(r, a, b)
    o["durum"] = {k: round(v) for k, v in durum.most_common()}
    o["kapsanan_ms"] = round(sum(durum.values()))
    uyandiran = collections.Counter()
    onalan = collections.Counter()
    bloklar = []
    for r in pen_ts:
        ms = kirp(r, a, b)
        if r["durum"] == "Blocked" and ms >= 1.0:
            # Blocked aralığını örten sistem çağrısı → sembol
            cs = next((s for s in sc if s["bas"] <= r["bas"] + 1e-4 and s["son"] >= r["son"] - 1e-4), None)
            if cs is None:
                cs = next((s for s in sc if s["bas"] <= r["son"] and s["son"] >= r["bas"]), None)
            dis, uyg, fw = cagiran(cs["cerceve"]) if cs else ("?", "-", "-")
            bloklar.append({"bas_s": round(r["bas"], 3), "ms": round(ms, 1), "cagri": cs["cagri"] if cs else "?",
                            "cagiran": dis, "uygulama": uyg, "framework": fw, "uyandiran": r["uyandiran"]})
        if r["durum"] == "Runnable" and r["uyandiran"]:
            uyandiran[r["uyandiran"]] += ms
        if r["durum"] in ("Preempted", "Runnable") and r["onalan"]:
            onalan[r["onalan"]] += ms
    bloklar.sort(key=lambda x: -x["ms"])
    o["blok_sayisi"] = len(bloklar)
    o["blok_ms"] = round(sum(x["ms"] for x in bloklar))
    o["bloklar"] = bloklar[:ust]
    # Blocked ms'i sembole göre topla
    grup = collections.Counter()
    for x in bloklar:
        grup[(x["cagri"], x["cagiran"], x["uygulama"], x["framework"])] += x["ms"]
    o["blok_sembol"] = [{"cagri": k[0], "cagiran": k[1], "uygulama": k[2], "framework": k[3], "ms": round(v)}
                        for k, v in grup.most_common(ust)]
    uy = collections.Counter(x["uyandiran"] or "?" for x in bloklar)
    o["uyandiran_blok"] = uy.most_common(6)
    o["uyandiran_runnable_ms"] = [(k, round(v)) for k, v in uyandiran.most_common(6)]
    o["onalan_ms"] = [(k, round(v)) for k, v in onalan.most_common(6)]
    # Sistem çağrıları (bekleyen) — pencere içinde başlayanlar
    sg = collections.Counter()
    sn = collections.Counter()
    for s in sc:
        if a <= s["bas"] <= b and s["bekle_ms"] >= 0.1:
            dis, uyg, fw = cagiran(s["cerceve"])
            sg[(s["cagri"], dis, uyg, fw)] += s["bekle_ms"]
            sn[(s["cagri"], dis, uyg, fw)] += 1
    o["syscall_bekleme"] = [{"cagri": k[0], "cagiran": k[1], "uygulama": k[2], "framework": k[3],
                             "ms": round(v, 1), "n": sn[k]} for k, v in sg.most_common(ust)]
    o["syscall_bekleme_toplam_ms"] = round(sum(sg.values()))
    # Sayfa hataları
    if vm is not None:
        vg = collections.Counter()
        vn = collections.Counter()
        for v in vm:
            if a <= v["bas"] <= b:
                dis, uyg, fw = cagiran(v["cerceve"])
                vg[(v["op"], dis, uyg)] += v["ms"]
                vn[(v["op"], dis, uyg)] += 1
        o["sayfa_hatasi"] = [{"op": k[0], "cagiran": k[1], "uygulama": k[2], "ms": round(x, 1), "n": vn[k]}
                             for k, x in vg.most_common(ust)]
        o["sayfa_hatasi_toplam_ms"] = round(sum(vg.values()), 1)
        o["sayfa_hatasi_n"] = sum(vn.values())
    else:
        o["sayfa_hatasi"] = "ÖLÇÜLEMEDİ (tablo yok)"
    return o


def olc(trace, damga_yolu, pencereler):
    t0 = kaydirma.iz_baslangici(trace)
    d = kaydirma.damgalar(damga_yolu)
    s = {"iz": os.path.basename(trace), "damga": len(d)}
    if t0 is None or not d:
        s["hata"] = "ÖLÇÜLEMEDİ (iz başlangıcı ya da damga yok)"
        return s
    ts = thread_durumlari(trace)
    sc = sistem_cagrilari(trace)
    vm = sayfa_hatalari(trace)
    if ts is None or sc is None:
        s["hata"] = "ÖLÇÜLEMEDİ (thread-state ya da syscall tablosu yok)"
        return s
    s["iz_ana_thread_kapsami_s"] = [round(ts[0]["bas"], 1), round(ts[-1]["son"], 1)] if ts else "ÖLÇÜLEMEDİ (ana thread satırı yok)"
    h = acilis.hanglar(trace)
    s["hangs"] = h if h is not None else "ÖLÇÜLEMEDİ"
    bas = {}
    s["pencereler"] = []
    for x in d:
        t = x["t"] - t0
        if x["adim"].endswith("-dokun-bas"):
            bas[x["adim"][:-10]] = t
        elif x["adim"].endswith("-dokun-son") and x["adim"][:-10] in bas:
            ad = x["adim"][:-10]
            if pencereler and ad not in pencereler:
                continue
            a = bas.pop(ad)
            o = pencere_ozeti(a, t, ts, sc, vm)
            o["adim"] = ad
            o["not"] = x["not"]
            # pencere içindeki hang'ler + hang başına durum dağılımı
            if h is not None:
                hh = [y for y in h if a <= y["baslangic_s"] <= t]
                o["hang"] = []
                for y in hh:
                    ha, hb = y["baslangic_s"], y["baslangic_s"] + y["sure_ms"] / 1000
                    ho = pencere_ozeti(ha, hb, ts, sc, vm, ust=8)
                    ho["sure_ms"] = round(y["sure_ms"])
                    o["hang"].append(ho)
            s["pencereler"].append(o)
    return s


def _satir(o, girinti="  "):
    if isinstance(o.get("durum"), str):
        print(f"{girinti}{o['durum']}")
        return
    print(f"{girinti}durum (ms): " + " · ".join(f"{k} {v}" for k, v in o["durum"].items())
          + f" · kapsanan {o['kapsanan_ms']} / {o['sure_ms']} ms")
    print(f"{girinti}Blocked ≥ 1 ms: {o['blok_sayisi']} aralık, {o['blok_ms']} ms · uyandıran: "
          + ", ".join(f"{k} ×{n}" for k, n in o["uyandiran_blok"]))
    for x in o["blok_sembol"]:
        print(f"{girinti}  {x['ms']:5} ms  {x['cagri']} ← {x['cagiran'][:70]} · uyg {x['uygulama'][:60]} · {x['framework'][:60]}")
    if o["onalan_ms"]:
        print(f"{girinti}Runnable/Preempted önalan: " + ", ".join(f"{k} {v} ms" for k, v in o["onalan_ms"]))
    print(f"{girinti}syscall bekleme toplam {o['syscall_bekleme_toplam_ms']} ms:")
    for x in o["syscall_bekleme"]:
        print(f"{girinti}  {x['ms']:7} ms ×{x['n']:<4} {x['cagri']} ← {x['cagiran'][:60]} · uyg {x['uygulama'][:50]} · {x['framework'][:50]}")
    if isinstance(o["sayfa_hatasi"], str):
        print(f"{girinti}sayfa hatası: {o['sayfa_hatasi']}")
    else:
        print(f"{girinti}sayfa hatası toplam {o['sayfa_hatasi_toplam_ms']} ms ×{o['sayfa_hatasi_n']}:")
        for x in o["sayfa_hatasi"]:
            print(f"{girinti}  {x['ms']:7} ms ×{x['n']:<4} {x['op']} ← {x['cagiran'][:60]} · uyg {x['uygulama'][:50]}")


def yaz(s):
    print(f"\n== {s['iz']} · damga {s['damga']}")
    if "hata" in s:
        print("  ", s["hata"])
        return
    print(f"  iz ana thread kapsamı (s): {s['iz_ana_thread_kapsami_s']}")
    ht = s["hangs"]
    print("  izin tamamı hang:", ", ".join(f"{y['baslangic_s']:.1f}s {y['sure_ms']:.0f} ms" for y in ht) if isinstance(ht, list) else ht)
    for o in s["pencereler"]:
        print(f"\n  ■ {o['adim']} · {o['bas_s']} s · pencere {o['sure_ms']} ms" + (f" · {o['not']}" if o["not"] else ""))
        _satir(o, "    ")
        for ho in o.get("hang", []):
            print(f"    ▸ hang {ho['bas_s']} s · {ho['sure_ms']} ms")
            _satir(ho, "      ")


def main(argv):
    js = "--json" in argv
    pen = None
    a = []
    i = 0
    while i < len(argv):
        if argv[i] == "--json":
            pass
        elif argv[i] == "--pencere":
            pen = argv[i + 1].split(","); i += 1
        else:
            a.append(argv[i])
        i += 1
    if len(a) != 2:
        print(__doc__)
        return 2
    s = olc(a[0], a[1], pen)
    print(json.dumps(s, ensure_ascii=False, indent=1)) if js else yaz(s)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
