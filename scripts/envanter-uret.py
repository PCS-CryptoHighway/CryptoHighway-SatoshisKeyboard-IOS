#!/usr/bin/env python3
# ═══════════════════════════════════════════════════════════════════════════
# ENVANTER ÜRETİCİ — "her şeyin tam listesi" (hüküm 21.264)
# ═══════════════════════════════════════════════════════════════════════════
# Reader: "Tüm planlarım, artifactlerim, memoryler, motorlar, talepler,
# istekler, talimatlar, kurallar, üretim gereken yeni ve tüm içerikler
# bunların hepsi Toplam sayıları ver bana isimleriyle birlikte isimlerin
# içindeki içerikleri de bilgi olarak altına yaz liste istiyorum."
#
# Diskten SAYAR ve ADIYLA yazar; tahmin yok. Her bölümün başında NEREDEN
# sayıldığı yazılır. Okunamayan kaynak "OKUNAMADI" diye yazılır ve SIFIR
# SAYILMAZ (sonda listelenir, çıkış 1).
#
# İlk koşunun üç ölçüm hatası düzeltildi (2026-09-15, aynı gün):
#   · nöbet sayısı 361 çıktı, suitin kendisi 332 der — keşif deseni docstring
#     ve yorumda da aranmıştı. Artık nobetler.sh'ın KENDİ kuralı: üç-tırnaklı
#     bloklar atılır, desen satırda `#` öncesinde geçmek zorunda.
#   · F21 adayı 51 çıktı, gerçek 36 — çürütme etiketleri `·` ile ayrılıyor,
#     her mercek ayrı kalem sanıldı.
#   · alt-faz 617 çıktı, indeksin kendisi 375 der — TABLO 2/3/4 satırları da
#     sayılmıştı. Artık yalnız TABLO 1 ve `N.N` biçimli kimlikler.
#
# Çıktı: ENVANTER.md (depo kökü) + isteğe bağlı --json <yol> (yapısal döküm).
# Salt okur — bu iki çıktı dışında hiçbir dosyaya yazmaz.
# Artifact listesi diskte değil claude.ai'dedir: scripts/envanter-artifactler.json
# (elle tazelenir; okunduğu tarih dosyanın içinde yazılı).
#
# Kullanım:  python3 scripts/envanter-uret.py [--json /yol/envanter.json]
# ═══════════════════════════════════════════════════════════════════════════
import collections
import datetime
import json
import re
import sys
from pathlib import Path

HOME = Path.home()
IOS = HOME / "Documents/CryptoHighwayIOS"
SRV = HOME / "Documents/CryptoH1/CryptoHighwayServer/.claude/worktrees/kusak-0"
PLANS = HOME / ".claude/plans"
GLOBAL = HOME / ".claude"
PROJECTS = HOME / ".claude/projects"
F21_GUNLUK = (PROJECTS / "-Users-ustareader-Documents-CryptoH1-CryptoHighwayServer--claude-"
              "worktrees-kusak-0/087ff8ed-cd6c-4b6e-be53-9e1253a71021/subagents/workflows/"
              "wf_95213b5b-0c5/journal.jsonl")
ARTIFACT_JSON = IOS / "scripts/envanter-artifactler.json"
CIKTI = IOS / "ENVANTER.md"
# Nöbet keşif deseni parçalı yazılır: bu dosya kendi desenini taşımasın.
KESIF = "sys.exit(" + "main())"

okunamayan = []


def oku(p):
    try:
        return Path(p).read_text(encoding="utf-8", errors="replace")
    except OSError as e:
        okunamayan.append(f"{p} — {e.strerror or e}")
        return None


def temizle(s, n=170):
    s = re.sub(r"\[([^\]]+)\]\([^)]+\)", r"\1", s or "")
    s = re.sub(r"[`*_#|]", "", s)
    s = s.lstrip("> -").strip()
    s = " ".join(s.split())
    return (s[: n - 1] + "…") if len(s) > n else s


def frontmatter(metin):
    if not metin.startswith("---"):
        return {}, metin
    kapanis = metin.find("\n---", 3)
    if kapanis < 0:
        return {}, metin
    fm = {}
    for satir in metin[3:kapanis].splitlines():
        m = re.match(r"^\s*([A-Za-z_]+):\s*(.*)$", satir)
        if m and m.group(2):
            fm[m.group(1)] = m.group(2).strip().strip('"')
    return fm, metin[kapanis + 4:]


