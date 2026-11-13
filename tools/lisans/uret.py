#!/usr/bin/env python3
"""Açık kaynak lisansları üreteci (X151, iOS) — uygulamanın DAĞITTIĞI üçüncü taraf yazılım.

  python3 tools/lisans/uret.py              üret: lisanslar.html + kayit.json
  python3 tools/lisans/uret.py --dogrula    nöbet (yazmaz): 0 🟢 · 1 🔴 · 2 ⚪
  seçenekler: --resolved <Package.resolved>  --checkouts <SourcePackages/checkouts>

Kaynaklar (elle liste YOK):
  1. SPM: Package.resolved'ın her pini dağıtılır sayılır; yalnız `sabit.json › baglanmayan` (gerekçeli,
     arşiv ölçümüyle) çıkar. Lisans metni pinin checkout'undaki LICENSE*/COPYING*/NOTICE* dosyaları
     + `ekMetin` (Firebase NOTICES, Lottie'nin ikiliye gömdüğü EpoxyCore/LRUCache/ZIPFoundation).
  2. `sabit.json › gomulu`: SPM dışından giren kod/font (LWC NOTICE, Inter OFL).
Package.resolved git'te İZLENİR (X179): gemideki pinler budur. Varsayılan yalnız bu ağacın izlenen dosyası
(başka ağaca geri düşüş yok; `--resolved` elle verilir). Nöbet Xcode koşmaz: project.pbxproj'un paket
referansları + ürün bağları, Package.resolved pinleri, sabit metinler ve bu betik kayıttaki izden saparsa,
HTML baytı kayıtta değilse 🔴. Ayrıca 🔴: dosya izlenmiyor / `.gitignore` yutuyor / çalışma kopyası
izlenenden sapmış (Xcode yeniden çözdü → geri al; üreteç koşulmaz).
"""
import glob
import hashlib
import html
import json
import os
import re
import subprocess
import sys

BURASI = os.path.dirname(os.path.abspath(__file__))
KOK = os.path.abspath(os.path.join(BURASI, "../.."))
SABIT = os.path.join(BURASI, "sabit")
HTML_YOLU = "CryptoHighway/Resources/Lisanslar/lisanslar.html"
KAYIT_YOLU = "tools/lisans/kayit.json"
PBX = "CryptoHighway.xcodeproj/project.pbxproj"
RESOLVED_GORELI = "CryptoHighway.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved"

LISANS_DOSYASI = re.compile(r"^(licen[cs]e|copying)([.\-_].*)?$", re.I)
BILDIRIM_DOSYASI = re.compile(r"^notice([.\-_].*)?$", re.I)


def sha(b):
    if isinstance(b, str):
        b = b.encode("utf-8")
    return hashlib.sha256(b).hexdigest()


def oku(p):
    with open(p, encoding="utf-8", errors="replace") as f:
        return f.read()


def sabit():
    return json.loads(oku(os.path.join(SABIT, "sabit.json")))


def arg(ad):
    return sys.argv[sys.argv.index(ad) + 1] if ad in sys.argv else None


# ─── Girdi izi ──────────────────────────────────────────────────────────────

def pbx_paketleri():
    """project.pbxproj: uzak paket referansları (url + gereksinim) ve hedeflere bağlı ürünler, sıralı."""
    t = oku(os.path.join(KOK, PBX))
    refler = []
    for m in re.finditer(r"isa = XCRemoteSwiftPackageReference;\s*repositoryURL = \"?([^\";]+)\"?;\s*requirement = \{(.*?)\};", t, re.S):
        refler.append(f"{m.group(1)} {' '.join(m.group(2).split())}")
    urunler = sorted(set(re.findall(r"isa = XCSwiftPackageProductDependency;.*?productName = \"?([^\";]+)\"?;", t, re.S)))
    return sorted(refler), urunler


def resolved_yolu():
    """`--resolved` ya da YALNIZ bu ağacın izlenen dosyası (X179: `../IOS` geri düşüşü kalktı)."""
    p = arg("--resolved") or os.path.join(KOK, RESOLVED_GORELI)
    return os.path.abspath(p) if os.path.exists(p) else None


def git(*a):
    return subprocess.run(["git", "-C", KOK, *a], capture_output=True, text=True)


