#!/usr/bin/env python3
"""
EŞYA NÖBETİ — KARAR 94 · DENETIM-TR-ONAY-8-2026-10-15.md §B (iOS Blok 244
`sk-ios-esya-244`; KARAR 57 · 81 · 94)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 Oyun eşyası rolü TR'de dört sözle çiziliyordu: 140 değerde «eşya», 50
 değerde «item», 4 değerde «Ürün», 1 değerde «nesne». Aynı oyuncu Wallet'ın
 boş hâlinde «Henüz item yok», LFK'nın boş hâlinde «Henüz eşya yok» okuyordu.
 KARAR 94: bu rolün TR sözü **eşya**. Bu nöbet öteki üç sözün geri dönmesini
 yakalar.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  E1 BEKLENEN + DEFTER — 65 TR satırı denetim metninde bayt bayt (TR onay 8
     §B 55 · onay 9 §C 5 + §D 5); EN tabloda anahtar var (eksiltme yasak).
     TR onay 9 (Blok 248) 45'ini ONAY'ladı → `esya244_onaysiz_tr.txt`de kalırsa
     🔴; Blok 248'in yazdığı 20 satır (YENI_248) defterde kaldı; TR onay 10
     (Blok 260 §A) 20/20 ONAY'ladı → onlar da defterde kalırsa 🔴. Defterde
     Blok 260'ın yazdığı stringsdict satırı (YENI_260) da TR onay 13 (Blok
     261 (B)) ile ONAY → defter boş; değeri STRINGSDICT_BEKLENEN'de bayt bayt. EN `menu.row.itemTerminal` = «Item Terminal».
  E2 SÖZ — bütün tr.lproj değerlerinde (.strings + .stringsdict) «item»
     (item'lar · Item · ITEM · itemlar …), «ürün» ve «nesne» sözcükleri 0.
     Dar istisna yalnız ISTISNA'da: Item Terminal dünya-çip-çekmece adı
     (KARAR 57 d'deki Keyboard istisnası gibi) · mağaza/IAP rolü «ürün».
     («nesne» ×5 bekleyeni Blok 248 §C ile kapandı → 0.) İstisna sözcüğü
     kaybederse BAYAT 🔴 (sil).
  K1 TAKAS (KARAR 95) — TR'de trade = işlem · barter = takas · exchange =
     bozdurma; «takas» yalnız barter rolünde: `barter.*` · `friends.barter*` ·
     `errors.social.barter*` ve TAKAS_ISTISNA'daki gerekçeli satırlar (devredilemez
     üçlüsü «hediye/takas/satış edilemez» · vitrin swap · mecaz · on-chain swap ·
     bekleyen trade satırı). Trade rolü anahtarlarında (market.err.trade ·
     etiket.trade · history.* · trade.leverage.* · sim.notice.*) «takas» 0.
  K2 YAZIM — tr+en'de «Item-Terminal» 0 (ad Item Terminal); TR'de
     «Inventory'» (İngilizce kelimeye TR ek) 0.
  E3 BOŞ HÂL — Wallet `empty.wallet.items.title` · LFK `lfk.items.empty.title`
     (SKLfk) · `No items yet` TR üçü de «Henüz eşya yok» (aynı EN cümle).
  E4 KADEME — `lfa.tut.rates.*` TR'de tier adları (Standard · Paragon ·
     Ancient · Primal) çevrilmez; eşya sözü yalnız kademe adının ardında.
  V1 VAKUM — TR değer ≥ 5000 · tablo ≥ 20 · BEKLENEN 65 · ONAY 45 · YENİ 20.
"""
from __future__ import annotations
import pathlib
import re
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
LOC = KOK / "CryptoHighway" / "Localization"
DEFTER = KOK / "tools" / "i18n" / "esya244_onaysiz_tr.txt"