def md_ozet(metin):
    """(başlık, ilk anlamlı satır) — başlık yoksa '(başlıksız)'."""
    _, govde = frontmatter(metin)
    if govde.lstrip().startswith('{"'):
        return "(ajan dökümü)", "JSON satırları — bir ajanın ham konuşma kaydı; okunur bir belge değil"
    baslik, ilk = None, None
    for satir in govde.splitlines():
        st = satir.strip()
        if not st or set(st) <= set("-=|:> "):
            continue
        if st.startswith("#"):
            if baslik is None:
                baslik = temizle(st.lstrip("#"), 140)
            continue
        if st.startswith("<!--"):
            continue
        ilk = temizle(st)
        if ilk:
            break
    return baslik or "(başlıksız)", ilk or ""


def satir_sayisi(metin):
    return metin.count("\n") + (0 if metin.endswith("\n") or not metin else 1)


def kod_basligi(metin):
    """Betik/nöbet dosyasının ilk açıklama satırı (docstring ya da yorum)."""
    for satir in metin.splitlines()[:40]:
        st = satir.strip()
        if not st or st.startswith("#!") or set(st) <= set('#="\'-═─ '):
            continue
        if st.startswith(('"""', "'''")):
            st = st[3:]
            if not st:
                continue
        if st.startswith(("#", "//", "*", "/*")):
            st = st.lstrip("#/* ").strip()
            if not st or set(st) <= set("=─═- "):
                continue
        if st.startswith(("import ", "from ", "set -", "const ", "use strict")):
            break
        return temizle(st, 150)
    return ""


def kesif_nobeti(metin):
    """nobetler.sh'ın keşif kuralının birebir karşılığı: üç-tırnaklı bloklar
    atılır (satırdaki üç-tırnak sayısı tek ise blok durumu değişir, çift ise
    satır atılır); desen satırda `#` öncesinde geçmek zorunda."""
    icerde = False
    for satir in metin.splitlines():
        n = satir.count('"""') + satir.count("'''")
        if icerde:
            if n % 2 == 1:
                icerde = False
            continue
        if n % 2 == 1:
            icerde = True
            continue
        if n >= 2:
            continue
        if KESIF in satir.split("#", 1)[0]:
            return True
    return False


D = {}          # yapısal döküm
OZET = []       # (kategori, sayı, nereden)
L = []          # ENVANTER.md satırları


def bolum(baslik, nereden):
    L.append(f"\n---\n\n## {baslik}\n")
    L.append(f"> Nereden sayıldı: {nereden}\n")


# ── 1 · PLANLAR ────────────────────────────────────────────────────────────
plan_md, plan_diger, plan_alt = [], [], {}
if PLANS.exists():
    for p in sorted(PLANS.glob("*.md")):
        m = oku(p)
        if m is None:
            continue
        b, i = md_ozet(m)
        plan_md.append({"ad": p.name, "satir": satir_sayisi(m), "baslik": b, "icerik": i})
    for p in sorted(x for x in PLANS.iterdir() if x.is_file() and x.suffix != ".md"
                    and not x.name.startswith(".")):
        kayit = {"ad": p.name, "bayt": p.stat().st_size}
        if p.suffix == ".jsonl":
            m = oku(p)
            kayit["kayit"] = sum(1 for s in (m or "").splitlines() if s.strip())
        plan_diger.append(kayit)
    for d in sorted(x for x in PLANS.iterdir() if x.is_dir() and not x.name.startswith(".")):
        liste = []
        for p in sorted(x for x in d.rglob("*") if x.is_file() and not x.name.startswith(".")):
            kayit = {"ad": str(p.relative_to(PLANS)), "bayt": p.stat().st_size}
            if p.suffix in (".md", ".txt"):
                m = oku(p)
                if m is not None:
                    kayit["baslik"], kayit["icerik"] = md_ozet(m)
            liste.append(kayit)
        plan_alt[d.name] = liste
else:
    okunamayan.append(f"{PLANS} — yok")
D["planlar"] = {"md": plan_md, "diger": plan_diger, "alt": plan_alt}
plan_toplam = len(plan_md) + len(plan_diger) + sum(len(v) for v in plan_alt.values())
OZET.append(("Plan belgesi (plans kökündeki .md)", len(plan_md), "~/.claude/plans/*.md"))
OZET.append(("Plans klasöründeki TÜM dosyalar", plan_toplam, "~/.claude/plans (git ve gizli dosyalar hariç)"))

bolum(f"1 · PLANLAR — {len(plan_md)} plan belgesi · klasörde toplam {plan_toplam} dosya",
      "`~/.claude/plans/` (kök .md dosyaları + alt klasörler; `.git` ve gizli dosyalar hariç)")
