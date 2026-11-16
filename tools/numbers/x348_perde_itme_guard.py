#!/usr/bin/env python3
"""X348 PERDE SÜRESİ İTMEYE BAĞLI + ÇİFT İTME — TF 2017 öncesi (2026-11-16) · mutasyon: x348_perde_itme_mutasyon.py

X345 hazır sinyalini hedef tablosuna koydu: itilen her hedef göründüğü turda perde süresini düşürür. Kalan kusur
(denetim tur 7 madde 4; ölçüm `TF-2017-kanit/x348-kare/OLCUM.md`): süre kurulup görünecek hedef DOĞMAYINCA 120 ms
sonra perde kurulmuş ekranın üstünde açılıp 450 ms duruyordu — itmeyen dal (`pushActivity` Classic sekme geçişi ·
`navigateToTerminal` SK `.signal` + `.newTerminal` zaten üstteyken), yerinde yeniden itme (çekmece satırı: yığın
boşalır + aynı hedef aynı turda itilir). Ayrıca perde 120–570 ms dokunuş yutuyordu; kalkınca `push…` işlevlerinin
çoğunda çift itme koruması yoktu. Kök tek dosyada kapandı (`Routing/MainFlowRouter.swift`), dal dal değil.

ROL: «perde süresi itmesiz kurulu kalmaz · üstteki ekranın aynısı üstüne itilmez».

  G  GÖZCÜ — yönlendiricinin `…Path: [Screen]` yığınlarının HER biri `@Published` + `didSet` ile
     `yiginYazildi(.<sekme>, eski: oldValue)` çağırır (sekme adı yığınla eşleşir); gözcüsüz yığın 🔴 (o yığına
     yazım tur sonu yasasının dışında kalır).
  T  TUR SONU YASASI — `triggerNavLoading` süreyi kurduğu turda `buTurKurulanSure = mySession` + `turSonunuKur()`
     yazar (120 ms'lik bloktan ÖNCE); `turSonunuKur` ana kuyruğa TEK blok (`DispatchQueue.main.async`, gecikmesiz);
     `turSonu` bu turda itme yoksa o turda kurulan süreyi düşürür (`guard !itildi, let kurulan,
     curtainArmedSession == kurulan else { return }` → `curtainArmedSession = nil`), görüntüyü ve işareti sıfırlar,
     `isLoadingDestination`a DOKUNMAZ (bilerek açılan `extendLoading` perdesi kalır); `itmeMi` = uç var VE tur
     başında aynı derinlikte aynı ekran yok.
  K  KURULUŞ TEK — `curtainArmedSession = mySession` yalnız `triggerNavLoading`de; `showCurtainNow(` yalnız o
     120 ms'lik blokta ve `extendLoading`de (tur sonu yasasını atlayan ikinci kuruluş yok).
  C  ÇİFT İTME YASASI — `activePath` yazıcısının İLK deyimi
     `if Self.ustuneAyniEkran(eski: activePath, yeni: newValue) { return }`; `ustuneAyniEkran` = uç aynı + boy bir
     fazla + gerisi eşit. Yönlendiricide yığına ekleyen her satır ya `activePath.append(` (kapıdan geçer) ya da
     kendi korumasını aynı satırda taşır (`if xPath.last != .e { xPath.append(.e) }`); yönlendirici DIŞINDA yığına
     ekleyen yazım yok (`…Path.append(` / `.insert(` / `+=` / `= [.…]`).
  L  CLASH LOBİSİ — kuyruk durumu okunmadan «GİR» basılmaz: `vm.kuyrugaGir()` çağıran tuş
     `.disabled(vm.yukleniyor || kuyrukBilinmiyor)` taşır; `kuyrukBilinmiyor` = `vm.queue == nil && vm.hata == nil`
     (cevap da hata da yok; herhangi bir lobi hatası tuşu açar: çıkmaz yok).
  V1 ÖLÇÜLEBİLİRLİK — dosyalar okunur, çıpalar bulunur; değilse 🔴.

Kök: `SK_X348_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X348_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
ROUTER = UYG / "Routing" / "MainFlowRouter.swift"
LOBI = UYG / "View" / "Main" / "Clash" / "ClashLobbyView.swift"

# Yığın → sekme (yönlendiricinin `activePath` eşlemesiyle aynı).
YIGINLAR = {"activityPath": "activity", "lfaPath": "lfa", "mainPath": "main", "proPath": "pro", "streakPath": "streak"}
KAPI = "if Self.ustuneAyniEkran(eski: activePath, yeni: newValue) { return }"


def kodsuz(s: str) -> str:
    return "\n".join(l.split("//")[0] if "//" in l and '"' not in l.split("//")[0] else l for l in s.split("\n")
                     if not l.strip().startswith("//"))


def blok(t: str, i: int) -> tuple[int, int]:
    j = t.find("{", i)
    if j < 0:
        return -1, -1
    d = 0
    for k in range(j, len(t)):
        if t[k] == "{":
            d += 1
        elif t[k] == "}":
            d -= 1
            if d == 0:
                return j, k
    return -1, -1


def govde(t: str, bas: str) -> str:
    i = t.find(bas)
    if i < 0:
        return ""
    j, k = blok(t, i)
    return t[j + 1:k] if j >= 0 else ""


def satirlar(g: str) -> list[str]:
    return [s.strip() for s in g.split("\n") if s.strip()]


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in ("G", "T", "K", "C", "L", "V1")}
    try:
        r = kodsuz(ROUTER.read_text(encoding="utf-8"))
        lobi = kodsuz(LOBI.read_text(encoding="utf-8"))
    except OSError as e:
        print(f"🔴 x348_perde_itme:\n   V1  dosya okunamadı: {e}")
        return 1

    # ── G · gözcü ────────────────────────────────────────────────────────────────────────────────────────
    bulunan = re.findall(r"^\s*(@Published\s+)?(?:private\s+|private\(set\)\s+)?var\s+(\w+Path)\s*:\s*\[Screen\]\s*(=\s*\[\])?", r, re.M)
    adlar = {ad for _, ad, ilk in bulunan if ilk}
    if adlar != set(YIGINLAR):
        yasa["V1" if not adlar else "G"].append(
            f"yığın kümesi değişti: {sorted(adlar)} (beklenen {sorted(YIGINLAR)}) — yeni yığın `YIGINLAR`a gözcüsüyle girer")
    for ad, sekme in YIGINLAR.items():
        m = re.search(r"@Published var " + ad + r": \[Screen\] = \[\]", r)
        if not m:
            yasa["G"].append(f"`{ad}` `@Published var {ad}: [Screen] = []` olarak bulunamadı")
            continue
        j, k = blok(r, m.end())
        ara = r[m.end():j] if j >= 0 else "x"
        g = r[j + 1:k] if j >= 0 and not ara.strip() else ""
        if f"yiginYazildi(.{sekme}, eski: oldValue)" not in g or "didSet" not in g:
            yasa["G"].append(f"`{ad}` gözcüsüz: `didSet {{ yiginYazildi(.{sekme}, eski: oldValue) }}` yok "
                             "(o yığına yazım tur sonu yasasının dışında kalır)")
    yy = satirlar(govde(r, "private func yiginYazildi(_ sekme: BottomTab, eski: [Screen])"))
    if yy != ["if turBasiYiginlari[sekme] == nil { turBasiYiginlari[sekme] = eski }", "turSonunuKur()"]:
        yasa["G"].append("`yiginYazildi` gövdesi değişti (tur başı görüntüsü İLK yazımda alınır + tur sonu kurulur)")

    # ── T · tur sonu yasası ──────────────────────────────────────────────────────────────────────────────
    tn = govde(r, "func triggerNavLoading(")
    if not tn:
        yasa["V1"].append("`triggerNavLoading` bulunamadı")
    else:
        i_kur, i_isaret, i_tur = (tn.find(x) for x in
                                  ("curtainArmedSession = mySession", "buTurKurulanSure = mySession", "turSonunuKur()"))
        i_blok = tn.find("DispatchQueue.main.asyncAfter(")
        if min(i_kur, i_isaret, i_tur, i_blok) < 0 or not (i_kur < i_isaret < i_blok and i_kur < i_tur < i_blok):
            yasa["T"].append("`triggerNavLoading` süreyi kurduğu turda `buTurKurulanSure = mySession` + `turSonunuKur()` "
                             "yazmıyor (120 ms'lik bloktan önce) — itmesiz kurulan süre düşmez, perde 450 ms açılır")
    tk = satirlar(govde(r, "private func turSonunuKur()"))
    if tk != ["guard !turSonuKurulu else { return }", "turSonuKurulu = true",
              "DispatchQueue.main.async { [weak self] in self?.turSonu() }"]:
        yasa["T"].append("`turSonunuKur` gövdesi değişti (ana kuyruğa TEK, gecikmesiz blok: 120 ms'lik perde bloğundan önce koşar)")
    ts = satirlar(govde(r, "private func turSonu()"))
    beklenen_ts = [
        "turSonuKurulu = false",
        "let itildi = turBasiYiginlari.contains { Self.itmeMi(eski: $0.value, yeni: activePathFor($0.key)) }",
        "turBasiYiginlari.removeAll()",
        "let kurulan = buTurKurulanSure",
        "buTurKurulanSure = nil",
        "guard !itildi, let kurulan, curtainArmedSession == kurulan else { return }",
        "curtainArmedSession = nil",
    ]
    if ts != beklenen_ts:
        yasa["T"].append("`turSonu` gövdesi değişti: itme yoksa o turda kurulan süre düşer, görüntü + işaret sıfırlanır, "
                         "`isLoadingDestination`a dokunulmaz")
    im = satirlar(govde(r, "static func itmeMi(eski: [Screen], yeni: [Screen]) -> Bool"))
    if im != ["guard let uc = yeni.last else { return false }",
              "return !(yeni.count <= eski.count && eski[yeni.count - 1] == uc)"]:
        yasa["T"].append("`itmeMi` gövdesi değişti (itme = uç var VE tur başında aynı derinlikte aynı ekran yok)")

    # ── K · kuruluş tek ──────────────────────────────────────────────────────────────────────────────────
    if len(re.findall(r"curtainArmedSession\s*=\s*(?!nil\b)[^=\s]", r)) != 1 or "curtainArmedSession = mySession" not in tn:
        yasa["K"].append("perde süresi `triggerNavLoading` dışında da kuruluyor (`curtainArmedSession = <oturum>` tek yerde olmalı)")
    ac = len(re.findall(r"(?<!func )\bshowCurtainNow\(", r))
    if ac != 2 or "showCurtainNow(" not in tn or "showCurtainNow(" not in govde(r, "func extendLoading("):
        yasa["K"].append(f"`showCurtainNow(` {ac} yerde çağrılıyor (yalnız `triggerNavLoading`in 120 ms'lik bloğu + `extendLoading`)")
    if len(re.findall(r"isLoadingDestination\s*=\s*true", r)) != 1:
        yasa["K"].append("`isLoadingDestination = true` birden çok yerde / hiç yok (perdeyi yalnız `showCurtainNow` açar)")

    # ── C · çift itme yasası ─────────────────────────────────────────────────────────────────────────────
    ap = govde(r, "private var activePath: [Screen]")
    si = ap.find("set {")
    sj, sk = blok(ap, si) if si >= 0 else (-1, -1)
    if sj < 0:
        yasa["V1"].append("`activePath` yazıcısı (`set { … }`) bulunamadı")
    else:
        ss = satirlar(ap[sj + 1:sk])
        if not ss or ss[0] != KAPI:
            yasa["C"].append(f"`activePath` yazıcısının ilk deyimi çift itme kapısı değil (`{KAPI}`)")
        for ad in YIGINLAR:
            if f"{ad} = newValue" not in ap[sj + 1:sk]:
                yasa["C"].append(f"`activePath` yazıcısı `{ad}`e yazmıyor (eşleme bozuk)")
    ua = satirlar(govde(r, "static func ustuneAyniEkran(eski: [Screen], yeni: [Screen]) -> Bool"))
    if ua != ["guard let uc = eski.last, yeni.count == eski.count + 1, yeni.last == uc else { return false }",
              "return yeni.dropLast().elementsEqual(eski)"]:
        yasa["C"].append("`ustuneAyniEkran` gövdesi değişti (çift itme = uç aynı + boy bir fazla + gerisi eşit)")
    ekleyen = 0
    for satir in r.split("\n"):
        for m in re.finditer(r"\b(\w+Path)\.(append|insert)\(", satir):
            ekleyen += 1
            ad = m.group(1)
            if ad == "activePath":
                continue
            if not re.search(r"\bif\s+" + ad + r"\.last\s*!=\s*(\.\w+)\s*\{\s*" + ad + r"\.append\(\1\)\s*\}", satir):
                yasa["C"].append(f"yönlendirici `{ad}`e kapıyı atlayarak ekliyor, kendi koruması da yok: `{satir.strip()[:90]}`")
        if re.search(r"\b\w+Path\s*\+=", satir):
            yasa["C"].append(f"yönlendirici yığına `+=` ile ekliyor (kapıyı atlar): `{satir.strip()[:90]}`")
    if ekleyen < 80:
        yasa["V1"].append(f"yönlendiricide yığına ekleyen {ekleyen} satır bulundu (11-16: 96) — ayrıştırma bozuk")
    dis_ekleyen = re.compile(r"\b(?:main|streak|lfa|activity|pro|active)Path\s*(?:\.append\(|\.insert\(|\+=|=\s*\[\s*\.)")
    taranan = 0
    for p in sorted(UYG.rglob("*.swift")):
        rel = p.relative_to(UYG).as_posix()
        if rel == "Routing/MainFlowRouter.swift":
            continue
        try:
            s = kodsuz(p.read_text(encoding="utf-8"))
        except OSError:
            continue
        taranan += 1
        if dis_ekleyen.search(s):
            yasa["C"].append(f"{rel}: yığına yönlendiricinin dışından ekliyor (çift itme kapısını atlar) — `push…` işlevinden geç")
    if taranan < 500:
        yasa["V1"].append(f"uygulama taraması {taranan} dosya okudu — kök yanlış")

    # ── L · Clash lobisi ─────────────────────────────────────────────────────────────────────────────────
    giris = [m.start() for m in re.finditer(r"vm\.kuyrugaGir\(\)", lobi)]
    if len(giris) != 1:
        yasa["V1" if not giris else "L"].append(f"lobide `vm.kuyrugaGir()` {len(giris)} yerde (11-16: 1 tuş)")
    else:
        sonra = lobi[giris[0]:giris[0] + 400]
        m = re.search(r"^vm\.kuyrugaGir\(\)\s*\}\s*\n\s*\)\s*\n\s*(\.\w+\([^\n]*\))", sonra)
        if not m or m.group(1) != ".disabled(vm.yukleniyor || kuyrukBilinmiyor)":
            yasa["L"].append("kuyruğa giriş tuşu `.disabled(vm.yukleniyor || kuyrukBilinmiyor)` taşımıyor "
                             "(kuyruk durumu okunmadan basılabilir: sıradaki oyuncu ikinci kez girer)")
    kb = re.search(r"private var kuyrukBilinmiyor: Bool \{([^}]*)\}", lobi)
    if not kb or kb.group(1).strip() != "vm.queue == nil && vm.hata == nil":
        yasa["L"].append("`kuyrukBilinmiyor` `vm.queue == nil && vm.hata == nil` değil (cevap da hata da yokken kapalı; "
                         "hata tuşu açar: çıkmaz yok)")

    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        print("🔴 x348_perde_itme:")
        for k, v in kirmizi.items():
            for s in v:
                print(f"   {k}  {s}")
        return 1
    print(f"✅ x348_perde_itme: G {len(YIGINLAR)} yığın gözcülü · T süre itmesiz turda düşer · K kuruluş tek · "
          f"C çift itme kapısı `activePath`te, {ekleyen} ekleme kapıdan / korumalı, dışarıdan 0 ({taranan} dosya) · "
          "L lobi tuşu kuyruk okunmadan kapalı")
    return 0


if __name__ == "__main__":
    sys.exit(main())