# DENETIM-TR-ONAY-8-2026-10-15.md §B (tr.lproj/Localizable.strings; kaçışlar tablodaki gibi).
# DENETIM-TR-ONAY-8 §B (55; 10'u TR onay 9 §B DÜZELT metniyle) + onay 9 §C «nesne» 5 + §D rol 5 (tr.lproj/Localizable.strings).
BEKLENEN: dict[str, str] = {
    'No Items Yet': 'Henüz Eşya Yok',
    'Item listed successfully!': 'Eşya başarıyla listelendi!',
    'No Items Yet!': 'Henüz Eşya Yok!',
    'Item description': 'Eşya Açıklaması',
    'Omegatsu can drop rare items. Higher combo = better odds.': 'Omegatsu nadir eşya düşürebilir. Yüksek kombo = daha iyi düşüş oranı.',  # Blok 382: KARAR 59 e + 118 d
    'Epic — Any Item +3': 'Destansı — Herhangi Bir Eşya +3',
    'All currencies and items stay inside the game.': 'Tüm paralar ve eşyalar oyunun içinde kalır.',
    'equip.empty.title': 'Kuşanılacak eşya yok',
    'sales.empty.reason': "LFA'da kazandığın eşyalar pazara konabilir — satışların burada görünür.",
    'orders.mine.empty.body': 'Açık teklif Sanal $ bakiyeni, açık ilan eşyanı tutar — dolana ya da sen geri çekene kadar. Şu an hiçbiri yok.',
    'orders.mine.locks.item': '%d EŞYA TUTULUYOR · süresi dolmaz',
    'orders.mine.confirm.sell': 'İlanı geri çekmek istiyor musun? Tuttuğu eşyalar sana geri döner.',
    'trade.bid.accept.confirm': 'Bu teklifi kabul etmek istiyor musun? Eşya teklif sahibine gider, karşılığındaki Sanal $ sana gelir.',
    'The market is not open. Items come from drops — free, for everyone, right now.': "Pazar açık değil. Eşyalar düşüşlerden gelir — ücretsiz, herkese, şu anda.",
    'The top lane is bought once and never closes. Gold and items only — never Virtual $.': 'Üst şerit bir kez alınır ve asla kapanmaz. Yalnız Gold ve eşya — asla Sanal $.',
    'barter.sheet.empty': 'Henüz takas edecek bir şey yok. Kazanılan eşyalar burada görünür.',
    'empty.market.body': 'Şu an meydanda ilan yok. Meydan senin — bir eşya listele ya da birazdan dön.',
    'empty.wallet.items.title': 'Henüz eşya yok',
    'empty.wallet.items.body': 'Düşüş kazanmak için LFA oyna — nadir kombo, nadir eşya.',
    'purchase.subs.wiifm': 'Eşyalar senin, günler değil.',
    'subs.p1xRule': 'Sanal $ asla satılmaz — oyunda kazanılır. Yalnız Gold, scroll ve eşyalar el değiştirir.',
    'pair.owned.emptyTitle': 'Henüz eşya yok.',
    'pair.owned.buyFirst': 'İLK EŞYAYI AL',
    'forge.status.pickSacrifice': "Bir feda eşyası seç ya da Copy Scroll'u aç",  # KARAR 96 (Blok 266): kurban → feda; söz onayı feda266 defterinde
    'guide.subs.i1': 'Basic: girişte 1.500 Gold + bir eşya + altı scroll — sonra her ay 1.500 Gold',
    'guide.subs.i2': 'Premium: girişte tüm taban eşyalar Standard + APS Master — sonra 4.000 Gold ve taban set yeniden',
    'guide.subs.i3': "Pro: girişte tüm taban ve işlev eşyaları Paragon +0 + iki Master — ikinci ay Standard'a döner",
    'guide.drop.i1': "Her 3,7 sn'lik Omegatsu seansından sonra eşya düşebilir",
    'guide.drop.i3': '%0,0999: herhangi bir eşya, Standard +0 · %0,0099: Paragon · %0,0009: Ancient · %0,00009: Primal',
    'guide.forge.i1': 'Eşyaları 4 kademede yükselt: Standard > Paragon > Ancient > Primal Ancient',
    'guide.forge.i2': 'Gold + Sanal $ + feda eşyası + kuşanılı Laser Focus Again Villain gerekir',  # KARAR 96 tamlama (Blok 266)
    'guide.forge.i4': "Copy Scroll feda eşyasının yerine geçer: klavyede ve Quantum Reforge Master'ında her adımda; teçhizatta yalnız Standard'da +9'a kadar — Paragon geçişi ve üstü gerçek feda ister.",  # Blok 395 KARAR 120 a (onay 88) · önce KARAR 96 tamlama (Blok 266) · 118 f (Blok 382)
    'subs.basic.desc': 'En küçük gerçek taahhüt. İlk gün bir eşya ve altı scroll — sonra her ay aynı Gold.',
    'subs.basic.fp2': "Reforge'a hazır 1 taban teçhizat",  # Blok 395 KARAR 120 b (onay 88)
    'subs.basic.ok1': "1.500 Gold + eşya ve scroll'lar",
    'subs.premium.fp2': "Her taban eşya Standard +0 — 1'er adet (Paragon değil)",
    'subs.premium.em2': "Her taban eşya +0 — 1'er adet",
    'subs.premium.ok1': '4.000 Gold + her taban eşya',
    'subs.pro.desc': "Her eşya ve iki işlev Master'ı, Paragon +0'da teslim. İkinci ay Standard'a döner — o satır aşağıda, gizlenmeden.",
    'subs.pro.fp2': "Her eşya Paragon +0 — 1'er adet",
    'subs.pro.em2': "Her taban eşya +0 — 1'er adet",
    'subs.pro.ok1': '22.500 Gold + Paragon eşyalar',
    'subs.ultimate.desc': "Her eşya ve her master, Paragon +0'da teslim. Endgame seti.",
    'subs.ultimate.fp2': "Her eşya Paragon +0 — 1'er adet",
    'subs.ultimate.em2': "Her eşya Paragon +0 — 1'er adet",
    'lfa.tut.moves.drops.d': 'Omegatsu nadir eşya düşürebilir. Yüksek kombo = daha iyi düşüş oranı.',  # Blok 382
    'lfa.tut.rates.normal.t': 'Normal düşüş — Standard eşya',
    'lfa.tut.rates.paragon.t': 'Paragon düşüş — Paragon eşya',
    'lfa.tut.rates.ancient.t': 'Ancient düşüş — Ancient eşya',
    'lfa.tut.rates.primal.t': 'Primal düşüş — Primal Ancient eşya',
    'lfa.tut.virtual.value.d': 'Tüm para birimleri ve eşyalar oyunun içinde kalır.',
    'subsTut.compliance.body': 'Abonelikler Gold, scroll ve eşya verir — Sanal $ asla. Sanal $ yalnız oynanışla kazanılır.',
    'trade.empty.listings.body': 'Satışa başlamak için envanterindeki eşyaları pazarda listele.',
    'forge.selectItem': 'Reforge için bir eşya seç',
    'cryptoEquip.intro': 'Pro işlem üstünlüğünü büyütmek için CryptoMarket eşyalarını kuşan. Kademe rengi ve Reforge seviyesi gücü belirler.',  # Blok 427 KARAR 123 S1 (onay 94) → X60-550 d (onay 252, KARAR 121 c)
    'gift.sheet.pick': 'Göndermek için bir eşya seç.',
    'gift.sheet.empty': 'Henüz hediye edecek bir şey yok. Kazanılan eşyalar burada görünür.',
    'gift.sheet.reason': 'Yalnız kazandığın eşyalar hediye edilebilir. Gerçek parayla alınan sende kalır.',
    'barter.sheet.pick': 'En az bir eşya seç.',
    'barter.sheet.reason': 'Eşyaya eşya. Para yok, gerçek parayla alınan da yok.',
    'market.err.trade': 'İşlem tamamlanmadı',  # KARAR 101 (Blok 266 eki): didn't settle = tamamlanmadı
    'etiket.trade': 'İŞLEM',
    'sim.notice.positions': 'Oyun içi pozisyonlar — sanal para birimi; gerçek para ya da bozdurma yok.',
    'sim.notice.trade': 'Oyun içi işlem — sanal para birimi; gerçek para ya da bozdurma yok.',
    'menu.row.itemTerminal': 'Item Terminal',
}
# TR onay 9 (Blok 248) §B: 45 satır ONAY → defterde KALMAZ.
ONAY_248 = {
    'No Items Yet',
    'Item listed successfully!',
    'No Items Yet!',
    'Item description',
    'Omegatsu can drop rare items. Higher combo = better odds.',
    'Epic — Any Item +3',
    'All currencies and items stay inside the game.',
    'equip.empty.title',
    'sales.empty.reason',
    'orders.mine.empty.body',
    'orders.mine.locks.item',
    'orders.mine.confirm.sell',
    'trade.bid.accept.confirm',
    'The market is not open. Items come from drops — free, for everyone, right now.',
    'The top lane is bought once and never closes. Gold and items only — never Virtual $.',
    'barter.sheet.empty',
    'empty.market.body',
    'empty.wallet.items.title',
    'empty.wallet.items.body',
    'purchase.subs.wiifm',
    'pair.owned.emptyTitle',
    'pair.owned.buyFirst',
    'forge.status.pickSacrifice',
    'guide.subs.i1',
    'guide.subs.i2',
    'guide.subs.i3',
    'guide.drop.i1',
    'guide.drop.i3',
    'guide.forge.i1',
    'guide.forge.i2',
    'guide.forge.i4',
    'subs.basic.desc',
    'subs.basic.fp2',
    'subs.basic.ok1',
    'subs.pro.desc',
    'subs.ultimate.desc',
    'lfa.tut.moves.drops.d',
    'lfa.tut.rates.normal.t',
    'lfa.tut.rates.paragon.t',
    'lfa.tut.rates.ancient.t',
    'lfa.tut.rates.primal.t',
    'lfa.tut.virtual.value.d',
    'subsTut.compliance.body',
    'forge.selectItem',
    'cryptoEquip.intro',
}
# Blok 248'in yazdığı 20 satır (§B DÜZELT 10 · §C 5 · §D 5) → defterde KALIR (KARAR 81 c; onay 10 başka göz).
YENI_248 = {
    'subs.premium.fp2',
    'subs.premium.em2',
    'subs.premium.ok1',
    'subs.pro.fp2',
    'subs.pro.em2',
    'subs.pro.ok1',
    'subs.ultimate.fp2',
    'subs.ultimate.em2',
    'subs.p1xRule',
    'trade.empty.listings.body',
    'gift.sheet.pick',
    'gift.sheet.empty',
    'gift.sheet.reason',
    'barter.sheet.pick',
    'barter.sheet.reason',
    'market.err.trade',
    'etiket.trade',
    'sim.notice.positions',
    'sim.notice.trade',
    'menu.row.itemTerminal',
}
# TR onay 10 §B (Blok 260 yazdı): identity.piecesHeld other — trade = «al ve sat» (KARAR 95); onay 13 başka göz.
YENI_260 = {"identity.piecesHeld"}
STRINGSDICT_BEKLENEN = {
    "identity.piecesHeld": "<string>%1$d/%2$d parça sende — sahada kazan, Terminal'de al ve sat.</string>",
}
# §D-3 ad yazımı EN'de de (EN tablosu, TR defterine girmez).
EN_BEKLENEN = {'menu.row.itemTerminal': 'Item Terminal'}