L.append("| # | plan | satır | içinde ne var |")
L.append("|---|---|---|---|")
for n, x in enumerate(plan_md, 1):
    L.append(f"| {n} | **{x['ad']}** — {x['baslik']} | {x['satir']} | {x['icerik']} |")
L.append("\n**Kökteki öteki dosyalar:**\n")
for x in plan_diger:
    ek = f" · **{x['kayit']} kayıt**" if "kayit" in x else ""
    L.append(f"- `{x['ad']}` — {x['bayt'] // 1024} KB{ek}")
for ad, liste in plan_alt.items():
    L.append(f"\n**Alt klasör `{ad}/` — {len(liste)} dosya:**\n")
    for x in liste:
        ek = f" — {x['baslik']}: {x.get('icerik', '')}" if "baslik" in x else ""
        L.append(f"- `{x['ad']}` ({x['bayt'] // 1024} KB){ek}")

# ── 2 · ARTIFACTLER ────────────────────────────────────────────────────────
artifactler, artifact_tarih = [], None
if ARTIFACT_JSON.exists():
    ham = oku(ARTIFACT_JSON)
    try:
        veri = json.loads(ham or "{}")
        artifactler = veri.get("artifactler", [])
        artifact_tarih = veri.get("okundu")
    except json.JSONDecodeError as e:
        okunamayan.append(f"{ARTIFACT_JSON} — JSON bozuk: {e}")
else:
    okunamayan.append(f"{ARTIFACT_JSON} — yok (artifact listesi elle tazelenir)")
D["artifactler"] = artifactler
OZET.append(("Artifact (claude.ai'de yayınlanmış sayfa)", len(artifactler),
             f"claude.ai listesi · okundu {artifact_tarih or '?'}"))
bolum(f"2 · ARTIFACTLER — {len(artifactler)} sayfa",
      f"claude.ai artifact listesi (`scripts/envanter-artifactler.json`, okundu {artifact_tarih or '?'})")
L.append("| # | sayfa | son güncelleme | içinde ne var |")
L.append("|---|---|---|---|")
for n, a in enumerate(artifactler, 1):
    L.append(f"| {n} | {a.get('favicon', '')} **{a.get('baslik', '?')}** | {a.get('guncelleme', '?')} | "
             f"{a.get('icerik', '')} |")

# ── 3 · HAFIZA ─────────────────────────────────────────────────────────────
ONEKLER = ("user", "feedback", "project", "reference", "glossary")
hafiza = []
for d in sorted(PROJECTS.glob("*/memory")):
    for p in sorted(d.glob("*.md")):
        if p.name == "MEMORY.md":
            continue
        m = oku(p)
        if m is None:
            continue
        fm, _ = frontmatter(m)
        tur = next((t for t in ONEKLER if p.name.startswith(t + "_")), None) or fm.get("type") or "diğer"
        if tur not in ONEKLER:
            tur = "diğer"
        if fm.get("description"):
            aciklama = temizle(fm["description"], 220)
        else:
            b, i = md_ozet(m)
            aciklama = f"{b}: {i}" if b != "(başlıksız)" else i
        hafiza.append({"dizin": d.parent.name, "ad": p.name, "tur": tur, "aciklama": aciklama})
D["hafiza"] = hafiza
TUR_AD = {"user": "SEN — kim olduğun, vizyonun", "feedback": "BANA VERDİĞİN KURALLAR ve düzeltmeler",
          "project": "YÜRÜYEN İŞ + inmiş sistemler", "reference": "BAŞVURU — nereye bakılır",
          "glossary": "SÖZLÜK — kanonik adlar", "diğer": "öteki notlar (ikinci hafıza dizini)"}
tur_say = collections.Counter(h["tur"] for h in hafiza)
OZET.append(("Hafıza notu", len(hafiza), f"{len(set(h['dizin'] for h in hafiza))} hafıza dizini · "
             + " · ".join(f"{t} {n}" for t, n in tur_say.most_common())))
bolum(f"3 · HAFIZA — {len(hafiza)} not",
      "`~/.claude/projects/*/memory/*.md` (her dizinin indeksi `MEMORY.md` sayılmadı; tür dosya adının önekinden)")
