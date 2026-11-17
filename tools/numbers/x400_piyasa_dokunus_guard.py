#!/usr/bin/env python3
"""X400 PİYASA DOKUNUŞU — TF 2017 son doğrulama 290c27f2 (RAPOR-AKIS-2A Y-A2 · G-A4) · mutasyon: x400_piyasa_dokunus_mutasyon.py

Kusur 1 (Y-A2): Piyasa › büyüteç › «Tümü» › ETH satırına dokunuş hiçbir şey yapmıyordu (4/4; 5cedb065'te de). Kök:
`FavoritesRow` (FavoritesCoins.swift) satırında yalnız yıldızın `onTapGesture`ı vardı (favori); `SearchAndFavoritesSheet`
seçim taşımıyordu (1.3'ten beri favori yönetim sayfası). Emsal Pro coin listesi (`ProView`: `Button` → seç + `dismiss`).
Kusur 2 (G-A4): aşağı kaydırılmış Piyasa'da «CryptoMarket» başlığının üstünde ≈ 85 pt boş şerit. Kök: itilen ekranın
üst çubuğu inset'tir (`SKItilenKabuk` → `SKItilenUstCam`) ve içerikle kayar (`SKKaydirmaOkuyucu` → `kayma.yaz`); Piyasa'nın
kaydırma kabı kendi sabit başlığının (`Header`) ve skorunun ALTINDA, çubuğun payına uzanamaz → çubuk gidince payı boş.
Onarım (27. denetim şart 1 a, X265 emsali; plan § 0.3 Chrome KARARI «içeriğin başı gibi içerikle kayar» korunur):
çubuk İÇERİKTE — `Market` çubuk + başlık + skoru BAŞ olarak kabın üstüne bindirir, kap başın altına uzanır, baş
kaydırmayla 1:1 kayar. (İlk onarım çubuğu sabitliyordu: KARAR'dan sapma, geri alındı.)

  S  SEÇİM — `FavoritesRow` `onSelect` taşır; ad · fiyat · yüzde `secimAlani` içinde düz (`.plain`) `Button`, boş alan
     dokunur (`contentShape`), düğme `onSelect()`i çağırır; yıldızın favori dokunuşu düğmenin DIŞINDA (önce) kalır.
     `FavoritesRowContainer` seçimi kısa adla iletir; sayfa iki sekmenin satırına da `onSelect`i verir; Piyasa seçer
     (`vm.selectedSymbol = kisa`) ve sayfayı kapatır (`vm.searchFavorite = false`).
  R  ROL TARAMASI — canlı her `SearchAndFavoritesSheet(` çağrısı `onSelect:` verir; her `FavoritesRowContainer(`
     `onSelect:` geçirir; `FavoritesRow(` yalnız seçimli yerden kurulur (seçimsiz satır = bu kusurun biçimi).
  K  KABUK — `Screen.skCubukIcerikte` `.market`i taşır (X265 tablosu; `x265_yapiskan_cubuk_guard` C1 üye kümesi);
     sabit-çubuk yolu YOK (`skUstCubukSabit` · `ustKaymaYaz` hiçbir Swift dosyasında yok; okuyucu itilen kanalı kapısız
     yazar). `Market`: ortamdan `skCubukIcerikte` · `skSeciliDunya` · `skEtkinCip`; BAŞ = tek `VStack` içinde sırayla
     `if cubukIcerikte { SKCamCubuk(dunya: skDunya, etkinCip: skEtkinCip) }` → `Header(` → kademe 1 skoru; başın boyu
     ölçülür (≥ 1 pt kapısı), `.modifier(PiyasaBasKaymaEfekti(kayma: basKayma, etkin: cubukIcerikte))` + `.zIndex(1)`;
     kap `.padding(.top, basUzanir ? -piyasaBasBoyu : 0)` ile başın altına uzanır, içerik `"top"` işaretinden hemen
     sonra `if basUzanir { Color.clear.frame(height: piyasaBasBoyu) }` ile başlar; `basUzanir` = SK VE iOS 18 (okuyucuyla
     AYNI `#available(iOS 18.0, *)`; 27. delta şart A: iOS 17'de baş kaymaz, kap uzansaydı sabitlenen sekme şeridi
     başın arkasına girerdi → orada eski düzen; kapsız `-piyasaBasBoyu` / pay 🔴); kabın ofseti
     `.modifier(PiyasaBasOkuyucu(kayma: basKayma, etkin: cubukIcerikte))` ile başa. Efekt: `visualEffect` ofseti
     `-min(o, g.size.height + g.safeAreaInsets.top)` (1:1, saatin altından tamamen çıkar), solma / gizleme yok, dokunuş
     `o <= SKUstKayma.tepePayi`; `etkin` değilse ofset 0 (Classic değişmez). Rol: kendi `Header(pageName:)`ını kaydırma
     DIŞINDA çizen ve yönlendirmenin kurduğu her ekran `skCubukIcerikte` tablosunda (yeni böyle ekran → 🔴).
  V1 ÖLÇÜLEBİLİRLİK — dosyalar okunur, gövdeler dilimlenir; okunamayan = 🔴.

Kök: `SK_X400_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X400_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
SATIR = UYG / "Components" / "CryptoMarket" / "FavoritesCoins.swift"
SAYFA = UYG / "Components" / "CryptoMarket" / "SearchAndFavoritesSheet" / "SearchAndFavoritesSheet.swift"
PIYASA = UYG / "View" / "Main" / "Market" / "Market.swift"
KABUK = UYG / "SK" / "Kabuk" / "SKKabuk.swift"
YONLENDIRICI = UYG / "Routing" / "MainFlowRouter.swift"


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


def govde(t: str, bas: str) -> str:
    i = t.find(bas)
    if i < 0:
        return ""
    j = t.find("{", i)
    if j < 0:
        return ""
    d = 0
    for k in range(j, len(t)):
        if t[k] == "{":
            d += 1
        elif t[k] == "}":
            d -= 1
            if d == 0:
                return t[i:k + 1]
    return ""


def cagri(t: str, bas: str) -> str:
    """`Ad(` ile başlayan çağrının argüman listesi (parantez eşlenir; argümandaki kapanışlar dahil)."""
    i = t.find(bas)
    if i < 0:
        return ""
    j = t.find("(", i)
    d = 0
    for k in range(j, len(t)):
        if t[k] == "(":
            d += 1
        elif t[k] == ")":
            d -= 1
            if d == 0:
                return t[i:k + 1]
    return ""


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return kodsuz(p.read_text(encoding="utf-8"))
    except OSError as e:
        yasa["V1"].append(f"{p.relative_to(KOK)} okunamadı: {e}")
        return ""


def canli_kaynaklar() -> list[tuple[Path, str]]:
    out = []
    for p in sorted(UYG.rglob("*.swift")):
        try:
            out.append((p, kodsuz(p.read_text(encoding="utf-8"))))
        except OSError:
            continue
    return out


def onizlemesiz(t: str) -> str:
    """`#Preview { … }` bloklarını atar (önizleme canlı çağrı değildir)."""
    while True:
        i = t.find("#Preview")
        if i < 0:
            return t
        g = govde(t[i:], "#Preview")
        if not g:
            return t[:i]
        t = t[:i] + t[i + len(g):]


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in ("S", "R", "K", "V1")}
    satir = oku(SATIR, yasa)
    kaynaklar = [(p, onizlemesiz(t)) for p, t in canli_kaynaklar()]
    sayfa = oku(SAYFA, yasa)
    piyasa = oku(PIYASA, yasa)
    kabuk = oku(KABUK, yasa)
    yon = oku(YONLENDIRICI, yasa)
    if yasa["V1"]:
        print("🔴 x400_piyasa_dokunus:")
        for m in yasa["V1"]:
            print(f"V1 {m}")
        return 1

    # ── S · seçim ────────────────────────────────────────────────────────────────────────────────
    row = govde(satir, "struct FavoritesRow<")
    body = govde(row, "var body: some View")
    secim = govde(row, "private func secimAlani")
    if not row or not body or not secim:
        yasa["V1"].append("`FavoritesRow` / `body` / `secimAlani` dilimlenemedi")
    else:
        if not re.search(r"var onSelect: \(\(\) -> Void\)\?", row):
            yasa["S"].append("`FavoritesRow.onSelect` yok")
        if "self.onSelect = onSelect" not in row:
            yasa["S"].append("`FavoritesRow` init `onSelect`i saklamıyor")
        if "secimAlani {" not in body:
            yasa["S"].append("satır gövdesi `secimAlani` ile sarılmıyor (ad · fiyat dokunuşsuz)")
        else:
            once, sonra = body.split("secimAlani {", 1)
            if ".onTapGesture" not in once or "onToggleFavorite()" not in once:
                yasa["S"].append("yıldızın favori dokunuşu seçim alanının DIŞINDA (önce) değil")
            for parca in ("Text(shortSymbol)", "priceContent", "Text(pnl)"):
                if parca not in sonra:
                    yasa["S"].append(f"`{parca}` seçim alanının içinde değil")
            if "onToggleFavorite" in sonra:
                yasa["S"].append("seçim alanı favoriyi değiştiriyor")
        if not re.search(r"if let onSelect \{\s*Button \{[^}]*onSelect\(\)", secim, flags=re.S):
            yasa["S"].append("`secimAlani` seçim varken `Button { … onSelect() }` kurmuyor")
        if ".buttonStyle(.plain)" not in secim:
            yasa["S"].append("seçim düğmesi `.plain` değil (satır görünümü değişir)")
        if ".contentShape(Rectangle())" not in secim:
            yasa["S"].append("seçim alanı boşluğa dokunmuyor (`contentShape(Rectangle())` yok)")
        if "hapticFeedback()" not in secim:
            yasa["S"].append("seçim sessiz (`hapticFeedback()` yok; emsal Pro listesi)")
    kap = govde(sayfa, "struct FavoritesRowContainer")
    if not kap:
        yasa["V1"].append("`FavoritesRowContainer` dilimlenemedi")
    else:
        if not re.search(r"var onSelect: \(\(String\) -> Void\)\?", kap):
            yasa["S"].append("`FavoritesRowContainer.onSelect` yok")
        if "onSelect: onSelect.map { sec in { sec(shortSymbol) } }" not in kap:
            yasa["S"].append("`FavoritesRowContainer` seçimi kısa adla iletmiyor")
    sheet = govde(sayfa, "struct SearchAndFavoritesSheet")
    if not re.search(r"var onSelect: \(\(String\) -> Void\)\?", sheet):
        yasa["S"].append("`SearchAndFavoritesSheet.onSelect` yok")
    fav_dal = govde(sheet, "if searchSelection == 0")
    i_tum = sheet.find("symbolSearchVM.topCoins : symbolSearchVM.results")
    tum_dal = sheet[i_tum:] if i_tum >= 0 else ""
    for ad, dal in (("Favoriler", fav_dal), ("Tümü", tum_dal)):
        c = cagri(dal, "FavoritesRowContainer(")
        if not c or "onSelect: onSelect" not in c:
            yasa["S"].append(f"«{ad}» sekmesinin satırı `onSelect` almıyor")
    sec = govde(cagri(piyasa, "SearchAndFavoritesSheet("), "onSelect: { kisa in")
    if not sec:
        yasa["S"].append("Piyasa sayfaya seçim vermiyor")
    else:
        if "vm.selectedSymbol = kisa" not in sec:
            yasa["S"].append("Piyasa seçilen coini `vm.selectedSymbol`a yazmıyor")
        if "vm.searchFavorite = false" not in sec:
            yasa["S"].append("Piyasa seçimden sonra sayfayı kapatmıyor")

    # ── R · rol taraması ────────────────────────────────────────────────────────────────────────
    n_sheet = n_kap = n_row = 0
    for p, t in kaynaklar:
        ad = p.relative_to(UYG)
        for m in re.finditer(r"\bSearchAndFavoritesSheet\(", t):
            n_sheet += 1
            if "onSelect:" not in cagri(t[m.start():], "SearchAndFavoritesSheet("):
                yasa["R"].append(f"{ad}: `SearchAndFavoritesSheet(` seçimsiz kuruluyor")
        for m in re.finditer(r"\bFavoritesRowContainer\(", t):
            n_kap += 1
            if "onSelect:" not in cagri(t[m.start():], "FavoritesRowContainer("):
                yasa["R"].append(f"{ad}: `FavoritesRowContainer(` seçimsiz kuruluyor")
        for m in re.finditer(r"\bFavoritesRow\(", t):
            n_row += 1
            if "onSelect:" not in cagri(t[m.start():], "FavoritesRow("):
                yasa["R"].append(f"{ad}: `FavoritesRow(` seçimsiz kuruluyor")
    if n_sheet == 0 or n_kap < 2 or n_row == 0:
        yasa["V1"].append(f"rol taraması boş (sayfa {n_sheet} · kap {n_kap} · satır {n_row})")

    # ── K · kabuk ───────────────────────────────────────────────────────────────────────────────
    tablo = govde(kabuk, "var skCubukIcerikte: Bool {\n        switch self")
    sabit = set(x for g in re.findall(r"case ([^:\n]+):\s*return true", tablo) for x in re.findall(r"\.(\w+)", g))
    if not tablo:
        yasa["K"].append("`Screen.skCubukIcerikte` tablosu yok")
    elif "market" not in sabit:
        yasa["K"].append("`.market` `skCubukIcerikte` tablosunda değil (inset çubuk kayıp gider, payı boş kalır)")
    for p, t in kaynaklar:
        for yasak in ("skUstCubukSabit", "ustKaymaYaz"):
            if yasak in t:
                yasa["K"].append(f"{p.relative_to(UYG)}: sabit-çubuk yolu (`{yasak}`) geri gelmiş (Chrome KARARI'ndan sapma)")
    okuyucu = govde(kabuk, "private struct SKKaydirmaOkuyucu")
    if "if let kayma { kayma.yaz(olcu.ofset); return }" not in okuyucu:
        yasa["K"].append("okuyucu itilen kanalı kapısız yazmıyor")
    pbody = govde(piyasa, "var body: some View")
    for env in ("@Environment(\\.skCubukIcerikte) private var cubukIcerikte",
                "@Environment(\\.skSeciliDunya) private var skDunya",
                "@Environment(\\.skEtkinCip) private var skEtkinCip"):
        if env not in piyasa:
            yasa["K"].append(f"Piyasa `{env}` okumuyor")
    m = re.search(r"VStack\(spacing: 0\) \{\s*if cubukIcerikte \{ SKCamCubuk\(dunya: skDunya, etkinCip: skEtkinCip\) \}\s*"
                  r"Header\(pageName: \"CryptoMarket\"\)", pbody)
    if not m:
        yasa["K"].append("Piyasa'nın başı çubuk → başlık sırasıyla tek VStack değil (çubuk içerikte çizilmiyor)")
    else:
        bas = govde(pbody[m.start():], "VStack(spacing: 0) {")
        if "if kademe >= 1 {" not in bas or "ScoreHeading()" not in bas:
            yasa["K"].append("skor başın içinde değil (baş kayınca skor yerinde kalır, şerit geri gelir)")
        kuyruk = pbody[m.start() + len(bas):m.start() + len(bas) + 600]
        for parca in (".onGeometryChange(for: CGFloat.self, of: { $0.size.height }) { h in",
                      "guard abs(h - piyasaBasBoyu) >= 1 else { return }",
                      ".modifier(PiyasaBasKaymaEfekti(kayma: basKayma, etkin: cubukIcerikte))", ".zIndex(1)"):
            if parca not in kuyruk:
                yasa["K"].append(f"başın arkasında `{parca}` yok")
    if ".padding(.top, basUzanir ? -piyasaBasBoyu : 0)" not in pbody:
        yasa["K"].append("kap başın altına uzanmıyor ya da iOS 17'de de uzanıyor (`.padding(.top, basUzanir ? -piyasaBasBoyu : 0)`)")
    if len(re.findall(r"-piyasaBasBoyu", piyasa)) != 1 or len(re.findall(r"frame\(height: piyasaBasBoyu\)", piyasa)) != 1:
        yasa["K"].append("uzanma / pay `basUzanir` kapısı dışında da kullanılıyor (iOS 17 gerilemesi)")
    uz = govde(piyasa, "private var basUzanir: Bool")
    if not re.fullmatch(r"\s*guard cubukIcerikte else \{ return false \}\s*if #available\(iOS 18\.0, \*\) \{ return true \}\s*return false\s*",
                        uz[uz.find("{") + 1:uz.rfind("}")] if uz else ""):
        yasa["K"].append("`basUzanir` SK + iOS 18 değil (iOS 17'de kap uzanır, sekme şeridi başın arkasına girer)")
    kay = govde(piyasa, "private func mainScrollView(proxy: ScrollViewProxy)")
    if not re.search(r'Color\.clear\.frame\(height: 1\)\.id\("top"\)\s*if basUzanir \{ Color\.clear\.frame\(height: piyasaBasBoyu\) \}', kay):
        yasa["K"].append("içerik başın payıyla başlamıyor (ilk satırlar başın altında kalır)")
    if ".modifier(PiyasaBasOkuyucu(kayma: basKayma, etkin: cubukIcerikte))" not in kay:
        yasa["K"].append("kabın ofseti başa yazılmıyor (baş kaymaz)")
    oky = govde(piyasa, "struct PiyasaBasOkuyucu: ViewModifier")
    if "g.contentOffset.y + g.contentInsets.top" not in oky or "guard etkin else { return }" not in oky \
            or "kayma.yaz(ofset)" not in oky or "if #available(iOS 18.0, *) {" not in oky:
        yasa["K"].append("`PiyasaBasOkuyucu` tepeye göre ofseti (yalnız SK'de) yazmıyor")
    ef = govde(piyasa, "struct PiyasaBasKaymaEfekti: ViewModifier")
    if "let o = etkin ? kayma.ofset : 0" not in ef:
        yasa["K"].append("efekt Classic'te de kayıyor ya da ofseti okumuyor")
    if "v.offset(y: -min(o, g.size.height + g.safeAreaInsets.top))" not in ef:
        yasa["K"].append("baş içerikle 1:1 kaymıyor ya da saatin altında park ediyor")
    if ".allowsHitTesting(o <= SKUstKayma.tepePayi)" not in ef:
        yasa["K"].append("kaymış baş alttaki içeriğin dokunuşunu yutuyor (tepe payı kapısı yok)")
    for yasak in (".opacity(", ".hidden(", "if o "):
        if yasak in ef:
            yasa["K"].append(f"baş soluyor / gizleniyor (`{yasak}`) — KARAR: kayar, yok olmaz")
    sinif = govde(piyasa, "final class PiyasaBasKaymasi: ObservableObject")
    if "if yeni != ofset { ofset = yeni }" not in sinif:
        yasa["K"].append("`PiyasaBasKaymasi` her karede yayınlıyor (yalnız değişince yazmalı)")
    # Rol: yönlendirmenin kurduğu, kendi `Header(pageName:)`ını çizen ekran → tabloda.
    hedef = govde(yon, "func destinationView(for screen: Screen)")
    if not hedef:
        yasa["V1"].append("`destinationView` dilimlenemedi")
    basliklilar = set()
    for p, t in kaynaklar:
        if re.search(r"\bHeader\(pageName:", t):
            basliklilar |= set(re.findall(r"^struct (\w+)\s*:\s*View\b", t, flags=re.M))
    if not basliklilar:
        yasa["V1"].append("`Header(pageName:)` çizen ekran bulunamadı (rol taraması boş)")
    rotali = 0
    for m in re.finditer(r"case \.(\w+)[^:\n]*:\s*\n?\s*(\w+)\(", hedef):
        ekran, tip = m.group(1), m.group(2)
        if tip in basliklilar:
            rotali += 1
            if ekran not in sabit:
                yasa["K"].append(f"`.{ekran}` (`{tip}`, kendi sabit `Header`ı) `skCubukIcerikte` tablosunda değil")
    if rotali == 0:
        yasa["V1"].append("yönlendirmede başlıklı ekran bulunamadı (rol taraması boş)")

    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        print("🔴 x400_piyasa_dokunus:")
        for k, v in kirmizi.items():
            for m in v:
                print(f"{k} {m}")
        return 1
    print(f"✅ x400_piyasa_dokunus: S satır seçer (ad · fiyat · yüzde düğme, yıldız dışarıda) · iki sekme · Piyasa seçip "
          f"kapatır · R {n_sheet} sayfa · {n_kap} kap · {n_row} satır seçimli · K çubuk içerikte {sorted(sabit)} · "
          f"baş içerikle 1:1 kayar, kap başın altına uzanır ({rotali} başlıklı rota)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