def izleme_bulgulari():
    """Pin dosyası git'te izleniyor, `.gitignore` yutmuyor, çalışma kopyası izlenenden sapmamış."""
    b = []
    if git("ls-files", "--error-unmatch", RESOLVED_GORELI).returncode != 0:
        b.append(f"{RESOLVED_GORELI} git'te izlenmiyor — gemideki pinler commit'lenir (X179)")
    if git("check-ignore", "-q", "--no-index", RESOLVED_GORELI).returncode == 0:
        b.append(f"{RESOLVED_GORELI} .gitignore'a takılıyor (git check-ignore) — satırı kaldır")
    if os.path.exists(os.path.join(KOK, RESOLVED_GORELI)) and git("diff", "--quiet", "--", RESOLVED_GORELI).returncode != 0:
        b.append("Package.resolved çalışma kopyası izlenenden sapmış (Xcode yeniden çözdü): "
                 f"git checkout -- {RESOLVED_GORELI} — üreteci KOŞMA. Bilinçli sürüm yükseltmesiyse: git add + üreteç + TF notu")
    return b


def pinler(yol):
    d = json.loads(oku(yol))
    return sorted(
        ({"kimlik": p["identity"], "konum": p["location"], "surum": p["state"].get("version") or p["state"].get("revision", "")[:12]}
         for p in d["pins"]), key=lambda p: p["kimlik"])


def dizin_izi(kok):
    satirlar = []
    for d, _, dosyalar in sorted(os.walk(kok)):
        for ad in sorted(dosyalar):
            p = os.path.join(d, ad)
            with open(p, "rb") as f:
                satirlar.append(f"{os.path.relpath(p, KOK)}\0{sha(f.read())}")
    return sha("\n".join(satirlar))


def girdi_izi():
    refler, urunler = pbx_paketleri()
    return {
        "pbxPaketleri": sha("\n".join(refler)),
        "pbxUrunleri": sha("\n".join(urunler)),
        "sabit": dizin_izi(SABIT),
        "uretec": sha(oku(os.path.join(BURASI, "uret.py"))),
    }


# ─── Bileşenler ─────────────────────────────────────────────────────────────

def checkout_kok(pins):
    if arg("--checkouts"):
        return arg("--checkouts")
    gerekli = None
    adaylar = []
    for d in glob.glob(os.path.expanduser("~/Library/Developer/Xcode/DerivedData/*/SourcePackages/checkouts")):
        adlar = {a.lower() for a in os.listdir(d)}
        if gerekli is None:
            gerekli = {p["konum"].rstrip("/").split("/")[-1].removesuffix(".git").lower() for p in pins}
        if gerekli <= adlar:
            adaylar.append((os.path.getmtime(d), d))
    return max(adaylar)[1] if adaylar else None


def checkout_dizini(kok, pin):
    ad = pin["konum"].rstrip("/").split("/")[-1].removesuffix(".git").lower()
    for a in os.listdir(kok):
        if a.lower() == ad:
            return os.path.join(kok, a)
    return None


def paket_metinleri(dizin):
    adlar = sorted(os.listdir(dizin))
    lis = [a for a in adlar if LISANS_DOSYASI.match(a) and os.path.isfile(os.path.join(dizin, a))]
    bil = [a for a in adlar if BILDIRIM_DOSYASI.match(a) and os.path.isfile(os.path.join(dizin, a))]
    return [oku(os.path.join(dizin, a)) for a in lis + bil]


def spm_bilesenleri(pins, kok, s):
    cikti, hatalar = [], []
    for p in pins:
        if p["kimlik"] in s["baglanmayan"]:
            continue
        d = checkout_dizini(kok, p)
        if not d:
            hatalar.append(f"{p['kimlik']}: checkout yok ({kok})")
            continue
        metinler = paket_metinleri(d)
        for ek in s["ekMetin"].get(p["kimlik"], []):
            if "dosya" in ek:
                metinler.append(oku(os.path.join(d, ek["dosya"])))
            else:
                metinler.append(f"{ek['baslik']}\n\n{oku(os.path.join(SABIT, ek['sabit']))}")
        lisans = s["lisansAdi"].get(p["kimlik"])
        if not lisans:
            hatalar.append(f"{p['kimlik']}: lisans adı yok (sabit.json › lisansAdi) — yeni paket mi?")
        if not metinler:
            hatalar.append(f"{p['kimlik']}: lisans metni yok")
        cikti.append({"tur": "spm", "ad": p["konum"].rstrip("/").split("/")[-1].removesuffix(".git"), "kimlik": p["kimlik"],
                      "surum": p["surum"], "lisans": lisans or "", "metinler": metinler,
                      "metinSha": sha("\0".join(metinler))})
    return cikti, hatalar