# E2 dar istisna: (tablo, anahtar) → neden. Boşaltmak serbest; eklemek karar.
ISTISNA = {
    ("Localizable.strings", "sk.cip.item.terminal"): "Item Terminal dünya-çip adı (KARAR 57 d emsali; TR onay 8 §B)",
    ("Localizable.strings", "sk.cekmece.item.terminal"): "Item Terminal çekmece adı (KARAR 57 d emsali; TR onay 8 §B)",
    ("Localizable.strings", "menu.row.itemTerminal"): "Item Terminal menü adı (tireli yazım ayrı aday — TR onay 8 §I)",
    ("Localizable.strings", "errors.backend.productNotDeliverable"): "mağaza/IAP ürünü (App Store), oyun eşyası değil",
    ("Localizable.strings", "errors.http.gone"): "mağaza/IAP ürünü (410 katalogdan kalktı), oyun eşyası değil",
}
# K1 gerekçeli «takas» (barter öneki dışında): (tablo, anahtar) → neden. Boşaltmak serbest; eklemek karar.
# KARAR 103 (e) (Blok 266 eki 3): showcase.limit.full «değiştirmek için» · performance.4 «ödün verilmez» → istisnadan çıktı.
TAKAS_ONEK = ("barter.", "friends.barter", "errors.social.barter")
TAKAS_ISTISNA = {
    ("Localizable.strings", "errors.sk.notTransferable"): "devredilemez üçlüsü hediye/takas/satış (TR onay 9 §D-1 doğru rol)",
    ("Localizable.strings", "lfa.tut.virtual.p1x.d"): "devredilemez üçlüsü «takas edilemez, bozdurulamaz» (onay 9 §D-1 komşu kanon)",
    ("Worn.strings", "worn.rule"): "devredilemez üçlüsü «hediye edilemez, takas edilemez» (notTransferable ile aynı kalıp)",
}
TRADE_ROLU = ("market.err.trade", "etiket.trade", "history.", "trade.leverage.", "sim.notice.")
BOS_HAL = "Henüz eşya yok"
KADEME_SATIRI = {  # drop merdiveni (drop_merdiveni_aynasi_guard aynı tier adlarını izler)
    "lfa.tut.rates.normal.t": "Standard",
    "lfa.tut.rates.paragon.t": "Paragon",
    "lfa.tut.rates.ancient.t": "Ancient",
    "lfa.tut.rates.primal.t": "Primal Ancient",
}

