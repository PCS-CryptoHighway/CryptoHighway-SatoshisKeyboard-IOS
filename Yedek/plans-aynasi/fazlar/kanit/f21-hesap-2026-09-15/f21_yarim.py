#!/usr/bin/env python3
# ═══════════════════════════════════════════════════════════════════════════
# F21 — YARIDA KESİLEN EMEK NEREDE? + harcamanın AĞIRLIKLI payı (SALT OKUR)
# ═══════════════════════════════════════════════════════════════════════════
# f21_hesap.py "kaç token" dedi; bu betik iki soruyu daha sorar:
#  ① Limit duvarına çarpan / durdurulan ajanlar ölmeden önce DİSKE ne yazdı,
#    o dosyalar bugün duruyor mu, depoda izli mi? (Write/Edit araç çağrıları)
#  ② Biten üretimlerin kendi bildirdiği dosyalar (`dosyalar`) bugün duruyor mu?
#  ③ Token türleri aynı fiyatta değildir. Payı "ham token" ile değil standart
#    fiyat ORANLARIYLA tartar: girdi 1 · çıktı 5 · önbellek yazma 1,25 ·
#    önbellek okuma 0,1. Bu bir DOLAR hesabı değildir (fiyat bilinmiyor);
#    yalnız harcamanın hangi gruba gittiğinin payıdır.
# Vakum: dökümsüz ajan ya da toplam ağırlık 0 → çıkış 1.
# ═══════════════════════════════════════════════════════════════════════════
import collections
import json
import subprocess
import sys
from pathlib import Path

RUN = Path("/Users/ustareader/.claude/projects/-Users-ustareader-Documents-CryptoH1-"
           "CryptoHighwayServer--claude-worktrees-kusak-0/087ff8ed-cd6c-4b6e-be53-"
           "9e1253a71021/subagents/workflows/wf_95213b5b-0c5")
IOS = Path.home() / "Documents/CryptoHighwayIOS"
SRV = Path("/Users/ustareader/Documents/CryptoH1/CryptoHighwayServer/.claude/worktrees/kusak-0")
SRV_ANA = Path("/Users/ustareader/Documents/CryptoH1/CryptoHighwayServer")
PLANS = Path.home() / ".claude/plans"
CIKTI = Path.home() / ".claude/jobs/a2aea522/tmp/f21-yarim-ham.md"
ALANLAR = ("input_tokens", "output_tokens", "cache_creation_input_tokens",
           "cache_read_input_tokens")
AGIRLIK = {"input_tokens": 1.0, "output_tokens": 5.0,
           "cache_creation_input_tokens": 1.25, "cache_read_input_tokens": 0.1}
YAZAN = {"Write", "Edit", "MultiEdit", "NotebookEdit"}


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
    return str(int(n))


ajan = {}
for e in oku_jsonl(RUN / "journal.jsonl"):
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


def dokum(aid):
    p = RUN / f"agent-{aid}.jsonl"
    if not p.exists():
        return None
    mesaj, yollar, bash = {}, set(), 0
    for i, e in enumerate(oku_jsonl(p)):
        if e.get("type") != "assistant":
            continue
        m = e.get("message") or {}
        u = m.get("usage") or {}
        mid = m.get("id") or f"satir-{i}"
        eski = mesaj.get(mid, {})
        mesaj[mid] = {k: max(int(u.get(k) or 0), int(eski.get(k) or 0)) for k in ALANLAR}
        ic = m.get("content")
        if isinstance(ic, list):
            for c in ic:
                if not (isinstance(c, dict) and c.get("type") == "tool_use"):
                    continue
                ad, inp = c.get("name"), (c.get("input") or {})
                if ad in YAZAN:
                    fp = inp.get("file_path") or inp.get("notebook_path")
                    if fp:
                        yollar.add(fp)
                elif ad == "Bash":
                    bash += 1
    top = collections.Counter()
    for u in mesaj.values():
        top.update(u)
    return {"top": top, "yollar": yollar, "bash": bash}


def agirlik(top):
    return sum(top[k] * AGIRLIK[k] for k in ALANLAR)


def git_izli(yol):
    p = Path(yol)
    for kok in (SRV, IOS, PLANS):
        try:
            p.relative_to(kok)
        except ValueError:
            continue
        r = subprocess.run(["git", "-C", str(kok), "ls-files", "--error-unmatch", str(p)],
                           capture_output=True, text=True)
        return "izli" if r.returncode == 0 else "izsiz"
    try:
        p.relative_to(SRV_ANA)
        return "sunucu-ana-kopya"
    except ValueError:
        pass
    if "/tmp" in yol or "/jobs/" in yol:
        return "geçici"
    return "depo-dışı"


def dosyalar_listesi(sonuc):
    if not isinstance(sonuc, dict):
        return []
    ham = sonuc.get("dosyalar") or []
    cikti = []
    for x in ham if isinstance(ham, list) else []:
        if isinstance(x, str):
            cikti.append(x)
        elif isinstance(x, dict):
            for k in ("yol", "path", "dosya", "file"):
                if isinstance(x.get(k), str):
                    cikti.append(x[k])
                    break
    return cikti


