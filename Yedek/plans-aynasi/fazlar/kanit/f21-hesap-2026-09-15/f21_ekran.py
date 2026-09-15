#!/usr/bin/env python3
# ═══════════════════════════════════════════════════════════════════════════
# F21 EKRAN MATRİSİ (v2) — üretilen her içerik oyuncunun EKRANINA ulaşıyor mu?
# ═══════════════════════════════════════════════════════════════════════════
# Reader (21.264): "bunlardan faydalanmak istiyorum pixel pixel her seyinden".
# v1 VAKUMU (kayıtlı): v1, ajanın ÜZERİNE YAZDIĞI eski ekranları (LFAGame,
# Inventory, DojoHomeView…) kalemin "kendi görünümü" saydı ve 24 kalemi
# "EKRANDA" ilan etti — o ekranlar F21'den önce de ekrandaydı. v2 kuralı:
#   · Bir dosya kalemin ÜRETİMİ sayılır ancak depoya ilk girişi F21 hattının
#     başlangıcından SONRA ise (git ilk ekleme tarihi) ya da hiç kaydedilmemişse.
#   · Hüküm yalnız YENİ tiplere bakar: yeni bir görünüm, uygulamanın kökünden
#     koddan ulaşılan başka bir dosyadan çağrılıyor mu? Yeni bir çekirdek/metin
#     tipi eski bir ekran tarafından kullanılıyor mu?
#   · Yalnız rotadan (MainFlowRouter) çağrılan görünüm için rotanın bir GİRİŞİ
#     (o rotayı açan bir dokunuş) aranır — girişi olmayan rota ölü varıştır.
#   · #Preview blokları, yorumlar ve metinler çağrı SAYILMAZ.
# Statik okuma — sınırı açık: bayrakla kapalı ya da çalışma anında hiç
# açılmayan bir ekran "bağlı" görünebilir. Son söz karedir.
# SALT OKUR. Vakum: kök yok · Swift 0 · F21 başlangıcı okunamadı → çıkış 1.
# ═══════════════════════════════════════════════════════════════════════════
import collections
import datetime
import json
import re
import subprocess
import sys
from pathlib import Path

HOME = Path.home()
RUN = (HOME / ".claude/projects/-Users-ustareader-Documents-CryptoH1-CryptoHighwayServer--claude-"
       "worktrees-kusak-0/087ff8ed-cd6c-4b6e-be53-9e1253a71021/subagents/workflows/wf_95213b5b-0c5")
IOS = HOME / "Documents/CryptoHighwayIOS"
APP = IOS / "CryptoHighway"
SRV = HOME / "Documents/CryptoH1/CryptoHighwayServer/.claude/worktrees/kusak-0"
CP = IOS / "ContentPacks"
ROUTER = APP / "Routing/MainFlowRouter.swift"
CIKTI = HOME / ".claude/jobs/a2aea522/tmp/f21-ekran-ham.md"
ALANLAR = ("input_tokens", "output_tokens", "cache_creation_input_tokens", "cache_read_input_tokens")
AGIRLIK = {"input_tokens": 1.0, "output_tokens": 5.0, "cache_creation_input_tokens": 1.25,
           "cache_read_input_tokens": 0.1}
PAKET_ESLE = {
    "durus-yemini": ["ciplak-zincir"], "sefer-hatti": ["sefer"], "vitrine-seyirci": ["vitrin-seyirci"],
    "kunye-uc-blok": ["kunye-uc-blok", "kunye"], "hazirlik-odasi": ["anteroom"],
    "deneme-ve-dusus-defteri": ["deneme-ve-dusus-defteri", "dusus-defteri"], "koken-muhru": [],
}
SWIFT_YOL = re.compile(r"CryptoHighway/[A-Za-z0-9_/&+.\-]+?\.swift")
TS_YOL = re.compile(r"src/[A-Za-z0-9_/.\-]+?\.ts\b")
DECL = re.compile(r"\b(struct|class|enum|actor|protocol|extension|typealias)\s+([A-Z][A-Za-z0-9_]*)([^{=\n]*)")
IDENT = re.compile(r"\b[A-Z][A-Za-z0-9_]*\b")
BIRINCIL = {"struct", "class", "enum", "actor", "protocol", "typealias"}
ANAHTAR = re.compile(r'^\s*"((?:\\.|[^"\\])+)"\s*=', re.M)


