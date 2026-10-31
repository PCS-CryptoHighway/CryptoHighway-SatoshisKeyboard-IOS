#!/usr/bin/env python3
"""
LWC DİKEY SÜRÜKLEME NÖBETİ — Train kalıp grafiğinde fiyat ekseni sürüklemesi
ölçeği bozamaz; öteki ekranlarda CH 1.3 davranışı kalır
(sk-lwc-dikey, KUYRUK başı, TF 2013 öncesi, 2026-10-30; d1 orkestra kararı)

═══ NEDEN DOĞDU ═════════════════════════════════════════════════════════════
534-f bulgusu (DEVIR-534 «grafiğe dikey sürükleme LWC fiyat ölçeğini
bozuyor»). SK-lwc klonunda ölçüldü (`karne/lwc-dikey/once/`): Pro ETH
grafiğinde sağdaki fiyat ekseninin üstünde aşağı sürükleme ölçeği
2.240–2.400'den 2.140–2.500'e açtı, eğri yassılaştı; 15 sn canlı tikten sonra
da geri dönmedi. Telefonda eksen ~60 pt'lik sağ şerittir: Train / Terminal /
Arena sayfasını kaydıran başparmak oraya değer.

Kök gömülü LWC 4.0'da (`lightweight-charts.js`, paket 5394d40f) TEK yoldur:
fiyat ekseni widget'ı `handleScale.axisPressedMouseMove.price` açıkken
`scaleTo` çağırır ve o işlev `autoScale:false` yazar
(`ro(t){…this.La({Fn:!1})…}`). Paneldeki dikey sürükleme `autoScale` açıkken
fiyatı hiç kaydırmaz (`jo(t,i,n){i.Ia()||…}`), yani tek kapı eksendir.

═══ ORKESTRA KARARI d1 (938ef051, denetim DENETIM-INIS-LWC-DIKEY-2026-10-30) ══
Eksiltme yasak: CH 1.3'te fiyat ekseni sürüklemesi vardı (iOS LWC varsayılanı;
RN Terminal açıkça `axisPressedMouseMove: true`) ve çift dokunuş geri alıyordu
→ Terminal · Pro · Classic · Arena · LSA'da AÇIK kalır. Train kalıp grafikleri
(tp-sl-tur P01/P05 · cagri P03 · bolge P04) pilot/M0 gibi sabit ölçekli:
orada KAPALI (TP/ENTRY/SL çizgisi ekrandan düşmez).

═══ YEDİ YASA ═══════════════════════════════════════════════════════════════
  L1 · BAYRAK KURULUMDA — `TradingChart` `var fiyatEkseniOlceklenir: Bool = true`
       taşır; `makeUIView` kurucudan ÖNCE `options.handleScale` yazar ve
       `AxisPressedMouseMoveOptions(… price: fiyatEkseniOlceklenir)` verir
       (yorum sayılmaz; sabit `true`/`false` da kırmızı — çağıran karar verir).
  L1b · KÖPRÜ — `SKFiyatGrafigi` aynı adlı `= true` özelliği taşır ve
       `TradingChart(`a `fiyatEkseniOlceklenir: fiyatEkseniOlceklenir` geçirir.
  L2 · TEK KURUCU — `LightweightCharts(options:` yalnız `TradingChart.swift`te.
  L3 · YENİDEN YAZAN YOK — `handleScale` uygulamada yalnız L1 atamasında.
  L4 · OTOMATİK ÖLÇEK — sağ fiyat ölçeği `autoScale: true`.
  L5 · REPO ÇAPI — `autoScale: false` ya da `PriceScaleOptions(autoScale:` hiçbir
       Swift dosyasında yok (başka yoldan otomatik ölçeği kapatan kaçış kör
       kalmasın; TradingChart'ın kendi `LCPriceScaleOpts` takma adı L4'te).
  L6 · KİM KAPATIR — `CryptoHighway/SK/Train/` altındaki her `SKFiyatGrafigi(`
       / `TradingChart(` çağrısı `fiyatEkseniOlceklenir: false` verir;
       Train dışındaki çağrılar bayrağı HİÇ vermez (varsayılan açık, CH 1.3) —
       tek istisna `SKFiyatGrafigi.swift`in L1b köprüsü.
       Blok 544 (R3 · KARAR 142): Train kalıpları `SKTrainGrafigi(` çağırır;
       sarmalayıcı `TradingChart(`a `false` verir, kalıp çağrısı bayrağı HİÇ
       taşımaz (çağırana açılmaz) ve Train dışında çağrılmaz. Sayım ≥ 5 =
       sarmalayıcının `TradingChart(`ı + 4 kalıp (tp-sl-tur · cagri · bolge · sinyal).

  ⓘ JS ÇAPASI — diskte gömülü LWC JS'i bulunursa (DerivedData paket
     kopyası) iki önerme okunur: (a) eksen fiyat sürüklemesi
     `axisPressedMouseMove.price` ile kapılı, (b) `scaleTo` `Fn:!1` yazar.
     Bulunamazsa satır «ölçülemedi» der; yasaların hükmü değişmez (kaynak bu
     depoda değil, kanıt `DURUM.md` sk-lwc-dikey satırında). Bulunup
     önermeler tutmazsa kırmızı: paket değişti, kök yeniden ölçülmeli.

═══ VAKUM ÇAPASI ════════════════════════════════════════════════════════════
`TradingChart` çağrı noktaları sayılır (≥ ASGARI_CAGRI); daha azı taramanın
boşa koştuğunu gösterir. L1 okuyucusu sentetik parçada iki yönden sınanır.
"""
from __future__ import annotations