def gomulu_bilesenler(s):
    return [{"tur": "gomulu", "ad": g["ad"], "surum": g["surum"], "lisans": g["lisans"],
             "metinler": [oku(os.path.join(SABIT, m)) for m in g["metin"]]} for g in s["gomulu"]]


# ─── HTML (RN `tools/lisans/uret.mjs` ile aynı biçim) ────────────────────────

APACHE_BAS = re.compile(r"^[^\S\n]*Apache License[^\S\n]*\n?\s*Version 2\.0, January 2004", re.M)
APACHE_SON = "END OF TERMS AND CONDITIONS"
# match(t, konum) zaten konumda çapalar; Python `^` konumda değil dizenin başında eşleşir (çapa konmaz).
APACHE_EK = re.compile(r"\s*APPENDIX: How to apply the Apache License to your work\.[\s\S]*?limitations under the License\.[^\S\n]*\n?")
TUR = {"gomulu": "bundled", "spm": "SPM"}


def bosluksuz(t):
    return " ".join(t.split())


def parcala(t):
    """Apache 2.0 gövdesi ortak metne çapa; gövde dışı her bayt ve doldurulmuş telif satırı yerinde."""
    cikti, i = [], 0
    for m in APACHE_BAS.finditer(t):
        if m.start() < i:
            continue
        son = t.find(APACHE_SON, m.start())
        if son < 0:
            break
        bitis = son + len(APACHE_SON)
        ek = APACHE_EK.match(t, bitis)
        dolu = []
        if ek:
            # Yalnız «Copyright» ile BAŞLAYAN doldurulmuş satır (şablon cümlesi «…as the copyright notice…» sızmaz).
            dolu = [s.strip() for s in ek.group(0).split("\n") if re.match(r"\s*copyright\b", s, re.I) and not re.search(r"[\[{]yyyy[\]}]", s, re.I)]
            bitis = ek.end()
        if m.start() > i:
            cikti.append(("metin", t[i:m.start()]))
        cikti.append(("ortak", "Apache-2.0"))
        if dolu:
            cikti.append(("metin", "\n".join(dolu) + "\n"))
        i = bitis
    if i < len(t):
        cikti.append(("metin", t[i:]))
    return [p for p in cikti if p[0] == "ortak" or p[1].strip()]


MADDE = re.compile(r"^\s*([-*•]|\d+[.)]|\([a-z0-9]+\))\s", re.I)
CIZGI = re.compile(r"^\s*[-=_*~#]{3,}")


def akit(t):
    """Paragraf akışı (RN `akit` ile aynı): düz paragrafta sabit satır sonu boşluk olur; girintili/maddeli/çizgili paragraf aynen."""
    parcalar = re.split(r"(\n[ \t]*\n)", t)
    cikti = []
    for p in parcalar:
        if re.fullmatch(r"\n[ \t]*\n", p):
            cikti.append(p)
            continue
        dolu = [x for x in p.split("\n") if x.strip()]
        # Tüm satırlar AYNI girintideyse girinti korunur ve satırlar akar; karışık girinti aynen (RN `akit` ile aynı).
        girintiler = {re.match(r"[ \t]*", x).group(0) for x in dolu}
        if len(dolu) < 2 or len(girintiler) != 1 or any(MADDE.match(x) or CIZGI.match(x) for x in dolu):
            cikti.append(p)
            continue
        cikti.append(next(iter(girintiler)) + " ".join(x.strip() for x in dolu))
    return "".join(cikti)


def sira(ad):
    return re.sub(r"^[^a-z0-9]+", "", ad, flags=re.I).lower()


def kac(t):
    return html.escape(str(t), quote=True).replace("&#x27;", "'")