def oku(p):
    try:
        return Path(p).read_text(encoding="utf-8", errors="replace")
    except OSError:
        return ""


def oku_jsonl(p):
    with Path(p).open(encoding="utf-8", errors="replace") as f:
        for s in f:
            s = s.strip()
            if s:
                try:
                    yield json.loads(s)
                except json.JSONDecodeError:
                    continue


def depo_yolu(yol):
    s = str(yol)
    if "/CryptoHighwayIOS/" in s:
        return IOS / s.rsplit("/CryptoHighwayIOS/", 1)[1]
    return Path(s)


def ayikla(t):
    t = re.sub(r'"""[\s\S]*?"""', '""', t)
    t = re.sub(r"/\*[\s\S]*?\*/", " ", t)
    t = re.sub(r"//[^\n]*", " ", t)
    t = re.sub(r'"(?:\\.|[^"\\\n])*"', '""', t)
    parca, i = [], 0
    while True:
        j = t.find("#Preview", i)
        if j < 0:
            parca.append(t[i:])
            break
        parca.append(t[i:j])
        k = t.find("{", j)
        if k < 0:
            i = j + 8
            continue
        derinlik, m = 0, k
        while m < len(t):
            if t[m] == "{":
                derinlik += 1
            elif t[m] == "}":
                derinlik -= 1
                if derinlik == 0:
                    break
            m += 1
        i = m + 1
    return "".join(parca)


def zaman(s):
    try:
        return datetime.datetime.fromisoformat(s.replace("Z", "+00:00"))
    except (ValueError, AttributeError):
        return None


# ── 1 · Swift dizini + kökten ulaşılabilirlik ─────────────────────────────
dosyalar = sorted(p for p in APP.rglob("*.swift") if not any(x.startswith(".") for x in p.relative_to(APP).parts))
if not dosyalar:
    print("🔴 VAKUM — Swift dosyası 0")
    sys.exit(1)
ayikli, bildirim, adlar, kokler = {}, {}, {}, []
birincil_dosya, uzanti_dosya = collections.defaultdict(set), collections.defaultdict(set)
for p in dosyalar:
    t = ayikla(oku(p))
    ayikli[p] = t
    ds = []
    for m in DECL.finditer(t):
        tur, ad, geri = m.group(1), m.group(2), m.group(3)
        ds.append((tur, ad, tur in ("struct", "class", "extension") and bool(re.search(r":[^{]*\bView\b", geri))))
        (birincil_dosya if tur in BIRINCIL else uzanti_dosya)[ad].add(p)
    bildirim[p] = ds
    adlar[p] = set(IDENT.findall(t))
    if "@main" in t:
        kokler.append(p)
if not kokler:
    print("🔴 VAKUM — @main kökü yok")
    sys.exit(1)
tip_dosya = {ad: fs | uzanti_dosya.get(ad, set()) for ad, fs in birincil_dosya.items()}
ulasilan, kuyruk = set(kokler), collections.deque(kokler)
while kuyruk:
    f = kuyruk.popleft()
    for x in adlar[f]:
        for g in tip_dosya.get(x, ()):
            if g not in ulasilan:
                ulasilan.add(g)
                kuyruk.append(g)


def cagiranlar(tip, kendi):
    return sorted(g for g in ulasilan if g != kendi and tip in adlar[g]
                  and tip not in {ad for _, ad, _ in bildirim[g]})


router_satir = ayikli.get(ROUTER, "").splitlines()


router_metin = ayikli.get(ROUTER, "")


def rota_girisi(tip):
    for i, s in enumerate(router_satir):
        if re.search(rf"\b{re.escape(tip)}\s*\(", s):
            for j in range(i, max(-1, i - 10), -1):
                m = re.search(r"case\s+\.(\w+)", router_satir[j])
                if m:
                    vaka = m.group(1)
                    # Giriş iki biçimde olur: vakanın kendisi (`.sefer`) ya da onu açan
                    # yardımcı işlev (`func pushSefer() { … .sefer … }`). v2'nin ilk
                    # koşusu yalnız birincisini aradı; Profil satırlarının çağırdığı
                    # `router.pushSefer()` girişlerini görmedi ve beş sayfayı "girişsiz"
                    # ilan etti. Gövdesi vakayı adıyla anan işlev de bir giriştir.
                    islevler = set()
                    for fm in re.finditer(r"func\s+(\w+)\s*\([^)]*\)[^{]*\{", router_metin):
                        bas, derinlik, k = fm.end(), 1, fm.end()
                        while k < len(router_metin) and derinlik:
                            derinlik += {"{": 1, "}": -1}.get(router_metin[k], 0)
                            k += 1
                        if re.search(rf"\.{vaka}\b", router_metin[bas:k]):
                            islevler.add(fm.group(1))
                    desenler = [rf"\.{vaka}\b"] + [rf"\b{re.escape(f)}\s*\(" for f in islevler]
                    girenler = sorted(g for g in ulasilan if g != ROUTER
                                      and any(re.search(d, ayikli[g]) for d in desenler))
                    return vaka, girenler
    return None, []