for tur in ONEKLER + ("diğer",):
    grup = [h for h in hafiza if h["tur"] == tur]
    if not grup:
        continue
    L.append(f"\n### {tur} — {TUR_AD.get(tur, tur)} ({len(grup)})\n")
    for h in grup:
        dz = "" if h["dizin"].endswith("CryptoHighwayServer") else f" *(dizin: {h['dizin']})*"
        L.append(f"- **{h['ad'][:-3]}**{dz} — {h['aciklama']}")

# ── 4 · MOTORLAR ───────────────────────────────────────────────────────────
motor_belge = []
adaylar = [GLOBAL / "CLAUDE.md", GLOBAL / "MOTOR-SABLONU.md"]
for kok in (IOS, SRV):
    adaylar += sorted(kok.glob("*.md"))
for durum in sorted((HOME / "Documents").glob("*/DURUM.md")) + sorted((HOME / "Documents").glob("*/*/DURUM.md")):
    kok = durum.parent
    if kok in (IOS, SRV) or "worktrees" in str(kok):
        continue
    adaylar += sorted(kok.glob("*.md"))
goruldu = set()
for p in adaylar:
    if p in goruldu or not p.exists():
        continue
    goruldu.add(p)
    m = oku(p)
    if m is None:
        continue
    b, i = md_ozet(m)
    yer = ("~/.claude" if p.parent == GLOBAL else
           "oyun (iOS)" if p.parent == IOS else
           "sunucu" if p.parent == SRV else str(p.parent).replace(str(HOME), "~"))
    motor_belge.append({"yer": yer, "ad": p.name, "satir": satir_sayisi(m), "baslik": b, "icerik": i})
ALET_ADLARI = {"nobetler.sh", "kapilar.sh", "sirada.py", "defter_kur.py", "defter_kapisi.py",
               "damgala.py", "indeks_kapisi.py", "kaynak_haritasi_kapisi.py", "plan-aynala.sh",
               "device-deploy.sh", "teslim-bekle.sh", "testflight.sh", "sim-probe.sh",
               "deploy.sh", "push-verify.sh", "envanter-uret.py", "alt-kare.sh",
               "tazelik-kapisi.sh", "test-izole.sh"}
motor_alet = []
for kok, alt in ((IOS, ("tools", "scripts")), (SRV, ("tools", "scripts"))):
    for a in alt:
        k = kok / a
        if not k.exists():
            continue
        for p in sorted(k.rglob("*")):
            if p.name in ALET_ADLARI and p.is_file() and "node_modules" not in p.parts:
                m = oku(p)
                motor_alet.append({"yer": "oyun (iOS)" if kok == IOS else "sunucu",
                                   "ad": str(p.relative_to(kok)), "aciklama": kod_basligi(m or "")})
D["motorlar"] = {"belge": motor_belge, "alet": motor_alet}
OZET.append(("Motor belgesi (anayasa · save point · defter · cevap · harita)", len(motor_belge),
             "~/.claude + oyun + sunucu depolarının kökündeki .md"))
OZET.append(("Motor aleti (kapı · nöbet koşucusu · teslim · ayna)", len(motor_alet),
             "tools/ + scripts/ içinde adıyla bilinen çalışan araçlar"))
bolum(f"4 · MOTORLAR — {len(motor_belge)} belge · {len(motor_alet)} çalışan alet",
      "global `~/.claude/*.md` · oyun ve sunucu depolarının kök `.md` dosyaları · `tools/` `scripts/` içindeki adıyla bilinen araçlar")
L.append("| yer | belge | satır | içinde ne var |")
L.append("|---|---|---|---|")
for x in motor_belge:
    L.append(f"| {x['yer']} | **{x['ad']}** — {x['baslik']} | {x['satir']} | {x['icerik']} |")
L.append("\n**Çalışan motor aletleri:**\n")
for x in motor_alet:
    L.append(f"- *{x['yer']}* `{x['ad']}` — {x['aciklama']}")

# ── 5 · TALEPLER / İSTEKLER ────────────────────────────────────────────────
talepler = []
for kok, yer in ((IOS, "oyun (iOS)"), (SRV, "sunucu")):
    m = oku(kok / "CEVAPLAR.md")
    if m is None:
        continue
    for satir in m.splitlines():
        if satir.startswith("## "):
            talepler.append({"yer": yer, "baslik": temizle(satir[3:], 180)})
