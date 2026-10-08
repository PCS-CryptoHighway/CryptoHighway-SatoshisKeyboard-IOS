#!/usr/bin/env python3
"""
"CHAIN" ÇİFT-YAZIM NÖBETİ — bir kelime, üç anlam, tek oyun-içi sözlük (İÇ-B6 · indeks:2.6, 2026-09-10)

═══ ÖLÇÜLEN DURUM ═══════════════════════════════════════════════════════════
"Chain" kelimesi üç ayrı anlamda yaşıyor: (1) MEKANİK birim — bir Omegatsu
tamamlaması = 1 Chain (`currentChainCount`); (2) item kodu `TETSU_CHAIN`
(Tetsu setinin reliki); (3) pazarlama dili "tap-chain dōjō" (sunucu
site/landing). Oyuncunun okuduğu tablolarda (EN/TR) bugün: TR'de İngilizce
"Chain" 0 · EN'de "tap-chain" 0 · tanım cümleleri iki dilde var. Bu nöbet o
hâli KİLİTLER — çift yazım geri sızamaz, tanım silinemez.

═══ YASALAR ═════════════════════════════════════════════════════════════════
  Y1  TR tablosunda hiçbir DEĞER İngilizce "chain" kelimesini taşımaz
      (kelime sınırı, büyük/küçük fark etmez). Mekanik TR'de "zincir"dir.
  Y2  Oyun-içi TANIM iki dilde CANLI: `lfa.tut.mech.attempt.t` ("Each Chain =
      Attempt" / "Her Zincir = Deneme") ve `streak.tut.chains.1`
      ("Each Omegatsu completion = 1 Chain" / "… = 1 zincir"); EN değer
      "Chain" (büyük C) taşır, TR değer "zincir"/"Zincir" taşır.
  Y3  Pazarlama biçimi "tap-chain" iki tabloda da 0 — oyun-içi sözlük
      pazarlama dilini ödünç almaz.
  Y4  VAKUM: EN'de "chain" geçen değer < 20 ise ölçüm yok.

═══ TEK İSTİSNA — AJAN KOMUT ALINTISI (2026-10-01, KARAR 22) ═══════════════
SK·AI ayrıştırıcısı yalnız İngilizce okur (`SKAjan.komut`, prototip
`agent.ts`); TR `sk.ajan.*` dizeleri oyuncunun YAZACAĞI komutu tırnak içinde
İngilizce verir ("buy 10 H2O on-chain" — marka sözlüğünün `on Jupiter` →
`on-chain` kuralı, ⓘ `agent` TR'si de aynı komutu öğretir). Tırnaklı komut
mekanik "Chain" değildir → Y1 YALNIZ `sk.ajan.*` anahtarlarında `\\"…\\"` içini
saymaz. Tırnak dışı "chain" ve başka anahtardaki tırnak hâlâ kırmızı
(mutasyon MZ5 · MZ6). Ajan TR komut okumaya başlarsa istisna kalkar.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
TABLOLAR = {
    "en": KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings",
    "tr": KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings",
}
STRINGS = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')
CHAIN = re.compile(r"\bchain\b", re.I)
TANIM = ("lfa.tut.mech.attempt.t", "streak.tut.chains.1")
AJAN_ONEK = "sk.ajan."
ALINTI = re.compile(r'\\".*?\\"')


def tablo(p: Path) -> dict:
    t = {}
    for satir in p.read_text(encoding="utf-8").splitlines():
        m = STRINGS.match(satir)
        if m:
            t[m.group(1)] = m.group(2)
    return t


def main() -> int:
    for p in TABLOLAR.values():
        if not p.exists():
            print("🔴 VAKUM: sözlük yok — %s" % p.name)
            return 2
    en, tr = tablo(TABLOLAR["en"]), tablo(TABLOLAR["tr"])
    en_chain = [k for k, v in en.items() if CHAIN.search(v)]
    if len(en_chain) < 20:
        print("🔴 VAKUM: EN'de 'chain' taşıyan değer %d (< 20) — ölçüm yok" % len(en_chain))
        return 2
    ihlal = []
    muaf = 0
    for k, v in tr.items():
        bakilan = v
        if k.startswith(AJAN_ONEK):
            muaf += sum(1 for a in ALINTI.findall(v) if CHAIN.search(a))
            bakilan = ALINTI.sub("", v)
        if CHAIN.search(bakilan):
            ihlal.append("Y1 TR `%s` İngilizce 'chain' taşıyor: %s" % (k, v[:70]))
    for k in TANIM:
        ev, tv = en.get(k), tr.get(k)
        if not ev or "Chain" not in ev:
            ihlal.append("Y2 EN tanım `%s` yok ya da 'Chain' (büyük C) taşımıyor" % k)
        if not tv or not re.search(r"zincir", tv, re.I):
            ihlal.append("Y2 TR tanım `%s` yok ya da 'zincir' taşımıyor" % k)
    for dil, t in (("en", en), ("tr", tr)):
        for k, v in t.items():
            if "tap-chain" in v.lower():
                ihlal.append("Y3 %s `%s` pazarlama biçimi 'tap-chain' taşıyor" % (dil, k))
    if ihlal:
        print("🔴 CHAIN ÇİFT-YAZIM: %d ihlal" % len(ihlal))
        for s in ihlal:
            print("   ✕ %s" % s)
        return 1
    print("✅ CHAIN TEK SÖZLÜK — EN 'chain' %d değer · TR İngilizce 'chain' 0 · tanım 2 anahtar iki dilde · 'tap-chain' 0"
          " · ajan komut alıntısı muaf %d" % (len(en_chain), muaf))
    return 0


sys.exit(main())