canli_anahtar = set()
for p in APP.rglob("*.strings"):
    canli_anahtar |= set(ANAHTAR.findall(oku(p)))

# ── 2 · Günlük + dökümler ─────────────────────────────────────────────────
ajan = {}
for e in oku_jsonl(RUN / "journal.jsonl"):
    aid = e.get("agentId")
    if not aid:
        continue
    a = ajan.setdefault(aid, {"label": "", "durum": "başladı-bitmedi", "sonuc": None})
    if e.get("type") == "started":
        a["label"] = e.get("label") or ""
    elif e.get("type") == "result":
        a["durum"], a["sonuc"] = "bitti", e.get("result")
    elif e.get("type") == "failed":
        a["durum"] = "düştü"

hat_baslangic = None


def dokum(aid):
    global hat_baslangic
    yeni, duz, mesaj = set(), set(), {}
    p = RUN / f"agent-{aid}.jsonl"
    if not p.exists():
        return yeni, duz, 0.0
    for i, e in enumerate(oku_jsonl(p)):
        z = zaman(e.get("timestamp"))
        if z and (hat_baslangic is None or z < hat_baslangic):
            hat_baslangic = z
        if e.get("type") != "assistant":
            continue
        m = e.get("message") or {}
        u = m.get("usage") or {}
        mid = m.get("id") or f"s{i}"
        eski = mesaj.get(mid, {})
        mesaj[mid] = {k: max(int(u.get(k) or 0), int(eski.get(k) or 0)) for k in ALANLAR}
        ic = m.get("content")
        for c in ic if isinstance(ic, list) else []:
            if isinstance(c, dict) and c.get("type") == "tool_use":
                fp = (c.get("input") or {}).get("file_path")
                if fp and c.get("name") == "Write":
                    yeni.add(str(depo_yolu(fp)))
                elif fp and c.get("name") in ("Edit", "MultiEdit"):
                    duz.add(str(depo_yolu(fp)))
    return yeni, duz, sum(v[k] * AGIRLIK[k] for v in mesaj.values() for k in ALANLAR)


kalem = collections.OrderedDict()


def kayit(ad):
    return kalem.setdefault(ad, {"tur": "", "kanal": "sorulmadı", "uretim": [], "yazilan": set(),
                                 "bildirilen": set(), "agirlik": 0.0})


toplam_ag = 0.0
for aid, a in ajan.items():
    lab = a["label"]
    yeni, duz, ag = dokum(aid)
    toplam_ag += ag
    if lab.startswith("hasat:"):
        if isinstance(a["sonuc"], dict):
            for x in a["sonuc"].get("adaylar", []) or []:
                if isinstance(x, dict) and x.get("ad"):
                    kayit(x["ad"])["tur"] = x.get("tur", "")
        continue
    if ":" not in lab:
        continue
    on, arka = lab.split(":", 1)
    k = kayit(re.split(r"[:·]", arka)[0])
    k["agirlik"] += ag
    if on == "kanal" and a["durum"] == "bitti" and isinstance(a["sonuc"], dict):
        k["kanal"] = "GEÇTİ" if a["sonuc"].get("gecti") else "RED"
    elif on in ("üret", "uret"):
        d = a["durum"]
        if d == "bitti" and isinstance(a["sonuc"], dict):
            d = f"bitti:{a['sonuc'].get('durum', '?')}"
            for y in a["sonuc"].get("dosyalar", []) or []:
                if isinstance(y, str):
                    k["bildirilen"] |= {str(IOS / m.group(0)) for m in SWIFT_YOL.finditer(y)}
        k["uretim"].append(d)
        k["yazilan"] |= yeni | duz

