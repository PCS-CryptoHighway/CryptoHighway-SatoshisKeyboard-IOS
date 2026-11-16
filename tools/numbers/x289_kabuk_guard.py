#!/usr/bin/env python3
"""X289 KABUK KÜÇÜK ONARIMLARI (2026-11-15, TF 2017 öncesi) · mutasyon: x289_kabuk_mutasyon.py

Kökler: `TF-2017-kanit/AYRISTIRMA-SAHIPSIZ-KABUK-TRAIN-2026-11-15.md` (B63 · B58 · B32 · B29 · B43) + DERSLER KARAR 161
(g) (h). Her kalem kendi harfiyle:

  Z  ZİL ROZETİ ÇUBUĞUN İÇİNDE (B63) — `SKUstBar.zilDugmesi`: rozet M0'ın 24'lük glif kutusuna bağlı (glif 16 +
     `.padding(normalize(4))`, M0 `px-1 py-1` + `h-4 w-4`), 44'lük dokunma kutusuna değil; kaydırma M0'ınki
     (`-right-0.5 -top-0.5` = 2 pt: `.offset(x: normalizeWidth(2), y: -normalize(2))`). Rozet `.overlay` zincirde
     44'lük `.frame`den ÖNCE; 44 hedef + `contentShape` + `skAyakIzi(24)` arkasından aynen (`ustbar_sigma_guard` S1).
     «9+» (X261 · X300 B62: zil ile çekmece aynı tavan): `RozetSayisi.metin(depo.ozet.okunmamis, tavan: RozetSayisi.bildirimTavani)`. Aynı rol: çubuktaki HİÇBİR
     `.overlay(alignment: .topTrailing)` 44'lük kutudan sonra takılmaz (sohbet tuşunun M0'da rozeti yok).
     Geometri (çıkarım): çubuk 48 · 44 kutu tepesi 2 · 24 kutu tepesi 12 · rozet tepesi 12 − 2 = 10 pt İÇERİDE
     (eski: 2 − 5 = −3, çubuğun 3 pt dışında).
  C  ÇİPTEN İTİLEN EKRAN ÇİPİNİ TAŞIR (KARAR 161 g · B58) — `MainFlowRouter.Screen.skItilenCipi` tek tablo:
     `skTrainDers` → LESSONS (M0 `'train-lessons': {chip: 'LESSONS'}`: ders kartı LESSONS ekranının parçası) ·
     `skTrainYollar` → PATHS, ustalık çıpasıyla MASTERCLASS (`SKYol.trainUstalik` aynı ekranı çıpayla iter) ·
     `skArenaDuelKoku` / `skArenaRoyaleKoku` → PVP (PVP sayfasının sekmesi iter, `SKArenaOrtak.sekmeTusu`;
     M0 `'arena'` / `'royale'` `chip: 'PVP'`); başkası `nil` (çekmeceden itilen ekranın rayı çipsiz, X265). Her ad
     rayın gerçek `SKCip.ad`ı ve o çip ekranın kendi yoluna gider. `SKItilenKabuk` → `SKItilenUstCam` →
     `SKCamCubuk(etkinCip:)` zinciri çipi taşır (inset çubukta `nil` sabiti yok). Çipe basış değişmedi:
     `SKRaySatiri.cipGit` içeride açılan çipte `cipSec` + `popToRoot` (M0 `rails.js` çip sayfayı yerinde açar).
  K  ALT KAPSÜLÜN CAMI HER SÜRÜMDE SK CAMI (KARAR 161 h · B32) — `SKAltNavigator.cam`: `Capsule()`
     `.fill(.ultraThinMaterial)` + `rdlCam` örtüsü + `rdlCizgi` 1 pt çerçeve, sürüm dalı yok; dosyada `glassEffect`
     ve `#available(iOS 26` yok (Liquid Glass alttan geçen parlak öğenin rengini alıp yazısını kırıyordu). Kapsül
     `.background { cam }` ile çizilir; ölçü ve küçülme aynen (`kucukOran` 0,84, ölçek `1 − (1 − kucukOran)·kucul`,
     çapa merkez). Yeni renk yok: camda yalnız `rdlCam` / `rdlCizgi`.
  I  TRAIN İLERLEME İZİ GİRDİ ZEMİNİ (B29) — PATHS ilerleme çubuğunun izi `Color.rdlGirdi` (M0 `bg-panel-2` =
     `--in`, girdi zemini; emsal `SKStreakKoku` ilerleme izi), `rdlCizgi` değil (çizgi rengiyle 0/3 dolu gibi
     okunuyordu). İki yer, aynı rol: `SKTrainKoku` yol satırı (`Rectangle`) ve `SKYollar.SKYolCubugu` (`Capsule`).
     Dolgu `rdlAmber` + `scaleEffect(x: oran, anchor: .leading)` ve 3 pt boy aynen. Aynı rol tarama: `SK/` altında
     dolgusu `scaleEffect(x:` / genişlik × oran olan hiçbir iz `rdlCizgi` ile boyanmaz — İSTİSNA ders kalıplarının
     kendi çubukları (`DERS_KALIPLARI`): kaynakları M0 değil pilot (P12 `kayip-aynasi.html:26` `.ayna .cubuk` izi
     `--line` %60; P09 pencere çubuğu), dosyaları bu işin değil; X289 raporunda yazılı.
  E  MTPI / LTPI ENDEKS BİÇİMİ (B43) — endeks fiyat değil: Server ölçeği [−1, +1] (`intel-panel.dogrula.ts`,
     panel `step="0.01"`), RN `toFixed(2)`. `Probabilities.endeksMetni` veri varken
     `SKSayi.sayi(deger, hane: 2, dil: AppLocale.paraDili)` (eski: `formattedPrice` → 5 / 8 hane), veri yokken «—»
     (X251) aynen; `ApplySignalSheet` aynı çağrı (eski `String(format: "%.2f")` yerelsizdi, TR'de nokta). İki dosyada
     yalnız sayı çağrısı; `Probabilities`ta `formattedPrice(` yok.
  B  BARBELL BİLDİRİMİ UYGULAMA DİLİNDE (X284 · Onay 286 (1a)(1b)) — iki Classic anahtar `signal.barbell.toast.on`
     / `.off` EN + TR, baytlar Onay 286'nın kesin baytı (sha256[:12]: EN `123fa7cbd3c8` · `30aa34928fca`, TR
     `77175c46ea05` · `3008a526a7c8`); iki çağrı yeri (`MainTabView.handleBarbellToggled` · `SKKokKatmani.barbellGeldi`)
     `AppLocale.t(…)` okur, Swift'te İngilizce sabit («Barbell Activated» / «All Positions Closed») yok; TR satırları
     `tools/i18n/x289_onayli.txt`te «onay 286 · sha» ile, canlı bayt sha'dan sapmaz.
  A  MASTER BAŞARIM SÖZÜ KOŞULA HİZALI (Onay 286 (3a)(3b), KARAR 161 «karara bağlanmayanlar» B45) — koşul
     `AchievementsViewModel.recompute`: `masterCount` = `_MASTER` sonekli eşya sayısı, `>= 1` / `>= 3` (herhangi üç
     farklı Master; «üç çekirdek» değil, «kuşan» değil). Söz koşula hizalanır, kod DEĞİŞMEZ: EN «Hold 1 Master
     item.» `e6c367aa8869` · «Hold 3 different Master items.» `9ebb61484ccc`, TR «1 Master eşya tut.» `f473b13d4eb8`
     · «3 farklı Master eşya tut.» `bc4a61d47f75`; TR satırları `x289_onayli.txt`te «onay 286 · sha».
  V1 ÖLÇÜLEBİLİRLİK — dosyalar okunur, çıpalar bulunur; değilse ⚪ (çıkış 2).

Kök: `SK_X289_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import hashlib
import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X289_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
USTBAR = UYG / "SK" / "Kabuk" / "SKUstBar.swift"
KABUK = UYG / "SK" / "Kabuk" / "SKKabuk.swift"
DUNYA = UYG / "SK" / "Kabuk" / "SKDunya.swift"
RAYS = UYG / "SK" / "Kabuk" / "SKRaySatiri.swift"
NAV = UYG / "SK" / "Kabuk" / "SKAltNavigator.swift"
TKOK = UYG / "SK" / "Train" / "SKTrainKoku.swift"
YOLLAR = UYG / "SK" / "Train" / "SKYollar.swift"
YASALAR = ("Z", "C", "K", "I", "E", "B", "A", "V1")
# Ders kalıbı çubukları: pilot kaynaklı (M0 `bar` rolü değil) — I taramasının dışında, gerekçe künyede.
PROB = UYG / "Components" / "Signal" / "Probabilities.swift"
SHEET = UYG / "NewComponents" / "Sheets" / "ApplySignalSheet.swift"
SAYI = UYG / "SK" / "Cekirdek" / "SKSayi.swift"
ENDEKS = "SKSayi.sayi({}, hane: 2, dil: AppLocale.paraDili)"
LOC = UYG / "Localization"
MAINTAB = UYG / "View" / "MainTabView.swift"
KOKKAT = UYG / "SK" / "Kabuk" / "SKKokKatmani.swift"
# X294 · Onay 289 (2): iki çağrı yeri metni tek çözümleyiciden alır (cevaba göre: on · held · off)
CUZDAN_SERVIS = UYG / "Service" / "BackendService" / "WalletService.swift"
ONAYLI = KOK / "tools" / "i18n" / "x289_onayli.txt"
# Onay 286 kesin baytları (sha256[:12]) — dil → anahtar → sha
ONAY286 = {
    "en": {"signal.barbell.toast.on": "123fa7cbd3c8", "signal.barbell.toast.off": "30aa34928fca"},
    "tr": {"signal.barbell.toast.on": "77175c46ea05", "signal.barbell.toast.off": "3008a526a7c8"},
}
ONAY286_BASARIM = {
    "en": {"ach.collector_master_1.desc": "e6c367aa8869", "ach.collector_master_3.desc": "9ebb61484ccc"},
    "tr": {"ach.collector_master_1.desc": "f473b13d4eb8", "ach.collector_master_3.desc": "bc4a61d47f75"},
}
BASARIM_VM = UYG / "ViewModel" / "AchievementsViewModel.swift"
DERS_KALIPLARI = {"SKP09Parcalari.swift", "SKP12Karnesi.swift"}

# Tablonun beklenen satırları: ekran deseni → (çip adı, rayın o çipe giden yolu)
CIP_TABLOSU = {
    "LESSONS": "trainDersler",
    "PATHS": "trainYollar",
    "MASTERCLASS": "trainUstalik",
    "PVP": "arenaDuel",
}


def yorumsuz(s: str) -> str:
    out, i, n, dize = [], 0, len(s), False
    while i < n:
        c = s[i]
        if dize:
            out.append(c)
            if c == "\\" and i + 1 < n:
                out.append(s[i + 1]); i += 2; continue
            if c in '"\n':
                dize = False
            i += 1
        elif c == '"':
            dize = True; out.append(c); i += 1
        elif s.startswith("//", i):
            j = s.find("\n", i); j = n if j < 0 else j
            out.append(" " * (j - i)); i = j
        elif s.startswith("/*", i):
            j = s.find("*/", i + 2); j = n if j < 0 else j + 2
            out.append(re.sub(r"[^\n]", " ", s[i:j])); i = j
        else:
            out.append(c); i += 1
    return "".join(out)


def govde(t: str, imza: str, bas: int = 0) -> tuple[int, str] | None:
    i = t.find(imza, bas)
    if i < 0:
        return None
    j = t.find("{", i)
    d = 0
    for k in range(j, len(t)):
        if t[k] == "{":
            d += 1
        elif t[k] == "}":
            d -= 1
            if d == 0:
                return i, t[j:k + 1]
    return None


def oku(p: Path, yasa: dict) -> str:
    try:
        return yorumsuz(p.read_text(encoding="utf-8"))
    except OSError as e:
        yasa["V1"].append(f"{p.relative_to(KOK)} okunamadı: {e}")
        return ""


HEDEF44 = ".frame(width: RDLOlcu.dokunmaTabani, height: RDLOlcu.dokunmaTabani)"


def zil(yasa: dict) -> None:
    t = oku(USTBAR, yasa)
    if not t:
        return
    g = govde(t, "private var zilDugmesi: some View {")
    r = govde(t, "private var zilRozeti: some View {")
    if g is None or r is None:
        yasa["V1"].append("`SKUstBar.zilDugmesi` / `zilRozeti` bulunamadı")
        return
    z, rz = g[1], r[1]
    o = z.find(".overlay(alignment: .topTrailing) { zilRozeti }")
    f = z.find(HEDEF44)
    p = z.find(".padding(normalize(4))")
    gl = z.find(".frame(width: normalize(16), height: normalize(16))")
    if o < 0:
        yasa["Z"].append("zil rozeti (`zilRozeti`) zile köşe bindirmesi olarak takılmıyor")
        o = len(z)
    if f < 0:
        yasa["Z"].append("zilin 44'lük dokunma hedefi yok (HIG 44, `hedef_alani_guard`)")
        f = len(z)
    if o > f:
        yasa["Z"].append("rozet 44'lük dokunma kutusuna bağlı (overlay 44 `.frame`den sonra) — çubuğun üstünden taşar")
    if p < 0 or gl < 0 or not (gl < p < o):
        yasa["Z"].append("rozet M0'ın 24'lük glif kutusuna bağlı değil (glif 16 → `.padding(normalize(4))` → overlay)")
    if ".offset(x: normalizeWidth(2), y: -normalize(2))" not in rz:
        yasa["Z"].append("rozet kaydırması M0'ın 2 pt'si değil (`-right-0.5 -top-0.5`)")
    if len(re.findall(r"\.offset\(", rz)) != 1:
        yasa["Z"].append("rozette eski / ikinci kaydırma kaldı")
    if not re.search(re.escape(HEDEF44) + r"\s*\.contentShape\(Rectangle\(\)\)\s*\.skAyakIzi\(24\)", z[f:]):
        yasa["Z"].append("44 hedef + `contentShape` + `skAyakIzi(24)` zinciri bozuldu (HIG 44, M0 ayak izi)")
    if "Text(verbatim: RozetSayisi.metin(depo.ozet.okunmamis, tavan: RozetSayisi.bildirimTavani))" not in rz:
        yasa["Z"].append("zil sayısı X261 / X300 tavanıyla (`RozetSayisi.metin(…, tavan: RozetSayisi.bildirimTavani)`) yazılmıyor")
    if "if depo.ozet.okunmamis > 0 {" not in rz:
        yasa["Z"].append("okunmamış yokken de rozet çiziliyor")
    # aynı rol: çubuğun hiçbir köşe rozeti 44'lük kutudan sonra takılmaz
    s = govde(t, "struct SKUstBar: View")
    if s:
        for m in re.finditer(r"\.overlay\(alignment: \.topTrailing\)", s[1]):
            bas = s[1].rfind("label: {", 0, m.start())
            if bas >= 0 and "dokunmaTabani" in s[1][bas:m.start()]:
                satir = t[:s[0]].count("\n") + s[1][:m.start()].count("\n") + 1
                yasa["Z"].append(f"SKUstBar.swift:{satir} köşe rozeti 44'lük dokunma kutusuna bağlı (aynı rol)")


def cip(yasa: dict) -> None:
    k, d, r = oku(KABUK, yasa), oku(DUNYA, yasa), oku(RAYS, yasa)
    if not (k and d and r):
        return
    e = k.find("extension MainFlowRouter.Screen")
    g = govde(k, "var skItilenCipi: String? {", e) if e >= 0 else None
    if g is None:
        yasa["V1"].append("`Screen.skItilenCipi` bulunamadı")
        return
    t = g[1]
    if not re.search(r'case\s+\.skTrainDers:\s*return\s+"LESSONS"', t):
        yasa["C"].append("ders oynatıcısı LESSONS çipini taşımıyor")
    if not (re.search(r'case\s+\.skTrainYollar\(let cipa\)\s+where\s+cipa\s*==\s*SKYollar\.ustalikCipasi:\s*return\s+"MASTERCLASS"', t)
            and re.search(r'case\s+\.skTrainYollar:\s*return\s+"PATHS"', t)):
        yasa["C"].append("yollar sayfası PATHS (ustalık çıpasıyla MASTERCLASS) çipini taşımıyor")
    if not re.search(r'case\s+\.skArenaDuelKoku,\s*\.skArenaRoyaleKoku:\s*return\s+"PVP"', t):
        yasa["C"].append("Arena düello / royale PVP çipini taşımıyor (PVP sayfasının sekmesi iter)")
    if not re.search(r"default:\s*return\s+nil", t):
        yasa["C"].append("tablonun varsayılanı nil değil (çekmeceden itilen ekran çip kazanır)")
    adlar = set(re.findall(r'"([A-Z ]+)"', t))
    if adlar - set(CIP_TABLOSU):
        yasa["C"].append(f"tabloda ölçülmemiş çip: {sorted(adlar - set(CIP_TABLOSU))}")
    if re.search(r"case\s+\.skDersListesi|case\s+\.skTrainIlerleme", t):
        yasa["C"].append("tablo ölçülmemiş Train ekranına çip veriyor")
    for ad, yol in CIP_TABLOSU.items():
        if not re.search(r'\.init\(ad:\s*"%s",\s*hedef:\s*\.yol\(\.%s\)\)' % (re.escape(ad), yol), d):
            yasa["C"].append(f"«{ad}» rayda `.yol(.{yol})` çipi değil — vurgu hiçbir çiple eşleşmez")
    ik = govde(k, "struct SKItilenKabuk: ViewModifier")
    if ik is None:
        yasa["V1"].append("`SKItilenKabuk` bulunamadı")
    else:
        if not re.search(r"var\s+etkinCip:\s*String\?\s*=\s*nil", ik[1]):
            yasa["C"].append("`SKItilenKabuk.etkinCip` (varsayılan nil) yok")
        if "SKItilenUstCam(dunya: dunya, kayma: kayma, etkinCip: etkinCip)" not in ik[1]:
            yasa["C"].append("inset çubuk itilen ekranın çipini almıyor")
    uc = govde(k, "private struct SKItilenUstCam: View")
    if uc is None:
        yasa["V1"].append("`SKItilenUstCam` bulunamadı")
    elif "SKCamCubuk(dunya: dunya, etkinCip: etkinCip)" not in uc[1] or "etkinCip: nil" in uc[1]:
        yasa["C"].append("`SKItilenUstCam` rayı çipsiz sabitliyor (`etkinCip: nil`)")
    if not re.search(r"\.modifier\(SKItilenKabuk\(dunya: dunya, cubukIcerikte: ekran\.skCubukIcerikte,\s*etkinCip: ekran\.skItilenCipi\)\)", k):
        yasa["C"].append("`skRotaHedefleri` çipi tablodan geçirmiyor")
    cg = govde(r, "private func cipGit(_ cip: SKCip) {")
    if cg is None:
        yasa["V1"].append("`SKRaySatiri.cipGit` bulunamadı")
    elif not re.search(r"if SKRayKoku\.icindeAcilir\(yol\) \{\s*durum\.cipSec\(dunya, cip\.ad\)\s*SKRayKoku\.secildi\(yol, router: router\)\s*router\.popToRoot\(\)", cg[1]):
        yasa["C"].append("çipe basış değişti (içeride açılan çip köke dönüp seçilmeli)")


def kapsul(yasa: dict) -> None:
    t = oku(NAV, yasa)
    if not t:
        return
    g = govde(t, "private var cam: some View {")
    if g is None:
        yasa["V1"].append("`SKAltNavigator.cam` bulunamadı")
        return
    c = g[1]
    if "glassEffect" in t or "#available(iOS 26" in t:
        yasa["K"].append("kapsülde Liquid Glass / iOS 26 dalı var — cam alttaki öğenin rengini alır (KARAR 161 h)")
    if not re.search(r"Capsule\(\)\s*\.fill\(\.ultraThinMaterial\)\s*"
                     r"\.overlay\(Capsule\(\)\.fill\(Color\.rdlCam\)\)\s*"
                     r"\.overlay\(Capsule\(\)\.strokeBorder\(Color\.rdlCizgi, lineWidth: 1\)\)", c):
        yasa["K"].append("cam SK camı değil (`ultraThinMaterial` + `rdlCam` + `rdlCizgi` 1 pt)")
    renkler = set(re.findall(r"Color\.(\w+)", c))
    if renkler - {"rdlCam", "rdlCizgi"}:
        yasa["K"].append(f"camda yeni renk: {sorted(renkler - {'rdlCam', 'rdlCizgi'})}")
    if re.search(r"\bif\b|#if", c):
        yasa["K"].append("camda dal var (her sürümde aynı cam)")
    if ".background { cam }" not in t:
        yasa["K"].append("kapsül camı `.background { cam }` ile çizilmiyor")
    if "static let kucukOran: CGFloat = 0.84" not in t \
            or ".scaleEffect(1 - (1 - Self.kucukOran) * kuculme.kucul, anchor: .center)" not in t:
        yasa["K"].append("küçülme değişti (×0,84, çapa merkez)")


def iz(yasa: dict) -> None:
    # KARAR 164 (c) (X321 Ajan T2, 2026-11-16): dolgu açık yolda amber, kilitli yolda satırın kilit rengi
    # (`rdlSoluk`); ayrıntı yasası `x321_train_basarim_guard` K. Burada iz / kalınlık / açık renk çivili kalır.
    tk, yl = oku(TKOK, yasa), oku(YOLLAR, yasa)
    if tk:
        if not re.search(r"Rectangle\(\)\s*\.fill\(Color\.rdlGirdi\)\s*\.frame\(height: normalizeHeight\(3\)\)\s*"
                         r"\.overlay\(alignment: \.leading\)\s*\{\s*Rectangle\(\)\s*\.fill\(y\.kilitli \? Color\.rdlSoluk : Color\.rdlAmber\)\s*"
                         r"\.scaleEffect\(x: y\.yayindaki > 0", tk):
            yasa["I"].append("SKTrainKoku yol satırının izi girdi zemini değil (ya da 3 pt / amber dolgu değişti)")
    if yl:
        g = govde(yl, "private struct SKYolCubugu: View")
        if g is None:
            yasa["V1"].append("`SKYolCubugu` bulunamadı")
        elif not re.search(r"Capsule\(\)\s*\.fill\(Color\.rdlGirdi\)\s*\.overlay\s*\{\s*Capsule\(\)\s*"
                           r"\.fill\(kilitli \? Color\.rdlSoluk : \.rdlAmber\)\s*\.scaleEffect\(x: oran, y: 1, anchor: \.leading\)\s*\}\s*"
                           r"\.frame\(height: normalize\(3\)\)", g[1]):
            yasa["I"].append("SKYolCubugu izi girdi zemini değil (ya da 3 pt / amber dolgu değişti)")
    # aynı rol: SK altında çizgi rengiyle boyanmış ilerleme izi yok
    sk = UYG / "SK"
    if sk.is_dir():
        for p in sorted(sk.rglob("*.swift")):
            if p.name in DERS_KALIPLARI:
                continue
            t = yorumsuz(p.read_text(encoding="utf-8", errors="replace"))
            for m in re.finditer(r"\.fill\(Color\.rdlCizgi\)", t):
                pencere = t[m.end():m.end() + 400]
                if re.search(r"scaleEffect\(x:|\.size\.width \*|width: max\(0, geo", pencere):
                    satir = t[:m.start()].count("\n") + 1
                    yasa["I"].append(f"{p.relative_to(KOK)}:{satir} ilerleme izi çizgi rengiyle (dolu okunur)")


def endeks(yasa: dict) -> None:
    pr, sh, sy = oku(PROB, yasa), oku(SHEET, yasa), oku(SAYI, yasa)
    if sy and "public static func sayi(_ n: Double, hane: Int, dil: SKParaDili) -> String {" not in sy:
        yasa["V1"].append("`SKSayi.sayi(_:hane:dil:)` sabit hane biçimleyicisi bulunamadı")
    if pr:
        g = govde(pr, "static func endeksMetni(_ deger: Double?) -> String {")
        if g is None:
            yasa["V1"].append("`Probabilities.endeksMetni` bulunamadı")
        else:
            if not re.search(r"guard let deger else \{ return veriYok \}", g[1]):
                yasa["E"].append("veri yokken «—» (X251) dönmüyor")
            if "return " + ENDEKS.format("deger") not in g[1]:
                yasa["E"].append("MTPI / LTPI endeks biçimiyle (2 hane, yerel) yazılmıyor")
        if "formattedPrice(" in pr:
            yasa["E"].append("Probabilities endeksi fiyat biçimleyicisiyle yazıyor (5 / 8 hane)")
    if sh:
        if "Text(verbatim: " + ENDEKS.format("value") + ")" not in sh:
            yasa["E"].append("ApplySignalSheet MTPI / LTPI aynı endeks biçimiyle yazılmıyor")
        if re.search(r'String\(format:\s*"%\.2f",\s*value\)', sh):
            yasa["E"].append("ApplySignalSheet yerelsiz `%.2f` (TR'de nokta)")


def strings_oku(p: Path, yasa: dict) -> dict[str, str]:
    """`.strings` → {anahtar: değer} (kaçışlar çözülür: \\n \\" \\\\)."""
    try:
        t = p.read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"{p.relative_to(KOK)} okunamadı: {e}")
        return {}
    d = {}
    for m in re.finditer(r'^"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)";', t, re.M):
        v = re.sub(r'\\(.)', lambda x: {"n": "\n", "t": "\t"}.get(x.group(1), x.group(1)), m.group(2))
        d[m.group(1)] = v
    return d


