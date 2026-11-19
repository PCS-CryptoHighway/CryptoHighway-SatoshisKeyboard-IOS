#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — X354 · X355 · X357: Piyasa'nın akış doğrulaması bulguları (TF 2017 doğrulama 0be0d890 · Y1 · Y2 · Y4, 2026-11-16)

Ölçüm `TF-2017-kanit/son-dogrulama-0be0d890/RAPOR-AKIS.md`; kanıt `TF-2017-kanit/x354-kare/`.

  S  SAHİPLİ KESME (X354 · Y1) — Fun › Piyasa açıkken Pro'ya gidip dönünce grafik çarkta kalıyordu, `/market/chart` hiç
     gitmiyordu (3 / 3). Mumlar ortaktır (`MarketViewModel`, Pro ↔ Piyasa ↔ CoinDetail): dönüşte Piyasa'nın bölümü
     `.task(id:)`la yeniden `start` diyor, Pro'nun `onDisappear` → `stop`u ertelenmiş bir `Task`ta `cancellables`ı
     siliyordu — o YENİ istek kesiliyor, `isLoading` havada kalıyordu. Şart: `private var grafikSahibi: String?`;
     `start(…, sahip: String? = nil)` sayacı artırdıktan sonra `grafikSahibi = sahip` yazar (istekten önce);
     `func stop(sahip: String? = nil)` `nonisolated` DEĞİL, `Task` açmaz, ilk iş `if let sahip, grafikSahibi != sahip
     { return }`, sonra `cancellables.removeAll()` ve kesilen isteğin bekleme bayrakları (`isLoading` ·
     `isLoadingTickers` — ikincisi havada kalınca `fetchAllTickers` kapısı bir daha açılmıyordu) iner;
     `grafigiDevret` sahibi bırakır (`grafikSahibi = nil`).
  C  ÇAĞRILAR — uygulamada her `marketVM.stop(` bir `sahip:` dizesi verir; o dosyanın her `marketVM.start(`ı AYNI
     sahibi verir; iki dosya aynı sahip dizesini paylaşmaz (birinin kesmesi ötekinin isteğini kesmesin). Sahipsiz
     `start` hiçbir sahipli `stop` ile kesilmez. X358 (tur 10 delta 2): isteği dosyanın kurduğu `MarketChartSection`
     atıyorsa (Fun › Piyasa `"piyasa"`) kurulum aynı `sahip:` dizesini verir ve bölümün `start`ı `sahip: sahip` iletir.
  K  KLAVYE HÂLİ (X355 · Y2) — soğuk açılışta Pro'ya girmeden Fun › Piyasa «KLAVYE YOK · İŞLEM İÇİN KUŞAN» diyordu:
     kaynağı `lfaVM.badgeSlots` (crypto yuvası 3) ve onu yalnız Pro'nun `MarketProvenanceLine`ı istiyordu.
     `MarketBottomControls` `.task`ında `if lfaVM.badgeSlots.isEmpty { lfaVM.fetchAllBadgeSlots() }`.
     Aynı rol: yuva hâlini OKUYAN her dosya (`isKeyboardEquipped` · `cryptoKeyboardLevel` · `keyboardLeverage` ·
     `badgeSlot(forSlot:` · `badgeSlots` · `badgeSlotsHali`) ya kendisi ister ya da onu kuran HER dosya ister
     (kendisi ya da kurduğu bir isteyen bileşen). Yeni okuyucu kendiliğinden denetime girer.
  E  EKSEN SÖZÜ (X357 · Y4) — 7GÜN ekseni «21:34 · 07:10 · 16:46» yazıyordu (tarih yok). `labelFormat` ayrı bir aralık
     listesiydi, pencere listesiyle (`defaultWindowSeconds`) ayrışmıştı. Şart: `labelFormat` pencereden türer
     (`switch` yok); `MarketIntervals.bilinen`in her aralığı için görünen 5 işaret (`fixedTicks`un 6.sı sağ uçta kırpılır) o biçimde AYRI söz basar
     ve pencere 1 günden uzunsa söz tarih taşır (saat biçimi değil). Biçimler: saat = saat + dakika · gün = gün + ay ·
     ay = ay + yıl. Eksen etiketi ve inceleme notu `xLabelFormat = labelFormat(for: interval)`ı okur.
     X401 (G-A2): çimdikle küçülen pencerede söz aynı kalıp işaretler sıklaşınca «10:13 · 10:13» yazıyordu. Söz ve
     işaretler artık GÖRÜNEN pencereden (`SKGrafikEksenIsaretleri.kur(bas: domainStart, son: domainEnd)` → `eksenBicimi(
     eksen.cozunurluk)`); `labelFormat(for:)` · `fixedTicks` geri gelemez. Pencere başına ayrı söz + 1 günden uzunda tarih
     ölçümü `x401_grafik_emir_guard` G'de swiftc altında (her aralığın varsayılan penceresi ve ¼'e dek her yakınlık).
  V1 VAKUM — kaynaklar okunur; okunamayan = 🔴.