def html_uret(bilesenler, s):
    standart = {k: oku(os.path.join(SABIT, v["metin"])) for k, v in s["standartMetin"].items()}
    standart_sha = {sha(bosluksuz(v)): k for k, v in standart.items()}
    kullanilan = set()
    satirlar = []
    for b in sorted(bilesenler, key=lambda x: (sira(x["ad"]), x["surum"], x["tur"])):
        parcalar, ortak = [], set()
        for m in b["metinler"]:
            st = standart_sha.get(sha(bosluksuz(m)))
            if st:
                ortak.add(st)
                continue
            p = parcala(m)
            if all(x[0] == "ortak" for x in p):
                ortak.update(x[1] for x in p)
                continue
            kullanilan.update(x[1] for x in p if x[0] == "ortak")
            ic = "".join(f'<a href="#lisans-{kac(x[1])}">{kac(x[1])}</a>\n' if x[0] == "ortak" else kac(akit(x[1])) for x in p).strip()
            parcalar.append(f"<pre>{ic}</pre>")
        for o in sorted(ortak):
            kullanilan.add(o)
            parcalar.append(f'<p><a href="#lisans-{kac(o)}">{kac(o)}</a></p>')
        ust = [f'<span class="ad">{kac(b["ad"])}</span>']
        if b["surum"]:
            ust.append(f'<span class="s">{kac(b["surum"])}</span>')
        if b["lisans"]:
            ust.append(f'<span class="s">{kac(b["lisans"])}</span>')
        ust.append(f'<span class="t">{TUR[b["tur"]]}</span>')
        satirlar.append(f"<details><summary>{' '.join(ust)}</summary>{''.join(parcalar)}</details>")
    ekler = [f'<section id="lisans-{kac(k)}"><h2>{kac(k)}</h2><pre>{kac(akit(standart[k]).strip())}</pre></section>' for k in sorted(kullanilan)]
    return ("<!doctype html>\n"
            '<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">\n'
            "<style>\n"
            ":root{--zemin:#0b0c10;--metin:#ecedf1;--soluk:#9096a3;--cizgi:rgba(255,255,255,.08);--vurgu:#f5b70a}\n"
            "html{background:var(--zemin)}body{margin:0;padding:0 0 40px;background:var(--zemin);color:var(--metin);font:14px/1.45 -apple-system,system-ui,Roboto,sans-serif;-webkit-text-size-adjust:100%}\n"
            "details{border-bottom:1px solid var(--cizgi)}summary{list-style:none;padding:12px 0;cursor:pointer}summary::-webkit-details-marker{display:none}\n"
            ".ad{font-weight:600;word-break:break-word}.s,.t{color:var(--soluk);margin-left:6px;font-size:12px}.t{text-transform:uppercase;letter-spacing:.04em}\n"
            "pre{white-space:pre-wrap;word-break:break-word;font:12px/1.5 -apple-system,system-ui,Roboto,sans-serif;color:var(--soluk);margin:0 0 12px}\n"
            "p{margin:0 0 12px;font-size:12px}a{color:var(--vurgu);word-break:break-all}h2{font-size:15px;margin:28px 0 8px}\n"
            "</style></head><body>\n"
            + "\n".join(satirlar) + "\n" + "\n".join(ekler) + "\n</body></html>\n")


# ─── Üret / doğrula ─────────────────────────────────────────────────────────

def uret():
    s = sabit()
    ry = resolved_yolu()
    if not ry:
        print("🔴 Package.resolved bulunamadı (--resolved ver)")
        sys.exit(1)
    if not arg("--resolved"):
        izl = izleme_bulgulari()
        if izl:
            for h in izl:
                print(f"🔴 {h}")
            sys.exit(1)
    pins = pinler(ry)
    kok = checkout_kok(pins)
    if not kok:
        print("🔴 SPM checkout klasörü bulunamadı (Xcode'da paketleri çöz ya da --checkouts ver)")
        sys.exit(1)
    spm, hatalar = spm_bilesenleri(pins, kok, s)
    bilinmeyen = sorted(set(s["baglanmayan"]) - {p["kimlik"] for p in pins})
    hatalar += [f"sabit.json › baglanmayan: {k} artık pin değil (satırı kaldır)" for k in bilinmeyen]
    if hatalar:
        for h in hatalar:
            print(f"🔴 {h}")
        sys.exit(1)
    gomulu = gomulu_bilesenler(s)
    sayfa = html_uret(gomulu + spm, s)
    os.makedirs(os.path.dirname(os.path.join(KOK, HTML_YOLU)), exist_ok=True)
    with open(os.path.join(KOK, HTML_YOLU), "w", encoding="utf-8") as f:
        f.write(sayfa)
    kayit = {
        "_not": "tools/lisans/uret.py üretir; elle düzenlenmez. `--dogrula` nöbeti bununla karşılaştırır.",
        "izi": girdi_izi(),
        "pinler": [{"kimlik": p["kimlik"], "surum": p["surum"]} for p in pins],
        "html": {"yol": HTML_YOLU, "sha256": sha(sayfa), "bayt": len(sayfa.encode("utf-8"))},
        "sayim": {"gomulu": len(gomulu), "spm": len(spm), "baglanmayan": len(s["baglanmayan"])},
        "spm": [{"kimlik": b["kimlik"], "ad": b["ad"], "surum": b["surum"], "lisans": b["lisans"], "metinSha": b["metinSha"]} for b in spm],
    }
    with open(os.path.join(KOK, KAYIT_YOLU), "w", encoding="utf-8") as f:
        f.write(json.dumps(kayit, ensure_ascii=False, indent=2) + "\n")
    print(f"🟢 {HTML_YOLU} ({kayit['html']['bayt']} bayt) · gömülü {len(gomulu)} · SPM {len(spm)} (bağlanmayan {len(s['baglanmayan'])}) · kaynak {ry}")