piksel_talep = []
tj = PLANS / "piksel/talepler.json"
if tj.exists():
    try:
        veri = json.loads(oku(tj) or "null")
        liste = veri if isinstance(veri, list) else next(
            (v for v in (veri or {}).values() if isinstance(v, list)), [])
        for x in liste:
            if isinstance(x, dict):
                kimlik = x.get("id") or x.get("kimlik") or x.get("kod") or ""
                metin = next((x[k] for k in ("talep", "baslik", "metin", "ad", "cumle", "söz", "soz")
                              if isinstance(x.get(k), str)), "")
                if not metin:
                    metin = next((v for v in x.values() if isinstance(v, str) and v != kimlik), "")
                piksel_talep.append({"id": str(kimlik), "metin": temizle(metin, 200)})
    except json.JSONDecodeError as e:
        okunamayan.append(f"{tj} — JSON bozuk: {e}")
D["talepler"] = {"cevaplar": talepler, "piksel": piksel_talep}
OZET.append(("Talep / soru (CEVAPLAR'da cevaplanan her mesajın)", len(talepler),
             "oyun + sunucu CEVAPLAR.md `## ` girdileri"))
OZET.append(("Kayıtlı talep (piksel/talepler.json)", len(piksel_talep), "~/.claude/plans/piksel/talepler.json"))
bolum(f"5 · TALEPLER ve İSTEKLER — {len(talepler)} cevaplanmış mesaj · {len(piksel_talep)} kayıtlı talep",
      "`CEVAPLAR.md` (oyun + sunucu; her `## ` bir mesajın cevabı, en yeni üstte) · `plans/piksel/talepler.json`")
for yer in ("oyun (iOS)", "sunucu"):
    grup = [t for t in talepler if t["yer"] == yer]
    L.append(f"\n### {yer} CEVAPLAR — {len(grup)}\n")
    for n, t in enumerate(grup, 1):
        L.append(f"{n}. {t['baslik']}")
if piksel_talep:
    L.append(f"\n### kayıtlı talepler — {len(piksel_talep)}\n")
    for t in piksel_talep:
        L.append(f"- **{t['id']}** — {t['metin']}")

# ── 6 · TALİMATLAR ─────────────────────────────────────────────────────────
talimat_hukum = []
m = oku(IOS / "HUKUM-DEFTERI.md")
if m is not None:
    for blok in re.split(r"\n(?=##+ )", m):
        ilk = blok.splitlines()[0] if blok else ""
        if ilk.startswith("### ") or re.match(r"^## T\d+", ilk):
            govde = next((temizle(s) for s in blok.splitlines()[1:] if s.strip() and not s.startswith("#")), "")
            talimat_hukum.append({"yer": "oyun (iOS)", "baslik": temizle(ilk.lstrip("#"), 140), "icerik": govde})
m = oku(SRV / "HUKUM-DEFTERI.md")
if m is not None:
    for blok in re.split(r"\n(?=## )", m):
        ilk = blok.splitlines()[0] if blok else ""
        if re.match(r"^## (T\d+|\d+\.\d+)", ilk):
            govde = next((temizle(s) for s in blok.splitlines()[1:]
                          if s.strip() and not s.startswith("#")), "")
            talimat_hukum.append({"yer": "sunucu", "baslik": temizle(ilk[3:], 140), "icerik": govde})
defter = []
m = oku(PLANS / "defter-hukumleri.jsonl")
if m is not None:
    for s in m.splitlines():
        if not s.strip():
            continue
        try:
            k = json.loads(s)
        except json.JSONDecodeError:
            okunamayan.append("defter-hukumleri.jsonl — bozuk satır")
            continue
        defter.append({"indeks": str(k.get("indeks", "?")), "tarih": k.get("tarih", ""),
                       "baslik": temizle(str(k.get("baslik", "")), 160)})
D["talimatlar"] = {"hukum_defteri": talimat_hukum, "defter": defter}
OZET.append(("Talimat (HUKUM-DEFTERI'nde senin cümlelerinle)", len(talimat_hukum),
             "oyun + sunucu HUKUM-DEFTERI.md bölümleri"))
OZET.append(("Hüküm (her turun kaydı, gerekçesiyle)", len(defter), "~/.claude/plans/defter-hukumleri.jsonl"))
bolum(f"6 · TALİMATLAR — {len(talimat_hukum)} talimat · {len(defter)} hüküm",
      "`HUKUM-DEFTERI.md` (oyun + sunucu) · `~/.claude/plans/defter-hukumleri.jsonl`")
L.append("\n### senin talimatların (HUKUM-DEFTERI)\n")
for t in talimat_hukum:
    L.append(f"- *{t['yer']}* **{t['baslik']}** — {t['icerik']}")