Koşum: python3 tools/numbers/x354_piyasa_donus_guard.py · Mutasyon: `x354_piyasa_donus_mutasyon.py` (SK_X354_KOK=<kopya>).
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X354_KOK") or Path(__file__).resolve().parents[2])
APP = KOK / "CryptoHighway"
VM = APP / "ViewModel" / "MarketViewModel.swift"
KONTROL = APP / "Components" / "Market" / "MarketBottomControls.swift"
GRAFIK = APP / "Components" / "CryptoMarket" / "CandleStickGraph.swift"
ARALIK = APP / "Extensions&Enums" / "MarketIntervals.swift"
LFAVM = "ViewModel/LFAViewModel.swift"
ISTEK = "lfaVM.fetchAllBadgeSlots()"
OKUR = re.compile(r"lfaVM\.(?:isKeyboardEquipped|cryptoKeyboardLevel|keyboardLeverage|badgeSlot\(forSlot|badgeSlots\b|badgeSlotsHali)")


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"okunamadı: {p.name} ({e})")
        return ""


def kod(metin: str) -> str:
    """`//` yorumlarını ve dize dışı satır sonu yorumlarını atar (dizeler kalır)."""
    out = []
    for l in metin.splitlines():
        if l.strip().startswith("//"):
            continue
        i = l.find(" //")
        if i >= 0 and l[:i].count('"') % 2 == 0:
            l = l[:i]
        out.append(l)
    return "\n".join(out)


def govde(t: str, imza: str) -> str:
    i = t.find(imza)
    if i < 0:
        return ""
    j = t.find("{", i + len(imza) - 1 if imza.endswith("{") else i)
    if j < 0:
        return ""
    d = 0
    for k in range(j, len(t)):
        if t[k] == "{":
            d += 1
        elif t[k] == "}":
            d -= 1
            if d == 0:
                return t[j:k + 1]
    return ""


def cagrilar(t: str, ad: str) -> list[str]:
    """`marketVM.<ad>(` çağrılarının argüman metinleri (parantez dengeli)."""
    out = []
    for m in re.finditer(r"marketVM\." + ad + r"\(", t):
        d, k = 1, m.end()
        while k < len(t) and d:
            d += {"(": 1, ")": -1}.get(t[k], 0)
            k += 1
        out.append(t[m.end():k - 1])
    return out


