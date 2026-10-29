#!/usr/bin/env python3
"""
LWC DİKEY SÜRÜKLEME NÖBETİ — fiyat ekseni sürüklemesi ölçeği bozamaz
(sk-lwc-dikey, KUYRUK başı, TF 2013 öncesi, 2026-10-30)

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

═══ DÖRT YASA ═══════════════════════════════════════════════════════════════
  L1 · EKSEN ÖLÇEKLEMESİ KAPALI — `TradingChart.makeUIView` kurulum
       seçeneklerinde `options.handleScale` `AxisPressedMouseMoveOptions`
       taşır ve `price:` değeri DÜZ `false`tır (yorum sayılmaz).
  L2 · TEK KURUCU — uygulamada `LightweightCharts(options:` yalnız
       `TradingChart.swift`te kurulur. Yeni bir LWC yüzeyi bu kapıdan geçmezse
       bayrağı taşımaz → kırmızı (rol kuralı: aynı grafik her yerde aynı).
  L3 · YENİDEN AÇAN YOK — `handleScale` adı uygulamada yalnız L1'in
       atamasında geçer (sonradan `applyOptions` ile açan kırmızı).
  L4 · OTOMATİK ÖLÇEK — sağ fiyat ölçeği `autoScale: true` kalır; L1 onu
       korur, L4 korunacak şeyin var olduğunu söyler.

  ⓘ JS ÇAPASI — diskte gömülü LWC JS'i bulunursa (DerivedData paket
     kopyası) iki önerme okunur: (a) eksen fiyat sürüklemesi
     `axisPressedMouseMove.price` ile kapılı, (b) `scaleTo` `Fn:!1` yazar.
     Bulunamazsa satır «ölçülemedi» der; L1–L4 hükmü değişmez (kaynak bu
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
# 10-30 ölçüm: TradingChart( 3 yerde (SKFiyatGrafigi · CryptoView · CoinDetailView);
# SKFiyatGrafigi( 7 yerde (Terminal · Arena düello · Arena royale · LSA ·
# Train tp-sl-tur P01/P05 · cagri P03 · bolge P04).
ASGARI_CAGRI = 3
ASGARI_FIYAT_GRAFIGI = 7

sys.path.insert(0, str(KOK / "tools" / "ortak"))
try:
    from kaynak import yorumsuz  # type: ignore
except Exception:  # pragma: no cover
    yorumsuz = None

ATAMA = re.compile(r"options\.handleScale\s*=\s*(.*?)\n\s*\)\)", re.S)


def eksen_kapali(kod: str) -> str | None:
    """L1: yorumsuz `makeUIView` gövdesinde handleScale ataması + price: false."""
    m = re.search(r"func makeUIView\(context: Context\) -> LightweightCharts \{(.*?)\n    \}", kod, re.S)
    if not m:
        return "`makeUIView` bulunamadı"
    govde = m.group(1)
    a = ATAMA.search(govde + "\n))")
    if not a:
        return "`options.handleScale` ataması yok (LWC varsayılanı: eksen sürüklemesi AÇIK)"
    deger = a.group(1)
    if "AxisPressedMouseMoveOptions(" not in deger:
        return "`handleScale` `AxisPressedMouseMoveOptions` taşımıyor"
    p = re.search(r"\bprice:\s*([A-Za-z]+)", deger)
    if not p or p.group(1) != "false":
        return f"eksen fiyat sürüklemesi `price: {p.group(1) if p else '—'}` (düz `false` olmalı)"
    if govde.find("options.handleScale") > govde.find("LightweightCharts(options: options)"):
        return "`handleScale` kurucudan SONRA yazılıyor (kurulum seçeneğine girmez)"
    return None


def okuyucu_sinavi() -> str | None:
    iyi = ("    func makeUIView(context: Context) -> LightweightCharts {\n"
           "        options.handleScale = .options(HandleScaleOptions(\n"
           "            axisPressedMouseMove: .options(AxisPressedMouseMoveOptions(time: true, price: false))\n"
           "        ))\n"
           "        let chart = LightweightCharts(options: options)\n"
           "    }\n")
    kotu = iyi.replace("price: false", "price: true")
    if eksen_kapali(iyi) is not None:
        return f"L1 okuyucusu doğruyu kırmızı gördü: {eksen_kapali(iyi)}"
    if eksen_kapali(kotu) is None:
        return "L1 okuyucusu `price: true`yu yeşil gördü"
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
    l1 = eksen_kapali(kod)
    if l1:
        hata.append(f"L1 EKSEN — TradingChart: {l1}")

    # ── L2 · L3 + vakum sayımı ───────────────────────────────────────────
    cagri = fiyat = 0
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
                hata.append(f"L3 YENİDEN AÇAN — {rel}: `handleScale` TradingChart dışında yazılıyor")
        cagri += len(re.findall(r"\bTradingChart\(", k))
        fiyat += len(re.findall(r"\bSKFiyatGrafigi\(", k))
    if kod.count("handleScale") != 1:
        hata.append(f"L3 YENİDEN AÇAN — TradingChart.swift: `handleScale` {kod.count('handleScale')} "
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

    print(f"✅ lwc_dikey: fiyat ekseni sürüklemesi kapalı (price: false) · tek kurucu · "
          f"yeniden açan 0 · autoScale açık · {cagri} TradingChart / {fiyat} SKFiyatGrafigi çağrısı")
    print(f"   {js}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
