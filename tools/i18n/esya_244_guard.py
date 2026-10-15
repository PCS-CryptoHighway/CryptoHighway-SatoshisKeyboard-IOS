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
  E1 BEKLENEN + DEFTER — 55 TR satırı denetim metninde bayt bayt; her biri
     `esya244_onaysiz_tr.txt`de (KARAR 81 c: yazan onaylamaz); defterde
     BEKLENEN dışı satır yok; EN tabloda anahtar var (eksiltme yasak).
  E2 SÖZ — bütün tr.lproj değerlerinde (.strings + .stringsdict) «item»
     (item'lar · Item · ITEM · itemlar …), «ürün» ve «nesne» sözcükleri 0.
     Dar istisna yalnız ISTISNA'da: Item Terminal dünya-çip-çekmece adı
     (KARAR 57 d'deki Keyboard istisnası gibi) · mağaza/IAP rolü «ürün» ·
     bekleyen aynı-rol «nesne» (§B dışı, rapora yazıldı; onay 9 / orkestra
     kararı). İstisna sözcüğü kaybederse BAYAT 🔴 (sil).
  E3 BOŞ HÂL — Wallet `empty.wallet.items.title` · LFK `lfk.items.empty.title`
     (SKLfk) · `No items yet` TR üçü de «Henüz eşya yok» (aynı EN cümle).
  E4 KADEME — `lfa.tut.rates.*` TR'de tier adları (Standard · Paragon ·
     Ancient · Primal) çevrilmez; eşya sözü yalnız kademe adının ardında.
  V1 VAKUM — TR değer ≥ 5000 · tablo ≥ 20 · BEKLENEN 55.
"""
from __future__ import annotations
import pathlib
import re
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
LOC = KOK / "CryptoHighway" / "Localization"
DEFTER = KOK / "tools" / "i18n" / "esya244_onaysiz_tr.txt"

# DENETIM-TR-ONAY-8-2026-10-15.md §B (tr.lproj/Localizable.strings; kaçışlar tablodaki gibi).
BEKLENEN: dict[str, str] = {
    'No Items Yet': 'Henüz Eşya Yok',
    'Item listed successfully!': 'Eşya başarıyla listelendi!',
    'No Items Yet!': 'Henüz Eşya Yok!',
    'Item description': 'Eşya Açıklaması',
    'Omegatsu can drop rare items. Higher combo = better odds.': 'Omegatsu nadir eşya düşürebilir. Yüksek kombo = daha iyi şans.',
    'Epic — Any Item +3': 'Destansı — Herhangi Bir Eşya +3',
    'All currencies and items stay inside the game.': 'Tüm paralar ve eşyalar oyunun içinde kalır.',
    'equip.empty.title': 'Kuşanılacak eşya yok',
    'sales.empty.reason': "LFA'da kazandığın eşyalar pazara konabilir — satışların burada görünür.",
    'orders.mine.empty.body': 'Açık teklif Sanal $ bakiyeni, açık ilan eşyanı tutar — dolana ya da sen geri çekene kadar. Şu an hiçbiri yok.',
    'orders.mine.locks.item': '%d EŞYA TUTULUYOR · süresi dolmaz',
    'orders.mine.confirm.sell': 'İlanı geri çekmek istiyor musun? Tuttuğu eşyalar sana geri döner.',
    'trade.bid.accept.confirm': 'Bu teklifi kabul etmek istiyor musun? Eşya teklif sahibine gider, karşılığındaki Sanal $ sana gelir.',
    'The market is not open. Items come from drops — free, for everyone, right now.': "Pazar açık değil. Eşyalar drop'lardan gelir — ücretsiz, herkese, şu anda.",
    'The top lane is bought once and never closes. Gold and items only — never Virtual $.': 'Üst şerit bir kez alınır ve asla kapanmaz. Yalnız Gold ve eşya — asla Sanal $.',
    'barter.sheet.empty': 'Henüz takas edecek bir şey yok. Kazanılan eşyalar burada görünür.',
    'empty.market.body': 'Şu an meydanda ilan yok. Meydan senin — bir eşya listele ya da birazdan dön.',
    'empty.wallet.items.title': 'Henüz eşya yok',
    'empty.wallet.items.body': 'Drop kazanmak için LFA oyna — nadir kombo, nadir eşya.',
    'purchase.subs.wiifm': 'Eşyalar senin, günler değil.',
    'subs.p1xRule': 'Sanal $ asla satılmaz — oyunda kazanılır. Yalnız Gold, scroll ve eşyalar takas görür.',
    'pair.owned.emptyTitle': 'Henüz eşya yok.',
    'pair.owned.buyFirst': 'İLK EŞYAYI AL',
    'forge.status.pickSacrifice': "Bir kurban eşya seç ya da Copy Scroll'u aç",
    'guide.subs.i1': 'Basic: girişte 1.500 Gold + bir eşya + altı scroll — sonra her ay 1.500 Gold',
    'guide.subs.i2': 'Premium: girişte tüm taban eşyalar Standard + APS Master — sonra 4.000 Gold ve taban set yeniden',
    'guide.subs.i3': "Pro: girişte tüm taban ve fonksiyon eşyaları Paragon +0 + iki Master — ikinci ay Standard'a döner",
    'guide.drop.i1': "Her 3,7 sn'lik Omegatsu seansından sonra eşya düşebilir",
    'guide.drop.i3': '%0,0999: herhangi bir eşya, Standard +0 · %0,0099: Paragon · %0,0009: Ancient · %0,00009: Primal',
    'guide.forge.i1': 'Eşyaları 4 kademede yükselt: Standard > Paragon > Ancient > Primal Ancient',
    'guide.forge.i2': 'Gold + Sanal $ + feda eşya + kuşanılı Laser Focus Again Villain gerekir',
    'guide.forge.i4': 'Copy Scroll feda eşyanın yerine geçer (feda koruması)',
    'subs.basic.desc': 'En küçük gerçek taahhüt. İlk gün bir eşya ve altı scroll — sonra her ay aynı Gold.',
    'subs.basic.fp2': "Reforge'a hazır 1 Equipment eşya",
    'subs.basic.ok1': "1.500 Gold + eşya ve scroll'lar",
    'subs.premium.fp2': "Her taban Eşya Standard +0 — 1'er adet (Paragon değil)",
    'subs.premium.em2': "Her taban Eşya +0 — 1'er adet",
    'subs.premium.ok1': '4.000 Gold + her taban Eşya',
    'subs.pro.desc': "Her eşya ve iki fonksiyon master'ı, Paragon +0'da teslim. İkinci ay Standard'a döner — o satır aşağıda, gizlenmeden.",
    'subs.pro.fp2': "Her Eşya Paragon +0 — 1'er adet",
    'subs.pro.em2': "Her taban Eşya +0 — 1'er adet",
    'subs.pro.ok1': '22.500 Gold + Paragon Eşyalar',
    'subs.ultimate.desc': "Her eşya ve her master, Paragon +0'da teslim. Endgame seti.",
    'subs.ultimate.fp2': "Her Eşya Paragon +0 — 1'er adet",
    'subs.ultimate.em2': "Her Eşya Paragon +0 — 1'er adet",
    'lfa.tut.moves.drops.d': 'Omegatsu nadir eşya düşürebilir. Yüksek kombo = daha iyi şans.',
    'lfa.tut.rates.normal.t': 'Normal drop — Standard eşya',
    'lfa.tut.rates.paragon.t': 'Paragon drop — Paragon eşya',
    'lfa.tut.rates.ancient.t': 'Ancient drop — Ancient eşya',
    'lfa.tut.rates.primal.t': 'Primal drop — Primal Ancient eşya',
    'lfa.tut.virtual.value.d': 'Tüm para birimleri ve eşyalar oyunun içinde kalır.',
    'subsTut.compliance.body': 'Abonelikler Gold, scroll ve eşya verir — Sanal $ asla. Sanal $ yalnız oynanışla kazanılır.',
    'trade.empty.listings.body': "Satışa başlamak için Inventory'deki eşyaları pazarda listele.",
    'forge.selectItem': 'Reforge için bir eşya seç',
    'cryptoEquip.intro': 'Pro ticaret üstünlüğünü büyütmek için CryptoMarket eşyalarını kuşan. Tier rengi ve reforge seviyesi gücü belirler.',
}

# E2 dar istisna: (tablo, anahtar) → neden. Boşaltmak serbest; eklemek karar.
ISTISNA = {
    ("Localizable.strings", "sk.cip.item.terminal"): "Item Terminal dünya-çip adı (KARAR 57 d emsali; TR onay 8 §B)",
    ("Localizable.strings", "sk.cekmece.item.terminal"): "Item Terminal çekmece adı (KARAR 57 d emsali; TR onay 8 §B)",
    ("Localizable.strings", "menu.row.itemTerminal"): "Item Terminal menü adı (tireli yazım ayrı aday — TR onay 8 §I)",
    ("Localizable.strings", "errors.backend.productNotDeliverable"): "mağaza/IAP ürünü (App Store), oyun eşyası değil",
    ("Localizable.strings", "errors.http.gone"): "mağaza/IAP ürünü (410 katalogdan kalktı), oyun eşyası değil",
    # Aynı rol, §B tablosu dışında (Blok 244 raporu: yazılmadı, listelendi → onay 9 / orkestra).
    ("Localizable.strings", "gift.sheet.pick"): "BEKLEYEN aynı rol «nesne» — §B dışı, rapora yazıldı",
    ("Localizable.strings", "gift.sheet.empty"): "BEKLEYEN aynı rol «nesneler» — §B dışı, rapora yazıldı",
    ("Localizable.strings", "gift.sheet.reason"): "BEKLEYEN aynı rol «nesneler» — §B dışı, rapora yazıldı",
    ("Localizable.strings", "barter.sheet.pick"): "BEKLEYEN aynı rol «nesne» — §B dışı, rapora yazıldı",
    ("Localizable.strings", "barter.sheet.reason"): "BEKLEYEN aynı rol «Nesneye nesne» — §B dışı, rapora yazıldı",
}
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
    for a in BEKLENEN:
        if a not in defter:
            bulgu.append(f"E1 {a[:50]} onaysız defterde yok ({DEFTER.name}; KARAR 81 c: yazan onaylamaz)")
    for a in sorted(defter - set(BEKLENEN)):
        bulgu.append(f"E1 defterde beklenmeyen satır {a[:50]}")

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
                          ("BEKLENEN", len(BEKLENEN), 55), ("lfa.tut.rates", len(oranlar), 4)):
        if sayi < alt:
            bulgu.append(f"V1 VAKUM {ad} {sayi} < {alt}")

    ozet = f"TR değer {taranan} · tablo {len(tablolar)} · BEKLENEN {len(BEKLENEN)} · istisna {len(ISTISNA)}"
    if bulgu:
        print(f"🔴 esya_244_guard: {len(bulgu)} bulgu [{ozet}]")
        for b in bulgu:
            print("   ·", b)
        return 1
    print(f"✅ esya_244_guard: TR oyun eşyası «eşya» · item/ürün/nesne yalnız dar istisnada · Wallet = LFK boş hâli; "
          f"55 satır onaysız defterde [{ozet}]")
    return 0


if __name__ == "__main__":
    sys.exit(main())