def sahiplik(yasa: dict[str, list[str]], v: str) -> None:
    if not v:
        return
    if "    private var grafikSahibi: String?\n" not in v:
        yasa["S"].append("`private var grafikSahibi: String?` yok (son isteğin sahibi bilinmiyor)")
    st = govde(v, "    func start(")
    if not st:
        yasa["V1"].append("`start(` gövdesi bulunamadı")
    else:
        if not re.search(r"func start\([^)]*sahip: String\? = nil\s*\)", v):
            yasa["S"].append("`start` `sahip: String? = nil` almıyor")
        a, s, g = st.find("grafikIstekNo += 1"), st.find("grafikSahibi = sahip"), st.find("getChart(")
        if a < 0 or s < 0 or g < 0 or not (a < s < g):
            yasa["S"].append("`start` sahibi sayaçtan sonra, istekten önce yazmıyor (`grafikSahibi = sahip`)")
    if "nonisolated func stop" in v:
        yasa["S"].append("`stop` hâlâ `nonisolated` (ertelenmiş kesme görünen ekranın isteğini siler)")
    sp = govde(v, "    func stop(sahip: String? = nil)")
    if not sp:
        yasa["S"].append("`func stop(sahip: String? = nil)` yok")
    else:
        if "Task" in sp or "DispatchQueue" in sp:
            yasa["S"].append("`stop` kesmeyi erteliyor (`Task` / `DispatchQueue`): o arada atılan istek de kesilir")
        k, r = sp.find("if let sahip, grafikSahibi != sahip { return }"), sp.find("cancellables.removeAll()")
        if k < 0 or r < 0 or k > r:
            yasa["S"].append("`stop` sahibi kesmeden ÖNCE denetlemiyor (`if let sahip, grafikSahibi != sahip { return }`)")
        for bayrak in ("if isLoading { isLoading = false }", "if isLoadingTickers { isLoadingTickers = false }"):
            b = sp.find(bayrak)
            if b < 0 or (r >= 0 and b < r):
                yasa["S"].append(f"`stop` kesilen isteğin bayrağını indirmiyor (`{bayrak}` kesmeden sonra)")
    dv = govde(v, "    func grafigiDevret()")
    if not dv or "grafikSahibi = nil" not in dv:
        yasa["S"].append("`grafigiDevret` sahibi bırakmıyor (önceki sahibin `stop`u devredilen hâli bozar)")
    if v.count("grafikSahibi =") != 2:
        yasa["S"].append(f"`grafikSahibi` {v.count('grafikSahibi =')} yerde yazılıyor (2 olmalı: `start` · `grafigiDevret`)")


def bolum_cagrilari(t: str) -> list[str]:
    """`MarketChartSection(` kurulumlarının argüman metinleri (tanımın kendisi hariç)."""
    out = []
    for m in re.finditer(r"(?<!struct )\bMarketChartSection\(", t):
        d, k = 1, m.end()
        while k < len(t) and d:
            d += {"(": 1, ")": -1}.get(t[k], 0)
            k += 1
        out.append(t[m.end():k - 1])
    return out