L.append(f"\n### hüküm defteri — {len(defter)} kayıt (en yeni altta)\n")
onceki_ana = None
for h in defter:
    ana = h["indeks"].split(".")[0]
    if ana != onceki_ana:
        L.append(f"\n**{ana}.x**\n")
        onceki_ana = ana
    L.append(f"- `{h['indeks']}` {h['tarih']} — {h['baslik']}")

# ── 7 · KURALLAR ───────────────────────────────────────────────────────────
yasak, dokunulmaz = [], []
m = oku(IOS / "HUKUM-DEFTERI.md")
if m is not None:
    for ad, hedef in (("YASAKLAR", yasak), ("DOKUNULMAZLAR", dokunulmaz)):
        blok = re.search(rf"^## {ad}.*?$(.*?)(?=^## |\Z)", m, re.S | re.M)
        for s in (blok.group(1).splitlines() if blok else []):
            if re.match(r"^\d+\.\s", s.strip()):
                hedef.append({"yer": "oyun (iOS)", "kural": temizle(re.sub(r"^\d+\.\s*", "", s.strip()), 220)})
m = oku(SRV / "HUKUM-DEFTERI.md")
if m is not None:
    for ad, hedef in (("YASAKLAR", yasak), ("DOKUNULMAZLAR", dokunulmaz)):
        blok = re.search(rf"^# \S+ {ad}.*?$(.*?)(?=^# |\Z)", m, re.S | re.M)
        for s in (blok.group(1).splitlines() if blok else []):
            h = [c.strip() for c in s.strip().strip("|").split("|")]
            if len(h) >= 3 and h[0].isdigit():
                hedef.append({"yer": "sunucu", "kural": temizle(f"{h[1]} — {h[2]}", 240)})
cit = []
m = oku(SRV / "CLAUDE.md")
if m is not None:
    blok = re.search(r"^## Güvenlik çiti.*?$(.*?)(?=^## |\Z)", m, re.S | re.M)
    for s in (blok.group(1).splitlines() if blok else []):
        if s.startswith("- "):
            cit.append(temizle(s[2:], 240))
nobet_ios, yardimci_sayisi = [], 0
for p in sorted((IOS / "tools").rglob("*.py")):
    rel = p.relative_to(IOS / "tools")
    if "__pycache__" in p.parts or any(x.startswith(".") for x in rel.parts[:-1]):
        continue
    m = oku(p)
    if m and kesif_nobeti(m):
        nobet_ios.append({"ad": str(rel), "aciklama": kod_basligi(m)})
    else:
        yardimci_sayisi += 1
nobet_srv = []
k = SRV / "tools/nobet"
if k.exists():
    for p in sorted(x for x in k.rglob("*") if x.is_file() and "yedek" not in x.parts
                    and not any(y.startswith(".") for y in x.relative_to(k).parts)):
        if p.suffix not in (".py", ".ts", ".sh", ".js", ".mjs"):
            continue
        m = oku(p)
        nobet_srv.append({"ad": str(p.relative_to(k)), "aciklama": kod_basligi(m or "")})
kural_hafiza = sum(1 for h in hafiza if h["tur"] == "feedback")
D["kurallar"] = {"yasak": yasak, "dokunulmaz": dokunulmaz, "guvenlik_citi": cit,
                 "nobet_ios": nobet_ios, "nobet_sunucu": nobet_srv}
OZET.append(("Kural — YASAK (bir daha denenmez)", len(yasak), "oyun + sunucu HUKUM-DEFTERI.md"))
OZET.append(("Kural — DOKUNULMAZ (bozulamaz)", len(dokunulmaz), "oyun + sunucu HUKUM-DEFTERI.md"))
OZET.append(("Kural — güvenlik çiti", len(cit), "sunucu CLAUDE.md"))
OZET.append(("Kural — bana verdiğin düzeltme notları", kural_hafiza, "hafıza `feedback_` notları (3. bölümde adıyla)"))
OZET.append(("Kural — makineye çevrilmiş (oyun nöbeti)", len(nobet_ios),
             f"oyun `tools/**/*.py` — nobetler.sh'ın kendi keşif kuralıyla · nöbet olmayan yardımcı {yardimci_sayisi}"))
OZET.append(("Kural — makineye çevrilmiş (sunucu nöbet aleti)", len(nobet_srv), "sunucu `tools/nobet/` (yedekler hariç)"))
bolum(f"7 · KURALLAR — {len(yasak)} yasak · {len(dokunulmaz)} dokunulmaz · {len(cit)} güvenlik çiti · "
      f"{len(nobet_ios)} + {len(nobet_srv)} nöbet",
      "`HUKUM-DEFTERI.md` (YASAKLAR / DOKUNULMAZLAR) · sunucu `CLAUDE.md` güvenlik çiti · nöbet dosyaları")