if hat_baslangic is None:
    print("🔴 VAKUM — F21 hattının başlangıç anı okunamadı")
    sys.exit(1)

ilk_ekleme_onbellek = {}


def yeni_mi(p):
    if p not in ilk_ekleme_onbellek:
        r = subprocess.run(["git", "-C", str(IOS), "log", "--follow", "--diff-filter=A", "--format=%aI", "--",
                            str(p.relative_to(IOS))], capture_output=True, text=True)
        tarihler = [zaman(s) for s in r.stdout.split() if s]
        tarihler = [t for t in tarihler if t]
        ilk_ekleme_onbellek[p] = min(tarihler) if tarihler else None
    ilk = ilk_ekleme_onbellek[p]
    return ilk is None or ilk >= hat_baslangic


# ── 3 · Kalem kalem hüküm ─────────────────────────────────────────────────
satirlar, sayac = [], collections.Counter()
for ad, k in kalem.items():
    paketler = [x for x in PAKET_ESLE.get(ad, [ad]) if (CP / x).exists() or (CP / f"{x}-content-pack.md").exists()]
    anilan, bekleyen, ts = set(), [], set()
    for pk in paketler:
        kaynaklar = [CP / f"{pk}-content-pack.md"]
        if (CP / pk).is_dir():
            kaynaklar += [f for f in (CP / pk).rglob("*") if f.is_file()]
            bekleyen += sorted((CP / pk).rglob("*.pending"))
        for f in kaynaklar:
            if f.exists() and f.suffix in (".md", ".json", ".txt"):
                metin = oku(f)
                anilan |= {str(IOS / m.group(0)) for m in SWIFT_YOL.finditer(metin)}
                ts |= {str(SRV / m.group(0)) for m in TS_YOL.finditer(metin)}
    kokadlar = {Path(y).name.split(".")[0] for y in k["yazilan"] if y.endswith(".swift")}
    kokadlar |= {f.name.split(".")[0] for f in bekleyen}
    kokadlar = {s for s in kokadlar if len(s) >= 5}
    ilgili = {str(p) for p in dosyalar if any(p.stem.startswith(s) for s in kokadlar)}
    adaylar_ = {Path(y) for y in (k["yazilan"] | anilan | k["bildirilen"] | ilgili) if y.endswith(".swift")}
    app = sorted(p for p in adaylar_ if p.exists() and APP in p.parents)
    yeni_dosya = [p for p in app if yeni_mi(p)]
    eski_dosya = [p for p in app if p not in yeni_dosya]
    yeni_kume = set(yeni_dosya)
    yeni_tip = [(tad, gor, p) for p in yeni_dosya for (tur, tad, gor) in bildirim.get(p, []) if tur in BIRINCIL]
    ekrandaki, baglanan = [], []
    for tad, gor, p in yeni_tip:
        c = cagiranlar(tad, p)
        if gor and c:
            ekrandaki.append((tad, c))
        elif not gor:
            eski_c = [g for g in c if g not in yeni_kume]
            if eski_c:
                baglanan.append((tad, eski_c))
    girisler = []
    for tad, c in ekrandaki:
        if all(g == ROUTER for g in c):
            vaka, girenler = rota_girisi(tad)
            girisler.append((tad, vaka, girenler))
    olu_rota = [g for g in girisler if not g[2]]
    kod_yamasi = [f for f in bekleyen if f.name.endswith(".swift.pending")]
    dize_dosya = [f for f in bekleyen if f not in kod_yamasi]
    bekleyen_anahtar = set().union(*[set(ANAHTAR.findall(oku(f))) for f in dize_dosya]) if dize_dosya else set()
    canli = bekleyen_anahtar & canli_anahtar
    sunucu = sorted({Path(y) for y in (k["yazilan"] | ts) if y.endswith(".ts") and Path(y).exists()
                     and SRV in Path(y).parents})
    if ekrandaki and len(olu_rota) < len(ekrandaki):
        hukum = "✅ EKRANDA"
    elif ekrandaki:
        hukum = "🟡 ROTASI VAR · GİRİŞİ YOK"
    elif baglanan:
        hukum = "✅ ESKİ BİR EKRANA BAĞLANDI"
    elif any(g for _, g, _ in yeni_tip):
        hukum = "🟡 GÖRÜNÜM YAZILDI · HİÇBİR EKRAN ÇAĞIRMIYOR"
    elif yeni_dosya:
        hukum = "🟠 ÇEKİRDEK/METİN YAZILDI · EKRAN KULLANMIYOR"
    elif eski_dosya:
        hukum = "✏️ YALNIZ ESKİ DOSYALARA DOKUNDU"
    else:
        hukum = "⚪ iOS DOSYASI YOK"
    sayac[hukum] += 1
    satirlar.append(dict(ad=ad, k=k, paket=paketler, yeni=yeni_dosya, eski=eski_dosya, ekrandaki=ekrandaki,
                         baglanan=baglanan, girisler=girisler, kod_yamasi=kod_yamasi,
                         anahtar=(len(canli), len(bekleyen_anahtar)), sunucu=sunucu, hukum=hukum))