def sha12(v: str) -> str:
    return hashlib.sha256(v.encode("utf-8")).hexdigest()[:12]


def onayli_oku() -> dict[str, list[str]]:
    d = {}
    if ONAYLI.is_file():
        for sat in ONAYLI.read_text(encoding="utf-8").splitlines():
            if sat.startswith("#") or not sat.strip():
                continue
            c = sat.split("\t")
            if len(c) == 4:
                d[c[1]] = [c[2], c[3]]
    return d


def onay_baytlari(yasa: dict, harf: str, tablolar: dict) -> None:
    sozluk = {dl: strings_oku(LOC / f"{dl}.lproj" / "Localizable.strings", yasa) for dl in ("en", "tr")}
    if not ONAYLI.is_file():
        yasa["V1"].append("tools/i18n/x289_onayli.txt yok")
    onayli = onayli_oku()
    for dl, tablo in tablolar.items():
        for k, sha in tablo.items():
            v = sozluk[dl].get(k)
            if v is None:
                yasa[harf].append(f"{dl}: `{k}` yok")
            elif sha12(v) != sha:
                yasa[harf].append(f"{dl}: `{k}` Onay 286 baytı değil ({sha12(v)} ≠ {sha})")
            if dl == "tr" and onayli.get(k) != ["onay 286", sha]:
                yasa[harf].append(f"x289_onayli.txt: `{k}` «onay 286 · {sha}» satırı yok / bozuk")