for ad, liste in (("YASAKLAR", yasak), ("DOKUNULMAZLAR", dokunulmaz)):
    L.append(f"\n### {ad} — {len(liste)}\n")
    for n, x in enumerate(liste, 1):
        L.append(f"{n}. *{x['yer']}* — {x['kural']}")
L.append(f"\n### Güvenlik çiti — {len(cit)}\n")
for n, x in enumerate(cit, 1):
    L.append(f"{n}. {x}")
L.append(f"\n### Oyun nöbetleri — {len(nobet_ios)} (her biri bir kuralı makineye çevirir)\n")
for x in nobet_ios:
    L.append(f"- `{x['ad']}` — {x['aciklama']}")
L.append(f"\n### Sunucu nöbet aletleri — {len(nobet_srv)}\n")
for x in nobet_srv:
    L.append(f"- `{x['ad']}` — {x['aciklama']}")

# ── 8 · ÜRETİM GEREKEN İÇERİKLER ───────────────────────────────────────────
f21 = collections.OrderedDict()
if F21_GUNLUK.exists():
    etiket, sonuc = {}, {}
    for s in (oku(F21_GUNLUK) or "").splitlines():
        try:
            e = json.loads(s)
        except json.JSONDecodeError:
            continue
        if e.get("type") == "started":
            etiket[e.get("agentId")] = e.get("label") or ""
        elif e.get("type") == "result":
            sonuc[e.get("agentId")] = e.get("result")
    for aid, r in sonuc.items():
        if etiket.get(aid, "").startswith("hasat:") and isinstance(r, dict):
            for a in r.get("adaylar", []) or []:
                if isinstance(a, dict) and a.get("ad"):
                    f21.setdefault(a["ad"], {"tur": a.get("tur", ""),
                                             "ilke": temizle(str(a.get("ilke", "")), 200),
                                             "kanal": "sorulmadı", "uretim": []})
    for aid, r in sonuc.items():
        lab = etiket.get(aid, "")
        if ":" not in lab or not isinstance(r, dict):
            continue
        on, arka = lab.split(":", 1)
        if on not in ("kanal", "üret", "uret"):
            continue
        x = f21.setdefault(re.split(r"[:·]", arka)[0], {"tur": "", "ilke": "", "kanal": "sorulmadı", "uretim": []})
        if on == "kanal":
            x["kanal"] = "GEÇTİ" if r.get("gecti") else f"RED — {temizle(str(r.get('red_gerekcesi', '')), 140)}"
        else:
            x["uretim"].append(temizle(str(r.get("durum", "?")), 40))
else:
    okunamayan.append(f"{F21_GUNLUK} — yok (F21 aday listesi okunamadı)")
paketler = []
for p in sorted((IOS / "ContentPacks").glob("*-content-pack.md")):
    m = oku(p)
    if m is None:
        continue
    b, i = md_ozet(m)
    dm = re.search(r"DURUM:\s*\**\s*`?([A-ZÇĞİÖŞÜ][A-ZÇĞİÖŞÜ0-9_-]+)", m)
    paketler.append({"ad": p.name.replace("-content-pack.md", ""), "baslik": b,
                     "durum": dm.group(1) if dm else "(yazılı değil)"})
altfaz = []
m = oku(PLANS / "fazlar/00-INDEKS.md")
if m is not None:
    tablo1 = re.search(r"^## TABLO 1.*?$(.*?)(?=^## )", m, re.S | re.M)
    faz = None
    for s in (tablo1.group(1).splitlines() if tablo1 else []):
        if s.startswith("### F"):
            faz = temizle(s[4:], 60)
        elif s.startswith("| ") and faz:
            h = [c.strip() for c in s.strip().strip("|").split("|")]
            if len(h) >= 3 and re.match(r"^\d+\.\d+$", h[0]):
                durum = temizle(h[2], 200).upper()
                sinif = next((c for c in ("KAPANDI-KARARLA", "KANITLI·KOD İNMİŞ", "KOD İNMİŞ", "KANITLI",
                                          "İNMİŞ", "READER-EL", "PARK", "AÇIK", "ÖLÇÜLMEDİ")
                              if durum.startswith(c)), "diğer")
                altfaz.append({"faz": faz, "id": h[0], "ad": temizle(h[1], 120), "sinif": sinif})
    if not tablo1:
        okunamayan.append("fazlar/00-INDEKS.md — TABLO 1 bölümü bulunamadı")
