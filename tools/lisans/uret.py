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
  3. `sabit.json › uzak` (X205): uygulamaya GÖMÜLMEYEN, çalışma anında sabit commit'le yüklenen içerik (coin
     ikonları). Sayfaya girmez (dağıtılmıyor); kayda iz için girer. Nöbet: `adres` satırı `nerede` dosyasında
     birebir geçer — kod commit'i değişip kayıt değişmezse (ya da tersi) 🔴.
Package.resolved git'te İZLENİR (X179): gemideki pinler budur. Varsayılan yalnız bu ağacın izlenen dosyası
(başka ağaca geri düşüş yok; `--resolved` elle verilir). Nöbet Xcode koşmaz: project.pbxproj'un paket
referansları + ürün bağları, Package.resolved pinleri, sabit metinler ve bu betik kayıttaki izden saparsa,
HTML baytı kayıtta değilse 🔴. Ayrıca 🔴: dosya izlenmiyor / `.gitignore` yutuyor / çalışma kopyası
izlenenden sapmış (Xcode yeniden çözdü → geri al; üreteç koşulmaz).
Checkout (X187): lisans metni yalnız pinin REVISION'ındaki checkout'tan okunur — her paket klasörünün HEAD'i
Package.resolved `state.revision` ile aynı olmalı. DerivedData'da adları tutan adaylardan en yeni UYUMLU olan seçilir;
hiçbiri tutmazsa ya da `--checkouts` başka sürümdeyse 🔴 (yanlış sürümün LICENSE'ı sessizce okunmaz).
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


def git_ortami():
    """X187-b: git çağrıları dış ortamın `GIT_*` değişkenleri OLMADAN koşar. pre-push kancası `GIT_DIR`'i sızdırır;
    sızarsa `git -C <klasör>` o klasörü değil dış depoyu okur (checkout HEAD'i yerine iniş ağacının HEAD'i)."""
    return {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}


def git(*a):
    return subprocess.run(["git", "-C", KOK, *a], capture_output=True, text=True, env=git_ortami())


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
        ({"kimlik": p["identity"], "konum": p["location"], "surum": p["state"].get("version") or p["state"].get("revision", "")[:12],
          "revizyon": p["state"].get("revision", "")}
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

DD_KOKU = "~/Library/Developer/Xcode/DerivedData"


def pin_adi(pin):
    return pin["konum"].rstrip("/").split("/")[-1].removesuffix(".git").lower()


def checkout_head(d):
    """Checkout'un HEAD commit'i (SPM checkout'u ayrık HEAD: `.git/HEAD` 40 hex; değilse `git rev-parse`); yoksa None."""
    try:
        with open(os.path.join(d, ".git", "HEAD"), encoding="utf-8") as f:
            h = f.read().strip()
        if re.fullmatch(r"[0-9a-f]{40}", h):
            return h
    except OSError:
        pass
    r = subprocess.run(["git", "-C", d, "rev-parse", "--verify", "-q", "HEAD"], capture_output=True, text=True, env=git_ortami())
    h = r.stdout.strip()
    return h if r.returncode == 0 and re.fullmatch(r"[0-9a-f]{40}", h) else None


def pin_uyusmazliklari(kok, pins):
    """X187: her pinin checkout klasörü Package.resolved'ın REVISION'ında mı (ada değil commit'e bakılır). Boş = uyumlu."""
    b = []
    for p in pins:
        d = checkout_dizini(kok, p)
        if not d:
            b.append(f"{p['kimlik']}: checkout yok")
        elif not p.get("revizyon"):
            b.append(f"{p['kimlik']}: Package.resolved pininde revision yok")
        else:
            h = checkout_head(d)
            if h != p["revizyon"]:
                b.append(f"{p['kimlik']}: checkout HEAD {h[:12] if h else 'okunamadı'} ≠ pin {p['revizyon'][:12]} ({p['surum']})")
    return b


def checkout_kok(pins, dd_koku=None):
    """(kök, bulgular). `--checkouts` verilmişse o klasör; yoksa DerivedData'da adları tutan adaylardan EN YENİ, bütün
    HEAD'leri pin revision'ında olan. Uyumlu klasör yoksa kök None + uyuşmazlıklar (🔴; yanlış sürüm okunmaz)."""
    if arg("--checkouts"):
        k = arg("--checkouts")
        u = pin_uyusmazliklari(k, pins) if os.path.isdir(k) else [f"{k}: klasör yok"]
        return (None, [f"--checkouts {k} · {x}" for x in u]) if u else (k, [])
    gerekli = {pin_adi(p) for p in pins}
    adaylar = []
    for d in glob.glob(os.path.join(os.path.expanduser(dd_koku or DD_KOKU), "*/SourcePackages/checkouts")):
        if gerekli <= {a.lower() for a in os.listdir(d)}:
            adaylar.append((os.path.getmtime(d), d))
    ilk = None
    for _, d in sorted(adaylar, reverse=True):
        u = pin_uyusmazliklari(d, pins)
        if not u:
            return d, []
        ilk = ilk or [f"{d} · {x}" for x in u]
    return None, (ilk or [])


def checkout_dizini(kok, pin):
    ad = pin_adi(pin)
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


# ─── Akış (X177; RN/web `bloklar` ile aynı kural) ─────────────────────────────
# Lisans metni blok dizisine döner; sözcük, noktalama ve sıra aynen kalır — yalnız sabit satır sonları
# (72–80 sütun) gider, telefonda taraklı satır kalmaz.
#   {"t": "p", "g", "i", "x"}  düz paragraf akar: g devam satırlarının girintisi, i ilk satırın ondan farkı.
#   {"t": "m", "g", "m", "x"}  madde (`2.` · `(a)` · `ii)` · `-` · `*` · `1.1`): işaret + gövde asılı girintiyle
#                              akar; iç içe madde kendi girintisinde (g) ayrı blok.
#   {"t": "v", "x", "c"?}      aynen: tablo (iç sütun boşluğu), devamı karışık girintili ya da bütün satırları kısa
#                              (başlık, adres) madde imsiz paragraf — satırları yeniden kırılmaz, gerekirse blok
#                              kendi içinde yana kayar; ortak girintisi sökülür. `c` çizgi satırı, taşanı kırpılır.
# Girintiler metnin en sığ akan bloğuna göre görelidir. CRLF → LF; sekme 8 sütuna açılır.
MADDE = re.compile(r"^([-*•+]|\d+(?:\.\d+)*[.)]|\d+(?:\.\d+)+|\(\d+\)|\(?[a-z]{1,4}\)|[IVX]+\.)\s+(?=\S)")
CUMLE_SONU = re.compile(r"[.:;!?\"')\]]\s*$")
CIZGI = re.compile(r"^\s*[-=_*~#]{3,}")
BOSLUK = re.compile(r"\S( {3,}|\t+)(?=\S)")
BOLUM_SONU = re.compile(r"([.:;,!?)]|\b(?:and|or))\s*$", re.I)
KISA = 50


def sutun(x):
    o = ""
    for c in x:
        o += " " * (8 - len(o) % 8) if c == "\t" else c
    return o


def girintisi(x):
    return len(re.match(r" *", sutun(x)).group(0))


def aynen(satirlar):
    """Aynen blok: satırlar yeniden kırılmaz; ortak girinti sökülür (ortalanmış başlık telefona sığar), hizalar kalır."""
    s = [sutun(y) for y in satirlar]
    g = min(len(re.match(r" *", y).group(0)) for y in s)
    return {"t": "v", "x": "\n".join(y[g:] for y in s)}


def tablo_mu(s):
    """Tablo: bir satırda iki sütun boşluğu ya da iki satırda aynı sütunda biten boşluk (madde işaretinden sonraki sekme sayılmaz)."""
    bitisler = set()
    for y in s:
        m = MADDE.match(y.lstrip())
        govde = sutun(y)[girintisi(y) + len(m.group(0)):] if m else sutun(y)
        kayma = len(sutun(y)) - len(govde)
        bosluklar = list(BOSLUK.finditer(govde))
        if len(bosluklar) >= 2:
            return True
        for b in bosluklar:
            sutunu = kayma + b.end()
            if sutunu in bitisler:
                return True
            bitisler.add(sutunu)
    return False


def duz_blok(satirlar):
    g0 = girintisi(satirlar[0])
    x = " ".join(y.strip() for y in satirlar)
    if len(satirlar) == 1:
        return {"t": "p", "g": g0, "i": 0, "x": x}
    devam = {girintisi(y) for y in satirlar[1:]}
    if len(devam) != 1 or all(len(sutun(y)) <= KISA for y in satirlar):
        return aynen(satirlar)
    g = next(iter(devam))
    return {"t": "p", "g": g, "i": g0 - g, "x": x}


def paragraf_bloklari(s):
    if not s:
        return []
    if tablo_mu(s):
        return [aynen(s)]
    gruplar = []
    for k, y in enumerate(s):
        m = MADDE.match(y.lstrip())
        son = gruplar[-1] if gruplar else None
        if m and (k == 0 or BOLUM_SONU.search(s[k - 1]) or (son and son.get("m") and girintisi(y) <= son["g"])):
            gruplar.append({"g": girintisi(y), "m": m.group(1), "satirlar": [y.lstrip()[len(m.group(0)):]]})
        elif son and not son.get("m") and girintisi(y) > girintisi(s[k - 1]) and CUMLE_SONU.search(s[k - 1]) and len(son["satirlar"]) > 1:
            # Boş satırsız paragraf dizisi (GPL kopyaları): cümle bitip ilk satır içeri girince yeni paragraf.
            gruplar.append({"satirlar": [y]})
        elif son:
            son["satirlar"].append(y)
        else:
            gruplar.append({"satirlar": [y]})
    return [{"t": "m", "g": gr["g"], "m": gr["m"], "x": " ".join(y.strip() for y in gr["satirlar"])} if gr.get("m") else duz_blok(gr["satirlar"]) for gr in gruplar]


def bloklar(t):
    cikti = []
    for p in re.split(r"\n[ \t]*\n", re.sub(r"\r\n?", "\n", t)):
        # Çizgi satırı (`-----`, `=====`) kendi bloğudur: paragrafın kalanını aynen tutmaz, kesip ayırır.
        parca = []
        for y in (z.rstrip() for z in p.split("\n") if z.strip()):
            if CIZGI.match(y) and not MADDE.match(y.lstrip()):
                cikti += paragraf_bloklari(parca) + [{"t": "v", "c": True, "x": y.strip()}]
                parca = []
            else:
                parca.append(y)
        cikti += paragraf_bloklari(parca)
    akan = [b for b in cikti if b["t"] != "v"]
    taban = min(min(b["g"], b["g"] + b.get("i", 0)) for b in akan) if akan else 0
    for b in akan:
        b["g"] -= taban
    return cikti


def blok_metni(bl):
    return "\n\n".join(f'{b["m"]} {b["x"]}' if b["t"] == "m" else b["x"] for b in bl)


def sozcuk_denetimi(kaynak, bl):
    """Sözcük kaybı sınavı: blokların sözcük dizisi kaynağınkiyle aynı değilse üretim durur."""
    a, b = kaynak.split(), blok_metni(bl).split()
    if a != b:
        j = next((i for i, (u, v) in enumerate(zip(a, b)) if u != v), min(len(a), len(b)))
        raise ValueError(f"akış sözcük kaybetti ({len(a)} → {len(b)}) ilk sapma #{j}: «{' '.join(a[j:j + 6])}» ≠ «{' '.join(b[j:j + 6])}»")
    return bl


def _sayi(n):
    return f"{n:g}"


def blok_html(b):
    if b["t"] == "v":
        return f'<pre class="c">{kac(b["x"])}</pre>' if b.get("c") else f'<pre>{kac(b["x"])}</pre>'
    st = []
    if b["g"]:
        st.append(f'margin-left:{_sayi(b["g"] * 0.5)}em')
    if b["t"] == "p" and b["i"]:
        st.append(f'text-indent:{_sayi(b["i"] * 0.5)}em')
    s = f' style="{";".join(st)}"' if st else ""
    if b["t"] == "p":
        return f'<p class="d"{s}>{kac(b["x"])}</p>'
    return f'<div class="m"{s}><span class="i">{kac(b["m"])}</span><span>{kac(b["x"])}</span></div>'


def metin_html(t):
    return "".join(blok_html(b) for b in sozcuk_denetimi(t, bloklar(t)))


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
            ic = "".join(f'<p><a href="#lisans-{kac(x[1])}">{kac(x[1])}</a></p>' if x[0] == "ortak" else metin_html(x[1]) for x in p)
            parcalar.append(f'<div class="l">{ic}</div>')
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
    ekler = [f'<section id="lisans-{kac(k)}"><h2>{kac(k)}</h2><div class="l">{metin_html(standart[k])}</div></section>' for k in sorted(kullanilan)]
    # X261 S20/S21 (TF 2017 elle deneme kare 31-32): gövde ailesi `--aile` (uygulama temanın gövde ailesini yükleme
    # öncesi yazar; yoksa sistem sans — bugünkü hâl). Lisansın AYNEN blokları (`.l pre`: Apache başlığı gibi boşlukla
    # ortalanmış satırlar) eş aralıklı: orantılı yazıda «Apache License» içeride, adres solda düzensiz duruyordu.
    # X300 · X301 (B35 kalanı, TF 2017 son doğrulama `tr/39`): `.s` / `.t` etiketleri (sürüm · lisans · tür)
    # BÖLÜNMEZ — WebKit tirede kırıyordu («Apache-» / «2.0 SPM»); etiket bütün olarak alt satıra iner.
    return ("<!doctype html>\n"
            '<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">\n'
            "<style>\n"
            ":root{--zemin:#0b0c10;--metin:#ecedf1;--soluk:#9096a3;--cizgi:rgba(255,255,255,.08);--vurgu:#f5b70a}\n"
            "html{background:var(--zemin)}body{margin:0;padding:0 0 40px;background:var(--zemin);color:var(--metin);font:14px/1.45 var(--aile,-apple-system,system-ui,Roboto,sans-serif);-webkit-text-size-adjust:100%}\n"
            "details{border-bottom:1px solid var(--cizgi)}summary{list-style:none;padding:12px 0;cursor:pointer}summary::-webkit-details-marker{display:none}\n"
            ".ad{font-weight:600;word-break:break-word}.s,.t{color:var(--soluk);margin-left:6px;font-size:12px;white-space:nowrap}.t{text-transform:uppercase;letter-spacing:.04em}\n"
            "pre{white-space:pre-wrap;word-break:break-word;font:12px/1.5 var(--aile,-apple-system,system-ui,Roboto,sans-serif);color:var(--soluk);margin:0 0 12px}\n"
            "p{margin:0 0 12px;font-size:12px}a{color:var(--vurgu);word-break:break-all}h2{font-size:15px;margin:28px 0 8px}\n"
            ".l{margin:0 0 12px;color:var(--soluk);font-size:12px;line-height:1.5}.l pre{margin:0 0 8px;white-space:pre;word-break:normal;overflow-x:auto;font-family:ui-monospace,Menlo,monospace}.l p,.l .m{margin:0 0 8px;overflow-wrap:anywhere}.l pre.c{white-space:pre;overflow:hidden}.m{display:flex}.m .i{flex:none;min-width:2em;padding-right:.4em}\n"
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
    kok, uyusmaz = checkout_kok(pins)
    if not kok:
        for h in uyusmaz:
            print(f"🔴 {h}")
        print("🔴 pin revision'ındaki SPM checkout klasörü bulunamadı (Xcode'da paketleri çöz ya da --checkouts ver)")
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
        "sayim": {"gomulu": len(gomulu), "spm": len(spm), "baglanmayan": len(s["baglanmayan"]), "uzak": len(s.get("uzak", []))},
        "spm": [{"kimlik": b["kimlik"], "ad": b["ad"], "surum": b["surum"], "lisans": b["lisans"], "metinSha": b["metinSha"]} for b in spm],
        "uzak": [{k: u[k] for k in ("ad", "surum", "lisans", "commit", "kaynak", "adres", "nerede")} for u in s.get("uzak", [])],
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
    for u in kayit.get("uzak", []):
        yer = os.path.join(KOK, u["nerede"])
        if not os.path.exists(yer):
            kirmizi += 1
            satir.append(f"uzak {u['ad']}: `{u['nerede']}` yok")
        elif f'"{u["adres"]}' not in oku(yer):
            kirmizi += 1
            satir.append(f"uzak {u['ad']}: kayıttaki adres `{u['nerede']}`de geçmiyor (commit kodda değişti, kayıt değişmedi?)")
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
    ozet = f"{kayit['sayim']['gomulu']} gömülü · {kayit['sayim']['spm']} SPM (bağlanmayan {kayit['sayim']['baglanmayan']}) · uzak {kayit['sayim'].get('uzak', 0)}"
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
