#!/usr/bin/env python3
# ═══════════════════════════════════════════════════════════════════════════
# F21 HESABI — içerik üretim hattının HER ajanı: ne yaptı · kaç token · ne kaldı
# ═══════════════════════════════════════════════════════════════════════════
# Reader (21.264): "700 dolar gibi bir para harcadim bunlardan faydalanmak
# istiyorum pixel pixel her seyinden" · "error yazıyor bosa mi gitti".
# Kaynak: iş akışı günlüğü (journal.jsonl) + her ajanın dökümü (agent-*.jsonl).
# SALT OKUR. Tahmin yok: token = dökümdeki `usage` alanları, MESAJ KİMLİĞİ
# BAŞINA en büyük değer (aynı mesaj birden çok satıra yazılır; toplanırsa şişer).
# Vakum kapıları: günlük yok/boş · dökümü olmayan ajan · toplam token 0 → çıkış 1.
# ═══════════════════════════════════════════════════════════════════════════
import collections
import datetime
import json
import sys
from pathlib import Path

RUN = Path("/Users/ustareader/.claude/projects/-Users-ustareader-Documents-CryptoH1-"
           "CryptoHighwayServer--claude-worktrees-kusak-0/087ff8ed-cd6c-4b6e-be53-"
           "9e1253a71021/subagents/workflows/wf_95213b5b-0c5")
CP = Path.home() / "Documents/CryptoHighwayIOS/ContentPacks"
NUM = Path.home() / "Documents/CryptoHighwayIOS/tools/numbers"
CIKTI = Path.home() / ".claude/jobs/a2aea522/tmp/f21-hesap-ham.md"
ALANLAR = ("input_tokens", "output_tokens", "cache_creation_input_tokens",
           "cache_read_input_tokens")


def oku_jsonl(p):
    with p.open(encoding="utf-8", errors="replace") as f:
        for satir in f:
            satir = satir.strip()
            if not satir:
                continue
            try:
                yield json.loads(satir)
            except json.JSONDecodeError:
                continue


def bicim(n):
    if n >= 1_000_000:
        return f"{n / 1_000_000:.2f}M"
    if n >= 1_000:
        return f"{n / 1_000:.1f}k"
    return str(n)


def istanbul(ts):
    if not ts:
        return "?"
    try:
        t = datetime.datetime.fromisoformat(ts.replace("Z", "+00:00"))
    except ValueError:
        return ts
    return (t + datetime.timedelta(hours=3)).strftime("%d.%m %H:%M")


gunluk = RUN / "journal.jsonl"
if not gunluk.exists():
    print("🔴 ÖLÇÜLEMEDİ — günlük yok")
    sys.exit(1)

ajan = {}
for e in oku_jsonl(gunluk):
    aid = e.get("agentId")
    if not aid:
        continue
    a = ajan.setdefault(aid, {"label": None, "phase": None, "durum": "başladı-bitmedi",
                              "sonuc": None})
    t = e.get("type")
    if t == "started":
        a["label"], a["phase"] = e.get("label"), e.get("phase")
    elif t == "result":
        a["durum"], a["sonuc"] = "bitti", e.get("result")
    elif t == "failed":
        a["durum"] = "düştü"
if not ajan:
    print("🔴 ÖLÇÜLEMEDİ — günlükte ajan yok")
    sys.exit(1)


def dokum(aid):
    p = RUN / f"agent-{aid}.jsonl"
    if not p.exists():
        return None
    mesaj, modeller, hatalar = {}, set(), []
    ilk = son = None
    for i, e in enumerate(oku_jsonl(p)):
        ts = e.get("timestamp")
        if ts:
            ilk = ilk or ts
            son = ts
        if e.get("type") != "assistant":
            continue
        m = e.get("message") or {}
        if m.get("model"):
            modeller.add(m["model"])
        u = m.get("usage") or {}
        mid = m.get("id") or f"satir-{i}"
        eski = mesaj.get(mid, {})
        mesaj[mid] = {k: max(int(u.get(k) or 0), int(eski.get(k) or 0)) for k in ALANLAR}
        if e.get("isApiErrorMessage") or m.get("model") == "<synthetic>":
            ic = m.get("content")
            if isinstance(ic, list):
                metin = " ".join(c.get("text", "") for c in ic if isinstance(c, dict))
            else:
                metin = str(ic or "")
            hatalar.append(" ".join(metin.split())[:180])
    top = collections.Counter()
    for u in mesaj.values():
        top.update(u)
    return {"top": top, "mesaj": len(mesaj), "model": sorted(modeller), "ilk": ilk,
            "son": son, "hata": hatalar}