def cagri_denetimi(yasa: dict[str, list[str]], dosyalar: list[tuple[str, str]]) -> tuple[int, int]:
    global bolum_iletir
    sahip_dosya: dict[str, str] = {}
    n_stop = n_start = 0
    bolum = next((t for rel, t in dosyalar if rel.endswith("Components/Market/MarketChartSection.swift")), "")
    bolum_iletir = bool(bolum) and "    var sahip: String? = nil\n" in bolum and any(
        re.search(r"\bsahip:\s*sahip\b", a) for a in cagrilar(bolum, "start"))
    for rel, t in dosyalar:
        for b in bolum_cagrilari(t):
            m = re.search(r'\bsahip:\s*"([^"]+)"', b)
            if m and sahip_dosya.setdefault(m.group(1), rel) != rel:
                yasa["C"].append(f"sahip \"{m.group(1)}\" iki dosyada: {sahip_dosya[m.group(1)]} · {rel}")
    for rel, t in dosyalar:
        stops, starts = cagrilar(t, "stop"), cagrilar(t, "start")
        if not stops:
            for a in starts:
                n_start += 1
                if "sahip:" in a:
                    m = re.search(r'sahip:\s*"([^"]+)"', a)
                    if m:
                        sahip_dosya.setdefault(m.group(1), rel)
            continue
        sahipler = set()
        for a in stops:
            n_stop += 1
            m = re.fullmatch(r'\s*sahip:\s*"([^"]+)"\s*', a)
            if not m:
                yasa["C"].append(f"{rel}: `marketVM.stop({a.strip()})` sahip dizesi vermiyor")
                continue
            sahipler.add(m.group(1))
        if len(sahipler) > 1:
            yasa["C"].append(f"{rel}: birden çok sahip ({', '.join(sorted(sahipler))})")
        if not sahipler:
            continue
        s = next(iter(sahipler))
        for a in starts:
            n_start += 1
            if not re.search(r'sahip:\s*"' + re.escape(s) + r'"', a):
                yasa["C"].append(f"{rel}: `marketVM.start(` `sahip: \"{s}\"` vermiyor (kendi `stop`u kendi isteğini kesemez)")
        # X358 · tur 10 delta 2: isteği dosyanın kurduğu grafik bölümü atıyorsa (Piyasa) bölüm AYNI sahibi alır ve
        # bölümün `start`ı onu iletir — yoksa `stop` hiç kesmez (isStarted açık kalır) ya da sahipsiz keser.
        bolumler = bolum_cagrilari(t)
        if not starts and not bolumler:
            yasa["C"].append(f"{rel}: `stop(sahip: \"{s}\")` var ama dosyada ne `marketVM.start(` ne `MarketChartSection(` var "
                             "(kesme kendi isteğini bulamaz)")
        # X358 tur 13 delta: dosya hem kendisi başlatıp hem bölüm kursa da bölüm aynı sahibi alır ve iletir.
        if any(not re.search(r'\bsahip:\s*"' + re.escape(s) + r'"', b) for b in bolumler):
            yasa["C"].append(f"{rel}: `MarketChartSection(` `sahip: \"{s}\"` almıyor (kesme bölümün isteğini bulamaz)")
        elif bolumler and not bolum_iletir:
            yasa["C"].append("MarketChartSection `start`ı kendi `sahip`ini iletmiyor (`sahip: sahip`)")
        if s in sahip_dosya and sahip_dosya[s] != rel:
            yasa["C"].append(f"sahip \"{s}\" iki dosyada: {sahip_dosya[s]} · {rel}")
        sahip_dosya.setdefault(s, rel)
    if n_stop == 0:
        yasa["V1"].append("hiç `marketVM.stop(` bulunamadı (tarama boş)")
    return n_stop, n_start


def sunumsuz(t: str) -> str:
    """`.sheet(…) { … }` / `.fullScreenCover(…) { … }` bloklarını atar: sunumda kurulan bileşen ekranın açılışında istemez."""
    for anahtar in (".sheet(", ".fullScreenCover("):
        while True:
            i = t.find(anahtar)
            if i < 0:
                break
            k, d = i + len(anahtar), 1
            while k < len(t) and d:
                d += {"(": 1, ")": -1}.get(t[k], 0)
                k += 1
            j = k
            while j < len(t) and t[j] in " \t\n":
                j += 1
            if j < len(t) and t[j] == "{":
                d, j = 1, j + 1
                while j < len(t) and d:
                    d += {"{": 1, "}": -1}.get(t[j], 0)
                    j += 1
                k = j
            t = t[:i] + t[k:]
    return t


def acilista_ister(t: str) -> bool:
    """Yuva hâlini ekranın açılışında (`.task {` ya da `.onAppear {` gövdesinde) istiyor mu (çek-yenile sayılmaz)."""
    for m in re.finditer(r"\.(?:task|onAppear) \{", t):
        if ISTEK in govde(t[m.start():], "{"):
            return True
    return False


