#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
SK KABUK X97 — X76 defterinin kabuk düzeltmeleri geri gitmesin (2026-11-09)

Dinamik kanıt (gerçek dokunuş, gerçek sürükleme) `X97-kare/`dedir; bu nöbet o
kanıtı üreten kod biçimlerini kilitler. Ölçülerin kaynağı DURUM.md X97 bloğu.

  G1  LFA ARAÇ RAYI — SK'de (kök + itilen) kapsülün örtüsünü (`SKAltNavigator.ortuPayi`)
      KABUK verir (X258 `SKAltPay`); rayın kendi alt payı SK'de 0 (ikinci kez eklenirse
      ray 57 pt havada kalır), Classic `normalizeHeight(40)` aynen. Formül kapsül
      ölçülerinden gelir (ikinci sayı doğmaz).
  G2  RAY HEDEFİ — pil seçeneği ve çip `hedefSekli` taşır; ScrollView satırın
      altına `hedefTasmasi` uzar, dış negatif pay yerleşimi korur; ⓘ aynı kaymada;
      taban `RDLOlcu.dokunmaTabani` üstünden ölçeksiz.
  G3  ÜST ÇUBUK HEDEFİ — dört ikon tuşu ölçeksiz taban; GUIDE · para · seri
      `SKDokunmaSekli`; çubuk `zIndex(1)` ile rayın kabının üstünde;
      `normalize(44)` iki dosyada da yok; ⓘ taşması ölçeksiz taban.
  G4  PRO TEPE — `SKCamCubuk(dunya: .pro…)` `tepeIsaretiPayi`yi geri alır.
  G5  GRAFİK DİKEYİ — tek kurucuda `vertTouchDrag: false`; `horzTouchDrag`
      kapatılmaz (yatay sürükleme ve artı imleci yerinde).
  G9  KAPALI MODÜL — BTC Fall `baslatilabilir` modül kapalıyken yanlış.
  G10 KONU — Signal Board ve Live Flow panelleri `modulSatiri` okur; satır
      modül kapalıda kök ailesinin onaylı anahtarı.
  G11 ÇİP = BAŞLIK — Keyboard kökü rayda `sk.cip.keyboard`, itilince
      `sk.cekmece.sk.inventory`.
  G13 LFA OKUNURLUK — koç satırı + kademe etiketi tek hale; hale kendi kutusunda.
  G16 UYANIŞ — istem Reduce Motion'da nabızsız dala gider.
  G17 0×0 DÜĞME — okunmamış H2O'da çip düğmesi çizilmez.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
K = KOK / "CryptoHighway"
sys.path.insert(0, str(KOK / "tools" / "ortak"))
from kaynak import yorumsuz  # type: ignore  # noqa: E402

D = {
    "lfa": K / "View/Main/Game/LFAPlayView.swift",
    "alt": K / "SK/Kabuk/SKAltNavigator.swift",
    "ray": K / "SK/Kabuk/SKRaySatiri.swift",
    "bar": K / "SK/Kabuk/SKUstBar.swift",
    "kabuk": K / "SK/Kabuk/SKKabuk.swift",
    "bilgi": K / "SK/Bilgi/SKBilgiDugmesi.swift",
    "pro": K / "View/Main/Terminal/CryptoView.swift",
    "lwc": K / "NewComponents/Crypto/TradingChart.swift",
    "btc": K / "SK/BtcFall/SKBtcFallOyunu.swift",
    "servis": K / "SK/Terminal/SKTerminalServisi.swift",
    "tahta": K / "SK/Terminal/SKTahtaPaneli.swift",
    "akis": K / "SK/Terminal/SKAkisPaneli.swift",
    "envanter": K / "SK/Ekranlar/SKEnvanterKoku.swift",
    "uyanis": K / "SK/Uyanis/SKUyanisSatirlari.swift",
}


