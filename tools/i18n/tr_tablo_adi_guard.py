#!/usr/bin/env python3
"""
TR TABLO ADI — leaderboard'un TR adı TABLO / LİDERLİK TABLOSU (sk-tr-terim-buyuk, 2026-10-08)

═══ BULGU ════════════════════════════════════════════════════════════════
Orkestra (KARAR 59 n uygulanmamış): TR `lsa.board.title` "BUGÜNÜN LFK
KURULU". Aynı rol iOS'un kendi tablolarında beş ayrı sözle duruyordu:
tahta (Hunt, Kanıt, Sicil, ParallelLanes, Witness, Kabuk) · KURULU (LFK) ·
SIRALAMA (Kanıt kanalı, Sicil, Künye) · "Leaderboard" (sayfa başlığı, menü,
VIP, bildirim) · "Sıralama tahtası" (Harita). Ölçüm taban 136c2ff5: 52 satır.

═══ YASA (DERSLER KARAR 59 n) ═════════════════════════════════════════════
leaderboard → **liderlik tablosu**; sıralama anlamındaki kısa "board" →
**tablo** (GÜNLÜK/HAFTALIK TABLO, BUGÜNÜN LFK TABLOSU); canlı panel (görev
panosu) → **pano**; oyun alanı (Clash, Merge Fall, BTC Fall) → **tahta**;
"sıralama" yalnız rank/ladder. Leaderboard anlamında tahta · kurul ·
sıralama · "Leaderboard" TR'de 0. Kod adı ve anahtar değişmez.

═══ DENETİMLER ═══════════════════════════════════════════════════════════
  T1 BOARD — EN değeri "board(s)" ya da "leaderboard" diyen iOS anahtarının
     TR değerinde tahta · TAHTA · kurul · KURUL · Leaderboard · LEADERBOARD
     yok (oyun alanı/pano anlamı `ISTISNA`da, KARAR harfiyle).
  T2 LEADERBOARD ≠ SIRALAMA — EN "leaderboard" diyen anahtarın TR değeri
     "sıralama" ile anmaz (sıralama yalnız rank/ladder).
  T3 İSTİSNA CANLI — her istisna anahtarı iki tabloda var ve EN'i hâlâ
     "board" diyor; ölü satır kırmızıdır (sessiz muafiyet yok).
  T4 TAHTA YALNIZ OYUN ALANI (birlesim-6 tur 12) — EN'i "board" demeyen
     TR satırı da leaderboard'u "tahta" diye anabilir (`footing.locked.II`
     EN "weekly top %d" ↔ TR "haftalık tahtada"); T1 bunu göremez. Oyuncu
     metninin HER TR kopyasında "tahta" yalnız `ISTISNA` / `ISTISNA_TAHTA`da
     yazılı olarak durur: canlı `tr.lproj` (sk.* hariç) · `ContentPacks/`
     `*.tr.strings[.pending]` · paket JSON'unun `TR` / `*_TR` alanları ·
     Swift `…Tr: "…"` literali. Rol EN kardeşinden + ekrandan kanıtlanır;
     `.md` tarihli tasarım kaydı ve JSON not alanları (kanit, niye, ne…)
     oyuncu metni değildir, sayılmaz. Anahtar/kanal adı (`tahta-teslimi`,
     `TAHTA`) değer değil kimliktir, sayılmaz (59 o).
  T5 İSTİSNA CANLI (T4) — her `ISTISNA_TAHTA` kimliği hâlâ var ve hâlâ
     "tahta" diyor; Server dilimi aynası gelince istisna kendiliğinden
     kırmızı verir ve silinir.
  V  VAKUM — EN "board/leaderboard" satırı ≥ 40 · tablo ≥ 20 · T4 kaynak
     başına taban (ölçüm 2026-10-08: canlı 4591 · paket dize 637 · paket
     JSON 268 · Swift Tr 6): canlı ≥ 4000 · paket dize ≥ 500 · JSON ≥ 200 ·
     Swift ≥ 3.

═══ KAPSAM — YAZILI ══════════════════════════════════════════════════════
  · `sk.*` anahtarları Server'ın aynasıdır (`sk_i18n_ayna_guard`); evleri
    `Server/src/content/sk/i18n/tr/*.json` — orada düzelir (ör.
    `arcade.tahta` "ARCADE TAHTASI", `cip/cekmece.leaderboards`). Bu nöbet
    onları SAYMAZ, ihlal listesine yazmaz; Server dilimine raporlanır.
  · ⓘ sayfaları (sk-bilgi aynası) da Server'ındır.

MUTASYON: `tr_tablo_adi_mutasyon.py`.
"""
import json
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
LOC = KOK / "CryptoHighway/Localization"
SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;', re.M)