def klavye(yasa: dict[str, list[str]], kontrol: str, dosyalar: list[tuple[str, str]]) -> int:
    if kontrol and not re.search(r"\.task \{\s*if lfaVM\.badgeSlots\.isEmpty \{ lfaVM\.fetchAllBadgeSlots\(\) \}", kontrol):
        yasa["K"].append("MarketBottomControls yuva hâlini istemiyor (soğuk açılışta Pro'ya girmeden «KLAVYE YOK»)")
    tip_dosya: dict[str, str] = {}
    for rel, t in dosyalar:
        for m in re.finditer(r"\bstruct (\w+)\s*:\s*View\b", t):
            tip_dosya.setdefault(m.group(1), rel)
    isteyen = {rel for rel, t in dosyalar if acilista_ister(t)}
    isteyen_tipler = {tp for tp, r in tip_dosya.items() if r in isteyen}

    def karsilar(rel: str, t: str) -> bool:
        if rel in isteyen:
            return True
        ts = sunumsuz(t)
        return any(re.search(r"\b" + tp + r"\(", ts) for tp in isteyen_tipler if tip_dosya.get(tp) != rel)

    okuyucu = 0
    for rel, t in dosyalar:
        if rel == LFAVM or not OKUR.search(t):
            continue
        okuyucu += 1
        if karsilar(rel, t):
            continue
        tipler = [tp for tp, r in tip_dosya.items() if r == rel]
        kuranlar = [(r2, t2) for r2, t2 in dosyalar if r2 != rel and any(re.search(r"\b" + tp + r"\(", t2) for tp in tipler)]
        if not kuranlar:
            yasa["K"].append(f"{rel}: yuva hâlini okuyor, açılışta istemiyor ve onu kuran dosya yok")
        for r2, t2 in kuranlar:
            if not karsilar(r2, t2):
                yasa["K"].append(f"{rel}: {r2} onu kuruyor ama ekranın açılışında yuva hâlini kimse istemiyor "
                                 "(soğuk açılışta bilinmeyen «yok» olur)")
    if okuyucu == 0:
        yasa["V1"].append("yuva hâli okuyucusu bulunamadı (tarama boş)")
    return okuyucu


def saniye(ifade: str) -> int:
    n = 1
    for p in ifade.split("*"):
        n *= int(p.strip())
    return n


def eksen(yasa: dict[str, list[str]], g: str, aralik: str) -> int:
    if not g or not aralik:
        return 0
    pg = govde(g, "private func defaultWindowSeconds(for interval: String) -> TimeInterval")
    pencere = {m.group(1): saniye(m.group(2)) for m in re.finditer(r'case "(\w+)": return ([\d\s*]+?)\s*(?:\n|$)', pg)}
    dm = re.search(r"default: return ([\d\s*]+?)\s*\n", pg)
    if not pencere or not dm:
        yasa["V1"].append("pencere işlevi okunamadı")
        return 0
    # X401 (G-A2): söz ve işaretler GÖRÜNEN pencereden (`SKGrafikEksenIsaretleri`); aralık başına ayrı biçim listesi
    # (`labelFormat(for:)`, X357) ve eşit bölme (`fixedTicks`) geri gelemez. Her aralığın varsayılan penceresinde ve
    # çimdikle inilen her pencerede (¼'e dek) işaretlerin AYRI söz bastığı + 1 günden uzun pencerede tarih taşıdığı
    # `x401_grafik_emir_guard` G'de swiftc altında KOŞAR (bu nöbetin eski Python benzetimi oraya taşındı, gevşemedi).
    for satir, neden in (
        ("let eksen: SKGrafikEksenIsaretleri.Sonuc = SKGrafikEksenIsaretleri.kur(bas: domainStart, son: domainEnd)",
         "işaretler görünen pencereden kurulmuyor"),
        ("let xLabelFormat: Date.FormatStyle = eksenBicimi(eksen.cozunurluk)", "eksen sözü işaret adımının çözünürlüğünü okumuyor"),
        ("let ticks: [Date] = eksen.anlar", "eksen işaretleri `SKGrafikEksenIsaretleri`nden gelmiyor"),
        ("AxisMarks(values: ticks)", "eksen işaretleri `ticks`i okumuyor"),
        ("Text(verbatim: xLabelFormat.format(d)).font(.caption)", "eksen etiketi `xLabelFormat`ı okumuyor"),
        ("AxisValueLabel { Text(verbatim: xLabelFormat.format(d)).fixedSize().hidden().frame(width: 0) }", "eksen sözünün yer tutucusu `xLabelFormat`ı okumuyor"),
    ):
        if satir not in g:
            yasa["E"].append(neden)
    for eski in ("fixedTicks(", "labelFormat(for:"):
        if eski in g:
            yasa["E"].append(f"`{eski}` geri geldi (pencereyi eşit bölen işaret / aralığa bağlı söz)")
    eb = govde(g, "private func eksenBicimi(_ c: SKGrafikEksenIsaretleri.Cozunurluk) -> Date.FormatStyle")
    eslem = dict(re.findall(r"case \.(\w+): return \.(\w+)", eb))
    beklenen = {"saniye": "HHmmss24", "dakika": "HHmm24", "gunSaat": "ddMMMHHmm", "gun": "ddMMM", "ay": "MMMYYYY"}
    if eslem != beklenen:
        yasa["E"].append(f"çözünürlük → biçim eşlemesi bozuk ({eslem or 'okunamadı'})")
    # X360: biçimlerin alanları saf dosyada (`SKGrafikEksenBicimi`, uygulama dili + 24 saat; x358 nöbeti swiftc'de koşar).
    bicimler = {"HHmm24": ("saat", ("hour", "minute")), "ddMMM": ("gunAy", ("day", "month")), "MMMYYYY": ("ayYil", ("month", "year")),
                "HHmmss24": ("saatSaniye", ("hour", "minute", "second")), "ddMMMHHmm": ("gunAySaat", ("day", "month", "hour", "minute"))}
    saf = kod(oku(APP / "NewComponents" / "Crypto" / "SKGrafikEksenBicimi.swift", {"V1": []}))
    for ad, (isim, alan) in bicimler.items():
        m = re.search(r"fileprivate static var " + ad + r": Date\.FormatStyle \{\s*([^}]*)\}", g)
        sg = govde(saf, f"static func {isim}(_ kimlik: String) -> Date.FormatStyle")
        if not m or f"SKGrafikEksenBicimi.{isim}(SKEksenJS.yerel(AppLocale.paraDili))" not in m.group(1) \
                or any("." + a + "(" not in sg for a in alan):
            yasa["E"].append(f"`{ad}` biçimi uygulama dilinde {' + '.join(alan)} değil")
    tick = re.search(r"static let tick: \[String\] = \[([^\]]*)\]", aralik)
    uzun = re.search(r"static let uzun: \[String\] = \[([^\]]*)\]", aralik)
    if not tick or not uzun:
        yasa["V1"].append("`MarketIntervals.tick` / `uzun` okunamadı")
        return 0
    return len(re.findall(r'"(\w+)"', tick.group(1) + "," + uzun.group(1)))


