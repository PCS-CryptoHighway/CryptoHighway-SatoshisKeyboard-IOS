#!/usr/bin/env python3
"""X345 HAZIR SİNYALİ HEDEF TABLOSUNDA — TF 2017 öncesi (2026-11-16) · mutasyon: x345_hazir_sinyali_mutasyon.py

Yönlendirici her itmede 120 ms'lik perde süresi kurar (`MainFlowRouter.triggerNavLoading`); hedef «hazır» sinyali
vermezse süre dolar ve yükleme perdesi (`ReaderLoadingView`) KURULMUŞ ekranın üstünde açılıp 450 ms durur. Sinyalin
tek evi `.pageTitle` idi (`PageTitleModifier`), yani sinyal başlığa bağlıydı: başlığı kendi çizen, hiç başlık yazmayan
ve başlığı yalnız Classic'te yazan SK sayfaları (`if kabukIcinde { … } else { ….pageTitle(…) }`; itilen ekranda
`SKItilenKabuk` `skKabukIcinde`i açar) sinyal vermiyordu. Ölçüm ve sayım: `TF-2017-kanit/x345-kare/OLCUM.md`.
Kök tek yerde kapandı: hedef tablosunun kendisi (`destinationView(for:)`) sinyali verir.

ROL: «itilen her hedef hazır sinyali verir ya da listede gerekçesiyle muaftır».

  K  KÖK — `destinationView(for:)` gövdesi TEK `Group { switch screen { … } }` + değiştirici zinciri; zincirde
     `.onAppear { [weak self] in self?.hedefGorundu() }` (hedef göründü) VE
     `.onChange(of: screen) { [weak self] _, _ in self?.hedefGorundu() }` (yığın boşaltılıp aynı turda yeniden
     itilince üstteki ekran YERİNDE değişir, `Group` yeniden görünmez: çekmece › DİĞER · SK satırı,
     `SKKabukDurumu.raydaAc`). `Group`tan önce ve `switch`in yanında başka görünüm yok
     (tablonun dışına hedef çizilmez), `switch`te `default` yok, `Screen`in her durumu `switch`te ve tersi (yeni
     hedef tabloya girmeden derlenmez; girince sinyali taşır).
  S  SİNYAL SÖZLEŞMESİ — `hedefGorundu`: ilk satır `guard curtainArmedSession != nil else { return }` (bilerek açılan
     `extendLoading` perdesine ve boşta hâle dokunmaz), süreyi düşürür, `isLoadingDestination`a yalnız perde AÇIKKEN
     yazar (`guard isLoadingDestination else { return }` yazmadan önce) → perde kapalıyken `@Published` yayın yok:
     başlıklı ekranın `dismissNavLoading`i ile ÇİFT SİNYAL zararsız. `triggerNavLoading` süreyi kurar (120 ms),
     `extendLoading` süreyi düşürür, `dismissNavLoading` aynen (süre + görev + perde).
  B  BAĞLAMA — `navigationDestination(for: MainFlowRouter.Screen.self)` yazan her yer hedefi
     `router.destinationView(for:` ile çizer (tabloyu atlayan ikinci bağlama yok); `destinationView(for:` çağıran
     dosyalar sınıflı (`CAGIRANLAR`), yenisi sınıflanmadan 🔴.
  A  KURAN — perde süresini yalnız `MainFlowRouter` kurar (`triggerNavLoading(` başka dosyada yok); kuran her
     fonksiyon ardından KOŞULSUZ bir yığına iter (`…Path.append(`). İtmeyen dalı olan fonksiyonlar `ITMESIZ`
     listesinde gerekçesiyle durur (X345'te açık istisnaydı; X348 ölçtü ve kökte kapattı: itmesiz turda kurulan
     süre tur sonunda düşer, `x348_perde_itme_guard` yasa T — liste artık ENVANTERDİR); liste dışı itmesiz kuruluş
     🔴, listedeki fonksiyon koşulsuz itmeye dönerse satırı silinir (🔴 ile hatırlatır).
  M  MUAF — perdeyi BİLEREK isteyen hedef `extendLoading`i kendi çağırır; çağıran her dosya `MUAF`ta gerekçesiyle
     durur (bugün 0 çağrı, liste boş: 11-16 sayımında gerçekten perde bekleyen hedef çıkmadı — her hedef kendi
     yüzeyinde BAĞLANIYOR / boş hâl çiziyor). Listede olmayan çağrı 🔴; listede olup çağırmayan satır 🔴.
  T  BAŞLIK SİNYALİ DURUR — `PageTitleModifier` `router.dismissNavLoading()` çağırmaya devam eder (Classic sekme
     kökleri ve tablo dışı yüzeyler sinyali oradan verir; eksiltme yok).
  V1 ÖLÇÜLEBİLİRLİK — dosyalar okunur, çıpalar bulunur; değilse 🔴.

Kök: `SK_X345_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X345_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
ROUTER = UYG / "Routing" / "MainFlowRouter.swift"
BASLIK = UYG / "Components" / "Common" / "PageTitleModifier.swift"

SINYAL = ".onAppear { [weak self] in self?.hedefGorundu() }"
YERINDE = ".onChange(of: screen) { [weak self] _, _ in self?.hedefGorundu() }"

# `destinationView(for:` çağıran dosyalar → rol. Yeni çağıran buraya gerekçesiyle girer.
CAGIRANLAR = {
    "View/MainTabView.swift": "Classic yığınlarının bağlaması (`withRouterDestinations`)",
    "SK/Kabuk/SKKabuk.swift": "SK yığınlarının bağlaması (`skRotaHedefleri`) + `SKItilenKabuk`",
    "SK/Ekranlar/SKRayKoku.swift": "dünya-içi kök (`SKRayEkrani`): itilmez, süre kurulmaz; sinyal boşta hâlde ilk satırda döner",
    "SK/Kabuk/SKIsitmaPrototipi.swift": "DEBUG ısıtma ölçümü: pencere dışı ağaç; sinyal boşta hâlde ilk satırda döner",
}

# Perde süresini kurup HER dalda itmeyen fonksiyonlar. X345'te açık istisnaydı (ölçülemedi); X348 ölçtü
# (`TF-2017-kanit/x348-kare/OLCUM.md`) ve KÖKTE kapattı: itmesiz turda kurulan süre tur sonunda düşer
# (`x348_perde_itme_guard` yasa T), perde açılmaz. Liste envanterdir: dokunuş sesi + kare hızı talebi için süreyi
# kuran ama itmeyen dal bilerek yazılır. Fonksiyon → gerekçe.
ITMESIZ = {
    "pushActivity": "Classic'te Activity sekmedir: yığın boşalır + sekme değişir, itme yok (SK dalı `skPushActivity`e gider, iter)",
    "navigateToTerminal": "SK'de `.signal` dünya değişimidir; `.newTerminal` zaten üstteyse yeniden itilmez (Classic + SK)",
}

# Perdeyi bilerek isteyen hedefler: `extendLoading(` çağıran dosya → gerekçe. Bugün boş.
MUAF: dict[str, str] = {}


def kodsuz(s: str) -> str:
    return "\n".join(l.split("//")[0] if "//" in l and '"' not in l.split("//")[0] else l for l in s.split("\n")
                     if not l.strip().startswith("//"))


def blok(t: str, i: int) -> tuple[int, int]:
    """`i`den sonraki ilk `{` ile eşinin konumu (yoksa -1, -1)."""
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


def ust_duzey_durumlar(sw: str) -> list[str]:
    """`switch` gövdesinin KENDİ derinliğindeki `case` etiketleri (iç bloklardakiler sayılmaz)."""
    ad: list[str] = []
    d = 0
    for satir in sw.split("\n"):
        if d == 0:
            m = re.match(r"\s*case\s+(.*)", satir)
            if m:
                ad += re.findall(r"(?:let\s+)?\.(\w+)", m.group(1).split(":")[0])
        d += satir.count("{") - satir.count("}")
    return ad


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in ("K", "S", "B", "A", "M", "T", "V1")}
    try:
        r = kodsuz(ROUTER.read_text(encoding="utf-8"))
        b = kodsuz(BASLIK.read_text(encoding="utf-8"))
    except OSError as e:
        print(f"🔴 x345_hazir_sinyali:\n   V1  dosya okunamadı: {e}")
        return 1

    # ── K · kök ──────────────────────────────────────────────────────────────────────────────────────────
    hedef_sayisi = 0
    dv = govde(r, "func destinationView(for screen: Screen) -> some View")
    if not dv:
        yasa["V1"].append("`destinationView(for screen: Screen)` bulunamadı")
    else:
        if not dv.lstrip().startswith("Group {"):
            yasa["K"].append("`destinationView` gövdesi `Group {` ile başlamıyor (tablonun önünde başka görünüm / dal var)")
        gi = dv.find("Group {")
        j, k = blok(dv, gi) if gi >= 0 else (-1, -1)
        if j < 0:
            yasa["V1"].append("`destinationView` içinde `Group { … }` bloğu çözülemedi")
        else:
            ic, zincir = dv[j + 1:k], dv[k + 1:]
            if SINYAL not in zincir:
                yasa["K"].append(f"`Group`un değiştirici zincirinde hazır sinyali yok (`{SINYAL}`)")
            if YERINDE not in zincir:
                yasa["K"].append(f"`Group`un değiştirici zincirinde yerinde değişim sinyali yok (`{YERINDE}`) — "
                                 "yığın boşaltılıp yeniden itilince hedef sinyalsiz kalır")
            if re.search(r"\bswitch\b|\bcase\s+\.|\bGroup\s*\{", zincir):
                yasa["K"].append("`Group`tan SONRA ikinci bir dal / tablo var (sinyalin dışında hedef)")
            if not ic.lstrip().startswith("switch screen {"):
                yasa["K"].append("`Group`un içi `switch screen {` ile başlamıyor")
            si = ic.find("switch screen {")
            sj, sk = blok(ic, si) if si >= 0 else (-1, -1)
            if sj < 0:
                yasa["V1"].append("`switch screen { … }` bloğu çözülemedi")
            else:
                if ic[sk + 1:].strip():
                    yasa["K"].append("`Group`un içinde `switch`in yanında başka görünüm var")
                sw = ic[sj + 1:sk]
                if re.search(r"^\s*default\s*:", sw, re.M):
                    yasa["K"].append("`switch screen` `default` taşıyor (yeni hedef tabloya girmeden derlenir)")
                tablo = ust_duzey_durumlar(sw)
                en = govde(r, "enum Screen: Hashable")
                durumlar = re.findall(r"^\s*case\s+(\w+)", en, re.M) if en else []
                if not durumlar:
                    yasa["V1"].append("`enum Screen` durumları okunamadı")
                eksik = sorted(set(durumlar) - set(tablo))
                fazla = sorted(set(tablo) - set(durumlar))
                if eksik:
                    yasa["K"].append(f"`Screen` durumu tabloda yok: {', '.join(eksik)}")
                if fazla:
                    yasa["K"].append(f"tabloda `Screen`de olmayan durum: {', '.join(fazla)}")
                hedef_sayisi = len(set(tablo))
                if hedef_sayisi < 90:
                    yasa["V1"].append(f"hedef tablosu {hedef_sayisi} durum okudu (11-16: 94) — ayrıştırma bozuk")

    # ── S · sinyal sözleşmesi ────────────────────────────────────────────────────────────────────────────
    hg = govde(r, "func hedefGorundu()")
    if not hg:
        yasa["S"].append("`func hedefGorundu()` yok")
    else:
        satirlar = [s.strip() for s in hg.split("\n") if s.strip()]
        if not satirlar or satirlar[0] != "guard curtainArmedSession != nil else { return }":
            yasa["S"].append("`hedefGorundu` ilk satırı `guard curtainArmedSession != nil else { return }` değil "
                             "(bilerek açılan perdeyi / boşta hâli tanımıyor)")
        if "curtainArmedSession = nil" not in satirlar:
            yasa["S"].append("`hedefGorundu` kurulu süreyi düşürmüyor (`curtainArmedSession = nil`)")
        yaz = [n for n, s in enumerate(satirlar) if re.match(r"isLoadingDestination\s*=[^=]", s)]
        kapi = [n for n, s in enumerate(satirlar) if s == "guard isLoadingDestination else { return }"]
        if not yaz:
            yasa["S"].append("`hedefGorundu` açık perdeyi kapatmıyor (`isLoadingDestination = false`)")
        elif any(satirlar[n] != "isLoadingDestination = false" for n in yaz):
            yasa["S"].append("`hedefGorundu` perdeyi AÇIYOR (`isLoadingDestination = false` dışında yazım)")
        elif not kapi or kapi[0] > yaz[0]:
            yasa["S"].append("`hedefGorundu` perde kapalıyken de `@Published` alana yazıyor "
                             "(`guard isLoadingDestination else { return }` yazımdan önce değil) — çift sinyal fazladan yayın yapar")
        if "loadingDismissTask?.cancel()" not in satirlar:
            yasa["S"].append("`hedefGorundu` perdenin sönüş görevini iptal etmiyor")
        if re.search(r"\bpageTitle\b|\bextendLoading\b|triggerNavLoading|showCurtainNow", hg):
            yasa["S"].append("`hedefGorundu` sinyal dışında iş yapıyor")
    tn = govde(r, "func triggerNavLoading(")
    if "curtainArmedSession = mySession" not in tn or ".milliseconds(120)" not in tn \
            or "self.curtainArmedSession == mySession" not in tn:
        yasa["S"].append("`triggerNavLoading` 120 ms'lik süreyi kurmuyor / oturumla sınamıyor (sözleşme değişti)")
    el = govde(r, "func extendLoading(")
    if "curtainArmedSession = nil" not in el:
        yasa["S"].append("`extendLoading` kurulu süreyi düşürmüyor (`hedefGorundu` bilerek açılan perdeyi kapatır)")
    dn = [s.strip() for s in govde(r, "func dismissNavLoading()").split("\n") if s.strip()]
    if dn != ["curtainArmedSession = nil", "loadingDismissTask?.cancel()", "isLoadingDestination = false"]:
        yasa["S"].append("`dismissNavLoading` gövdesi değişti (süre + görev + perde)")

    # ── T · başlık sinyali durur ─────────────────────────────────────────────────────────────────────────
    if "router.dismissNavLoading()" not in b or "router.pageTitle = title" not in b:
        yasa["T"].append("`PageTitleModifier` artık `router.dismissNavLoading()` çağırmıyor / başlığı yazmıyor")

    # ── B · A · M · uygulama taraması ────────────────────────────────────────────────────────────────────
    cagiran: set[str] = set()
    muaf_bulunan: set[str] = set()
    baglama = 0
    for p in sorted(UYG.rglob("*.swift")):
        try:
            s = kodsuz(p.read_text(encoding="utf-8"))
        except OSError:
            continue
        rel = p.relative_to(UYG).as_posix()
        for m in re.finditer(r"navigationDestination\(for:\s*MainFlowRouter\.Screen\.self\)", s):
            baglama += 1
            j, k = blok(s, m.end())
            if j < 0 or "router.destinationView(for:" not in s[j:k]:
                yasa["B"].append(f"{rel}: `navigationDestination(for: MainFlowRouter.Screen.self)` hedefi "
                                 "`router.destinationView(for:` ile çizmiyor (tabloyu atlayan bağlama)")
        if rel != "Routing/MainFlowRouter.swift":
            if "router.destinationView(for:" in s:
                cagiran.add(rel)
            if re.search(r"\btriggerNavLoading\(", s):
                yasa["A"].append(f"{rel}: perde süresini yönlendiricinin dışından kuruyor (`triggerNavLoading(`)")
            if re.search(r"\bextendLoading\(", s):
                muaf_bulunan.add(rel)
    if baglama < 2:
        yasa["V1"].append(f"`Screen` bağlaması {baglama} yerde bulundu (11-16: 2 — Classic + SK)")
    for rel in sorted(cagiran - set(CAGIRANLAR)):
        yasa["B"].append(f"{rel}: `destinationView(for:` çağırıyor, `CAGIRANLAR`da sınıflı değil")
    for rel in sorted(set(CAGIRANLAR) - cagiran):
        yasa["B"].append(f"{rel}: `CAGIRANLAR`da duruyor ama artık çağırmıyor — satırını sil")
    for rel in sorted(muaf_bulunan - set(MUAF)):
        yasa["M"].append(f"{rel}: `extendLoading(` çağırıyor, `MUAF`ta gerekçesi yok (perde bekleme göstergesidir)")
    for rel in sorted(set(MUAF) - muaf_bulunan):
        yasa["M"].append(f"{rel}: `MUAF`ta duruyor ama `extendLoading(` çağırmıyor — satırını sil")
    for rel, neden in MUAF.items():
        if len(neden.strip()) < 20:
            yasa["M"].append(f"{rel}: `MUAF` gerekçesi boş / kısa")

    # ── A · kuran her fonksiyon iter ─────────────────────────────────────────────────────────────────────
    kuran = 0
    itmesiz_bulunan: set[str] = set()
    for m in re.finditer(r"^    (?:private )?func (\w+)\(", r, re.M):
        ad = m.group(1)
        if ad == "triggerNavLoading":
            continue
        j, k = blok(r, m.end())
        if j < 0:
            continue
        g = r[j + 1:k]
        if "triggerNavLoading(" not in g:
            continue
        kuran += 1
        sonra = g.split("triggerNavLoading(", 1)[1]
        kosulsuz = bool(re.search(r"\w+Path\.append\(", sonra)) and not re.search(r"\bif\b|\bguard\b|\breturn\b|\bswitch\b", sonra)
        if not kosulsuz:
            itmesiz_bulunan.add(ad)
    if kuran < 80:
        yasa["V1"].append(f"perde süresini kuran {kuran} fonksiyon bulundu (11-16: 94) — ayrıştırma bozuk")
    for ad in sorted(itmesiz_bulunan - set(ITMESIZ)):
        yasa["A"].append(f"`{ad}`: perde süresini kuruyor ama her dalda itmiyor — it ya da `ITMESIZ`e gerekçesiyle yaz "
                         "(perdeyi `x348_perde_itme_guard` yasa T tutar; envanter sessizce büyümez)")
    for ad in sorted(set(ITMESIZ) - itmesiz_bulunan):
        yasa["A"].append(f"`{ad}`: artık koşulsuz itiyor / süre kurmuyor — `ITMESIZ` satırını sil")

    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        print("🔴 x345_hazir_sinyali:")
        for k, v in kirmizi.items():
            for s in v:
                print(f"   {k}  {s}")
        return 1
    print(f"✅ x345_hazir_sinyali: K {hedef_sayisi} hedef tek `Group`ta, sinyal tabloda · S çift sinyal yayınsız · "
          f"B {baglama} bağlama + {len(cagiran)} çağıran sınıflı · A {kuran} kuran, itmesiz dal {len(ITMESIZ)} (X348 yasa T) · "
          f"M muaf {len(MUAF)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