STRINGS_SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')
DICT_DEGER = re.compile(r"<string>(.*?)</string>", re.S)
YASAK = re.compile(r"(?<![\wçğıöşü])(item|ürün|nesne)", re.I)


def tr_kucuk(s: str) -> str:
    return s.replace("İ", "i").replace("I", "ı").lower()


def yasak_var(v: str) -> list[str]:
    # «Item» büyük I → tr_kucuk «ıtem»; iki yazımı da yakala.
    k = tr_kucuk(v).replace("ıtem", "item")
    return [m.group(1) for m in YASAK.finditer(k)]


def tablo(yol: pathlib.Path) -> dict[str, str]:
    d: dict[str, str] = {}
    for s in yol.read_text(encoding="utf-8").splitlines():
        m = STRINGS_SATIR.match(s)
        if m:
            d.setdefault(m.group(1), m.group(2))
    return d


def main() -> int:
    bulgu: list[str] = []
    tr_dir = LOC / "tr.lproj"
    tablolar = {p: tablo(p) for p in sorted(tr_dir.glob("*.strings"))}
    sozluk = {p: DICT_DEGER.findall(p.read_text(encoding="utf-8")) for p in sorted(tr_dir.glob("*.stringsdict"))}
    tr_loc = tablolar.get(tr_dir / "Localizable.strings", {})
    en_loc = tablo(LOC / "en.lproj" / "Localizable.strings")

    # E1
    for a, t in BEKLENEN.items():
        if tr_loc.get(a) != t:
            bulgu.append(f"E1 TR {a[:50]} «{tr_loc.get(a)}» ≠ «{t}»")
        if a not in en_loc:
            bulgu.append(f"E1 EN {a[:50]} tabloda yok (anahtar silinmez — eksiltme yasak)")
    defter: set[str] = set()
    if DEFTER.exists():
        for s in DEFTER.read_text(encoding="utf-8").splitlines():
            s = s.split("#", 1)[0].strip()
            if s:
                defter.add(s)
    # Blok 248: 45 ONAY (DENETIM-TR-ONAY-9 §B) defterden çıktı; Blok 248'in yazdığı 20 satır onay 10'u bekler.
    for a in sorted(ONAY_248):
        if a in defter:
            bulgu.append(f"E1 {a[:50]} onaylı (TR onay 9 §B) ama {DEFTER.name}'de kalmış")
    # Blok 260: YENI_248 20/20 ONAY (DENETIM-TR-ONAY-10 §A) → defterde kalmaz.
    for a in sorted(YENI_248):
        if a in defter:
            bulgu.append(f"E1 {a[:50]} onaylı (TR onay 10 §A) ama {DEFTER.name}'de kalmış")
    # Blok 261: YENI_260 ONAY (DENETIM-TR-ONAY-13 (B)) → defter boş.
    for a in sorted(YENI_260):
        if a in defter:
            bulgu.append(f"E1 {a[:50]} onaylı (TR onay 13 (B)) ama {DEFTER.name}'de kalmış")
    for a in sorted(defter - YENI_260 - ONAY_248 - YENI_248):
        bulgu.append(f"E1 defterde beklenmeyen satır {a[:50]}")
    tr_dict = (tr_dir / "Localizable.stringsdict").read_text(encoding="utf-8")
    for a, t in STRINGSDICT_BEKLENEN.items():
        if tr_dict.count(t) != 1:
            bulgu.append(f"E1 stringsdict {a} TR «{t[8:60]}…» yok (TR onay 10 §B metni)")
    if ONAY_248 | YENI_248 != set(BEKLENEN) or ONAY_248 & YENI_248:
        bulgu.append("E1 ONAY_248 ∪ YENI_248 ≠ BEKLENEN (her satır ya onaylı ya defterde)")
    for a, t in EN_BEKLENEN.items():
        if en_loc.get(a) != t:
            bulgu.append(f"E1 EN {a} «{en_loc.get(a)}» ≠ «{t}»")

    # E2
    taranan = 0
    istisna_goruldu: set[tuple[str, str]] = set()
    degerler = [(p.name, a, v) for p, t in tablolar.items() for a, v in t.items()]
    degerler += [(p.name, "<stringsdict>", v) for p, l in sozluk.items() for v in l]
    for ad, a, v in degerler:
        taranan += 1
        sozler = yasak_var(v)
        if not sozler:
            continue
        if (ad, a) in ISTISNA:
            istisna_goruldu.add((ad, a))
            continue
        bulgu.append(f"E2 {ad} {a[:50]} «{v[:70]}» {'/'.join(sorted(set(sozler)))} (KARAR 94: oyun eşyası TR «eşya»)")
    for (ad, a), neden in ISTISNA.items():
        if (ad, a) not in istisna_goruldu:
            bulgu.append(f"E2 İSTİSNA BAYAT: {ad} {a[:50]} artık sözü taşımıyor ya da tabloda yok — sil ({neden[:40]}…)")

    # K1 · K2
    takas_goruldu: set[tuple[str, str]] = set()
    for ad, a, v in degerler:
        k = tr_kucuk(v)
        if "takas" in k:
            if a.startswith(TRADE_ROLU):
                bulgu.append(f"K1 {ad} {a[:50]} «{v[:70]}» trade rolünde «takas» (KARAR 95: trade = işlem)")
            elif a.startswith(TAKAS_ONEK):
                pass
            elif (ad, a) in TAKAS_ISTISNA:
                takas_goruldu.add((ad, a))
            else:
                bulgu.append(f"K1 {ad} {a[:50]} «{v[:70]}» barter dışı «takas» (KARAR 95: takas yalnız barter)")
        if "item-terminal" in k:
            bulgu.append(f"K2 {ad} {a[:50]} «{v[:60]}» «Item-Terminal» (ad Item Terminal)")
        if "inventory'" in k:
            bulgu.append(f"K2 {ad} {a[:50]} «{v[:60]}» «Inventory'» (İngilizce kelimeye TR ek; envanter)")
    for (ad, a), neden in TAKAS_ISTISNA.items():
        if (ad, a) not in takas_goruldu:
            bulgu.append(f"K1 İSTİSNA BAYAT: {ad} {a[:50]} artık «takas» taşımıyor — sil ({neden[:40]}…)")
    for a, v in en_loc.items():
        if "Item-Terminal" in v:
            bulgu.append(f"K2 EN {a[:50]} «{v[:60]}» «Item-Terminal» (ad Item Terminal)")

    # E3
    lfk = tablolar.get(tr_dir / "SKLfk.strings", {})
    for ad, deger in (("empty.wallet.items.title", tr_loc.get("empty.wallet.items.title")),
                      ("SKLfk lfk.items.empty.title", lfk.get("lfk.items.empty.title")),
                      ("No items yet", tr_loc.get("No items yet"))):
        if deger != BOS_HAL:
            bulgu.append(f"E3 {ad} «{deger}» ≠ «{BOS_HAL}» (Wallet ↔ LFK boş hâli tek söz)")

    # E4
    oranlar = {a: tr_loc.get(a) for a in KADEME_SATIRI}
    for a, kademe in KADEME_SATIRI.items():
        v = oranlar[a] or ""
        if not v.endswith(f"{kademe} eşya"):
            bulgu.append(f"E4 {a} «{v}» ≠ «… {kademe} eşya» (tier adı çevrilmez, eşya ardında)")

    # V1
    for ad, sayi, alt in (("TR değer", taranan, 5000), ("TR tablo", len(tablolar), 20),
                          ("BEKLENEN", len(BEKLENEN), 65), ("ONAY_248", len(ONAY_248), 45), ("YENI_248", len(YENI_248), 20), ("lfa.tut.rates", len(oranlar), 4)):
        if sayi < alt:
            bulgu.append(f"V1 VAKUM {ad} {sayi} < {alt}")

    ozet = f"TR değer {taranan} · tablo {len(tablolar)} · BEKLENEN {len(BEKLENEN)} · istisna {len(ISTISNA)}"
    if bulgu:
        print(f"🔴 esya_244_guard: {len(bulgu)} bulgu [{ozet}]")
        for b in bulgu:
            print("   ·", b)
        return 1
    print(f"✅ esya_244_guard: TR oyun eşyası «eşya» · item/ürün/nesne yalnız dar istisnada · Wallet = LFK boş hâli; "
          f"takas yalnız barter (KARAR 95) · 65 satır + stringsdict identity.piecesHeld onaylı (onay 13), defter boş [{ozet}]")
    return 0


if __name__ == "__main__":
    sys.exit(main())