def kalem_ayir(label):
    if not label:
        return ("?", "?", "")
    if ":" not in label:
        return (label, label, "")
    on, arka = label.split(":", 1)
    parca = arka.split(":")
    return (on, parca[0], ":".join(parca[1:]))


def ozet(sonuc):
    if sonuc is None:
        return ""
    if isinstance(sonuc, str):
        return " ".join(sonuc.split())[:110]
    if isinstance(sonuc, dict):
        for k in ("karar", "hukum", "hüküm", "durum", "verdict", "sonuc", "sonuç",
                  "ayakta", "gecti", "kanal_var", "dustu"):
            if k in sonuc:
                return f"{k}={' '.join(str(sonuc[k]).split())[:100]}"
        return "anahtarlar: " + ",".join(list(sonuc.keys())[:8])
    return type(sonuc).__name__


cp_adlar = sorted(p.name for p in CP.iterdir()) if CP.exists() else []


def paket(kalem):
    k = kalem.lower()
    adaylar = {k, k.replace("vitrine-", "vitrin-")}
    if "-" in k:
        adaylar.add(k.rsplit("-", 1)[0])
    return sorted(a for a in cp_adlar for c in adaylar
                  if len(c) >= 4 and (a == c or a.startswith(c + "-") or a.startswith(c + ".")))


def nobet(kalem):
    k = kalem.replace("-", "_").replace("vitrine_", "vitrin_")
    return sorted(p.name for p in NUM.glob(f"{k}*.py")) if NUM.exists() else []


dokumsuz = 0
satirlar = []
for aid, a in ajan.items():
    d = dokum(aid)
    if d is None:
        dokumsuz += 1
    on, kalem, mercek = kalem_ayir(a["label"])
    satirlar.append({"aid": aid, **a, "on": on, "kalem": kalem, "mercek": mercek, "d": d})

TOP = collections.Counter()
for s in satirlar:
    if s["d"]:
        TOP.update(s["d"]["top"])
toplam = sum(TOP.values())

L = []
L.append("# F21 HESABI — ham döküm (salt okur, tmp)\n")
L.append(f"Kaynak: `{RUN.name}` · günlük + {len(satirlar)} ajan dökümü · dökümü olmayan ajan: {dokumsuz}\n")

durum_say = collections.Counter(s["durum"] for s in satirlar)
L.append("## 1 · Ajan durumu\n")
L.append("| durum | ajan | input | output | cache yazma | cache okuma | toplam |")
L.append("|---|---|---|---|---|---|---|")
for durum in ("bitti", "düştü", "başladı-bitmedi"):
    c = collections.Counter()
    for s in satirlar:
        if s["durum"] == durum and s["d"]:
            c.update(s["d"]["top"])
    L.append(f"| {durum} | {durum_say.get(durum, 0)} | " +
             " | ".join(bicim(c[k]) for k in ALANLAR) + f" | {bicim(sum(c.values()))} |")
L.append(f"| **HEPSİ** | {len(satirlar)} | " + " | ".join(bicim(TOP[k]) for k in ALANLAR) +
         f" | **{bicim(toplam)}** |\n")

L.append("## 2 · Faz\n")
L.append("| faz | ajan | bitti | düştü | bitmedi | toplam token | düşenlerin tokenı |")
L.append("|---|---|---|---|---|---|---|")
for faz in ("Hasat", "Kanal", "Uret", "Curut", "Sentez"):
    grup = [s for s in satirlar if s["phase"] == faz]
    tt = sum(sum(s["d"]["top"].values()) for s in grup if s["d"])
    td = sum(sum(s["d"]["top"].values()) for s in grup if s["d"] and s["durum"] == "düştü")
    say = collections.Counter(s["durum"] for s in grup)
    L.append(f"| {faz} | {len(grup)} | {say.get('bitti', 0)} | {say.get('düştü', 0)} | "
             f"{say.get('başladı-bitmedi', 0)} | {bicim(tt)} | {bicim(td)} |")
L.append("")

L.append("## 3 · Koşu pencereleri (İstanbul saati, ajanın ilk satırı)\n")
pencere = collections.defaultdict(list)
for s in satirlar:
    ilk = s["d"]["ilk"] if s["d"] else None
    pencere[istanbul(ilk)[:8] + "0" if ilk else "?"].append(s)