def main() -> int:
    yasa: dict[str, list[str]] = {"S": [], "C": [], "K": [], "E": [], "V1": []}
    v = kod(oku(VM, yasa))
    kontrol = kod(oku(KONTROL, yasa))
    g = kod(oku(GRAFIK, yasa))
    aralik = kod(oku(ARALIK, yasa))
    dosyalar: list[tuple[str, str]] = []
    if APP.is_dir():
        for p in sorted(APP.rglob("*.swift")):
            try:
                dosyalar.append((p.relative_to(APP).as_posix(), kod(p.read_text(encoding="utf-8"))))
            except OSError as e:
                yasa["V1"].append(f"okunamadı: {p.name} ({e})")
    if len(dosyalar) < 500:
        yasa["V1"].append(f"yalnız {len(dosyalar)} Swift dosyası (tarama eksik)")
    sahiplik(yasa, v)
    n_stop, n_start = cagri_denetimi(yasa, dosyalar)
    okuyucu = klavye(yasa, kontrol, dosyalar)
    n_aralik = eksen(yasa, g, aralik)
    kirmizi = {k: x for k, x in yasa.items() if x}
    if kirmizi:
        print("🔴 x354_piyasa_donus:")
        for k, x in kirmizi.items():
            for s in x:
                print(f"   {k}  {s}")
        return 1
    print(f"✅ x354_piyasa_donus: S kesme sahipli, aynı turda, bayraklar iner, devir sahibi bırakır · "
          f"C {n_stop} `stop` · {n_start} `start` sahibiyle tutarlı · K yuva hâli {okuyucu} okuyucu, hepsi isteyen ekranda "
          f"(Piyasa dahil) · E {n_aralik} aralık: eksen görünen pencereden (`SKGrafikEksenIsaretleri`), söz adımın çözünürlüğünde · "
          f"{len(dosyalar)} Swift dosyası")
    return 0


if __name__ == "__main__":
    sys.exit(main())
