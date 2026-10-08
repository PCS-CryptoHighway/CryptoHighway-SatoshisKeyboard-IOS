#!/usr/bin/env python3
"""
CONTENTPACKS TR AYNASI — iOS paket kopyası Server TR'sini BAYT BAYT izler
══════════════════════════════════════════════════════════════════════════════

Doğuş (2026-10-08 · birlesim-6 tur 11): Server 1b23c350 (KARAR 59 n)
leaderboard'u TR'de "tablo", canlı paneli "pano" yaptı. iOS canlı dizeleri
aynadan geldi, ama `ContentPacks/` altındaki kopyalar ESKİ "tahta"da kaldı:
`av-defteri-icerik.json` `hunt.empty.body` "mesafe tahtanın üstünde" ↔ Server
`av-defteri.icerik.ts` "mesafe panonun üstünde". Paket nöbetleri EN aynasını
denetliyor, TR'yi atlıyordu (paralel_kulvar Y2 `:TR` kimliklerini geçer) —
ayrışma bu yüzden sessizdi.

YASA — iOS paketindeki bir metnin EN kardeşi Server içerik kaynağında
(`src/content/<paket>/*.ts`, birleştirilmiş string literal) BİREBİR geçiyorsa,
TR kardeşi de aynı kaynakta BİREBİR geçer. EN'i Server'da olmayan satır bu
nöbetin konusu değildir (sayılır, "karşılığı yok" diye basılır).

  · JSON: aynı nesnede `<önek>TR` ↔ `<önek>EN` (TR/EN · kilit_TR/kilit_EN …)
  · dize: `*.tr.strings[.pending]` ↔ `*.en.strings[.pending]`, aynı anahtar

İSTİSNA — canlı Localizable da aynı ayrık metni taşıyan satırlar ayrı bir
ayna dilimi ister (canlı yüzey + kare); burada YAZILI durur ve ayrışma
kapanınca nöbet istisnanın SİLİNMESİNİ ister (kendiliğinden kapanan istisna).

VAKUM KAPISI: eşleşen satır sayısı TABAN'ın altındaysa ya da Server kökü
okunamıyorsa kırmızı — bakılmayan yer yeşil sayılmaz.
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402 — sunucu kökü tek kapıdan

KOK = Path(__file__).resolve().parents[2]
PAKETLER = KOK / "ContentPacks"

# 2026-10-08 ölçümü: 9 ortak paket, 242 eşleşen satır. Taban altı = vakum.
TABAN = 200

# Kimlik: "<paket-göreli dosya>#<anahtar>:<alan>" (JSON) · "<dosya>#<anahtar>" (dize)
ISTISNALAR: dict[str, str] = {
    "ciplak-zincir/ciplak-zincir-icerik.json#lore:TR":
        "Server 'Zaten bunun için var.' · iOS canlı BareChain.strings + pending 'içindir' — canlı ayna dilimi",
    "ciplak-zincir/BareChain.tr.strings.pending#barechain.note.lore":
        "Server 'Zaten bunun için var.' · iOS canlı BareChain.strings aynı — canlı ayna dilimi",
    "paralel-kulvar/paralel-kulvar-icerik.json#highwater.lore:TR":
        "Server çift tırnak \"ne kadar ilerledin\" · iOS canlı ParallelLanes.strings tek tırnak — canlı ayna dilimi",
    "paralel-kulvar/ParallelLanes.tr.strings.pending#highwater.lore":
        "Server çift tırnak · iOS canlı ParallelLanes.strings tek tırnak — canlı ayna dilimi",
}

_LITERAL = re.compile(r"'(?:[^'\\\n]|\\.)*'|`(?:[^`\\]|\\.)*`|\"(?:[^\"\\\n]|\\.)*\"")
_DIZE = re.compile(r'^\s*"([^"]+)"\s*=\s*"(.*)";\s*$')


def literaller(metin: str) -> set[str]:
    """`'a' +\\n 'b'` zincirlerini tek literal olarak birleştirir."""
    out: set[str] = set()
    toks = list(_LITERAL.finditer(metin))
    k = 0
    while k < len(toks):
        s, son = toks[k].group(0)[1:-1], toks[k].end()
        while k + 1 < len(toks) and re.fullmatch(r"\s*\+\s*", metin[son:toks[k + 1].start()]):
            k += 1
            s += toks[k].group(0)[1:-1]
            son = toks[k].end()
        out.add(s.replace("\\'", "'").replace('\\"', '"').replace("\\n", "\n"))
        k += 1
    return out


def dizeler(p: Path) -> dict[str, str]:
    d: dict[str, str] = {}
    for satir in p.read_text(encoding="utf-8").splitlines():
        m = _DIZE.match(satir)
        if m:
            d[m.group(1)] = m.group(2).replace('\\"', '"').replace("\\n", "\n")
    return d


def nesneler(o):
    if isinstance(o, dict):
        yield o
        for v in o.values():
            yield from nesneler(v)
    elif isinstance(o, list):
        for v in o:
            yield from nesneler(v)


def ciftler(paket: Path):
    """(kimlik, EN, TR) üçlüleri."""
    for jf in sorted(paket.rglob("*.json")):
        rel = jf.relative_to(PAKETLER).as_posix()
        for o in nesneler(json.loads(jf.read_text(encoding="utf-8"))):
            ad = o.get("anahtar") or o.get("kimlik") or o.get("id") or o.get("hal") or "?"
            for k, v in o.items():
                if isinstance(v, str) and k.endswith("TR"):
                    en = o.get(k[:-2] + "EN")
                    if isinstance(en, str):
                        yield f"{rel}#{ad}:{k}", en, v
    for tf in sorted(list(paket.rglob("*.tr.strings.pending")) + list(paket.rglob("*.tr.strings"))):
        ef = tf.with_name(tf.name.replace(".tr.", ".en."))
        if not ef.exists():
            continue
        rel = tf.relative_to(PAKETLER).as_posix()
        en = dizeler(ef)
        for k, v in dizeler(tf).items():
            if k in en:
                yield f"{rel}#{k}", en[k], v


def main() -> int:
    kok = ortak_kok("ev")
    icerik = kok / "src/content"
    if not icerik.is_dir():
        print(f"🔴 CONTENTPACKS TR AYNASI: Server içerik kökü OKUNAMADI ({kok.name}) — ölçülemedi")
        return 1
    ayrisik: list[str] = []
    istisna_gorulen: set[str] = set()
    eslesen = karsiliksiz = 0
    paket_sayisi = 0
    for paket in sorted(p for p in PAKETLER.iterdir() if p.is_dir()):
        srv = icerik / paket.name
        if not srv.is_dir():
            continue
        paket_sayisi += 1
        L: set[str] = set()
        for f in srv.glob("*.ts"):
            L |= literaller(f.read_text(encoding="utf-8"))
        for kimlik, en, tr in ciftler(paket):
            if len(en) <= 8 or en not in L:
                karsiliksiz += 1
                continue
            eslesen += 1
            if tr in L:
                if kimlik in ISTISNALAR:
                    ayrisik.append(f"{kimlik}: istisna KAPANDI (TR artık Server'la aynı) — ISTISNALAR'dan sil")
                continue
            if kimlik in ISTISNALAR:
                istisna_gorulen.add(kimlik)
                continue
            ayrisik.append(f"{kimlik}: TR Server'dan ayrışmış · iOS {tr[:70]!r}")
    for k in ISTISNALAR:
        if k not in istisna_gorulen and not any(a.startswith(k + ":") for a in ayrisik):
            ayrisik.append(f"{k}: istisna kimliği artık bulunmuyor — ISTISNALAR'dan sil")
    if eslesen < TABAN:
        ayrisik.append(f"VAKUM: yalnız {eslesen} satır eşleşti (taban {TABAN}) — ayrıştırıcı kör olabilir")
    print(f"   · {paket_sayisi} ortak paket · {eslesen} EN↔Server eşleşen satır · {karsiliksiz} Server karşılığı yok · kök {kok.name}")
    for k in sorted(istisna_gorulen):
        print(f"   ⏸ istisna {k} — {ISTISNALAR[k]}")
    if ayrisik:
        print(f"🔴 CONTENTPACKS TR AYNASI: {len(ayrisik)} ayrışma")
        for a in ayrisik[:30]:
            print(f"   ✕ {a}")
        return 1
    print(f"✅ CONTENTPACKS TR AYNASI: {eslesen} satırın TR'si Server'la bayt bayt aynı · {len(istisna_gorulen)} yazılı istisna")
    return 0


if __name__ == "__main__":
    sys.exit(main())