EN_BOARD = re.compile(r"\bboards?\b|\bBOARDS?\b|[Ll]eaderboards?|LEADERBOARDS?")
EN_LIDER = re.compile(r"[Ll]eaderboard|LEADERBOARD")
TR_YASAK = re.compile(r"tahta|TAHTA|[Kk]urul(?:u|un|a|da)?\b|KURUL|[Ll]eaderboard|LEADERBOARD")
TR_SIRALAMA = re.compile(r"[Ss]ıralama|SIRALAMA")

# (tablo, anahtar) → KARAR gerekçesi. Eklemek karardır.
ISTISNA = {
    ("Localizable", "clash.match.loading"): "59 n — oyun alanı (Clash tahtası) tahta kalır",
    ("Localizable", "clash.result.decided"): "59 n — oyun alanı (Clash tahtası) tahta kalır",
    ("Localizable", "daily.ch.subtitle"):
        "59 n kapsamı dışı — günün hedef+kese düzeni (sıralama değil); 'Tahta herkes için aynı'",
}

# T4 · kimlik → gerekçe. Kimlik: "tr.lproj/<tablo>#<anahtar>" ·
# "ContentPacks/<dosya>#<anahtar>" · "ContentPacks/<json>#<id>:<alan>".
ISTISNA_TAHTA = {
    # Server dilimi sk-tr-pano (Blok 71) — Daily Challenge / Anteroom ops tahtası;
    # iOS aynası Server bitince ayrı tur (orkestra tur 12: DOKUNMA).
    "ContentPacks/anteroom/Anteroom.tr.strings.pending#anteroom.op.empty.reason":
        "Server dilimi Blok 71 — Daily Challenge ops; ayna Server'dan gelir",
    "ContentPacks/anteroom/Anteroom.tr.strings.pending#anteroom.op.empty.cta":
        "Server dilimi Blok 71 — Daily Challenge ops; ayna Server'dan gelir",
    "ContentPacks/anteroom/Anteroom.tr.strings.pending#anteroom.op.line.FIRE_ONLY":
        "Server dilimi Blok 71 — Daily Challenge ops; ayna Server'dan gelir",
    "ContentPacks/anteroom/Anteroom.tr.strings.pending#anteroom.op.line.PRECISION":
        "Server dilimi Blok 71 — Daily Challenge ops; ayna Server'dan gelir",
    "ContentPacks/anteroom/anteroom-icerik.json#FIRE_ONLY:oda_satiri_TR":
        "Server dilimi Blok 71 — Daily Challenge ops; ayna Server'dan gelir",
    "ContentPacks/anteroom/anteroom-icerik.json#PRECISION:oda_satiri_TR":
        "Server dilimi Blok 71 — Daily Challenge ops; ayna Server'dan gelir",
}
TR_TAHTA = re.compile(r"[Tt]ahta|TAHTA")
# Paket dosyalarında satır başı `/* kanal: X */ "k" = "v";` olabilir (ProofShelf).
SATIR_T4 = re.compile(r'^\s*(?:/\*[^\n]*?\*/\s*)?"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;', re.M)
SWIFT_TR = re.compile(r'\b\w+Tr:\s*"((?:[^"\\]|\\.)*)"')
JSON_ID = ("anahtar", "kimlik", "id", "hal", "modifierId")


def _nesneler(o):
    if isinstance(o, dict):
        yield o
        for v in o.values():
            yield from _nesneler(v)
    elif isinstance(o, list):
        for v in o:
            yield from _nesneler(v)


def tr_metinleri():
    """T4 · (kimlik, TR metni) — oyuncu metninin canlı ve paket kopyaları."""
    for p in sorted((LOC / "tr.lproj").glob("*.strings")):
        for m in SATIR_T4.finditer(p.read_text(encoding="utf-8")):
            if not m.group(1).startswith("sk."):
                yield f"tr.lproj/{p.stem}#{m.group(1)}", m.group(2), (p.stem, m.group(1))
    paket = KOK / "ContentPacks"
    for p in sorted(list(paket.rglob("*.tr.strings.pending")) + list(paket.rglob("*.tr.strings"))):
        rel = p.relative_to(KOK).as_posix()
        for m in SATIR_T4.finditer(p.read_text(encoding="utf-8")):
            yield f"{rel}#{m.group(1)}", m.group(2), None
    for p in sorted(paket.rglob("*.json")):
        rel = p.relative_to(KOK).as_posix()
        for o in _nesneler(json.loads(p.read_text(encoding="utf-8"))):
            ad = next((o[a] for a in JSON_ID if isinstance(o.get(a), str)), "?")
            for k, v in o.items():
                if isinstance(v, str) and (k == "TR" or k.endswith("_TR")):
                    yield f"{rel}#{ad}:{k}", v, None
    for p in sorted((KOK / "CryptoHighway").rglob("*.swift")):
        rel = p.relative_to(KOK).as_posix()
        for no, satir in enumerate(p.read_text(encoding="utf-8").splitlines(), 1):
            if satir.lstrip().startswith("//"):
                continue
            for m in SWIFT_TR.finditer(satir):
                yield f"{rel}:{no}", m.group(1), None


