#!/usr/bin/env python3
"""X411 SON TARAMA A — TF 2017 son tarama 85860e80 (✗1 · ✗4 · ✗5) · mutasyon: x411_son_tarama_mutasyon.py

✗1 Piyasa: tutar alanına dokununca üstte boş şerit, üst çubuk ≈ 66 pt aşağıda (`son-tarama-85860e80/tr/w2-piyasa-klavye-
   ust-bos-serit.png`). Ölçüldü (SK-ork-2017, 11-17, geçici günlük): klavyeyle `Market`in dış `GeometryReader`ı 812 → 444
   pt'ye iner (alt güvenli alan 368 = klavye + yığının «Tamam» çubuğu `SKAltKapsul`); içteki ZStack / VStack yalnız
   klavyenin payını geri alıyordu, kalan 66 pt başı aşağı itiyordu (VStack 62 → 128, kaydırma kabı 1 pt). Onarım: dış kap
   da bütün alt güvenli alanı yok sayar (`.ignoresSafeArea(edges: .bottom)`); klavyeyi ekran kendisi taşır (emir
   kontrollerinin `keyboard.height` payı). Sonra: VStack 62–874, kontroller 320–524 (klavye çerçevesi 524).
✗4 Item Terminal «Limit Fiyat» kilit balonu kesik («Limit, satış tara…»): `ToastMessageView` metni `lineLimit(1)` +
   0.85 küçültme. Onarım: başlık ve mesaj sarar (`balonSatirSiniri`), küçültme yok, zemin sarılınca da köşeli hap.
✗5 Kapat onay sayfası: aynı tablonun değerleri farklı boy (adet 14 kalın, uPnL `minimumScaleFactor(0.7)` ile küçük).
   Onarım (rol kuralı, plan § 0.3): ad `.satirMetni`, değer `.buyukDeger` — tek hücre (`kapatTabloAdi` / `kapatTabloDegeri`),
   küçültme yok, satır önce değere yer verir. Pro'nun sayfası da bu gövde (X403); sözler / baytlar değişmez.

  K  KLAVYE  — `Market.body`nin dış `GeometryReader { geo in … }` kapanışını İZLEYEN ilk modifier
              `.ignoresSafeArea(edges: .bottom)` (bölge kısıtsız: `.keyboard` tek başına ölçüldü, işe yaramadı);
              içteki VStack ile ZStack `.ignoresSafeArea(.keyboard, edges: .bottom)` (iki site) ve kontrollerin alt payı
              klavye açıkken `klavyePayi` (klavyeyi ekran taşır); X400 şart A: `basUzanir` iOS 17'de `false` (aynı `#available(iOS 18.0, *)`).
  B  BALON   — `ToastMessageView`: dosyada `lineLimit(1)` ve `minimumScaleFactor` YOK; iki `Text` de
              `.lineLimit(Self.balonSatirSiniri)` + `.fixedSize(horizontal: false, vertical: true)`; sınır ≥ 2; zemin
              katmanları `RoundedRectangle(cornerRadius: normalize(Self.balonKosesi)` (Capsule zemini yok). Rol taraması:
              `.showInAppToast` yayınını balonla çizen her host `ToastMessageView(` kurar (kendi tek satırlık balonu yok).
  R  ROL     — `SKKapatOnaySayfasi` tablosu: `minimumScaleFactor` yok; tabloda `.font(` yok; iki `.kapatTabloAdi()` iki
              `.kapatTabloDegeri(renk:`; ad = `.rdlYazi(.satirMetni)`, değer = `.rdlYazi(.buyukDeger)` + `lineLimit(1)`
              + `.fixedSize(horizontal: true, vertical: false)`; iki değer de `.layoutPriority(1)`; uPnL yaş katmanını korur
              (`.skPnlYasi(an: pnlAn` X165).
  P  PENCERE (38. denetim Ş1) — klavye açıkken baş sabit kalsaydı pencere ≈ 20–45 pt: 32 pt tepe boşluğu + yarım
              aralık çipi. Klavye açılınca sayfa grafiğe kayar, grafik pencereyi doldurur: `grafikKlavyeyiDoldurur`
              `basUzanir` + `keyboard.height > 0` + `klavyeliPencere` taşır; `piyasaGrafikBoyu`nun ilk satırı
              `if grafikKlavyeyiDoldurur { return klavyeliPencere - grafikEki }` (bölümün kendi payı `grafikEki` ölçülür); grafik `.id(Self.grafikCapasi)`; kabın
              `onChange(of: keyboard.height > 0)`ı `guard basUzanir` ile kapanışta tepeye döner (açılışta kaydırmaz); klavye
              YERLEŞİNCE `keyboardDidShow` gözcüsü grafiğe kaydırır (zamanlayıcı yok, H3);
              klavyeli pencere ölçümü ayrı (`klavyeliPencere = h`), açık pencere donuk; boy yerleşince
              `onChange(of: grafikKlavyeyiDoldurur ? piyasaGrafikBoyu : 0)` çapaya yeniden oturur.
  T  TAMAM (X413) — tek «Tamam»: `CustomRoundedTextField` sistem çubuğunu `isFocused && sistemTamami` ile verir;
              `LeverageLimitMarket`teki her `CustomRoundedTextField(` `sistemTamami: !skKabukIcinde` geçirir (SK'de
              yığının `SKKlavyeCubugu`); çubuk üst kenarını `SKKlavye.ortak.cubukYaz(` ile yazar; Piyasa kontrolleri
              `klavyePayi`yla biter: SK'de `UIScreen.main.bounds.height - k.cubukUstY`, değilse `keyboard.height`.
  Ü  ÜST ÇUBUK (38. denetim Ş3) — bildirim tostu üst camın ALTINDA: `SKCamCubuk` boyunu `SKUstCamOlcusu.ortak.yaz(`
              ile yazar; `SKBildirimTostuHost` tost kabı `.padding(.top, SKUstCamOlcusu.ortak.boy)`.
  V1 ÖLÇÜLEBİLİRLİK — dosyalar okunur, gövdeler bulunur; okunamayan = ⚪ (rc 2).

Kök: `SK_X411_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X411_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
PIYASA = UYG / "View/Main/Market/Market.swift"
BALON = UYG / "NewComponents/Common/ToastMessageView.swift"
ALAN = UYG / "Components/CryptoMarket/CustomRoundedTextField.swift"
KALDIRAC = UYG / "Components/CryptoMarket/LeverageLimitMarket.swift"
SAYI_KLAVYESI = UYG / "SK/Bilesen/SKSayiKlavyesi.swift"
KABUK = UYG / "SK/Kabuk/SKKabuk.swift"
KOK_KATMANI = UYG / "SK/Kabuk/SKKokKatmani.swift"
SAYFA = UYG / "View/Main/Terminal/SKKapatOnaySayfasi.swift"

YASALAR = {"K": "Piyasa klavyesi: dış kap alt güvenli alanı yok sayar",
           "B": "bilgi balonu sarar, küçültmez",
           "R": "kapat sayfası tablosu tek rol",
           "P": "klavyeli Piyasa: grafik pencereyi doldurur",
           "T": "tek «Tamam» (X413)",
           "Ü": "bildirim tostu üst camın altında",
           "V1": "ölçülebilirlik"}


def kodsuz(s: str) -> str:
    """Satır yorumlarını atar (dize içi `//` korunur)."""
    out = []
    for satir in s.split("\n"):
        i, tirnak = 0, False
        while i < len(satir):
            c = satir[i]
            if c == '"' and (i == 0 or satir[i - 1] != "\\"):
                tirnak = not tirnak
            if not tirnak and satir.startswith("//", i):
                satir = satir[:i]
                break
            i += 1
        out.append(satir)
    return "\n".join(out)


def kapanis(s: str, ac: int) -> int:
    """`s[ac] == '{'` → eşleşen `}` indeksi; yoksa -1."""
    d = 0
    for k in range(ac, len(s)):
        if s[k] == "{":
            d += 1
        elif s[k] == "}":
            d -= 1
            if d == 0:
                return k
    return -1


def fonksiyon(s: str, imza: str) -> str | None:
    i = s.find(imza)
    if i < 0:
        return None
    a = s.find("{", i)
    b = kapanis(s, a)
    return s[a:b + 1] if b > 0 else None


def klavye(yasa: dict) -> None:
    try:
        s = kodsuz(PIYASA.read_text(encoding="utf-8"))
    except OSError as e:
        yasa["V1"].append(f"Market.swift okunamadı: {e}")
        return
    govde = fonksiyon(s, "var body: some View {")
    if govde is None:
        yasa["V1"].append("Market.body bulunamadı")
        return
    i = govde.find("GeometryReader { geo in")
    if i < 0:
        yasa["V1"].append("Market.body dış GeometryReader bulunamadı")
        return
    b = kapanis(govde, govde.find("{", i))
    if b < 0:
        yasa["V1"].append("GeometryReader kapanışı bulunamadı")
        return
    sonra = govde[b + 1:].strip()
    m = re.match(r"\.(\w+)\(([^)]*)\)", sonra)
    if not m or m.group(1) != "ignoresSafeArea" or m.group(2).replace(" ", "") != "edges:.bottom":
        yasa["K"].append(f"dış GeometryReader'ı izleyen ilk modifier `.ignoresSafeArea(edges: .bottom)` değil: "
                         f"«{sonra[:60]}»")
    ic = govde[i:b]
    if ic.count(".ignoresSafeArea(.keyboard, edges: .bottom)") != 2:
        yasa["K"].append("içteki iki kap (VStack + ZStack) klavyeyi yok saymıyor "
                         f"(`.ignoresSafeArea(.keyboard, edges: .bottom)` × {ic.count('.ignoresSafeArea(.keyboard, edges: .bottom)')}, beklenen 2)")
    if not re.search(r"\.padding\(\.bottom,\s*keyboard\.height\s*>\s*0\s*\?\s*klavyePayi\s*:", ic):
        yasa["K"].append("emir kontrollerinin alt payı klavye açıkken `klavyePayi` değil (klavyeyi ekran taşımalı)")
    kp = fonksiyon(s, "private var klavyePayi: CGFloat {")
    if kp is None:
        yasa["V1"].append("Market.klavyePayi bulunamadı")
    elif not ("if skKabukIcinde, k.acik, k.cubukUstY > 0 {" in kp
              and "UIScreen.main.bounds.height - k.cubukUstY" in kp
              and kp.rstrip("}").rstrip().endswith("return keyboard.height")):
        yasa["T"].append("`klavyePayi` SK'de «Tamam» çubuğunun üst kenarında, değilse klavyede bitmiyor")
    # P · Ş1
    gd = fonksiyon(s, "private var grafikKlavyeyiDoldurur: Bool {")
    if gd is None:
        yasa["V1"].append("Market.grafikKlavyeyiDoldurur bulunamadı")
    elif re.sub(r"\s+", " ", gd.strip("{} \n")) != "basUzanir && keyboard.height > 0 && klavyeliPencere > 0":
        yasa["P"].append(f"`grafikKlavyeyiDoldurur` = «{gd.strip('{} ')[:80]}» (beklenen basUzanir && keyboard.height > 0 && klavyeliPencere > 0)")
    gb = fonksiyon(s, "private var piyasaGrafikBoyu: CGFloat {")
    if gb is None or not gb.lstrip("{ \n").startswith("if grafikKlavyeyiDoldurur { return klavyeliPencere - grafikEki }"):
        yasa["P"].append("grafik boyu klavyede pencereyi doldurmuyor (`piyasaGrafikBoyu` ilk satırı pencere − bölüm payı)")
    if "grafikEki = ek" not in s:
        yasa["P"].append("grafik bölümünün payı ölçülmüyor (`grafikEki`): saat etiketleri şeridin altında kalır")
    if ".id(Self.grafikCapasi)" not in s:
        yasa["P"].append("grafiğin kaydırma çapası yok")
    oc = s.find(".onChange(of: keyboard.height > 0) { _, acik in")
    blok = s[oc:s.find("\n        }\n", oc)] if oc >= 0 else ""
    if "Self.grafikCapasi" in blok:
        yasa["P"].append("klavye açılışında animasyonlu kaydırma (yerleşim sırasında kesilir; oturma boy gözcüsünde)")
    if not blok or "guard basUzanir else { return }" not in blok or "guard !acik else { return }" not in blok \
            or 'proxy.scrollTo("top", anchor: .top)' not in blok:
        yasa["P"].append("klavye kapanınca tepeye dönüş yok (ya da `basUzanir` kapısız)")
    ds = s.find(".onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardDidShowNotification)) { _ in")
    if ds < 0 or "guard basUzanir, keyboard.height > 0 else { return }" not in s[ds:ds + 400] \
            or "proxy.scrollTo(Self.grafikCapasi, anchor: .top)" not in s[ds:ds + 400]:
        yasa["P"].append("klavye yerleşince (`keyboardDidShow`) grafiğe kaydırma yok / kapısız")
    oc2 = s.find(".onChange(of: grafikKlavyeyiDoldurur ? piyasaGrafikBoyu : 0) { _, boy in")
    if oc2 < 0 or "withTransaction(t) { proxy.scrollTo(Self.grafikCapasi, anchor: .top) }" not in s[oc2:oc2 + 400] \
            or "t.disablesAnimations = true" not in s[oc2:oc2 + 400]:
        yasa["P"].append("grafiğin klavyeli boyu yerleşince çapaya yeniden oturulmuyor (yarı yolda kalır)")
    if not re.search(r"guard keyboard\.height > 0, abs\(h - klavyeliPencere\) >= 1 else \{ return \}\s*klavyeliPencere = h", s):
        yasa["P"].append("klavyeli pencere ölçülmüyor (`klavyeliPencere = h`)")
    bu = fonksiyon(s, "private var basUzanir: Bool {")
    if bu is None:
        yasa["V1"].append("basUzanir bulunamadı")
    elif "guard cubukIcerikte else { return false }" not in bu or "if #available(iOS 18.0, *) { return true }" not in bu \
            or not bu.rstrip("}").rstrip().endswith("return false"):
        yasa["K"].append("X400 şart A: `basUzanir` iOS 17'de false değil")


def balon(yasa: dict) -> None:
    try:
        s = kodsuz(BALON.read_text(encoding="utf-8"))
    except OSError as e:
        yasa["V1"].append(f"ToastMessageView.swift okunamadı: {e}")
        return
    if re.search(r"\.lineLimit\(\s*1\s*\)", s):
        yasa["B"].append("balonda `lineLimit(1)` var (söz kesilir)")
    if "minimumScaleFactor" in s:
        yasa["B"].append("balonda `minimumScaleFactor` var (balonlar ayrı puntoda)")
    m = re.search(r"static let balonSatirSiniri\s*=\s*(\d+)", s)
    if not m:
        yasa["B"].append("`balonSatirSiniri` sabiti yok")
    elif int(m.group(1)) < 2:
        yasa["B"].append(f"`balonSatirSiniri` = {m.group(1)} (< 2, söz kesilir)")
    govde = fonksiyon(s, "var body: some View {")
    if govde is None:
        yasa["V1"].append("ToastMessageView.body bulunamadı")
        return
    metinler = [m.start() for m in re.finditer(r"\bText\(", govde)]
    if len(metinler) != 2:
        yasa["B"].append(f"balonda {len(metinler)} Text (beklenen 2: başlık + mesaj)")
    for k, bas in enumerate(metinler):
        son = metinler[k + 1] if k + 1 < len(metinler) else govde.find("Spacer(", bas)
        parca = govde[bas:son if son > 0 else len(govde)]
        if ".lineLimit(Self.balonSatirSiniri)" not in parca or ".fixedSize(horizontal: false, vertical: true)" not in parca:
            yasa["B"].append(f"balon Text #{k + 1} sarmıyor (`lineLimit(Self.balonSatirSiniri)` + dikey `fixedSize`)")
    z = govde.find(".background(")
    zemin = govde[z:govde.find(".overlay(alignment: .leading)", z)] if z >= 0 else ""
    if not zemin:
        yasa["V1"].append("balon zemini bulunamadı")
    else:
        if "Capsule(" in zemin:
            yasa["B"].append("balon zemini Capsule (sarılınca köşeler metni keser)")
        if zemin.count("RoundedRectangle(cornerRadius: normalize(Self.balonKosesi)") != 3:
            yasa["B"].append("balon zemininin üç katmanı `balonKosesi` köşeli hap değil")
    # Rol taraması: `.showInAppToast` yayınını çizen her host ortak balonu kurar.
    hostlar = 0
    for p in UYG.rglob("*.swift"):
        try:
            t = kodsuz(p.read_text(encoding="utf-8"))
        except OSError:
            continue
        if "publisher(for: .showInAppToast)" not in t:
            continue
        if "inlineError" in t:   # ItemStageView: bant kendi satırında (balon değil, kesif-3 § 7)
            continue
        hostlar += 1
        if "ToastMessageView(" not in t:
            yasa["B"].append(f"{p.relative_to(UYG)}: `.showInAppToast` host'u ortak balonu (`ToastMessageView`) kurmuyor")
    if hostlar < 2:
        yasa["V1"].append(f"balon host'u {hostlar} (beklenen ≥ 2: SK kökü + Classic)")


def rol(yasa: dict) -> None:
    try:
        s = kodsuz(SAYFA.read_text(encoding="utf-8"))
    except OSError as e:
        yasa["V1"].append(f"SKKapatOnaySayfasi.swift okunamadı: {e}")
        return
    if "minimumScaleFactor" in s:
        yasa["R"].append("sayfada `minimumScaleFactor` var (değerlerden biri küçülür)")
    a = s.find("VStack(spacing: normalizeHeight(12)) {")
    b = s.find(".cardStyle()", a)
    if a < 0 or b < 0:
        yasa["V1"].append("tablo (VStack 12 … cardStyle) bulunamadı")
        return
    tablo = s[a:b]
    if ".font(" in tablo:
        yasa["R"].append("tabloda elle `.font(` (rol değil)")
    if tablo.count(".kapatTabloAdi()") != 2:
        yasa["R"].append(f"tabloda {tablo.count('.kapatTabloAdi()')} `.kapatTabloAdi()` (beklenen 2)")
    degerler = [m.start() for m in re.finditer(r"\.kapatTabloDegeri\(renk:", tablo)]
    if len(degerler) != 2:
        yasa["R"].append(f"tabloda {len(degerler)} `.kapatTabloDegeri(renk:` (beklenen 2)")
    for k, d in enumerate(degerler):
        son = tablo.find("Divider()", d)
        if ".layoutPriority(1)" not in tablo[d:son if son > 0 else len(tablo)]:
            yasa["R"].append(f"değer #{k + 1} satırda önce yer almıyor (`.layoutPriority(1)`)")
    if len(degerler) == 2 and ".skPnlYasi(an: pnlAn" not in tablo[degerler[1]:]:
        yasa["R"].append("uPnL değeri yaş katmanını kaybetti (X165 `.skPnlYasi(an: pnlAn`)")
    ad = fonksiyon(s, "func kapatTabloAdi(")
    dh = fonksiyon(s, "func kapatTabloDegeri(")
    if ad is None or dh is None:
        yasa["V1"].append("`kapatTabloAdi` / `kapatTabloDegeri` bulunamadı")
        return
    if ".rdlYazi(.satirMetni)" not in ad or ".font(" in ad:
        yasa["R"].append("`kapatTabloAdi` rolü `.satirMetni` değil")
    if ".rdlYazi(.buyukDeger)" not in dh or ".font(" in dh:
        yasa["R"].append("`kapatTabloDegeri` rolü `.buyukDeger` değil")
    if ".lineLimit(1)" not in dh or ".fixedSize(horizontal: true, vertical: false)" not in dh:
        yasa["R"].append("`kapatTabloDegeri` tek satır + yatay `fixedSize` değil (değer küçülür / kesilir)")


def tamam(yasa: dict) -> None:
    try:
        alan = kodsuz(ALAN.read_text(encoding="utf-8"))
        kal = kodsuz(KALDIRAC.read_text(encoding="utf-8"))
        sk = kodsuz(SAYI_KLAVYESI.read_text(encoding="utf-8"))
    except OSError as e:
        yasa["V1"].append(f"X413 dosyası okunamadı: {e}")
        return
    if "if isFocused && sistemTamami {" not in alan or "var sistemTamami: Bool = true" not in alan:
        yasa["T"].append("`CustomRoundedTextField` sistem «Tamam»ını `sistemTamami` kapısız veriyor")
    cagri = [m.start() for m in re.finditer(r"CustomRoundedTextField\(", kal)]
    if not cagri:
        yasa["V1"].append("LeverageLimitMarket'te alan bulunamadı")
    for k, c in enumerate(cagri):
        son = kal.find("\n                    )", c)
        if "sistemTamami: !skKabukIcinde" not in kal[c:son if son > 0 else len(kal)]:
            yasa["T"].append(f"LeverageLimitMarket alanı #{k + 1} SK'de sistem «Tamam»ını da veriyor (iki «Tamam»)")
    if "@Environment(\\.skKabukIcinde) private var skKabukIcinde" not in kal:
        yasa["T"].append("LeverageLimitMarket SK yığınını okumuyor (`skKabukIcinde`)")
    cb = fonksiyon(sk, "struct SKKlavyeCubugu: View {")
    if cb is None or "SKKlavye.ortak.cubukYaz(" not in cb:
        yasa["T"].append("`SKKlavyeCubugu` üst kenarını yazmıyor (Piyasa kontrolleri çubuğun altında kalır)")


def ust_cubuk(yasa: dict) -> None:
    try:
        kb = kodsuz(KABUK.read_text(encoding="utf-8"))
        kk = kodsuz(KOK_KATMANI.read_text(encoding="utf-8"))
    except OSError as e:
        yasa["V1"].append(f"Ş3 dosyası okunamadı: {e}")
        return
    cc = fonksiyon(kb, "struct SKCamCubuk: View {")
    if cc is None or "SKUstCamOlcusu.ortak.yaz(" not in cc:
        yasa["Ü"].append("`SKCamCubuk` boyunu yazmıyor (`SKUstCamOlcusu`)")
    t = fonksiyon(kk, "@ViewBuilder private var tost: some View {")
    if t is None:
        yasa["V1"].append("SKBildirimTostuHost.tost bulunamadı")
    elif ".padding(.top, SKUstCamOlcusu.ortak.boy)" not in t:
        yasa["Ü"].append("bildirim tostu üst camın altına inmiyor (çubuğun üstüne biner)")


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in YASALAR}
    klavye(yasa)
    balon(yasa)
    rol(yasa)
    tamam(yasa)
    ust_cubuk(yasa)
    kirmizi = False
    for k, ad in YASALAR.items():
        if yasa[k]:
            isaret = "⚪" if k == "V1" else "🔴"
            print(f"{isaret} {k} {ad}:")
            for h in yasa[k]:
                print(f"     · {h}")
            kirmizi = True
        else:
            print(f"✅ {k} {ad}")
    if yasa["V1"]:
        print("x411_son_tarama: ÖLÇÜLEMEDİ")
        return 2
    print("x411_son_tarama: " + ("KIRMIZI" if kirmizi else "yeşil"))
    return 1 if kirmizi else 0


if __name__ == "__main__":
    sys.exit(main())