def basarim(yasa: dict) -> None:
    onay_baytlari(yasa, "A", ONAY286_BASARIM)
    t = oku(BASARIM_VM, yasa)
    if not t:
        return
    if 'let masterCount = userVM.userItems.filter { $0.itemCode.hasSuffix("_MASTER") }.count' not in t:
        yasa["V1"].append("başarım koşulu (`masterCount`, `_MASTER` soneki) bulunamadı — söz neye hizalı ölçülemez")
    for no, esik in (("1", "1"), ("3", "3")):
        if not re.search(r'id:\s*"collector-master-%s".*?description:\s*AppLocale\.t\("ach\.collector_master_%s\.desc"\)'
                         r'.*?unlocked:\s*masterCount\s*>=\s*%s\b' % (no, no, esik), t, re.S):
            yasa["A"].append(f"collector-master-{no}: koşul `masterCount >= {esik}` / söz anahtarı değişti (söz koşula hizalıydı)")


def barbell(yasa: dict) -> None:
    onay_baytlari(yasa, "B", ONAY286)
    for p, imza in ((MAINTAB, "private func handleBarbellToggled("), (KOKKAT, "private func barbellGeldi(")):
        t = oku(p, yasa)
        if not t:
            continue
        g = govde(t, imza)
        if g is None:
            yasa["V1"].append(f"{p.name}: `{imza}` bulunamadı")
            continue
        if "BarbellBildirimi.cozumle(" not in g[1]:
            yasa["B"].append(f"{p.name}: Barbell bildirimi tek çözümleyiciden (`BarbellBildirimi.cozumle`) okunmuyor")
    cs = oku(CUZDAN_SERVIS, yasa)
    if cs:
        c = govde(cs, "static func cozumle(")
        if c is None:
            yasa["V1"].append("WalletService.swift: `BarbellBildirimi.cozumle` bulunamadı")
        elif ('AppLocale.t("signal.barbell.toast.on")' not in c[1] or 'AppLocale.t("signal.barbell.toast.off")' not in c[1]):
            yasa["B"].append("WalletService.swift: Barbell bildirimi anahtardan okunmuyor")
    for p in sorted(UYG.rglob("*.swift")) if UYG.is_dir() else []:
        t = yorumsuz(p.read_text(encoding="utf-8", errors="replace"))
        if "Barbell Activated" in t or "All Positions Closed" in t:
            yasa["B"].append(f"{p.relative_to(KOK)}: İngilizce Barbell bildirimi sabit dize olarak kaldı")


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in YASALAR}
    zil(yasa)
    cip(yasa)
    kapsul(yasa)
    iz(yasa)
    endeks(yasa)
    barbell(yasa)
    basarim(yasa)

    print("X289 KABUK KÜÇÜK ONARIMLARI")
    for k in YASALAR:
        print(f"  {'✅' if not yasa[k] else ('⚪' if k == 'V1' else '🔴')} {k}")
        for b in yasa[k]:
            print(f"      · {b}")
    if yasa["V1"]:
        print("⚪ ÖLÇÜLEMEDİ — yeşil sayılmaz")
        return 2
    if any(yasa[k] for k in YASALAR):
        print("🔴 KIRMIZI")
        return 1
    print("✅ yeşil · zil rozeti M0 glif kutusunda (çubuğun içinde) · çipten itilen ekran çipini taşır, çekmeceden itilen çipsiz · kapsül camı her sürümde SK camı · Train ilerleme izi girdi zemini · MTPI / LTPI 2 haneli endeks · Barbell bildirimi uygulama dilinde · Master başarım sözü koşula hizalı")
    return 0


if __name__ == "__main__":
    sys.exit(main())