import glob
import os
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
GRAFIK = KAYNAK / "NewComponents" / "Crypto" / "TradingChart.swift"
SARMAL = KAYNAK / "SK" / "Terminal" / "SKFiyatGrafigi.swift"
TRAIN = KAYNAK / "SK" / "Train"
BAYRAK = "fiyatEkseniOlceklenir"
ASGARI_TRAIN = 5  # SKTrainGrafigi'nin TradingChart'ı + tp-sl-tur · cagri · bolge · sinyal (Blok 544)
# 10-30 ölçüm: TradingChart( 3 yerde (SKFiyatGrafigi · CryptoView · CoinDetailView);
# SKFiyatGrafigi( 7 yerde (Terminal · Arena düello · Arena royale · LSA ·
# Train tp-sl-tur P01/P05 · cagri P03 · bolge P04).
# 10-31 Blok 544: Train kalıpları `SKTrainGrafigi(`e geçti → TradingChart( 4
# (+ SKTrainGrafigi), SKFiyatGrafigi( 4 (Terminal · Arena düello · royale · LSA).
ASGARI_CAGRI = 4
ASGARI_FIYAT_GRAFIGI = 4
TRAIN_SARMAL = "SKTrainGrafigi"

sys.path.insert(0, str(KOK / "tools" / "ortak"))
try:
    from kaynak import yorumsuz  # type: ignore
except Exception:  # pragma: no cover
    yorumsuz = None

ATAMA = re.compile(r"options\.handleScale\s*=\s*(.*?)\n\s*\)\)", re.S)


def eksen_bagli(kod: str) -> str | None:
    """L1: özellik + yorumsuz `makeUIView`de handleScale ataması `price: <bayrak>`."""
    if not re.search(rf"\bvar {BAYRAK}: Bool = true\b", kod):
        return f"`var {BAYRAK}: Bool = true` özelliği yok"
    m = re.search(r"func makeUIView\(context: Context\) -> LightweightCharts \{(.*?)\n    \}", kod, re.S)
    if not m:
        return "`makeUIView` bulunamadı"
    govde = m.group(1)
    a = ATAMA.search(govde + "\n))")
    if not a:
        return "`options.handleScale` ataması yok (LWC varsayılanı: her yerde açık, Train dahil)"
    deger = a.group(1)
    if "AxisPressedMouseMoveOptions(" not in deger:
        return "`handleScale` `AxisPressedMouseMoveOptions` taşımıyor"
    p = re.search(r"\bprice:\s*([A-Za-z]+)", deger)
    if not p or p.group(1) != BAYRAK:
        return f"eksen fiyat sürüklemesi `price: {p.group(1) if p else '—'}` (`{BAYRAK}` olmalı)"
    if govde.find("options.handleScale") > govde.find("LightweightCharts(options: options)"):
        return "`handleScale` kurucudan SONRA yazılıyor (kurulum seçeneğine girmez)"
    return None


def cagrilar(k: str, ad: str) -> list[str]:
    """`ad(` çağrılarının tam argüman metni (parantez dengeli)."""
    out = []
    for m in re.finditer(rf"\b{ad}\(", k):
        d, i = 1, m.end()
        while i < len(k) and d:
            d += {"(": 1, ")": -1}.get(k[i], 0)
            i += 1
        out.append(k[m.end():i - 1])
    return out