rel = lambda p: str(p).replace(str(IOS) + "/", "").replace(str(SRV) + "/", "sunucu:")
L = ["# F21 EKRAN MATRİSİ v2 — ham (salt okur, tmp)\n",
     f"Swift {len(dosyalar)} · kök {', '.join(rel(p) for p in kokler)} · kökten ulaşılan {len(ulasilan)} · "
     f"canlı dize anahtarı {len(canli_anahtar)} · F21 hattı başlangıcı {hat_baslangic.isoformat()}\n",
     "## Özet\n"]
for h, n in sayac.most_common():
    L.append(f"- {h}: **{n}**")
L.append("\n## Kalem kalem\n")
L.append("| kalem | tür | kanal | üretim | harcama payı | hüküm | yeni iOS dosyası | dize canlıda | sunucu dosyası |")
L.append("|---|---|---|---|---|---|---|---|---|")
for s in sorted(satirlar, key=lambda s: -s["k"]["agirlik"]):
    k = s["k"]
    pay = f"{100 * k['agirlik'] / toplam_ag:.1f}%" if toplam_ag else "?"
    a_c, a_t = s["anahtar"]
    L.append(f"| **{s['ad']}** | {k['tur']} | {k['kanal']} | {', '.join(k['uretim']) or '—'} | {pay} | {s['hukum']} | "
             f"{len(s['yeni'])} | {a_c}/{a_t} | {len(s['sunucu'])} |")
L.append("\n## Ayrıntı\n")
for s in sorted(satirlar, key=lambda s: s["ad"]):
    L.append(f"\n### {s['ad']} — {s['hukum']}\n")
    for p in s["yeni"]:
        tipler = [f"{t}{' (görünüm)' if g else ''}" for (tr, t, g) in bildirim.get(p, []) if tr in BIRINCIL]
        L.append(f"- yeni: `{rel(p)}` — {', '.join(tipler) or 'tip yok'}")
    for tad, c in s["ekrandaki"]:
        L.append(f"  - ✅ `{tad}` ← " + ", ".join(f"`{rel(g)}`" for g in c[:4]) + (" …" if len(c) > 4 else ""))
    for tad, vaka, girenler in s["girisler"]:
        L.append(f"  - rota `.{vaka}` ← giriş: " + (", ".join(f"`{rel(g)}`" for g in girenler[:4]) if girenler else "**YOK**"))
    for tad, c in s["baglanan"]:
        L.append(f"  - ↪ `{tad}` eski ekranda kullanılıyor: " + ", ".join(f"`{rel(g)}`" for g in c[:3]))
    if s["eski"]:
        L.append("- dokunulan eski dosyalar: " + ", ".join(f"`{rel(p)}`" for p in s["eski"][:6]))
    a_c, a_t = s["anahtar"]
    if a_t:
        L.append(f"- bekleyen dize anahtarı {a_t} · canlı dosyada olan {a_c}")
    for f in s["kod_yamasi"]:
        L.append(f"- bekleyen KOD yaması: `{rel(f)}`")
    if s["sunucu"]:
        L.append(f"- sunucu dosyası {len(s['sunucu'])}: " + ", ".join(f"`{rel(p)}`" for p in s["sunucu"][:5]))
CIKTI.write_text("\n".join(L) + "\n", encoding="utf-8")
print(f"Swift {len(dosyalar)} · ulaşılan {len(ulasilan)} · kalem {len(satirlar)} · başlangıç {hat_baslangic.isoformat()}")
for h, n in sayac.most_common():
    print(f"  {n:>3}  {h}")
print(f"yazıldı: {CIKTI}")