L.append("| pencere (10 dk) | ajan | bitti | düştü | bitmedi | token |")
L.append("|---|---|---|---|---|---|")
for k in sorted(pencere):
    grup = pencere[k]
    say = collections.Counter(s["durum"] for s in grup)
    tt = sum(sum(s["d"]["top"].values()) for s in grup if s["d"])
    L.append(f"| {k} | {len(grup)} | {say.get('bitti', 0)} | {say.get('düştü', 0)} | "
             f"{say.get('başladı-bitmedi', 0)} | {bicim(tt)} |")
L.append("")

L.append("## 4 · Düşenlerin sebebi (dökümdeki hata mesajı)\n")
sebep = collections.Counter()
for s in satirlar:
    if s["durum"] == "düştü":
        h = s["d"]["hata"][-1] if s["d"] and s["d"]["hata"] else "(dökümde hata mesajı yok)"
        sebep[h] += 1
for h, n in sebep.most_common():
    L.append(f"- **{n}×** {h}")
L.append("")

L.append("## 5 · Kalem kalem\n")
L.append("| kalem | kanal | üret | çürüt (bitti/düştü) | token | düşen token | paket (ContentPacks) | iOS nöbet |")
L.append("|---|---|---|---|---|---|---|---|")
kalemler = collections.defaultdict(list)
for s in satirlar:
    if s["on"] in ("hasat",) or s["phase"] in ("Hasat", "Sentez"):
        continue
    kalemler[s["kalem"]].append(s)


def faz_durum(grup, faz):
    say = collections.Counter(s["durum"] for s in grup if s["phase"] == faz)
    if not say:
        return "—"
    return " ".join(f"{k}×{v}" for k, v in sorted(say.items()))


for kalem in sorted(kalemler):
    grup = kalemler[kalem]
    tt = sum(sum(s["d"]["top"].values()) for s in grup if s["d"])
    td = sum(sum(s["d"]["top"].values()) for s in grup if s["d"] and s["durum"] == "düştü")
    cur = [s for s in grup if s["phase"] == "Curut"]
    cb = sum(1 for s in cur if s["durum"] == "bitti")
    cd = sum(1 for s in cur if s["durum"] == "düştü")
    pk = paket(kalem)
    nb = nobet(kalem)
    L.append(f"| {kalem} | {faz_durum(grup, 'Kanal')} | {faz_durum(grup, 'Uret')} | {cb}/{cd} | "
             f"{bicim(tt)} | {bicim(td)} | {', '.join(pk) if pk else '—'} | {len(nb)} |")
L.append("")

L.append("## 6 · Ajan ajan\n")
L.append("| başlangıç | etiket | faz | durum | model | mesaj | token | sonuç özeti |")
L.append("|---|---|---|---|---|---|---|---|")
for s in sorted(satirlar, key=lambda s: (s["d"]["ilk"] or "") if s["d"] else ""):
    d = s["d"]
    L.append(f"| {istanbul(d['ilk']) if d else '?'} | {s['label']} | {s['phase']} | {s['durum']} | "
             f"{','.join(d['model']) if d else '?'} | {d['mesaj'] if d else '?'} | "
             f"{bicim(sum(d['top'].values())) if d else '?'} | "
             f"{ozet(s['sonuc']).replace('|', '/') if s['durum'] == 'bitti' else ''} |")

CIKTI.write_text("\n".join(L) + "\n", encoding="utf-8")

print(f"ajan {len(satirlar)} · bitti {durum_say.get('bitti', 0)} · düştü {durum_say.get('düştü', 0)} · "
      f"bitmedi {durum_say.get('başladı-bitmedi', 0)} · dökümsüz {dokumsuz}")
print("token: " + " · ".join(f"{k} {bicim(TOP[k])}" for k in ALANLAR) + f" · TOPLAM {bicim(toplam)}")
for faz in ("Hasat", "Kanal", "Uret", "Curut", "Sentez"):
    ilk_sonuc = next((s for s in satirlar if s["phase"] == faz and s["durum"] == "bitti"), None)
    if ilk_sonuc and isinstance(ilk_sonuc["sonuc"], dict):
        print(f"  {faz} sonuç anahtarları: {list(ilk_sonuc['sonuc'].keys())[:12]}")
print(f"yazıldı: {CIKTI}")
if dokumsuz or toplam == 0:
    print("🔴 VAKUM — dökümsüz ajan var ya da toplam token 0")
    sys.exit(1)