def okuyucu_sinavi() -> str | None:
    iyi = (f"    var {BAYRAK}: Bool = true\n"
           "    func makeUIView(context: Context) -> LightweightCharts {\n"
           "        options.handleScale = .options(HandleScaleOptions(\n"
           f"            axisPressedMouseMove: .options(AxisPressedMouseMoveOptions(time: true, price: {BAYRAK}))\n"
           "        ))\n"
           "        let chart = LightweightCharts(options: options)\n"
           "    }\n")
    for kotu in (iyi.replace(f"price: {BAYRAK}", "price: false"),
                 iyi.replace(f"price: {BAYRAK}", "price: true")):
        if eksen_bagli(kotu) is None:
            return "L1 okuyucusu sabit `price:` değerini yeşil gördü"
    if eksen_bagli(iyi) is not None:
        return f"L1 okuyucusu doğruyu kırmızı gördü: {eksen_bagli(iyi)}"
    if cagrilar("A(x, B(y), z: C(1)) A(q)", "A") != ["x, B(y), z: C(1)", "q"]:
        return "çağrı okuyucusu parantez dengesini kaçırdı"
    return None


def js_capasi() -> str:
    """ⓘ satırı; önerme tutmazsa '🔴' ile başlar."""
    adaylar = glob.glob(os.path.expanduser(
        "~/Library/Developer/Xcode/DerivedData/*/SourcePackages/checkouts/"
        "LightweightChartsIOS/Sources/LightweightCharts/Assets/lightweight-charts.js"))
    if not adaylar:
        return "ⓘ JS çapası ölçülemedi (gömülü LWC JS diskte yok; L1–L4 hükmü değişmez)"
    js = Path(adaylar[0]).read_text(encoding="utf-8", errors="replace")
    a = "Lightweight Charts v4.0.0" in js[:400]
    b = re.search(r"if\(null===this\.\w+\|\|!this\.un\.handleScale\.axisPressedMouseMove\.price\)return;"
                  r"const i=this\.tn\.Bf\(\)\.Ut\(\),n=this\.tn\.Qf\(\),s=this\.\w+;i\.Vo\(", js)
    c = re.search(r"if\(null===this\.Ca\)return;this\.La\(\{Fn:!1\}\)", js)
    if a and b and c:
        return "ⓘ JS çapası: LWC 4.0.0 · eksen sürüklemesi `axisPressedMouseMove.price` kapılı · scaleTo `autoScale:false` yazar"
    return (f"🔴 JS çapası tutmadı (v4.0.0 {bool(a)} · kapı {bool(b)} · Fn:!1 {bool(c)}) — "
            "gömülü LWC değişti, kök yeniden ölçülmeli")


