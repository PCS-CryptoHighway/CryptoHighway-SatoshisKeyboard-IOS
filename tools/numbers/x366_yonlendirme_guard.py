#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — X366 + X367 (Ajan R, TF 2017 son doğrulama 5cedb065 · RAPOR-AKIS-1 satır 63 · 66), 2026-11-17

X366 · Piyasa › avatar (profil) → kenardan geri = Fun › TERMINAL kökü (2 / 2; eski aday 79c36e7e'de de VAR).
  Kök: yığın derinliği ≥ 2 iken KENARDAN başlayan kaydırmayı iki tanıyıcı birden tanıyordu: sistemin kenar jesti
  (`Extensions&Enums/SwipeBackExtension.swift`: `interactivePopGestureRecognizer`ın delegesi gezinme denetleyicisi,
  `shouldRecognizeSimultaneouslyWith` her tanıyıcıya `true`) ve `Components/Common/FullSwipeBack.swift`in tam ekran
  jesti (aynı hedef, aynı `handleNavigationTransition:`). İki etkileşimli pop = iki ekran çıkar: profil + Piyasa.
  Derinlik 1'de görünmüyordu (kökten öte pop yok) — Classic'in dört yığını da aynı jesti takar (`MainTabView`).
  Onarım: tam ekran jesti kenar jestinin BAŞARISIZ olmasını bekler (`pan.require(toFail: original)`): kenardan
  başlayanı yalnız sistem, ortadan başlayanı yalnız tam ekran jesti sürer.

X367 · Pro › LİDERLİK TABLOLARI (dünya İÇİNDE açık çip): dönem Haftalık'a alınır, çekmece › LİDERLİK TABLOLARI
  yeniden → Haftalık'ta KALIYOR. X348'in «ekran üstteyken aynı çağrı sayfayı girişine çevirir» kuralı yalnız
  `push…` yolundaydı (`pushLeaderBoard` / `pushPurchase` → `yerindeIste`); çekmecenin dünya satırı çipi
  `SKKabukDurumu.raydaAc` ile dünya içinde açar ve `push…`a hiç uğramaz: aynı dünyada aynı çip = hiçbir şey.
  Onarım: aynı dünyada açık çip aynı çağrıyla (çekmece satırı · rayın kendi çipi) yeniden istenince yönlendiricinin
  `ayniCipCagrisi(ekran)`i Mağaza ile AYNI yerinde isteği yazar — yalnız yerinde yanıt veren ekran için (Liderlik ·
  Mağaza); öteki çiplerin sayfası (LASER koşusu, düello odası) DENETIM-TUR6 § A-1 gereği dokunulmaz.

  K  KENAR — `FullSwipeBack.installIfNeeded`: `pan.require(toFail: original)` jest eklenmeden önce; `original` =
     `nav.interactivePopGestureRecognizer`. `handleNavigationTransition:` depoda tek jestte. `SwipeBackExtension`
     eşzamanlıya `true` diyorsa (bugün öyle) bekleme şart; yoksa 🔴.
  Y  YERİNDE ÇİP — `raydaAc`ın `ac` kapanışında «aynı dünya + aynı çip» satırı `router.ayniCipCagrisi(ekran)`
     (`!baskaSekme` · `acikCip == cip.ad` · `SKRayKoku.ekran(yol)`); `SKRaySatiri.cipGit` açık çipe basışta aynı
     çağrı (seçimden ÖNCE okur, yığın boşaldıktan sonra yazar; x289 C sırası aynen); `ayniCipCagrisi` = `guard Self.yerindeYanitlar(ekran)` + `yerindeIste(ekran)`;
     `yerindeYanitlar` tam olarak `.purchase` + `.leaderBoard`; isteği tüketen her görünüm bu kümede (bilinmeyen
     tüketici 🔴); `SKRayKoku.ekran` tablonun kendisini döndürür; Pro rayının LEADERBOARDS çipi tabloda.
  V  VAKUM — kaynaklar okunur; okunamayan = 🔴.

Koşum: python3 tools/numbers/x366_yonlendirme_guard.py · Mutasyon: `x366_yonlendirme_mutasyon.py` (SK_X366_KOK=<kopya>).
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X366_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
DOSYALAR = {
    "tam": UYG / "Components" / "Common" / "FullSwipeBack.swift",
    "kenar": UYG / "Extensions&Enums" / "SwipeBackExtension.swift",
    "router": UYG / "Routing" / "MainFlowRouter.swift",
    "durum": UYG / "SK" / "Kabuk" / "SKKabukDurumu.swift",
    "ray": UYG / "SK" / "Kabuk" / "SKRaySatiri.swift",
    "raykoku": UYG / "SK" / "Ekranlar" / "SKRayKoku.swift",
    "dunya": UYG / "SK" / "Kabuk" / "SKDunya.swift",
    "lider": UYG / "View" / "Main" / "LeaderBoard" / "LeaderBoard.swift",
    "magaza": UYG / "View" / "Main" / "Purchase" / "PurchaseScreen.swift",
}
# Yerinde isteği tüketen görünüm dosyası → tükettiği `Screen` vakası.
TUKETICILER = {"PurchaseScreen.swift": "purchase", "LeaderBoard.swift": "leaderBoard"}


def govde(metin: str, imza: str) -> str:
    i = metin.find(imza)
    if i < 0:
        return ""
    j = metin.find("{", i + len(imza) - 1 if imza.endswith("{") else i)
    d = 0
    for k in range(j, len(metin)):
        if metin[k] == "{":
            d += 1
        elif metin[k] == "}":
            d -= 1
            if d == 0:
                return metin[j + 1:k]
    return ""


def kodsuz(s: str) -> str:
    return "\n".join(l.split("//")[0] for l in s.splitlines())


def satirlar(g: str) -> list[str]:
    return [l.strip() for l in kodsuz(g).splitlines() if l.strip()]


def ust(g: str) -> list[str]:
    """Gövdenin ÜST düzey deyimleri: başı süslü derinlik 0'da olan satırlar (tur 18 madde 5: satır bir koşulun / kapanışın
    içine gömülünce listede kalıyor ama ölüyordu). Dize içindeki parantez sayılmaz."""
    sonuc, d = [], 0
    for l in kodsuz(g).splitlines():
        if l.strip() and d == 0:
            sonuc.append(l.strip())
        temiz = re.sub(r'"(?:\\.|[^"\\])*"', '""', l)
        d += temiz.count("{") - temiz.count("}")
    return sonuc


def govde_den(metin: str, desen: str) -> str:
    """`desen` (regex) eşleşmesinin başladığı yerdeki ilk süslü bloğun gövdesi."""
    m = re.search(desen, metin)
    if not m:
        return ""
    b = govde(metin[m.start():], metin[m.start():m.end()])
    ilk, _, kalan = b.partition("\n")
    return kalan if ilk.strip().endswith(" in") else b   # kapanış başlığı (`_, istek in`) deyim değil


def main() -> int:
    yasa: dict[str, list[str]] = {"K": [], "Y": [], "B": [], "V": []}
    m: dict[str, str] = {}
    for ad, yol in DOSYALAR.items():
        try:
            m[ad] = yol.read_text(encoding="utf-8")
        except OSError as e:
            m[ad] = ""
            yasa["V"].append(f"{yol.name} okunamadı: {e}")

    # ── K · kenar jesti tek tanıyıcı ─────────────────────────────────────────────────────────────────────
    kur_govde = kodsuz(govde(m["tam"], "private func installIfNeeded()"))
    kur = ust(kur_govde)
    if not kur:
        yasa["V"].append("`FullSwipeBack.installIfNeeded` bulunamadı")
    else:
        if "let original = nav.interactivePopGestureRecognizer," not in kur:
            yasa["K"].append("`original` artık sistemin kenar jesti (`nav.interactivePopGestureRecognizer`) değil")
        try:
            i_bek = kur.index("pan.require(toFail: original)")
            i_ekle = kur.index("nav.view.addGestureRecognizer(pan)")
            if i_bek > i_ekle:
                yasa["K"].append("tam ekran jesti kenar jestini jest EKLENDİKTEN sonra bekliyor (ilk dokunuşta yarış)")
            # tur 18 delta madde 4 (d): doğru satırlar yerinde ama ÖNCESİNDEKİ bir satır onları boşa çıkarabilir —
            # `require`dan önce (her derinlikte) jest eklenmez ve kurulumdan çıkılmaz; tek serbest çıkış guard'ın
            # `else { return }` dalı (gezgin yok · jest zaten kurulu · özel anahtar yok).
            once = kur_govde[:kur_govde.find("pan.require(toFail: original)")]
            if "addGestureRecognizer" in once:
                yasa["K"].append("`installIfNeeded`: `pan.require(toFail: original)`dan ÖNCE `addGestureRecognizer` — jest "
                                 "bekleme kurulmadan eklenir, kenardan geri iki pop (X366, tur 18 delta d)")
            if re.search(r"\breturn\b", re.sub(r"else\s*\{\s*return\s*\}", "", once)):
                yasa["K"].append("`installIfNeeded`: `require`dan önce guard dışı `return` — bekleme satırı atlanabilir "
                                 "(tur 18 delta d)")
        except ValueError:
            yasa["K"].append("tam ekran jesti kenar jestinin başarısız olmasını KOŞULSUZ beklemiyor (`pan.require(toFail: original)` "
                             "`installIfNeeded`in üst düzeyinde yok ya da bir koşula gömülü) — kenardan geri iki etkileşimli pop "
                             "sürer: derinlik ≥ 2'de iki ekran çıkar (X366)")
    tum = []
    for p in UYG.rglob("*.swift"):
        try:
            t = kodsuz(p.read_text(encoding="utf-8"))
        except OSError:
            continue
        if '"handleNavigationTransition:"' in t:
            tum.append(p.name)
    if tum != ["FullSwipeBack.swift"]:
        yasa["K"].append(f"`handleNavigationTransition:` tek jestte değil ({tum}) — ikinci sürücü yine çift pop yapar")
    es = govde(m["kenar"], "shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool")
    if m["kenar"] and not es:
        yasa["V"].append("`SwipeBackExtension` eşzamanlılık delegesi bulunamadı")
    elif satirlar(es) not in (["true"], ["return true"], ["false"], ["return false"]):
        yasa["K"].append(f"`SwipeBackExtension` eşzamanlılık kararı okunamadı ({satirlar(es)[:3]}) — K yasası yeniden ölçülmeli")

    # ── Y · dünya içi açık çipin aynı çağrısı ────────────────────────────────────────────────────────────
    r = m["router"]
    acc = ust(govde(r, "func ayniCipCagrisi(_ ekran: Screen)"))
    if acc != ["guard Self.yerindeYanitlar(ekran) else { return }", "yerindeIste(ekran)"]:
        yasa["Y"].append(f"`ayniCipCagrisi` yerinde isteği yalnız yanıt veren ekrana yazmıyor ({acc})")
    yy = kodsuz(govde(r, "static func yerindeYanitlar(_ ekran: Screen) -> Bool"))
    dogru = re.findall(r"case\s+([^:]+):\s*return true", yy)
    vakalar = sorted(re.findall(r"\.(\w+)", dogru[0])) if len(dogru) == 1 else []
    if vakalar != ["leaderBoard", "purchase"] or not re.search(r"default:\s*return false", yy):
        yasa["Y"].append(f"`yerindeYanitlar` tam olarak Mağaza + Liderlik değil ({vakalar or dogru})")
    bulunan = {}
    for p in (UYG / "View").rglob("*.swift"):
        try:
            t = p.read_text(encoding="utf-8")
        except OSError:
            continue
        if ".onChange(of: router.yerindeIstek)" in kodsuz(t):
            bulunan[p.name] = TUKETICILER.get(p.name)
    for ad_, vaka in bulunan.items():
        if vaka is None:
            yasa["Y"].append(f"`{ad_}` yerinde isteği tüketiyor ama `yerindeYanitlar`da değil (çipten gelen istek ona hiç ulaşmaz)")
        elif vaka not in vakalar:
            yasa["Y"].append(f"`{ad_}` (`.{vaka}`) yerinde yanıt veriyor ama `yerindeYanitlar` onu dışarıda bırakıyor")
    if set(bulunan) != set(TUKETICILER):
        yasa["Y"].append(f"yerinde isteği tüketen görünümler beklenen iki değil ({sorted(bulunan)})")

    ray = govde(m["durum"], "func raydaAc(_ yol: SKYol, dunya: SKDunya, pil: String?, router: MainFlowRouter)")
    rus = ust(ray)
    if "let acikCip = rayCipi[dunya]" not in rus or "let baskaSekme = router.activeTab != dunya.yigin" not in rus:
        yasa["Y"].append("`raydaAc` açık çipi / sekmeyi üst düzeyde, olduğu gibi okumuyor (`let acikCip = rayCipi[dunya]` · "
                         "`let baskaSekme = router.activeTab != dunya.yigin`) — «aynı çip» koşulu hiç tutmaz")
    ac = govde(ray, "let ac: () -> Void = { [weak self] in")
    if not ac:
        yasa["V"].append("`raydaAc` `ac` kapanışı bulunamadı")
    else:
        satir = "if !baskaSekme, acikCip == cip.ad, let ekran = SKRayKoku.ekran(yol) { router.ayniCipCagrisi(ekran) }"
        acs = ust(govde(ac, "if let cip {"))
        if satir not in acs:
            yasa["Y"].append("çekmece satırı aynı dünyada açık çipi yeniden isteyince yerinde istek yazmıyor "
                             "(`raydaAc` · `ac`: «!baskaSekme, acikCip == cip.ad» → `router.ayniCipCagrisi`) — X367")
        elif acs.index(satir) < acs.index("self?.cipSec(dunya, cip.ad)"):
            yasa["Y"].append("yerinde istek çip seçiminden önce yazılıyor (istek açılan sayfaya değil öncekine gider)")
        # tur 18 delta madde 4 (e): `ac` kapanışında `acikCip` / `baskaSekme` yeniden bağlanırsa (gölgeleme) satır
        # yerinde durur ama üst düzeyin okuduğu değeri görmez — çekmece yolu ölür.
        for l in satirlar(ac):
            if re.search(r"\b(?:let|var)\b[^=]*\b(?:acikCip|baskaSekme)\b", l) or re.search(r"\b(?:acikCip|baskaSekme)\b[^{}=]*\bin\b", l):
                yasa["Y"].append(f"`raydaAc` · `ac` kapanışında `acikCip` / `baskaSekme` yeniden bağlanıyor (gölgeleme): «{l[:80]}» "
                                 "— «aynı çip» koşulu üst düzeyin okumasını görmez (tur 18 delta e)")
        if "router.ayniCipCagrisi" in kodsuz(ray).replace(satir, ""):
            yasa["Y"].append("`raydaAc` yerinde isteği ikinci bir yerden de yazıyor")
    cg = govde(m["ray"], "private func cipGit(_ cip: SKCip)")
    cgs = ust(cg)
    ic = ust(govde(cg, "if SKRayKoku.icindeAcilir(yol) {"))
    rsat = "if acikti, let ekran = SKRayKoku.ekran(yol) { router.ayniCipCagrisi(ekran) }"
    if not cgs or cgs[0] != "let acikti = durum.rayCipi[dunya] == cip.ad":
        yasa["Y"].append("`cipGit` açık çipi seçimden ÖNCE okumuyor (ilk deyim `let acikti = durum.rayCipi[dunya] == cip.ad`) — "
                         "her basış «aynı çağrı» sayılır")
    if rsat not in ic:
        yasa["Y"].append("rayın açık çipine yeniden basış yerinde istek yazmıyor (`SKRaySatiri.cipGit`) — çekmeceyle iki davranış")
    elif "router.popToRoot()" not in ic or ic.index(rsat) < ic.index("router.popToRoot()"):
        yasa["Y"].append("`cipGit` yerinde isteği yığın boşalmadan yazıyor (istek çip sayfasına değil üstteki ekrana gider)")
    if satirlar(govde(m["raykoku"], "static func ekran(_ yol: SKYol) -> MainFlowRouter.Screen?")) != ["ekranlar[yol]"] \
            and "static func ekran(_ yol: SKYol) -> MainFlowRouter.Screen? { ekranlar[yol] }" not in m["raykoku"]:
        yasa["Y"].append("`SKRayKoku.ekran` çip tablosunu (`ekranlar`) döndürmüyor")
    if ".leaderboards:   .leaderBoard(context: .cryptoMarket)," not in m["raykoku"]:
        yasa["Y"].append("Liderlik çipi dünya içi CH ekran tablosunda değil (`.leaderboards` → `.leaderBoard(context: .cryptoMarket)`)")
    if '.init(ad: "LEADERBOARDS",    hedef: .yol(.leaderboards)),' not in m["dunya"]:
        yasa["Y"].append("Pro rayında LEADERBOARDS çipi yok")

    # ── B · görünmezken gelen istek bekletilir, görünürken uygulanır (tur 18 madde 4) ─────────────────────
    for ad_, kaynak, vaka, son in (
            ("LeaderBoard", m["lider"], "istek.ekran == .leaderBoard(context: context)", ["basaDon()"]),
            ("PurchaseScreen", m["magaza"], "case let .purchase(sekme) = istek.ekran",
             ["guard selectedTab != sekme else { return }", "sekmeyiSec(sekme)"])):
        if not kaynak:
            continue
        if "@State private var bekleyenSira: Int?" not in kaynak:
            yasa["B"].append(f"`{ad_}` görünmezken gelen isteğin sırasını tutmuyor (`@State private var bekleyenSira: Int?`)")
        oc = ust(govde_den(kaynak, r"\.onChange\(of: router\.yerindeIstek\) \{ _, istek in"))
        if oc != [f"guard let istek, {vaka} else {{ bekleyenSira = nil; return }}",
                  "guard ekranda else { bekleyenSira = istek.sira; return }", "router.yerindeIstek = nil"] + son:
            yasa["B"].append(f"`{ad_}` isteği görünmezken bekletmiyor ya da başkasının tüketimiyle bekleyeni düşürmüyor ({oc[:2]})")
        bu = ust(govde(kaynak, "private func bekleyeniUygula()"))
        if bu != ["guard let sira = bekleyenSira else { return }", "bekleyenSira = nil",
                  f"guard let istek = router.yerindeIstek, istek.sira == sira, {vaka} else {{ return }}",
                  "router.yerindeIstek = nil"] + son:
            yasa["B"].append(f"`{ad_}.bekleyeniUygula` bekleyen isteği yalnız sırası tutarken uygulayıp sıfırlamıyor ({bu[:3]})")
        ap = ust(govde_den(kaynak, r"\.onAppear \{\s*gorunurluk \+= 1"))
        if not ap or ap[0] != "gorunurluk += 1" or "bekleyeniUygula()" not in ap:
            yasa["B"].append(f"`{ad_}` göründüğünde bekleyen isteği uygulamıyor (`onAppear` üst düzeyinde `bekleyeniUygula()`) — "
                             "Pro › Liderlik › Haftalık › avatar › çekmece › Liderlik Haftalık'ta kalır")
        elif ad_ == "LeaderBoard" and ap.index("bekleyeniUygula()") < ap.index("setupInitialState()"):
            yasa["B"].append("`LeaderBoard` bekleyeni girişten (`setupInitialState`) önce uyguluyor")

    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        for k, v in kirmizi.items():
            for s in v:
                print(f"🔴 {k} · {s}")
        print(f"🔴 x366_yonlendirme: {sum(len(v) for v in kirmizi.values())} ihlal")
        return 1
    print(f"✅ x366_yonlendirme: K kenardan geri tek pop (tam ekran jesti kenar jestini bekler; sürücü 1) · "
          f"Y açık çipin aynı çağrısı yerinde ({len(bulunan)} tüketici: {', '.join(sorted(bulunan))}) · "
          f"B görünmezken gelen istek göründüğünde uygulanır · V kaynaklar okundu")
    return 0


if __name__ == "__main__":
    sys.exit(main())
