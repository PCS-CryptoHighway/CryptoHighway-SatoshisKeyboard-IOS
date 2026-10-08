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
  · CANLI (tur 12): EN'i Server'da eşleşen paket dizesinin anahtarı canlı
    `tr.lproj/*.strings`te de varsa ve (i) canlı EN paket EN'iyle aynı
    sürümse, (ii) Server'ın ayrı bir TR'si varsa (paket TR ≠ EN), canlı TR
    de Server'da BİREBİR geçer (`%%` → `%` biçim kaçışı katlanır) — oyuncunun
    gördüğü kopya paket kopyasından ayrı kalamaz (barechain.note.lore /
    highwater.lore bu yüzden sessizdi).
  · CANLI SÜRÜM (tur 13): EN'i Server'da eşleşen paket dizesinin canlı EN'i
    paket EN'inden FARKLIYSA, canlı EN de Server'da BİREBİR geçer — yoksa
    oyuncu Server'ın eski (ölü) sürümünü görüyordur. Tur 12'nin (i) şartı bu
    yüzden kördü: `identity.ladder.*` canlı EN eski "Pieces fall in LFA"
    sürümüydü (Server rank-slice `oluCumleEN`), paket EN yeni sürümdü, kural
    satırı atlıyordu. Paket kökündeki `<paket>-strings.{en,tr}.strings`
    kopyaları da artık o paketin parçası sayılır.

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
CANLI_TR = KOK / "CryptoHighway/Localization/tr.lproj"

# 2026-10-08 ölçümü: 9 ortak paket, 242 eşleşen satır. Taban altı = vakum.
TABAN = 200
CANLI_TABAN = 30  # tur 12 ölçümü aşağıda; taban altı = canlı eşleme kör

# Kimlik: "<paket-göreli dosya>#<anahtar>:<alan>" (JSON) · "<dosya>#<anahtar>" (dize)
# Tur 12 (2026-10-08): dört canlı ayna istisnası (barechain.note.lore "içindir",
# highwater.lore tek tırnak) kapandı — iOS canlı + paket Server c87231b6'ya
# bayt bayt çekildi. Yeni istisna eklemek karardır.
ISTISNALAR: dict[str, str] = {
    # KARAR 62: sayı + küçük ASCII x, sonda — canlı "2x" DOĞRU, Server/paket
    # "×2" yanlış; Server dilimi Blok 75 düzeltir. Düzelince istisna kapanır.
    "en.lproj/DayLedger#dayLedger.cap.counts": "KARAR 62 · Server ×2 → 2x (Blok 75)",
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
    kok_tr = PAKETLER / f"{paket.name}-strings.tr.strings"
    for tf in sorted(list(paket.rglob("*.tr.strings.pending")) + list(paket.rglob("*.tr.strings"))
                     + ([kok_tr] if kok_tr.exists() else [])):
        ef = tf.with_name(tf.name.replace(".tr.", ".en."))
        if not ef.exists():
            continue
        rel = tf.relative_to(PAKETLER).as_posix()
        en = dizeler(ef)
        for k, v in dizeler(tf).items():
            if k in en:
                yield f"{rel}#{k}", en[k], v


def canli(dil: str) -> dict[str, tuple[str, str]]:
    """Canlı dize: anahtar → (tablo, değer). Aynı anahtar iki tabloda olabilir; ilki."""
    out: dict[str, tuple[str, str]] = {}
    for p in sorted((CANLI_TR.parent / f"{dil}.lproj").glob("*.strings")):
        for k, v in dizeler(p).items():
            out.setdefault(k, (p.stem, v))
    return out


def main() -> int:
    kok = ortak_kok("ev")
    canli_tr, canli_en = canli("tr"), canli("en")
    canli_eslesen = 0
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
            if "#" in kimlik and ":" not in kimlik.split("#", 1)[1]:
                anahtar = kimlik.split("#", 1)[1]
                if anahtar in canli_en:
                    tablo_en, cev = canli_en[anahtar]
                    cev = cev.replace("%%", "%")
                    sk = f"en.lproj/{tablo_en}#{anahtar}"
                    if cev != en.replace("%%", "%") and cev not in L:
                        if sk in ISTISNALAR:
                            istisna_gorulen.add(sk)
                        elif not any(a.startswith(sk + ":") for a in ayrisik):
                            ayrisik.append(f"{sk}: CANLI EN Server'ın eski sürümü · iOS {cev[:70]!r}")
                    elif sk in ISTISNALAR and cev in L:
                        ayrisik.append(f"{sk}: istisna KAPANDI (canlı EN Server'la aynı) — ISTISNALAR'dan sil")
                if (anahtar in canli_tr and tr != en
                        and canli_en.get(anahtar, ("", ""))[1].replace("%%", "%") == en):
                    canli_eslesen += 1
                    tablo, cv = canli_tr[anahtar]
                    cv = cv.replace("%%", "%")
                    ck = f"tr.lproj/{tablo}#{anahtar}"
                    if cv not in L and ck not in ISTISNALAR:
                        ayrisik.append(f"{ck}: CANLI TR Server'dan ayrışmış · iOS {cv[:70]!r}")
                    elif cv not in L:
                        istisna_gorulen.add(ck)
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
    if canli_eslesen < CANLI_TABAN:
        ayrisik.append(f"VAKUM: canlı tr.lproj'da yalnız {canli_eslesen} eşleşen anahtar (taban {CANLI_TABAN})")
    print(f"   · {paket_sayisi} ortak paket · {eslesen} EN↔Server eşleşen satır · {canli_eslesen} canlı tr.lproj kopyası · "
          f"{karsiliksiz} Server karşılığı yok · kök {kok.name}")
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
