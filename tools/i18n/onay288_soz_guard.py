#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — Onay 288 · iOS söz dilimi (G10 özdeyişler · G17 Orders · G22 Oyunlar kartı), 2026-11-16

Kaynak: `DENETIM-TR-ONAY-288.md` «Kesin baytlar / kurallar» + «Uygulama». Baytları bağımsız okur yazdı;
bu nöbet onları sha256[:12] ile çiviler (bayt kayarsa kırmızı) ve uygulama kurallarını sınar.

  B  BAYT — her anahtarın TR (ve değişmeyen EN) değeri okurun kesin baytı; sha256(UTF-8)[:12] tabloyla aynı.
  K  KAYIT — [K] kaydı baytla tutarlı: çevrilen anahtar mühür / muafiyet listesinde kalmaz, mühürlenen anahtar
     satır başı `/* [K] */` taşır (`tools/ortak/kaynak.py` `muhurlu_anahtarlar`).
  V1 VAKUM — kaynaklar okunur; okunamayan dosya / bulunamayan anahtar = 🔴.

Koşum: python3 tools/i18n/onay288_soz_guard.py · Mutasyon: `onay288_soz_mutasyon.py` (SK_ONAY288_KOK=<kopya>).
"""
from __future__ import annotations

import hashlib
import os
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from kaynak import muhurlu_anahtarlar, strings_kayitlari  # noqa: E402

KOK = Path(os.environ.get("SK_ONAY288_KOK") or Path(__file__).resolve().parents[2])
LOC = KOK / "CryptoHighway" / "Localization"

# (tablo, anahtar, EN kesin, TR kesin, TR sha256[:12]) — DENETIM-TR-ONAY-288 «Kesin baytlar»
BAYTLAR = [
    ("Localizable", "lfa.mantra.line1", "STOP COUNTING", "SAYMAYI BIRAK", "f6c52b4190df"),
    ("Localizable", "lfa.mantra.line2", "JUST ATTACK", "SADECE SALDIR", "491da1aea635"),
    ("Footing", "footing.mantra.wrote", "YOU WROTE THIS.", "BUNU SEN YAZDIN.", "cb9a5caec7cf"),
    ("Localizable", "orders.threeOrders", "THE THREE ORDERS", "ÜÇ ORDER", "53d4543e771d"),
    ("SKBtcFall", "btcfall.play.title", "BTC FALL", "BTC FALL", "348a2239cd9b"),
    # G12 · G17 ayna satırları (evi Server `src/content/sk/i18n/tr/cekmece.json`; iOS `ayna.py --i18n` ile çeker)
    ("Localizable", "sk.cekmece.caravan", "CARAVAN", "CARAVAN", "85a3fa31d32e"),
    ("Localizable", "sk.cekmece.locker", "LOCKER", "KAZANIM DOLABI", "147df0413a8b"),
]
# G10 F6 mühürler (bayt 0): satır başı `/* [K] */`, EN + TR tablo — KARAR 132 c, NOT-3
MUHURLER = [
    ("Footing", "footing.mantra.remembers"),
    ("Footing", "footing.mantra.neverStands"),
    ("Kanit", "kanit.mantra"),
    ("Sicil", "sicil.mantra"),
]
# G10 F3 koç havuzu: dizinin hemen üstünde `i18n:[K]` (DENETIM «Uygulama» :263 · :273 · :316)
LFAPLAY = KOK / "CryptoHighway" / "View" / "Main" / "Game" / "LFAPlayView.swift"
KOC_HAVUZLARI = ["coachIdlePrompts", "coachActivePrompts", "coachHardPrompts"]
# G22 Oyunlar kartı: başlık `btcfall.play.title` («BTC FALL» · 348a2239cd9b), açık hâlde ad bir kez (NOT-11)
OYUNLAR = KOK / "CryptoHighway" / "View" / "Main" / "Games" / "GamesHubView.swift"
BTCKART = KOK / "CryptoHighway" / "SK" / "BtcFall" / "SKBtcFallHubKarti.swift"
PAKET = KOK / "ContentPacks" / "durus-hafizasi"
DURUS_MUT = KOK / "tools" / "numbers" / "durus_hafizasi_mutasyon.py"


def sha(s: str) -> str:
    return hashlib.sha256(s.encode("utf-8")).hexdigest()[:12]


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"okunamadı: {p.relative_to(KOK) if p.is_relative_to(KOK) else p} ({e})")
        return ""


def main() -> int:
    yasa: dict[str, list[str]] = {"B": [], "K": [], "V1": []}
    tablolar: dict[tuple[str, str], dict] = {}
    metinler: dict[tuple[str, str], str] = {}

    def tablo(dil: str, ad: str) -> dict:
        if (dil, ad) not in tablolar:
            m = oku(LOC / f"{dil}.lproj" / f"{ad}.strings", yasa)
            metinler[(dil, ad)] = m
            tablolar[(dil, ad)] = strings_kayitlari(m) if m else {}
        return tablolar[(dil, ad)]

    # ── B · baytlar ──────────────────────────────────────────────────────
    for ad, anahtar, en_k, tr_k, tr_sha in BAYTLAR:
        if sha(tr_k) != tr_sha:
            yasa["B"].append(f"{anahtar}: nöbetin kendi TR sabiti tablo sha'sını tutmuyor ({sha(tr_k)} ≠ {tr_sha})")
        en, tr = tablo("en", ad), tablo("tr", ad)
        if anahtar not in en or anahtar not in tr:
            yasa["V1"].append(f"{ad}.strings: `{anahtar}` EN/TR tablosunda yok")
            continue
        if en[anahtar] != en_k:
            yasa["B"].append(f"{ad}/{anahtar}: EN «{en[anahtar]}» ≠ kesin «{en_k}» (EN değişmez)")
        if tr[anahtar] != tr_k:
            yasa["B"].append(f"{ad}/{anahtar}: TR «{tr[anahtar]}» ({sha(tr[anahtar])}) ≠ kesin «{tr_k}» ({tr_sha})")

    # ── K · G10 lfa.mantra.line1/2: [K] yorumundan ve kopya muafiyetinden çıktı ──
    tr_loc = metinler.get(("tr", "Localizable"), "")
    blok = re.search(r"// \[K\] — F3\.1, çevrilmeden anahtarlanır.*?\n(?://.*\n)*", tr_loc)
    if not blok:
        yasa["V1"].append("tr Localizable: C9 D4 `[K] — F3.1` yorum bloğu bulunamadı")
    elif "lfa.mantra.line" in blok.group(0):
        yasa["K"].append("tr Localizable: `[K] — F3.1` yorumu hâlâ lfa.mantra.line1/2'yi çevrilmez sayıyor")
    kopya = oku(KOK / "tools" / "i18n" / "tr_etiket_kopyasi_guard.py", yasa)
    if kopya and re.search(r'^\s*"lfa\.mantra\.line[12]"\s*:', kopya, flags=re.M):
        yasa["K"].append("tr_etiket_kopyasi_guard ISTISNA: lfa.mantra.line1/2 bayat muafiyet olarak duruyor")

    # ── K · G10 footing.mantra.wrote: canlı tablo = paket; [K] listesinden çıktı (NOT-1) ──
    import json
    paket_tr = strings_kayitlari(oku(PAKET / "Footing.tr.strings.pending", yasa))
    if paket_tr and paket_tr.get("footing.mantra.wrote") != "BUNU SEN YAZDIN.":
        yasa["K"].append(f"Footing.tr.strings.pending: wrote «{paket_tr.get('footing.mantra.wrote')}» ≠ canlı tablo baytı")
    icerik = oku(PAKET / "durus-hafizasi-icerik.json", yasa)
    if icerik:
        try:
            m = json.loads(icerik).get("metinler", {})
            if any(x.get("anahtar") == "footing.mantra.wrote" for x in m.get("mantralar_K", [])):
                yasa["K"].append("durus-hafizasi-icerik.json: footing.mantra.wrote hâlâ `mantralar_K`de (Y12 TR'yi kırmızı sayar)")
            if "footing.mantra.wrote" not in m.get("cevrilenler", []):
                yasa["K"].append("durus-hafizasi-icerik.json: footing.mantra.wrote `cevrilenler`de değil")
        except ValueError as e:
            yasa["V1"].append(f"durus-hafizasi-icerik.json ayrıştırılamadı ({e})")
    mut = oku(DURUS_MUT, yasa)
    if mut and '"footing.mantra.wrote" = "BUNU SEN YAZDIN.";' in mut:
        yasa["K"].append("durus_hafizasi_mutasyon m15 hâlâ onaylı TR baytını «ihlal» diye yazıyor (mutasyon yeşil kalır)")

    # ── K · G10 dört mühür: satır başı `/* [K] */`, değer EN = TR ────────────
    for ad, anahtar in MUHURLER:
        en, tr = tablo("en", ad), tablo("tr", ad)
        for dil in ("en", "tr"):
            if anahtar not in tablo(dil, ad):
                yasa["V1"].append(f"{dil} {ad}.strings: `{anahtar}` yok")
            elif anahtar not in muhurlu_anahtarlar(metinler.get((dil, ad), "")):
                yasa["K"].append(f"{dil} {ad}.strings: `{anahtar}` satır başı `/* [K] */` mührü taşımıyor")
        if anahtar in en and anahtar in tr and en[anahtar] != tr[anahtar]:
            yasa["B"].append(f"{ad}/{anahtar}: mühürlü değer TR'de EN'den ayrışmış («{tr[anahtar]}»)")

    # ── K · G10 koç havuzu: `private let <havuz>: [String] = [` satırının bir üstü `i18n:[K]` ──
    lfa = oku(LFAPLAY, yasa)
    if lfa:
        satirlar = lfa.split("\n")
        for havuz in KOC_HAVUZLARI:
            idx = [i for i, s in enumerate(satirlar) if s.strip() == f"private let {havuz}: [String] = ["]
            if len(idx) != 1:
                yasa["V1"].append(f"LFAPlayView: `{havuz}` dizisi {len(idx)} kez bulundu (1 beklenir)")
            elif idx[0] == 0 or "i18n:[K]" not in satirlar[idx[0] - 1]:
                yasa["K"].append(f"LFAPlayView: `{havuz}` dizisinin üstünde `i18n:[K]` satırı yok")

    # ── K · G22: kart başlığı modülün adı; açık hâlin gövdesinde ad tek satır ──
    def kodsuz(s: str) -> str:
        return "\n".join(l for l in s.split("\n") if not l.strip().startswith("//"))
    oy = kodsuz(oku(OYUNLAR, yasa))
    if oy:
        m = re.search(r"SKBtcFallHubKarti\(\s*title:\s*([^,\n]+),", oy)
        if not m:
            yasa["V1"].append("GamesHubView: `SKBtcFallHubKarti(title:` çağrısı bulunamadı")
        elif m.group(1).strip() != 'SKBtcFallMetin.t("btcfall.play.title")':
            yasa["K"].append(f"GamesHubView: BTC Fall kartının başlığı `{m.group(1).strip()}` "
                             f"(beklenen `SKBtcFallMetin.t(\"btcfall.play.title\")`; MERGEFALL yalnız kod adı)")
        if re.search(r'"MERGEFALL"', oy):
            yasa["K"].append("GamesHubView: çıplak `\"MERGEFALL\"` literali çiziliyor")
    bk = kodsuz(oku(BTCKART, yasa))
    if bk:
        i, j = bk.find("if SKBtcFallKayit.modulAcik {"), bk.find("} else {\n            dovuluyor")
        if i < 0 or j < 0:
            yasa["V1"].append("SKBtcFallHubKarti: açık hâl dalı (`modulAcik` … `dovuluyor`) bulunamadı")
        else:
            acik = bk[i:j]
            if "Text(verbatim: title)" not in acik:
                yasa["V1"].append("SKBtcFallHubKarti: açık hâlde başlık satırı yok")
            if "btcfall.play.title" in acik:
                yasa["K"].append("SKBtcFallHubKarti: açık hâlde `btcfall.play.title` üst satırı duruyor — ad iki kez basılır")

    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        print("🔴 onay288_soz:")
        for k, v in kirmizi.items():
            for s in v:
                print(f"   {k}  {s}")
        return 1
    print(f"✅ onay288_soz: B {len(BAYTLAR)} anahtar kesin baytta (TR sha tabloyla aynı, EN değişmedi) · "
          f"K lfa.mantra.line1/2 [K] yorumunda ve kopya muafiyetinde değil · footing.mantra.wrote paket = canlı, `mantralar_K` dışında · {len(MUHURLER)} mühür EN + TR satır başında · {len(KOC_HAVUZLARI)} koç havuzu `i18n:[K]` · "
          f"BTC Fall kartı adı modül tablosundan, açık hâlde tek satır")
    return 0


if __name__ == "__main__":
    sys.exit(main())