def main() -> int:
    eksik = [str(p) for p in D.values() if not p.exists()]
    if eksik:
        print("🔴 VAKUM: dosya yok: " + ", ".join(eksik))
        return 1
    s = {a: yorumsuz(p.read_text(encoding="utf-8")) for a, p in D.items()}
    h: list[str] = []

    def var(etiket: str, dosya: str, desen: str, not_: str) -> None:
        if not re.search(desen, s[dosya]):
            h.append(f"{etiket} — {not_}")

    # G1
    var("G1 LFA", "lfa", r"\.padding\(\.bottom, \(skKabukIcinde \|\| skItilenEkran\) \? 0 : normalizeHeight\(40\)\)",
        "araç rayı SK'de 0 (örtüyü kabuk verir, X258), Classic 40 değil")
    var("G1 LFA", "lfa", r"@Environment\(\\\.skItilenEkran\) private var skItilenEkran", "itilen LFA bayrağı okunmuyor")
    var("G1 LFA", "alt", r"static var ortuPayi: CGFloat \{ normalize\(yukseklik \+ altPay \+ insetUst\) \}",  # X107: alt pay güvenli alana göre (`altPay`)
        "`ortuPayi` kapsül ölçülerinden türemiyor")

    # G2
    if len(re.findall(r"\.contentShape\(Self\.hedefSekli\)", s["ray"])) != 2:
        h.append("G2 RAY — pil seçeneği ve çip `hedefSekli` taşımıyor (2 bekleniyor)")
    var("G2 RAY", "ray", r"\.padding\(\.bottom, Self\.hedefTasmasi\)\s*\n\s*\}\s*\n\s*\.padding\(\.bottom, -Self\.hedefTasmasi\)",
        "ScrollView kabı uzamıyor ya da yerleşim korunmuyor")
    var("G2 RAY", "ray", r"dokunmaKaymasi: Self\.hedefTasmasi / 2", "ray ⓘ'si aynı kaymada değil")
    var("G2 RAY", "ray", r"hedefBoyu: CGFloat \{ RDLOlcu\.dokunmaTabani \+ cubukTasmasi \}", "ray hedefi ölçeksiz taban + çubuk taşması değil")
    var("G2 RAY", "ray", r"hedefTasmasi: CGFloat \{ max\(0, hedefBoyu - satirBoyu\) \}", "taşma hedef − satır değil")

    # G3
    if len(re.findall(r"\.frame\(width: RDLOlcu\.dokunmaTabani, height: RDLOlcu\.dokunmaTabani\)", s["bar"])) != 4:
        h.append("G3 ÇUBUK — dört ikon tuşu ölçeksiz tabanda değil")
    if len(re.findall(r"contentShape\(SKDokunmaSekli\(\)\)", s["bar"])) != 3:
        h.append("G3 ÇUBUK — GUIDE · para · seri `SKDokunmaSekli` taşımıyor (3 bekleniyor)")
    var("G3 ÇUBUK", "bar", r"\.frame\(height: RDLOlcu\.dokunmaTabani\)", "seri düğmesi ölçeksiz tabanda değil")
    var("G3 ÇUBUK", "kabuk", r"SKUstBar\(dunya: dunya\)\.zIndex\(1\)", "çubuk rayın kabının üstünde değil")
    for ad in ("bar", "ray", "bilgi"):
        if "normalize(44)" in s[ad]:
            h.append(f"G3 ÖLÇEKSİZ — {D[ad].name} `normalize(44)` yazıyor")
    var("G3 ÇUBUK", "bilgi", r"hedefTasmasi: CGFloat \{ \(RDLOlcu\.dokunmaTabani - RDLOlcu\.bilgiCapi\) / 2 \}", "ⓘ taşması ölçeksiz değil")

    # G4
    var("G4 PRO", "pro", r'SKCamCubuk\(dunya: \.pro, etkinCip: "PRO"\)\s*\n\s*\.padding\(\.top, -Self\.tepeIsaretiPayi\)',
        "Pro çubuğu tepe payını geri almıyor (9,1 pt zıplama)")

    # G5
    var("G5 GRAFİK", "lwc", r"options\.handleScroll = \.options\(HandleScrollOptions\.Options\(vertTouchDrag: false\)\)",
        "panelde dikey sürükleme sayfaya bırakılmıyor")
    if re.search(r"horzTouchDrag:\s*false", s["lwc"]):
        h.append("G5 GRAFİK — yatay sürükleme kapatılmış")

    # G9
    var("G9 KAPALI", "btc", r"var baslatilabilir: Bool \{[^}]*baslatmaHatasi != \.modulKapali[^}]*\}", "modül kapalıyken START açık")

    # G10
    var("G10 KONU", "servis", r'var modulSatiri: String \{ self == \.modulKapali \? "sk\.m3\.durum\.kapali" : metinAnahtari \}',
        "`modulSatiri` kök ailesinin anahtarına inmiyor")
    var("G10 KONU", "tahta", r"tahtaHatasi\?\.modulSatiri \?\? servis\.neden\?\.modulSatiri", "Signal Board konuyu yanlış söylüyor")
    var("G10 KONU", "akis", r"akisHatasi\?\.modulSatiri \?\? servis\.neden\?\.modulSatiri", "Live Flow konuyu yanlış söylüyor")

    # G11
    var("G11 BAŞLIK", "envanter", r'dilAnahtari: kabukIcinde \? "sk\.cip\.keyboard" : "sk\.cekmece\.sk\.inventory"', "çip adı başlık değil")
    var("G11 BAŞLIK", "envanter", r'baslik: kabukIcinde \? Self\.rayAdi : Self\.cekmeceAdi', "EN yedeği çip adı değil")
    var("G11 BAŞLIK", "envanter", r'rayAdi = "KEYBOARD"', "ray adı KEYBOARD değil")

    # G13
    if len(re.findall(r"\.background \{ okunurlukHalesi\(yaricap: \d+\) \}", s["lfa"])) != 2:
        h.append("G13 LFA — koç satırı ve kademe etiketi okunurluk halesi taşımıyor (2 bekleniyor)")
    var("G13 LFA", "lfa", r"\.frame\(width: normalize\(yaricap \* 2\), height: normalize\(yaricap \* 2\)\)\s*\n\s*\.scaleEffect\(x: 1, y: 0\.32\)",
        "hale kendi kutusunda değil (yazı boyunda ezilip çizgiye döner)")

    # G16
    var("G16 UYANIŞ", "uyanis", r"if hareketiAzalt \{\s*satir\(dalga: 0\)\s*\} else \{\s*nabizli\s*\}", "istem Reduce Motion'a bakmıyor")

    # G17
    var("G17 0×0", "bar", r"if depo\.ozet\.h2o != nil \{\s*cuzdanCipi\(SKParaCipi\(deger: depo\.ozet\.h2o", "okunmamış H2O'da boş düğme çiziliyor")

    if h:
        print(f"🔴 sk_kabuk_x97_guard — {len(h)} ihlal")
        for x in h:
            print("  🔴 " + x)
        return 1
    print(f"✅ sk_kabuk_x97_guard — {len(D)} dosya · 11 yasa (G1 G2 G3 G4 G5 G9 G10 G11 G13 G16 G17) temiz")
    return 0


if __name__ == "__main__":
    sys.exit(main())