def dogrula():
    """(kod, satırlar) — 0 yeşil · 1 kırmızı · 2 ölçülemedi."""
    if not (os.path.exists(os.path.join(KOK, KAYIT_YOLU)) and os.path.exists(os.path.join(KOK, HTML_YOLU))):
        return 1, [f"kayıt ya da HTML yok ({KAYIT_YOLU}, {HTML_YOLU}) — python3 tools/lisans/uret.py"]
    kayit = json.loads(oku(os.path.join(KOK, KAYIT_YOLU)))
    satir, kirmizi, olculemedi = [], 0, 0
    simdi = girdi_izi()
    degisen = [k for k in simdi if simdi[k] != kayit["izi"].get(k)]
    if degisen:
        kirmizi += 1
        satir.append(f"girdi değişti ({', '.join(degisen)}) — liste bayat: python3 tools/lisans/uret.py")
    with open(os.path.join(KOK, HTML_YOLU), "rb") as f:
        ham = f.read()
    if sha(ham) != kayit["html"]["sha256"]:
        kirmizi += 1
        satir.append(f"{HTML_YOLU} kayıttaki bayt değil (elle düzenlendi ya da eksik üretildi)")
    metin = ham.decode("utf-8")
    for b in kayit["spm"]:
        if f'<span class="ad">{kac(b["ad"])}</span>' not in metin:
            kirmizi += 1
            satir.append(f"{b['ad']}: kayıtta var, HTML'de yok")
    ry = os.path.join(KOK, RESOLVED_GORELI)
    izl = izleme_bulgulari()
    kirmizi += len(izl)
    satir += izl
    if not os.path.exists(ry):
        kirmizi += 1
        satir.append(f"{RESOLVED_GORELI} yok — izlenen pin dosyası silinmiş")
    elif izl:
        pass  # sapma/izleme sorunu önce çözülür; pin farkı üretece itilmez
    else:
        simdiki = [{"kimlik": p["kimlik"], "surum": p["surum"]} for p in pinler(ry)]
        if simdiki != kayit["pinler"]:
            kirmizi += 1
            eski = {p["kimlik"]: p["surum"] for p in kayit["pinler"]}
            yeni = {p["kimlik"]: p["surum"] for p in simdiki}
            fark = sorted(k for k in set(eski) | set(yeni) if eski.get(k) != yeni.get(k))
            satir.append(f"Package.resolved pinleri kayıttan farklı ({', '.join(f'{k} {eski.get(k)}→{yeni.get(k)}' for k in fark)}) — pin değişti → sürüm yükseltme dilimi: üreteci koş + TF notu")
    ozet = f"{kayit['sayim']['gomulu']} gömülü · {kayit['sayim']['spm']} SPM (bağlanmayan {kayit['sayim']['baglanmayan']})"
    if kirmizi:
        return 1, satir + [ozet]
    if olculemedi:
        return 2, satir + [ozet]
    return 0, [ozet]


if __name__ == "__main__":
    if "--dogrula" in sys.argv:
        kod, satirlar = dogrula()
        print(f"{['🟢', '🔴', '⚪'][kod]} acik_kaynak: {satirlar[-1]}")
        for s_ in satirlar[:-1]:
            print(f"   {s_}")
        sys.exit(kod)
    uret()