def main() -> int:
    if yorumsuz is None:
        print("🔴 ÖLÇÜLEMEDİ: tools/ortak/kaynak.py yüklenemedi")
        return 2
    sinav = okuyucu_sinavi()
    if sinav:
        print(f"🔴 VAKUM — {sinav}")
        return 1
    if not GRAFIK.is_file():
        print(f"🔴 ÖLÇÜLEMEDİ: {GRAFIK.relative_to(KOK)} yok")
        return 2

    hata: list[str] = []
    kod = yorumsuz(GRAFIK.read_text(encoding="utf-8"))

    # ── L1 ────────────────────────────────────────────────────────────────
    l1 = eksen_bagli(kod)
    if l1:
        hata.append(f"L1 EKSEN — TradingChart: {l1}")

    # ── L1b ───────────────────────────────────────────────────────────────
    sarmal = yorumsuz(SARMAL.read_text(encoding="utf-8")) if SARMAL.is_file() else ""
    if not re.search(rf"\bvar {BAYRAK}: Bool = true\b", sarmal):
        hata.append(f"L1b KÖPRÜ — SKFiyatGrafigi: `var {BAYRAK}: Bool = true` yok")
    tc = cagrilar(sarmal, "TradingChart")
    if len(tc) != 1 or not re.search(rf"\b{BAYRAK}:\s*{BAYRAK}\b", tc[0]):
        hata.append(f"L1b KÖPRÜ — SKFiyatGrafigi: `TradingChart(` `{BAYRAK}: {BAYRAK}` geçirmiyor")

    # ── L2 · L3 · L5 · L6 + vakum sayımı ─────────────────────────────────
    cagri = fiyat = train_kapali = 0
    for p in sorted(KAYNAK.rglob("*.swift")):
        if "Arsiv" in p.parts:
            continue
        k = yorumsuz(p.read_text(encoding="utf-8"))
        rel = p.relative_to(KOK)
        if p != GRAFIK:
            if "LightweightCharts(options:" in k:
                hata.append(f"L2 TEK KURUCU — {rel}: LWC `TradingChart` dışında kuruluyor "
                            "(eksen bayrağı taşımaz)")
            if "handleScale" in k:
                hata.append(f"L3 YENİDEN YAZAN — {rel}: `handleScale` TradingChart dışında yazılıyor")
        if re.search(r"autoScale:\s*false\b", k) or "PriceScaleOptions(autoScale:" in k:
            hata.append(f"L5 REPO ÇAPI — {rel}: otomatik ölçeği kapatan yazım "
                        "(`autoScale: false` / `PriceScaleOptions(autoScale:`)")
        trainde = TRAIN in p.parents
        for arg in cagrilar(k, TRAIN_SARMAL):
            if not trainde:
                hata.append(f"L6 TRAIN — {rel}: `{TRAIN_SARMAL}(` Train dışında çağrılıyor")
            elif BAYRAK in arg:
                hata.append(f"L6 TRAIN — {rel}: `{TRAIN_SARMAL}(` `{BAYRAK}` taşıyor (sarmalayıcı hep kapalı)")
            else:
                train_kapali += 1
        for ad in ("SKFiyatGrafigi", "TradingChart"):
            for arg in cagrilar(k, ad):
                if ad == "TradingChart":
                    cagri += 1
                else:
                    fiyat += 1
                if trainde:
                    if re.search(rf"\b{BAYRAK}:\s*false\b", arg):
                        train_kapali += 1
                    else:
                        hata.append(f"L6 TRAIN — {rel}: `{ad}(` `{BAYRAK}: false` vermiyor "
                                    "(kalıp grafiği sabit ölçekli olmalı)")
                elif BAYRAK in arg and p != SARMAL:
                    hata.append(f"L6 CH 1.3 EŞLİĞİ — {rel}: `{ad}(` `{BAYRAK}` veriyor "
                                "(Train dışı varsayılan açık kalır; eksiltme yasak)")
    if train_kapali < ASGARI_TRAIN:
        hata.append(f"L6 TRAIN — `{BAYRAK}: false` veren Train çağrısı {train_kapali} "
                    f"(< {ASGARI_TRAIN}: SKTrainGrafigi + tp-sl-tur · cagri · bolge · sinyal)")
    if kod.count("handleScale") != 1:
        hata.append(f"L3 YENİDEN YAZAN — TradingChart.swift: `handleScale` {kod.count('handleScale')} "
                    "kez (yalnız L1 ataması olmalı)")

    # ── L4 ────────────────────────────────────────────────────────────────
    r = re.search(r"options\.rightPriceScale\s*=\s*LCPriceScaleOpts\((.*?)\)\n", kod, re.S)
    if not r or not re.search(r"autoScale:\s*true\b", r.group(1)):
        hata.append("L4 OTOMATİK ÖLÇEK — sağ fiyat ölçeği `autoScale: true` taşımıyor")

    if cagri < ASGARI_CAGRI or fiyat < ASGARI_FIYAT_GRAFIGI:
        print(f"🔴 VAKUM — `TradingChart(` {cagri} (< {ASGARI_CAGRI}) ya da "
              f"`SKFiyatGrafigi(` {fiyat} (< {ASGARI_FIYAT_GRAFIGI}); tarama boşa koştu")
        return 1

    js = js_capasi()
    if js.startswith("🔴"):
        hata.append(js[2:].strip())

    if hata:
        print("🔴 LWC DİKEY")
        for h in hata:
            print(f"   · {h}")
        return 1

    print(f"✅ lwc_dikey: fiyat ekseni sürüklemesi çağıranın bayrağında · Train {train_kapali} çağrı "
          f"kapalı · ötekiler varsayılan açık (CH 1.3) · tek kurucu · handleScale tek · "
          f"autoScale açık, repo çapı kapatan 0 · {cagri} TradingChart / {fiyat} SKFiyatGrafigi çağrısı")
    print(f"   {js}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
