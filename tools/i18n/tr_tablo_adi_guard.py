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
  V  VAKUM — EN "board/leaderboard" satırı ≥ 40 · tablo ≥ 20.

═══ KAPSAM — YAZILI ══════════════════════════════════════════════════════
  · `sk.*` anahtarları Server'ın aynasıdır (`sk_i18n_ayna_guard`); evleri
    `Server/src/content/sk/i18n/tr/*.json` — orada düzelir (ör.
    `arcade.tahta` "ARCADE TAHTASI", `cip/cekmece.leaderboards`). Bu nöbet
    onları SAYMAZ, ihlal listesine yazmaz; Server dilimine raporlanır.
  · ⓘ sayfaları (sk-bilgi aynası) da Server'ındır.

MUTASYON: `tr_tablo_adi_mutasyon.py`.
"""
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
    if aday < 40 or len(t) < 20:
        print(f"🔴 VAKUM: EN board satırı {aday} (≥ 40) · tablo {len(t)} (≥ 20) — dedektör kör")
        return 1
    if kirmizi:
        for s in kirmizi:
            print(f"  · {s}")
        print(f"🔴 TR TABLO ADI — {len(kirmizi)} ihlal: leaderboard TR'de tablo / liderlik tablosu (KARAR 59 n).")
        return 1
    print(f"✅ TR TABLO ADI TEK SÖZ — {aday} EN board satırı · tahta/kurul/Leaderboard 0 · "
          f"{len(ISTISNA)} KARAR'lı istisna (oyun alanı)")
    return 0


sys.exit(main())