def coz(yol):
    p = Path(yol)
    if p.is_absolute():
        return p
    for kok in (IOS, SRV):
        if (kok / p).exists():
            return kok / p
    return IOS / p


satirlar, dokumsuz = [], 0
for aid, a in ajan.items():
    d = dokum(aid)
    if d is None:
        dokumsuz += 1
        continue
    satirlar.append({"aid": aid, **a, "d": d})

L = ["# F21 — yarıda kesilen emek + ağırlıklı pay (ham, tmp)\n"]

# ③ ağırlıklı pay
L.append("## A · Harcamanın ağırlıklı payı (girdi 1 · çıktı 5 · önbellek yazma 1,25 · okuma 0,1)\n")
L.append("| grup | ajan | çıktı token | ağırlık birimi | pay |")
L.append("|---|---|---|---|---|")
toplam_ag = sum(agirlik(s["d"]["top"]) for s in satirlar)
for durum in ("bitti", "düştü", "başladı-bitmedi"):
    grup = [s for s in satirlar if s["durum"] == durum]
    ag = sum(agirlik(s["d"]["top"]) for s in grup)
    out = sum(s["d"]["top"]["output_tokens"] for s in grup)
    L.append(f"| {durum} | {len(grup)} | {bicim(out)} | {bicim(ag)} | "
             f"{(100 * ag / toplam_ag) if toplam_ag else 0:.1f}% |")
L.append("")
L.append("| faz × grup | ajan | ağırlık | pay |")
L.append("|---|---|---|---|")
for faz in ("Hasat", "Kanal", "Uret", "Curut", "Sentez"):
    for durum in ("bitti", "düştü", "başladı-bitmedi"):
        grup = [s for s in satirlar if s["phase"] == faz and s["durum"] == durum]
        if not grup:
            continue
        ag = sum(agirlik(s["d"]["top"]) for s in grup)
        L.append(f"| {faz} · {durum} | {len(grup)} | {bicim(ag)} | "
                 f"{(100 * ag / toplam_ag) if toplam_ag else 0:.1f}% |")
L.append("")

# ① yarıda kesilenlerin yazdıkları
L.append("## B · Yarıda kesilen ajanlar ölmeden önce diske ne yazdı?\n")
L.append("| etiket | durum | ağırlık | yazılan dosya | bugün duruyor | depoda izli | örnek |")
L.append("|---|---|---|---|---|---|---|")
kesik_yol_top = kesik_var = kesik_izli = 0
for s in sorted(satirlar, key=lambda s: -agirlik(s["d"]["top"])):
    if s["durum"] == "bitti":
        continue
    ag = agirlik(s["d"]["top"])
    if ag == 0:
        continue
    yollar = sorted(s["d"]["yollar"])
    var = [y for y in yollar if Path(y).exists()]
    izli = [y for y in var if git_izli(y) == "izli"]
    kesik_yol_top += len(yollar)
    kesik_var += len(var)
    kesik_izli += len(izli)
    ornek = ", ".join(Path(y).name for y in yollar[:4])
    L.append(f"| {s['label']} | {s['durum']} | {bicim(ag)} | {len(yollar)} | {len(var)} | "
             f"{len(izli)} | {ornek} |")
sifir_kesik = sum(1 for s in satirlar if s["durum"] != "bitti" and agirlik(s["d"]["top"]) == 0)
L.append(f"\nToken harcamadan düşen (limit başlangıçta): **{sifir_kesik}** ajan.\n")

# ② bitenlerin bildirdiği dosyalar
L.append("## C · Biten üretimlerin bildirdiği dosyalar bugün duruyor mu?\n")
L.append("| etiket | bildirilen | bugün duruyor | eksik örnek |")
L.append("|---|---|---|---|")
bit_top = bit_var = 0
for s in sorted(satirlar, key=lambda s: s["label"] or ""):
    if s["durum"] != "bitti" or s["phase"] != "Uret":
        continue
    liste = dosyalar_listesi(s["sonuc"])
    var = [y for y in liste if coz(y).exists()]
    eksik = [y for y in liste if not coz(y).exists()]
    bit_top += len(liste)
    bit_var += len(var)
    L.append(f"| {s['label']} | {len(liste)} | {len(var)} | "
             f"{', '.join(Path(y).name for y in eksik[:3])} |")
L.append("")

CIKTI.write_text("\n".join(L) + "\n", encoding="utf-8")
print(f"ajan {len(satirlar)} · dökümsüz {dokumsuz} · toplam ağırlık {bicim(toplam_ag)}")
for durum in ("bitti", "düştü", "başladı-bitmedi"):
    ag = sum(agirlik(s["d"]["top"]) for s in satirlar if s["durum"] == durum)
    print(f"  {durum}: pay {(100 * ag / toplam_ag) if toplam_ag else 0:.1f}%")
print(f"yarıda kesilenlerin yazdığı dosya {kesik_yol_top} · bugün duran {kesik_var} · depoda izli {kesik_izli}")
print(f"token harcamadan düşen ajan {sifir_kesik}")
print(f"biten üretimlerin bildirdiği dosya {bit_top} · bugün duran {bit_var}")
print(f"yazıldı: {CIKTI}")
if dokumsuz or toplam_ag == 0:
    print("🔴 VAKUM")
    sys.exit(1)
