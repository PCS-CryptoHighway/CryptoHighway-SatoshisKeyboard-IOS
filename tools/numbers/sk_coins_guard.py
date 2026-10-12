#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
COINS + KASA + CARAVAN · OFFICIAL — PARA YOLU NÖBETİ (E-3/COINS, 2026-10-01)

═══ NEDEN ═════════════════════════════════════════════════════════════════════
Item Terminal'in SK gövdesi iki para yolu açtı: Kasa takası (DERSLER KARAR
27 (a): coin'in TEK giriş/çıkışı, canlı Binance tiki, %0,1 ücret, P1X) ve
CARAVAN · OFFICIAL alımı (h.50, Gold). İkisi de sunucuda idempotent ve
denetimli; istemcinin işi oyuncuyu ONAYSIZ, BAKİYESİZ, MAKBUZSUZ ya da
UYDURMA FİYATLA bırakmamak. `gold_harcama_onayi_guard` bu iki ucu kapsamıyor
(kozmetik + SK paket); bu nöbet onların ikizi.

═══ KAPSAM TÜRETİLİR ══════════════════════════════════════════════════════════
Harcayan servis fonksiyonları UÇ METNİNDEN türetilir (gövdesinde
`"/marketplace/coins/vault/trade"` ya da `"/caravan/official/purchase"`
geçen `func`), çağrı yerleri tüm uygulamada aranır. Liste elle yazılmaz.