D["icerik"] = {"f21": f21, "paketler": paketler, "altfaz": altfaz}
sinif_say = collections.Counter(a["sinif"] for a in altfaz)
acik_siniflar = ("ÖLÇÜLMEDİ", "AÇIK", "PARK", "READER-EL", "diğer")
acik = [a for a in altfaz if a["sinif"] in acik_siniflar]
OZET.append(("İçerik adayı (F21 — 228 ekrandan hasat)", len(f21), "F21 üretim hattı günlüğü"))
OZET.append(("İçerik paketi (üretilmiş içeriğin tek kaynağı)", len(paketler), "oyun `ContentPacks/*-content-pack.md`"))
OZET.append(("Alt-faz (planın iş kalemleri)", len(altfaz), f"`fazlar/00-INDEKS.md` TABLO 1 · açık {len(acik)}"))
bolum(f"8 · ÜRETİM GEREKEN İÇERİKLER — {len(f21)} aday · {len(paketler)} paket · {len(altfaz)} alt-faz ({len(acik)} açık)",
      "F21 üretim hattı günlüğü · `ContentPacks/` · `~/.claude/plans/fazlar/00-INDEKS.md` (TABLO 1)")
L.append(f"\n### F21 içerik adayları — {len(f21)}\n")
L.append("| aday | tür | kazanım kanalı | üretim | ilke |")
L.append("|---|---|---|---|---|")
for ad, x in f21.items():
    L.append(f"| **{ad}** | {x['tur']} | {x['kanal']} | {', '.join(x['uretim']) or '—'} | {x['ilke']} |")
L.append(f"\n### İçerik paketleri — {len(paketler)}\n")
for x in paketler:
    L.append(f"- **{x['ad']}** — {x['baslik']} · durum: `{x['durum']}`")
L.append(f"\n### Alt-fazlar — {len(altfaz)} · durum dağılımı\n")
for c, n in sinif_say.most_common():
    L.append(f"- {c}: **{n}**")
L.append(f"\n### Açık alt-fazlar — {len(acik)} (ÖLÇÜLMEDİ · AÇIK · PARK · READER-EL)\n")
onceki = None
for a in acik:
    if a["faz"] != onceki:
        L.append(f"\n**{a['faz']}**\n")
        onceki = a["faz"]
    L.append(f"- `{a['id']}` [{a['sinif']}] {a['ad']}")

# ── ÖZET (en üste) ─────────────────────────────────────────────────────────
simdi = datetime.datetime.now().strftime("%Y-%m-%d %H:%M")
bas = [f"# ENVANTER — her şeyin tam listesi ({simdi} ölçümü)\n",
       "> Senin isteğin (21.264): *planlar, artifactler, hafıza, motorlar, talepler, istekler,",
       "> talimatlar, kurallar, üretim gereken içerikler — toplam sayılar, isimleriyle,",
       "> içlerinde ne olduğu altında.*",
       ">",
       "> Bu dosya ELLE YAZILMADI: `python3 scripts/envanter-uret.py` diskten sayar ve üretir.",
       "> Harita için `HARITA.md` (nerede durur), liste için bu dosya (ne var).\n",
       "## ÖZET — toplam sayılar\n",
       "| ne | kaç | nereden |", "|---|---|---|"]
for ad, n, nereden in OZET:
    bas.append(f"| {ad} | **{n}** | {nereden} |")
if okunamayan:
    bas.append(f"\n> 🔴 **OKUNAMAYAN {len(okunamayan)} kaynak** — sayısı sıfır değil, BİLİNMİYOR:")
    for o in okunamayan:
        bas.append(f"> - {o}")
CIKTI.write_text("\n".join(bas + L) + "\n", encoding="utf-8")

if "--json" in sys.argv:
    hedef = Path(sys.argv[sys.argv.index("--json") + 1])
    D["ozet"] = [{"ad": a, "sayi": n, "nereden": w} for a, n, w in OZET]
    D["olcum"] = simdi
    D["okunamayan"] = okunamayan
    hedef.write_text(json.dumps(D, ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"json: {hedef}")

for ad, n, _ in OZET:
    print(f"{n:>6}  {ad}")
print(f"yazıldı: {CIKTI} · {sum(1 for _ in CIKTI.open(encoding='utf-8'))} satır")
if okunamayan:
    print(f"🔴 OKUNAMAYAN {len(okunamayan)}:")
    for o in okunamayan:
        print("   " + o)
    sys.exit(1)