def tablolar():
    out = {}
    for dil in ("en", "tr"):
        for p in sorted((LOC / f"{dil}.lproj").glob("*.strings")):
            d = {m.group(1): m.group(2) for m in SATIR.finditer(p.read_text(encoding="utf-8"))}
            out.setdefault(p.stem, {})[dil] = d
    return out


def main() -> int:
    t = tablolar()
    kirmizi, aday = [], 0
    for tablo, d in sorted(t.items()):
        en, tr = d.get("en", {}), d.get("tr", {})
        for k, v in en.items():
            if k.startswith("sk.") or not EN_BOARD.search(v) or k not in tr:
                continue
            aday += 1
            if (tablo, k) in ISTISNA:
                continue
            w = tr[k]
            m = TR_YASAK.search(w)
            if m:
                kirmizi.append(f"T1 · {tablo}:{k} = \"{w[:70]}\"  ← \"{m.group(0)}\" (EN \"{v[:40]}\")")
            elif EN_LIDER.search(v) and TR_SIRALAMA.search(w):
                kirmizi.append(f"T2 · {tablo}:{k} = \"{w[:70]}\"  ← sıralama (EN leaderboard)")
    for (tablo, k), neden in ISTISNA.items():
        d = t.get(tablo, {})
        if k not in d.get("en", {}) or k not in d.get("tr", {}) or not EN_BOARD.search(d["en"][k]):
            kirmizi.append(f"T3 · ölü istisna {tablo}:{k} ({neden})")
    taranan, gorulen = 0, set()
    kaynak = {"canlı": 0, "paket dize": 0, "paket JSON": 0, "Swift": 0}
    for kimlik, w, canli in tr_metinleri():
        taranan += 1
        kaynak["canlı" if kimlik.startswith("tr.lproj/") else "Swift" if kimlik.startswith("CryptoHighway/")
               else "paket JSON" if ".json#" in kimlik else "paket dize"] += 1
        if not TR_TAHTA.search(w):
            continue
        if kimlik in ISTISNA_TAHTA:
            gorulen.add(kimlik)
            continue
        if canli in ISTISNA:
            continue
        kirmizi.append(f"T4 · {kimlik} = \"{w[:70]}\"  ← tahta (leaderboard → tablo · pano · oyun alanı istisna)")
    for kimlik, neden in ISTISNA_TAHTA.items():
        if kimlik not in gorulen:
            kirmizi.append(f"T5 · istisna kapandı ya da kimlik yok: {kimlik} ({neden}) — ISTISNA_TAHTA'dan sil")
    taban = {"canlı": 4000, "paket dize": 500, "paket JSON": 200, "Swift": 3}
    kor = [f"{k} {kaynak[k]} (≥ {v})" for k, v in taban.items() if kaynak[k] < v]
    if aday < 40 or len(t) < 20 or kor:
        print(f"🔴 VAKUM: EN board satırı {aday} (≥ 40) · tablo {len(t)} (≥ 20) · "
              f"T4 {' · '.join(kor) or 'tam'} — dedektör kör")
        return 1
    if kirmizi:
        for s in kirmizi:
            print(f"  · {s}")
        print(f"🔴 TR TABLO ADI — {len(kirmizi)} ihlal: leaderboard TR'de tablo / liderlik tablosu (KARAR 59 n).")
        return 1
    print(f"✅ TR TABLO ADI TEK SÖZ — {aday} EN board satırı · tahta/kurul/Leaderboard 0 · "
          f"{len(ISTISNA)} KARAR'lı istisna (oyun alanı) · T4 {taranan} TR metni, tahta yalnız "
          f"{len(ISTISNA_TAHTA)} yazılı istisnada")
    return 0


sys.exit(main())