═══ YASALAR ═══════════════════════════════════════════════════════════════════
  K1  ONAY: harcayan her çağrı bir `.confirmationDialog`/`.alert` EYLEM
      gövdesinin içinde — ya doğrudan, ya da onu çağıran görünüm fonksiyonunun
      BÜTÜN çağrıları onay gövdesinde.
  K2  DECIMAL: Kasa DTO'sunun P1X alanları `String`; hiçbiri `Double(`a girmez
      (G6 sözleşmesi: "iOS Decimal/Int64, Double değil").
  K3  METİN ADET: istek `quantity` alanı `String`, değeri `SKCoinPara.coinMetni`.
  K4  YEDEK FİYAT YOK: tahmin fiyatı yalnız canlı akıştan (`canli ?` … `: nil`);
      Kasa tuşları canlı değilken kapalı (`acik:` `canli` okur).
  K5  TEKRAR ANAHTARI: Kasa anahtarı girdi/yön değişince yenilenir; Caravan
      alımı anahtarı niyetten taşır (ağ hatasında aynı anahtar).
  K6  METİN: `SKCoin.strings` EN ↔ TR ↔ `SKCoinMetin.enYedek` anahtar kümesi
      aynı, EN değerleri yedekle birebir; kodda çağrılan her anahtar tabloda,
      tablodaki her anahtar kodda (ölü yok).
  K7  OFFERS SÜZGECİ: coin ağları (METİN adet) OFFERS'ın tamsayı akışına girmez
      (`MarketPlaceViewModel` `coinSymbol != nil` satırlarını düşürür).
  K8  KASA ADI: oyuncuya görünen ad tek anahtar `coin.kasa.ad` (KARAR 22 (d));
      sunucunun `"Vault"` dizesi SK/Coin'de basılmaz; ders atfı tam yolla.
  K9  MAKBUZ: Kasa makbuzu sunucunun `netP1x`/`feeP1x`ini, Caravan makbuzu
      `spentGold`u okur ve `.realizePop` ile yüzeye çıkar.
  K10 BAKİYE: Kasa sayfası `p1xBalance`, Caravan onayı `userVM.goldMetni`
      okur (Gold'un TEK biçimi — elle doğrulama K3, 2026-10-02).
  K11 BASKI DİLİ YOK: onay/makbuz dizelerinde kıtlık-aciliyet sözcüğü yok.
  K12 HATA YERİNDE (elle doğrulama K1, 2026-10-02): Caravan alım reddi
      `satirKarti` İÇİNDE, `alimHatasiSatiri == satir.itemCode` kapısıyla ve
      BUY tuşundan (`SKAksiyonTusu`) ÖNCE çizilir; `body`de (rafın dibinde)
      çizilmez. Kasa'da `durumSatiri` REVIEW tuşundan önce.
  K13 HAM KOD YOK (K2): `unavailable` kodları ekrana `joined` ile basılmaz;
      ad `SKResmiEksikler.ayir` (katalog aynası) üzerinden gelir.
  VAKUM: türetme boşsa ya da dosya yoksa çıkış 2 (yeşil değil).

Kullanım:  python3 tools/numbers/sk_coins_guard.py
Çıkış   :  0 yeşil · 1 ihlal · 2 vakum
"""

import pathlib
import re
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / "ortak"))
from kaynak import yorumsuz, strings_kayitlari  # noqa: E402

KOK = pathlib.Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
COIN = UYG / "SK" / "Coin"
SERVIS = COIN / "SKCoinServisi.swift"
MODEL = COIN / "SKCoinModel.swift"
METIN = COIN / "SKCoinMetin.swift"
GOVDE = COIN / "SKCoinsGovdesi.swift"
KASA = COIN / "SKKasaSayfasi.swift"
CARAVAN = UYG / "SK" / "Ekranlar" / "SKCaravanOfficial.swift"
PAZAR_VM = UYG / "ViewModel" / "MarketPlaceViewModel.swift"
PAIR = UYG / "Model" / "PairData.swift"
TABLO = {
    "EN": UYG / "Localization" / "en.lproj" / "SKCoin.strings",
    "TR": UYG / "Localization" / "tr.lproj" / "SKCoin.strings",
}
UCLAR = ('"/marketplace/coins/vault/trade"', '"/caravan/official/purchase"')
DERS_YOLU = "FULL GMB + SEO PROJECT WALKTHROUGH (2026)/02-ALTYAZI.md"
BASKI = ["last chance", "son şans", "hurry", "acele", "act now", "expires", "expiring",
         "sona eriyor", "bitiyor", "tükeniyor", "only ", "sadece ", "yalnızca ",
         "limited time", "sınırlı süre", "don't miss", "kaçırma", "countdown",
         "geri sayım", "final call"]


def vakum(m):
    print("🔴 VAKUM: " + m)
    print("   Boş küme hüküm veremez; 'bulamadım' ile 'yok' AYRI şeylerdir.")
    return 2


def es(metin, i, ac, kapa):
    if i >= len(metin) or metin[i] != ac:
        return -1
    d = 0
    for j in range(i, len(metin)):
        if metin[j] == ac:
            d += 1
        elif metin[j] == kapa:
            d -= 1
            if d == 0:
                return j
    return -1


def onay_araliklari(kod):
    """`.confirmationDialog(...) { … }` / `.alert(...) { … }` EYLEM gövdeleri."""
    ara = []
    for m in re.finditer(r"\.(confirmationDialog|alert)\s*\(", kod):
        ac = kod.index("(", m.end() - 1)
        kapa = es(kod, ac, "(", ")")
        if kapa == -1:
            continue
        j = kapa + 1
        while j < len(kod) and kod[j] in " \t\n":
            j += 1
        if j < len(kod) and kod[j] == "{":
            son = es(kod, j, "{", "}")
            if son != -1:
                ara.append((j, son))
    return ara


def fonksiyonlar(kod):
    """[(ad, gövde_baş, gövde_son)] — parametre listesi eşleştirilerek."""
    out = []
    for m in re.finditer(r"func\s+(\w+)\s*\(", kod):
        pa = kod.index("(", m.end() - 1)
        pk = es(kod, pa, "(", ")")
        if pk == -1:
            continue
        ga = kod.find("{", pk)
        if ga == -1:
            continue
        gs = es(kod, ga, "{", "}")
        out.append((m.group(1), ga, gs if gs != -1 else len(kod), m.start()))
    return out


def cagrilar(kod, ad, tanimlar):
    """`ad(` çağrı konumları — `func ad(` tanımları hariç."""
    tanim_bas = {t for (_, _, _, t) in tanimlar}
    out = []
    # `.ad(` başka bir nesnenin yöntemidir (servis çağrısı) — görünüm fonksiyonunun
    # çağrısı noktasızdır.
    for m in re.finditer(r"(?<![\w.])" + re.escape(ad) + r"\s*\(", kod):
        on = kod[max(0, m.start() - 6):m.start()]
        if "func " in on or any(abs(m.start() - t) < 8 for t in tanim_bas):
            continue
        out.append(m.start())
    return out


def main():
    for p in (SERVIS, MODEL, METIN, GOVDE, KASA, CARAVAN, PAZAR_VM, PAIR, *TABLO.values()):
        if not p.exists():
            return vakum("dosya yok — %s" % p.relative_to(KOK))
    ihlal = []
    kodlar = {p: yorumsuz(p.read_text(encoding="utf-8")) for p in (SERVIS, MODEL, METIN, GOVDE, KASA, CARAVAN, PAZAR_VM, PAIR)}
    ham = {p: p.read_text(encoding="utf-8") for p in (GOVDE, KASA)}

    # ═══ TÜRETME · HARCAYAN SERVİS FONKSİYONLARI ════════════════════════
    harcayan = {}   # ad → (tanımlandığı dosya, gövde başı, gövde sonu)
    for p in (SERVIS, CARAVAN):
        for ad, ga, gs, _ in fonksiyonlar(kodlar[p]):
            if any(u in kodlar[p][ga:gs] for u in UCLAR):
                harcayan[ad] = (p, ga, gs)
    if len(harcayan) < 2:
        return vakum("uç metninden türetilen harcayan fonksiyon < 2 (%s) — Kasa ve "
                     "Caravan yollarının ikisi de bulunmalı." % sorted(harcayan))

    # ═══ K1 · ONAY ════════════════════════════════════════════════════════
    toplam = 0
    for p in sorted(UYG.rglob("*.swift")):
        kod = kodlar.get(p) or yorumsuz(p.read_text(encoding="utf-8", errors="replace"))
        tanimlar = fonksiyonlar(kod)
        araliklar = onay_araliklari(kod)
        for ad, (evi, eva, evs) in harcayan.items():
            for m in re.finditer(r"\.\s*" + re.escape(ad) + r"\s*\(", kod):
                off = m.start()
                # Servisin KENDİ tanım gövdesindeki öz-çağrılar sayılmaz (aynı
                # adlı görünüm fonksiyonu sayılır — ad değil KONUM).
                if p == evi and eva <= off <= evs:
                    continue
                toplam += 1
                if any(a <= off <= b for a, b in araliklar):
                    continue
                kapsayan = [t for t in tanimlar if t[1] <= off <= t[2]]
                if not kapsayan:
                    ihlal.append("K1 %s → `.%s(` onay gövdesinin dışında ve bir fonksiyonda değil"
                                 % (p.relative_to(KOK), ad))
                    continue
                g = min(kapsayan, key=lambda t: t[2] - t[1])[0]
                yerler = cagrilar(kod, g, tanimlar)
                if not yerler:
                    ihlal.append("K1 %s → `.%s(` `%s()` içinde; `%s` hiç çağrılmıyor (ölçülemedi = kırmızı)"
                                 % (p.relative_to(KOK), ad, g, g))
                for y in yerler:
                    if not any(a <= y <= b for a, b in araliklar):
                        satir = kod.count("\n", 0, y) + 1
                        ihlal.append("K1 %s:%d → `%s()` (`.%s(` harcaması) ONAY gövdesinin dışında "
                                     "çağrılıyor — tek dokunuşta para oynar." % (p.relative_to(KOK), satir, g, ad))
    if toplam < 2:
        return vakum("harcayan fonksiyonların çağrı yeri < 2 (%d) — ölçüm yapılmadı." % toplam)

    # ═══ K2 · DECIMAL ═════════════════════════════════════════════════════
    model = kodlar[MODEL]
    m = re.search(r"struct SKKasaIslemi\b[^{]*\{(.*?)\n\}", model, re.S)
    if not m:
        return vakum("`SKKasaIslemi` DTO'su bulunamadı")
    for alan in ("priceP1x", "exactP1x", "grossP1x", "feeP1x", "netP1x", "quantity"):
        if not re.search(r"let\s+" + alan + r"\s*:\s*String\b", m.group(1)):
            ihlal.append("K2 `SKKasaIslemi.%s` String değil — P1X/adet metinle okunur, Double ile değil." % alan)
    for p in (GOVDE, KASA, SERVIS, CARAVAN):
        for mm in re.finditer(r"Double\s*\([^)\n]*(P1x|p1xBalance|netP1x|feeP1x|spentGold)", kodlar[p]):
            ihlal.append("K2 %s → para alanı `Double(`a giriyor: `%s`" % (p.relative_to(KOK), mm.group(0)))

    # ═══ K3 · METİN ADET ══════════════════════════════════════════════════
    m3 = re.search(r"struct SKKasaIstegi\b[^{]*\{(.*?)\n\}", model, re.S)
    if not m3 or not re.search(r"let\s+quantity\s*:\s*String\b", m3.group(1)):
        ihlal.append("K3 `SKKasaIstegi.quantity` String değil — coin adedi METİN gider.")
    if not re.search(r"quantity:\s*SKCoinPara\.coinMetni\(", kodlar[KASA]):
        ihlal.append("K3 Kasa isteğinin adedi `SKCoinPara.coinMetni` ile kurulmuyor.")

    # ═══ K4 · YEDEK FİYAT YOK ═════════════════════════════════════════════
    if not re.search(r"let\s+fiyatP1x\s*=\s*canli\s*\?[^\n]*:\s*nil", kodlar[KASA]):
        ihlal.append("K4 Kasa tahmin fiyatı canlı akışa kapılı değil (`canli ? … : nil` yok) — yedek fiyat sızar.")
    for p in (KASA, GOVDE):
        for mm in re.finditer(r"SKAksiyonTusu\s*\(", kodlar[p]):
            pa = kodlar[p].index("(", mm.end() - 1)
            pk = es(kodlar[p], pa, "(", ")")
            arg = kodlar[p][pa:pk]
            if "acik:" in arg and "canli" not in arg.split("acik:", 1)[1].split("\n", 1)[0] \
                    and ("kasa" in arg.lower() or "coin.kasa" in arg):
                ihlal.append("K4 %s → Kasa tuşu canlı fiyat yokken de açık (`acik:` `canli` okumuyor)."
                             % p.relative_to(KOK))
    if "?? 0" in kodlar[KASA] and "fiyat" in kodlar[KASA].split("?? 0", 1)[0][-80:]:
        ihlal.append("K4 Kasa'da fiyata sıfır/sabit yedek (`?? 0`).")

    # ═══ K5 · TEKRAR ANAHTARI ═════════════════════════════════════════════
    k = kodlar[KASA]
    if not re.search(r"clientKey:\s*anahtar\b", k):
        ihlal.append("K5 Kasa isteği `clientKey: anahtar` taşımıyor.")
    for kaynak in ("girdi", "yon"):
        if not re.search(r"\.onChange\(of:\s*" + kaynak + r"\)\s*\{[^}]*yeniAnahtar\(\)", k):
            ihlal.append("K5 Kasa anahtarı `%s` değişince yenilenmiyor — farklı işlem eski anahtarla "
                         "gider (409 CLIENT_KEY_REUSED ya da yanlış replay)." % kaynak)
    if not re.search(r"clientKey:\s*niyet\.anahtar\b", kodlar[CARAVAN]):
        ihlal.append("K5 Caravan alımı anahtarı niyetten taşımıyor (`clientKey: niyet.anahtar`).")

    # ═══ K6 · METİN ═══════════════════════════════════════════════════════
    yedek = dict(re.findall(r'^\s*"([^"]+)":\s*"((?:[^"\\]|\\.)*)",\s*$', METIN.read_text(encoding="utf-8"), re.M))
    if not yedek:
        return vakum("`SKCoinMetin.enYedek` okunamadı")
    tablolar = {d: strings_kayitlari(p.read_text(encoding="utf-8")) for d, p in TABLO.items()}
    for d, t in tablolar.items():
        if set(t) != set(yedek):
            ihlal.append("K6 %s tablosu ↔ enYedek anahtar farkı: %s" % (d, sorted(set(t) ^ set(yedek))))
    for a, v in yedek.items():
        if tablolar["EN"].get(a) not in (None, v):
            ihlal.append("K6 EN `%s` yedekle aynı değil: %r ↔ %r" % (a, tablolar["EN"][a], v))
    kullanilan = set()
    for p in sorted(UYG.rglob("*.swift")):
        kod = p.read_text(encoding="utf-8", errors="replace")
        kullanilan |= set(re.findall(r'SKCoinMetin\.(?:t|bicimli)\(\s*"([^"]+)"', kod))
        for mm in re.finditer(r'SKCoinMetin\.t\(\s*([^"\n)]*\?\s*"[^"]+"\s*:\s*"[^"]+")', kod):
            kullanilan |= set(re.findall(r'"([^"]+)"', mm.group(1)))
        if "metinAnahtari" in kod and ("SKKasaHatasi" in kod or "SKResmiAlimHatasi" in kod):
            for blok in re.finditer(r"var metinAnahtari: String \{(.*?)\n    \}", kod, re.S):
                # Blok 210: `.hesapGerekli` onaylı hesap cümlesini Localizable'dan
                # okur (`sk.paket.hata.hesap`, `SKKasaHatasi.metin`); `sk.*`
                # anahtarı SKCoin tablosunun değildir, burada sayılmaz.
                kullanilan |= {a for a in re.findall(r'return "([^"]+)"', blok.group(1))
                               if not a.startswith("sk.")}
    eksik = sorted(kullanilan - set(yedek))
    olu = sorted(set(yedek) - kullanilan)
    if eksik:
        ihlal.append("K6 kodda çağrılan ama tabloda olmayan anahtar: %s" % eksik)
    if olu:
        ihlal.append("K6 tabloda olup kodda çağrılmayan (ölü) anahtar: %s" % olu)

    # ═══ K7 · OFFERS SÜZGECİ ══════════════════════════════════════════════
    if not re.search(r"\bcoinSymbol\s*:\s*String\?", kodlar[PAIR]):
        ihlal.append("K7 `PairData.coinSymbol` yok — coin ağı tanınamaz.")
    if not re.search(r"self\.pairs\.removeAll\s*\{\s*\$0\.coinSymbol\s*!=\s*nil\s*\}", kodlar[PAZAR_VM]):
        ihlal.append("K7 `MarketPlaceViewModel` coin ağlarını OFFERS listesinden düşürmüyor — METİN adet "
                     "tamsayı akışında decode/400 hatası doğurur.")

    # ═══ K8 · KASA ADI ════════════════════════════════════════════════════
    for p in (GOVDE, KASA, SERVIS, MODEL):
        if re.search(r'"Vault"', kodlar[p]):
            ihlal.append("K8 %s sunucunun `\"Vault\"` dizesini basıyor — ad tek yerde: `coin.kasa.ad`."
                         % p.relative_to(KOK))
    if yedek.get("coin.kasa.ad") is None or tablolar["TR"].get("coin.kasa.ad") is None:
        ihlal.append("K8 `coin.kasa.ad` EN/TR'de yok.")
    if DERS_YOLU not in ham[GOVDE]:
        ihlal.append("K8 Kasa adının ders atfı (tam yol) `SKCoinsGovdesi.swift` başlığında yok.")

    # ═══ K9 · MAKBUZ ══════════════════════════════════════════════════════
    mk = re.search(r"func makbuz\([^)]*\)\s*\{(.*?)\n    \}", kodlar[KASA], re.S)
    if not mk or "islem.netP1x" not in mk.group(1) or "islem.feeP1x" not in mk.group(1) \
            or ".realizePop" not in mk.group(1):
        ihlal.append("K9 Kasa makbuzu sunucunun `netP1x`/`feeP1x`ini `.realizePop` ile yüzeye çıkarmıyor.")
    if "spentGold" not in kodlar[CARAVAN] or ".realizePop" not in kodlar[CARAVAN]:
        ihlal.append("K9 Caravan makbuzu `spentGold` + `.realizePop` taşımıyor.")

    # ═══ K10 · BAKİYE ═════════════════════════════════════════════════════
    if "p1xBalance" not in kodlar[KASA]:
        ihlal.append("K10 Kasa sayfası oyuncunun $ bakiyesini (`p1xBalance`) okumuyor.")
    if "userVM.goldMetni" not in kodlar[CARAVAN]:
        ihlal.append("K10 Caravan onayı oyuncunun Gold'unu tek kaynaktan (`userVM.goldMetni`) okumuyor.")

    # ═══ K12 · HATA YERİNDE ═══════════════════════════════════════════════
    # Blok 211: satır `hata.metin` okur (hesap duvarı onaylı hesap cümlesi; öteki
    # retler SKCoinMetin). Çizimin YERİ değişmedi — yalnız okunan alan.
    hata_cizimi = "SKYuzeyDurumu(metin: hata.metin,"
    fns = {ad: kodlar[CARAVAN][ga:gs] for ad, ga, gs, _ in fonksiyonlar(kodlar[CARAVAN])}
    sk = fns.get("satirKarti")
    if sk is None:
        ihlal.append("K12 `satirKarti` bulunamadı (ölçülemedi = kırmızı).")
    else:
        hi, ti = sk.find(hata_cizimi), sk.find("SKAksiyonTusu(")
        if hi < 0 or "alimHatasiSatiri == satir.itemCode" not in sk:
            ihlal.append("K12 Caravan alım reddi satırın içinde, kendi satırına kapılı çizilmiyor.")
        elif ti < 0 or hi > ti:
            ihlal.append("K12 Caravan alım reddi BUY tuşundan SONRA/tuşsuz — tuşun hemen üstünde olmalı.")
    gv = re.search(r"var body: some View \{(.*?)\n    \}", kodlar[CARAVAN], re.S)
    if gv and "alimHatasi" in gv.group(1):
        ihlal.append("K12 Caravan alım reddi `body`de (rafın dibinde) çiziliyor — sekme çubuğunun arkasında kalır.")
    kb = re.search(r"var body: some View \{(.*?)\n    \}", kodlar[KASA], re.S)
    if not kb or kb.group(1).find("durumSatiri(") < 0 or \
            kb.group(1).find("durumSatiri(") > kb.group(1).find("SKAksiyonTusu("):
        ihlal.append("K12 Kasa `durumSatiri` REVIEW tuşundan önce değil.")

    # ═══ K13 · HAM KOD YOK ════════════════════════════════════════════════
    if re.search(r"(eksik|unavailable)[^\n]*\.joined\(", kodlar[CARAVAN]) or \
            "SKResmiEksikler.ayir(" not in kodlar[CARAVAN]:
        ihlal.append("K13 Caravan NOT AVAILABLE kartı ham eşya kodu basıyor (ad `SKResmiEksikler.ayir`dan gelmeli).")

    # ═══ K11 · BASKI DİLİ ═════════════════════════════════════════════════
    for d, t in tablolar.items():
        for a, v in t.items():
            if ".onay" in a or "makbuz" in a:
                kucuk = v.lower()
                for s in BASKI:
                    if s in kucuk:
                        ihlal.append("K11 %s `%s` baskı dili taşıyor: %r" % (d, a, s))

    if ihlal:
        print("🔴 COINS/KASA/CARAVAN PARA YOLU — %d ihlal" % len(ihlal))
        for i in ihlal:
            print("   · " + i)
        return 1
    print(f"✅ COINS PARA YOLU TEMİZ — {len(harcayan)} harcayan uç ({', '.join(sorted(harcayan))}) · "
          f"{toplam} çağrı onayda · {len(yedek)} metin anahtarı EN=TR")
    return 0


if __name__ == "__main__":
    sys.exit(main())
