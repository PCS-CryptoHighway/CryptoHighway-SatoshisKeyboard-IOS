#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
TR YER TUTUCU SIRASI NÖBETİ — TR cümlede argüman EN'deki ROLÜNÜ korur
(2026-10-09 iOS Blok 117, orkestra local_8d536373)

═══ NEDEN DOĞDU ══════════════════════════════════════════════════════════════
Türkçe cümle sırası İngilizceden farklıdır; sırasız `%d`/`%@` taşıyan TR satırı
argümanları EN sırasıyla alır. İki canlı hata ölçüldü:
  · `fight.bout.answered` EN "You answered %d of %d strikes" (cevaplanan, toplam)
    ↔ TR "%d vuruşun %d'ine" → 2/5 için "2 vuruşun 5'ine" (ters).
  · `sk.events.soru` EN "%@ above %@ at %@ UTC?" (sembol, fiyat, saat) ↔ TR
    "%@, %@ UTC'de %@ üstünde mi?" → "Bitcoin, $81.750 UTC'de 23:00 üstünde mi?"
    (Server Blok 118 konumluya çevirdi; iOS Blok 122 aynası aldı).
Tarama: TR'de iki ve daha çok sırasız yer tutuculu 125 satır okundu; ters
olan yalnız bu ikisi. Kuralı iki yasa genel olarak taşır.

═══ YASALAR ══════════════════════════════════════════════════════════════════
  Y1 · KESİR  — TR "M X'in N'i" yapısı (sayı + ilgi ekli sözcük + sayı'ek)
                ile EN "N of M" aynı satırda: TR'nin TOPLAM yeri EN'in "of"tan
                sonraki argümanı, PARÇA yeri "of"tan önceki argümanı olmalı.
  Y2 · ÇAPA   — EN ve TR değerinde aynı yazılan Latin sözcük (UTC, GOLD, x,
                Tier…) bir yer tutucuya bitişikse (aynı yanda, en çok bir boşluk)
                iki dilde AYNI argüman olmalı. "→" de çapadır (ELO a → b).
                ⚠ Kör nokta (mutasyonla ölçüldü): aynı çapa bir dilde iki
                argümana bitişikse ("%d GOLD gerekiyor, sende %d GOLD var")
                yasa karar vermez — TR'de yan cümle sırası meşru değişebilir.
  Y3 · İSTİSNA — Server'ın sahibi olduğu `sk.*` şablonu iOS'ta düzeltilemez
                (ayna Server → iOS bayt bayt; `sk_i18n_ayna`). Yazılı istisna
                yalnız ihlal SÜRDÜKÇE geçerlidir; ihlal kalkınca istisna bayat
                sayılır → 🔴 (silinsin). Gerekçe ve sahibi satırda yazılı.
VAKUM: TR tablo ≥ 10 · iki dilde çoklu yer tutuculu satır ≥ 100 · Y1 kesir ≥ 3;
altında YEŞİL DEMEZ (🔴).
Mutasyon: `python3 tools/i18n/tr_yer_tutucu_sirasi_mutasyon.py`.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from cogul_metin import cogul_metinleri  # noqa: E402 — stringsdict girişleri de tablodadır (Blok 156)

KOK = Path(__file__).resolve().parents[2]
LOC = KOK / "CryptoHighway" / "Localization"
STRINGS_SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')
S = r"%(?:(\d+)\$)?[-+ 0#']*\d*(?:\.\d+)?(?:hh|h|ll|l|q|z|t|j)?[@dDiuUxXoOfFeEgGcCsSpaA]"
SPEC = re.compile(r"%%|" + S)
SAYI = r"%(?:\d+\$)?[-+ 0#']*\d*(?:hh|h|ll|l|q|z|t|j)?[@dDiuU]"
EN_OF = re.compile(rf"({SAYI})(?: [A-Za-z]+)? of ({SAYI})")
TR_KESIR = re.compile(rf"({SAYI}) [A-Za-zÇĞİÖŞÜçğıöşü]*[aeıioöuü]n ({SAYI})['’]")

# Y3 — Server şablonu istisnaları. Boş: `sk.events.soru` Server Blok 118'de
# konumluya döndü (TR `{{p1}}, {{p3}} UTC'de {{p2}} üstünde mi?` +
# `yerTutucu["events:soru"].tr` = %1$@ %3$@ %2$@), iOS Blok 122 `ayna.py --i18n`
# ile aldı; bayatlayan istisna silindi.
ISTISNA: dict[str, str] = {
}


def tablo(yol: Path) -> dict[str, str]:
    t: dict[str, str] = {}
    for s in yol.read_text(encoding="utf-8").splitlines():
        m = STRINGS_SATIR.match(s)
        if m:
            t[m.group(1)] = m.group(2)
    for k, v in cogul_metinleri(yol).items():
        t.setdefault(k, v)
    return t


def belirtecler(v: str) -> list[tuple[int, int, int]]:
    """(başlangıç, bitiş, argüman 1-tabanlı) — konumlu ya da sıralı."""
    out: list[tuple[int, int, int]] = []
    sira = 0
    for m in SPEC.finditer(v):
        if m.group(0) == "%%":
            continue
        if m.group(1):
            a = int(m.group(1))
        else:
            sira += 1
            a = sira
        out.append((m.start(), m.end(), a))
    return out


def arguman(v: str, konum: int) -> int | None:
    return next((a for s, _, a in belirtecler(v) if s == konum), None)


def komsular(v: str) -> dict[tuple[str, str], set[int]]:
    out: dict[tuple[str, str], set[int]] = {}
    for s, e, a in belirtecler(v):
        sonra = re.match(r" ?([A-Za-z0-9]+|→)", v[e:])
        once = re.search(r"([A-Za-z0-9]+|→) ?$", v[:s])
        if sonra:
            out.setdefault(("sonra", sonra.group(1)), set()).add(a)
        if once:
            out.setdefault(("once", once.group(1)), set()).add(a)
    return out


def main() -> int:
    tr_dosyalar = sorted((LOC / "tr.lproj").glob("*.strings"))
    k: list[str] = []
    istisna_gorulen: set[str] = set()
    cift = kesir = 0
    for tr_yol in tr_dosyalar:
        en_yol = LOC / "en.lproj" / tr_yol.name
        if not en_yol.exists():
            continue
        tr, en = tablo(tr_yol), tablo(en_yol)
        for anahtar, tv in tr.items():
            ev = en.get(anahtar)
            if ev is None or len(belirtecler(tv)) < 2 or len(belirtecler(ev)) < 2:
                continue
            cift += 1
            ad = f"{tr_yol.name}:{anahtar}"
            bulgu: list[str] = []
            # ── Y1 kesir ───────────────────────────────────────────────────
            mt = TR_KESIR.search(tv)
            if mt:
                kesir += 1
                me = EN_OF.search(ev)
                if me:
                    tr_toplam, tr_parca = arguman(tv, mt.start(1)), arguman(tv, mt.start(2))
                    en_parca, en_toplam = arguman(ev, me.start(1)), arguman(ev, me.start(2))
                    if (tr_toplam, tr_parca) != (en_toplam, en_parca):
                        bulgu.append(f"Y1 {ad}: TR kesir toplam=arg{tr_toplam} parça=arg{tr_parca} ↔ "
                                     f"EN «of» parça=arg{en_parca} toplam=arg{en_toplam} — «{tv[:70]}»")
            # ── Y2 çapa ────────────────────────────────────────────────────
            a, b = komsular(ev), komsular(tv)
            for cap in sorted(set(a) & set(b)):
                if len(a[cap]) == 1 and len(b[cap]) == 1 and a[cap] != b[cap]:
                    yan, soz = cap
                    bulgu.append(f"Y2 {ad}: «{soz}» {'öncesi' if yan == 'sonra' else 'sonrası'} EN arg{min(a[cap])} "
                                 f"↔ TR arg{min(b[cap])} — «{tv[:70]}»")
            if bulgu and ad in ISTISNA:
                istisna_gorulen.add(ad)
                continue
            k.extend(bulgu)
    # ── Y3 bayat istisna ───────────────────────────────────────────────────
    for ad, neden in ISTISNA.items():
        if ad not in istisna_gorulen:
            k.append(f"Y3 istisna bayat (ihlal yok artık, satırı sil): {ad} — {neden}")
    # ── VAKUM ──────────────────────────────────────────────────────────────
    if len(tr_dosyalar) < 10 or cift < 100 or kesir < 3:
        k.append(f"VAKUM TR tablo {len(tr_dosyalar)} (≥10) · çoklu yer tutuculu çift {cift} (≥100) · kesir {kesir} (≥3)")

    if k:
        for x in k:
            print(f"🔴 {x}")
        print(f"🔴 TR YER TUTUCU SIRASI: {len(k)} ihlal")
        return 1
    print(f"✅ TR YER TUTUCU SIRASI: {cift} çoklu yer tutuculu satır · kesir {kesir} · çapa uyumlu · "
          f"yazılı istisna {len(ISTISNA)} (Server şablonu)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
